import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:pilot/core/widgets/permission_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart';
import 'package:pilot/features/home/presentation/requests_home_view.dart';
import 'package:pilot/features/home/presentation/incoming_request_view.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/core/notifications/pilot_gps_alert_service.dart';
import 'package:pilot/features/location/gps_warning_banner.dart';
import 'package:pilot/features/location/gps_watchdog.dart';
import 'package:pilot/features/location/location_gateway.dart';
import 'package:pilot/features/location/location_update_strategy.dart';
import 'package:pilot/features/money/presentation/earnings_tab.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/features/push/push_bootstrap.dart';
import 'package:pilot/features/push/topic_subscription.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pilot/features/push/data/devices_repository.dart';

class PilotHomeShell extends ConsumerStatefulWidget {
  const PilotHomeShell({super.key});

  @override
  ConsumerState<PilotHomeShell> createState() => _PilotHomeShellState();
}

class _PilotHomeShellState extends ConsumerState<PilotHomeShell>
    with WidgetsBindingObserver {
  var _index = 0;
  var _toggling = false;

  /// Set for 2 s after the first back press on an idle Requests tab; a second press then exits.
  var _exitArmed = false;
  Timer? _exitTimer;
  LocationUpdateStrategy? _location;
  late final GpsWatchdog _gpsWatchdog;

  /// A trip was seen this session. Once it ends while the pilot is Offline, polling and GPS stop again.
  var _hadActiveRide = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gpsWatchdog =
        GpsWatchdog(
            alerts: LocalGpsAlerts(copy: _gpsAlertCopy),
            isOnline: () => ref.read(pilotOnlineProvider),
            hasActiveRide: _rideIsActive,
            goOffline: () => _setOnline(false, auto: true),
          )
          ..warning.addListener(() {
            if (mounted)
              ref.read(gpsWarningProvider.notifier).state =
                  _gpsWatchdog.warning.value;
          });
    // A city change (new bootstrap) moves the city-topic subscription.
    ref.listenManual(bootstrapProvider, (_, _) {
      unawaited(
        syncCityTopic(
          ref.read(topicSubscriptionProvider),
          () => ref.read(bootstrapProvider).valueOrNull?.cityTopic,
        ),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      unawaited(_resumeLocationForActiveRide());
      await bootstrapPush(ref);
      final loc = await Permission.locationWhenInUse.status;
      final notif = await Permission.notification.status;
      await ref
          .read(devicesRepositoryProvider)
          .syncPermissions(
            locationPermission: loc.isGranted
                ? 'whileInUse'
                : loc.isPermanentlyDenied
                ? 'denied'
                : 'unknown',
            notificationPermission: notif.isGranted
                ? 'granted'
                : notif.isDenied
                ? 'denied'
                : 'unknown',
          );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _exitTimer?.cancel();
    unawaited(_location?.stop());
    _gpsWatchdog.dispose();
    super.dispose();
  }

  static const _activeRideStatuses = {
    'pilot_assigned',
    'pilot_arriving',
    'pilot_arrived',
    'in_progress',
  };

  bool _rideIsActive() => _activeRideStatuses.contains(
    ref.read(pilotOfferProvider).valueOrNull?['status'],
  );

  /// Notification copy in the pilot's chosen language (the service has no BuildContext of its own).
  GpsAlertCopy get _gpsAlertCopy => (kind) {
    final l10n = AppLocalizations.of(context);
    return switch (kind) {
      GpsAlertKind.graceWarning => (
        title: l10n.gpsOffGraceTitle,
        body: l10n.gpsOffGraceBody,
      ),
      GpsAlertKind.autoOffline => (
        title: l10n.gpsAutoOfflineTitle,
        body: l10n.gpsAutoOfflineBody,
      ),
      GpsAlertKind.activeRide => (
        title: l10n.gpsActiveRideTitle,
        body: l10n.gpsActiveRideBody,
      ),
    };
  };

  /// One GPS stream, started if it is not already running. Used for Online *and* for any active
  /// ride, so the rider keeps seeing the vehicle move even after an app restart or going offline.
  Future<void> _ensureLocation() async {
    _location ??= LocationUpdateStrategy(
      ref.read(pilotRideRepositoryProvider),
      onGpsDisabled: _gpsWatchdog.onGpsDisabled,
      onGpsEnabled: _gpsWatchdog.onGpsEnabled,
      onPermissionLost: _gpsWatchdog.onPermissionLost,
    );
    if (!_location!.running) await _location!.start();
  }

  /// App reopened mid-ride (killed while the pilot was in Google Maps, etc.) or back from background:
  /// ask the server for the active ride. A live ride restarts GPS and the ride poll even if the pilot never
  /// toggled Online; no ride clears whatever the screen still holds (rider / ops cancelled while away).
  Future<void> _resumeLocationForActiveRide() async {
    try {
      final offers = ref.read(pilotOfferProvider.notifier);
      final active = await ref.read(pilotRideRepositoryProvider).active();
      if (!mounted) return;
      if (active != null) {
        _hadActiveRide = true;
        await _ensureLocation();
        offers.startPolling();
      } else if (ref.read(pilotOnlineProvider) ||
          ref.read(pilotOfferProvider).valueOrNull != null) {
        await offers.refresh();
      }
    } catch (_) {
      // not signed in yet / offline: the online toggle and the listener below still cover it
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_resumeLocationForActiveRide());
      // Silent: picks up GPS turned back on in Settings (clears banner + notification) or still off.
      unawaited(_location?.recheck());
    }
  }

  /// The trip is over (finished, cancelled by the rider or by ops) and the pilot is not Online: stop the
  /// ride poll and the GPS stream we started for it. Online pilots keep polling for offers as before.
  void _endRidePollIfIdle() {
    _hadActiveRide = false;
    if (ref.read(pilotOnlineProvider)) return;
    ref.read(pilotOfferProvider.notifier).stopPolling();
    unawaited(_location?.stop());
    unawaited(_gpsWatchdog.reset());
  }

  /// Real GPS fix or null. Never a made-up fallback: the server checks this point
  /// against the service zones before letting the pilot go online.
  Future<(double, double)?> _coords() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _showOutsideArea(String message) async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.wrong_location_outlined),
        title: Text(l10n.outsideServiceAreaTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.okGotIt),
          ),
        ],
      ),
    );
  }

  /// Location permission denied: a snackbar is easy to miss and gives no way forward, so explain it and
  /// offer the app's Settings page (opened only from the tap).
  Future<void> _promptLocationPermission() async {
    final allowed = await PermissionSheet.location(context);
    if (allowed) unawaited(openAppSettings());
  }

  /// Plain flat dialog with one user-tapped action. Settings open only from that tap.
  Future<void> _promptTurnOnGps() async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.location_off_outlined),
        title: Text(l10n.gpsNeededPromptTitle),
        content: Text(l10n.gpsNeededPromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.okGotIt),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed) {
                unawaited(const GeolocatorGateway().openLocationSettings());
              }
            },
            child: Text(l10n.turnOnGps),
          ),
        ],
      ),
    );
  }

  /// [auto]: the GPS watchdog is switching the pilot Offline (not a tap), so no GPS fix is taken
  /// (GPS is off) and the "You are now Offline" notification is left in place.
  Future<void> _setOnline(bool online, {bool auto = false}) async {
    if (!auto) {
      unawaited(_gpsWatchdog.clearAlert());
      // Going Online with GPS off: one clear prompt instead of a fix attempt (which could pop an OS dialog).
      if (online && !await const GeolocatorGateway().isServiceEnabled()) {
        if (mounted) await _promptTurnOnGps();
        return;
      }
    }
    setState(() => _toggling = true);
    try {
      // Offline needs no fix (the server ignores it); asking GPS while it is off would hang or pop a dialog.
      final coords = online ? await _coords() : null;
      if (online && coords == null) {
        if (!mounted) return;
        final perm = await Geolocator.checkPermission();
        if (!mounted) return;
        if (perm == LocationPermission.denied ||
            perm == LocationPermission.deniedForever) {
          await _promptLocationPermission();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).locationNeededToGoOnline,
            ),
          ),
        );
        return;
      }
      // Going offline: the server ignores the location, any valid point satisfies the schema.
      final (lat, lng) = coords ?? (0.0, 0.0);
      await ref
          .read(pilotRideRepositoryProvider)
          .setOnline(online: online, lat: lat, lng: lng);
      ref.read(pilotOnlineProvider.notifier).state = online;
      if (!online) unawaited(ref.read(rideAlarmServiceProvider).stop());
      if (online) {
        ref.read(pilotOfferProvider.notifier).startPolling();
        await _ensureLocation();
      } else {
        ref.read(pilotOfferProvider.notifier).stopPolling();
        await _location?.stop();
      }
    } catch (e) {
      if (!mounted) return;
      if (e is AppFailure && e.code == 'OUT_OF_SERVICE_AREA') {
        await _showOutsideArea(e.message);
        return;
      }
      if (e is AppFailure && e.code == 'SAFETY_PAUSED')
        ref.invalidate(kycStatusProvider);
      if (e is AppFailure && e.code == 'KYC_NOT_APPROVED') {
        final l10n = AppLocalizations.of(context);
        String? status;
        try {
          status = (await ref.read(kycRepositoryProvider).fetchStatus()).status;
        } catch (_) {}
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'pending'
                  ? l10n.kycPendingMessage
                  : l10n.kycIncompleteMessage,
            ),
          ),
        );
        context.go(status == 'not_started' ? '/kyc' : '/kyc-review');
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is AppFailure ? e.message : e.toString())),
      );
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  /// System back / swipe-back: secondary tabs return to Requests, an active trip never exits the
  /// app, and an idle Requests tab needs a second press within 2 s.
  void _onBack(bool didPop) {
    if (didPop) return;
    if (_index != 0) {
      setState(() => _index = 0);
      return;
    }
    if (_rideIsActive()) return;
    setState(() => _exitArmed = true);
    _exitTimer?.cancel();
    _exitTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _exitArmed = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).pressBackAgainToExit),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(pilotOnlineProvider);
    // A ride is active (offer accepted, restored after restart…): make sure GPS is streaming.
    ref.listen(pilotOfferProvider, (_, next) {
      if (_activeRideStatuses.contains(next.valueOrNull?['status'])) {
        _hadActiveRide = true;
        unawaited(_ensureLocation());
      } else if (_hadActiveRide && next.hasValue && !next.hasError) {
        _endRidePollIfIdle();
      }
    });
    final pages = [
      _RequestTab(
        online: online,
        toggling: _toggling,
        onToggle: _setOnline,
        onOpenEarnings: () => setState(() => _index = 1),
      ),
      const EarningsTab(),
      const ReviewsTab(),
    ];
    // The capsule hides only under a full-screen incoming request.
    final rideStatus =
        ref.watch(pilotOfferProvider).valueOrNull?['status'] as String?;
    return PopScope(
      canPop: _index == 0 && _exitArmed && !_rideIsActive(),
      onPopInvokedWithResult: (didPop, _) => _onBack(didPop),
      child: Scaffold(
        extendBody: true,
        // Requests is a full-screen map with its own top bar (and GPS banner); other tabs sit under
        // the flat GPS warning.
        body: _index == 0
            ? pages[0]
            : Column(
                children: [
                  SafeArea(bottom: false, child: const GpsWarningBanner()),
                  Expanded(child: pages[_index]),
                ],
              ),
        bottomNavigationBar: online && rideStatus == 'searching' && _index == 0
            ? null
            : PrilaBottomNav(
                index: _index,
                onChanged: (i) {
                  if (i == 3) {
                    context.push('/wallet');
                    return;
                  }
                  setState(() => _index = i);
                },
                labels: [
                  l10n.requestTab,
                  l10n.earningTab,
                  l10n.reviewTab,
                  l10n.walletTab,
                ],
              ),
      ),
    );
  }
}

class _RequestTab extends ConsumerWidget {
  const _RequestTab({
    required this.online,
    required this.toggling,
    required this.onToggle,
    required this.onOpenEarnings,
  });
  final bool online;
  final bool toggling;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpenEarnings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offerAsync = ref.watch(pilotOfferProvider);
    // Ring while a new ride request is waiting; stop once accepted / taken / expired.
    final alarm = ref.watch(rideAlarmServiceProvider);
    ref.listen(pilotOfferProvider, (prev, next) {
      unawaited(
        alarm.syncWithOffer(
          online: ref.read(pilotOnlineProvider),
          offerStatus: next.valueOrNull?['status'] as String?,
        ),
      );
    });
    // Going Offline silences a ringing request immediately.
    ref.listen(pilotOnlineProvider, (prev, next) {
      if (!next) unawaited(alarm.stop());
    });
    final ride = offerAsync.valueOrNull;
    final status = ride?['status'] as String?;
    final isOffer = status == 'searching';
    if (online && isOffer && ride != null) {
      return IncomingRequestView(
        key: ValueKey(ride['id']),
        ride: ride,
        onSkip: () async {
          unawaited(
            alarm.stop(),
          ); // Decline: silence at once, before the network call
          final id = ride['id'] as String?;
          if (id == null) return;
          try {
            await ref.read(pilotRideRepositoryProvider).skip(id);
            await ref.read(pilotOfferProvider.notifier).refresh();
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(actionErrorText(AppLocalizations.of(context), e)),
              ),
            );
          }
        },
        // true = accepted (slider stays locked while the trip screen opens); false = failed, retry.
        onAccept: () async {
          unawaited(
            alarm.stop(),
          ); // Accept: silence at once, before the network call
          final id = ride['id'] as String?;
          if (id == null) return false;
          try {
            final accepted = await ref
                .read(pilotRideRepositoryProvider)
                .accept(
                  id,
                  'accept-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 32)}',
                );
            await ref.read(pilotOfferProvider.notifier).refresh();
            final aid = accepted['id'] as String?;
            if (aid != null && context.mounted) context.push('/ride/$aid');
            return true;
          } catch (e) {
            if (context.mounted) {
              final l10n = AppLocalizations.of(context);
              // Someone else got it / the offer lapsed: say so plainly and drop the stale card.
              final code = e is AppFailure ? e.code : null;
              final taken =
                  code == 'RIDE_TAKEN' ||
                  code == 'OFFER_NOT_FOR_YOU' ||
                  code == 'RIDE_STATE_INVALID';
              final msg = taken
                  ? l10n.rideTakenByOther
                  : code == 'OFFER_EXPIRED'
                  ? l10n.offerExpired
                  : actionErrorText(l10n, e);
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(msg)));
              if (taken || code == 'OFFER_EXPIRED')
                unawaited(ref.read(pilotOfferProvider.notifier).refresh());
            }
            return false;
          }
        },
      );
    }

    return RequestsHomeView(
      online: online,
      toggling: toggling,
      onToggle: onToggle,
      onOpenEarnings: onOpenEarnings,
    );
  }
}
