import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/theme/theme_mode_controller.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart';
import 'package:pilot/core/widgets/prila_brand.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/core/widgets/settings_tile.dart';
import 'package:pilot/core/widgets/stat_tile.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/features/home/presentation/incoming_request_view.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/location/location_update_strategy.dart';
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/features/money/presentation/earnings_tab.dart';
import 'package:pilot/features/money/presentation/reviews_tab.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/features/push/push_bootstrap.dart';
import 'package:pilot/features/push/topic_subscription.dart';
import 'package:pilot/features/push/ride_alert_sound.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/presentation/ride_status_text.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pilot/features/push/data/devices_repository.dart';

final homeTodayEarningsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(moneyRepositoryProvider).earnings('today');
});

class PilotHomeShell extends ConsumerStatefulWidget {
  const PilotHomeShell({super.key});

  @override
  ConsumerState<PilotHomeShell> createState() => _PilotHomeShellState();
}

class _PilotHomeShellState extends ConsumerState<PilotHomeShell> {
  var _index = 0;
  var _toggling = false;
  LocationUpdateStrategy? _location;

  @override
  void initState() {
    super.initState();
    // A city change (new bootstrap) moves the city-topic subscription.
    ref.listenManual(bootstrapProvider, (_, _) {
      unawaited(syncCityTopic(ref.read(topicSubscriptionProvider), () => ref.read(bootstrapProvider).valueOrNull?.cityTopic));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      unawaited(_resumeLocationForActiveRide());
      await bootstrapPush(ref);
      final loc = await Permission.locationWhenInUse.status;
      final notif = await Permission.notification.status;
      await ref.read(devicesRepositoryProvider).syncPermissions(
            locationPermission: loc.isGranted
                ? 'whileInUse'
                : loc.isPermanentlyDenied
                    ? 'denied'
                    : 'unknown',
            notificationPermission: notif.isGranted ? 'granted' : notif.isDenied ? 'denied' : 'unknown',
          );
    });
  }

  @override
  void dispose() {
    unawaited(_location?.stop());
    super.dispose();
  }

  static const _activeRideStatuses = {
    'pilot_assigned',
    'pilot_arriving',
    'pilot_arrived',
    'in_progress',
  };

  /// One GPS stream, started if it is not already running. Used for Online *and* for any active
  /// ride, so the rider keeps seeing the vehicle move even after an app restart or going offline.
  Future<void> _ensureLocation() async {
    _location ??= LocationUpdateStrategy(ref.read(pilotRideRepositoryProvider));
    if (!_location!.running) await _location!.start();
  }

  /// App reopened mid-ride (killed while the pilot was in Google Maps, etc.): resume streaming.
  Future<void> _resumeLocationForActiveRide() async {
    try {
      final active = await ref.read(pilotRideRepositoryProvider).active();
      if (active == null || !mounted) return;
      await _ensureLocation();
      unawaited(ref.read(pilotOfferProvider.notifier).refresh());
    } catch (_) {
      // not signed in yet / offline: the online toggle and the listener below still cover it
    }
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
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.okGotIt)),
        ],
      ),
    );
  }

  Future<void> _setOnline(bool online) async {
    setState(() => _toggling = true);
    try {
      final coords = await _coords();
      if (online && coords == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).locationNeededToGoOnline)),
        );
        return;
      }
      // Going offline: the server ignores the location, any valid point satisfies the schema.
      final (lat, lng) = coords ?? (0.0, 0.0);
      await ref.read(pilotRideRepositoryProvider).setOnline(online: online, lat: lat, lng: lng);
      ref.read(pilotOnlineProvider.notifier).state = online;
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
      if (e is AppFailure && e.code == 'KYC_NOT_APPROVED') {
        final l10n = AppLocalizations.of(context);
        String? status;
        try {
          status = (await ref.read(kycRepositoryProvider).fetchStatus()).status;
        } catch (_) {}
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(status == 'pending' ? l10n.kycPendingMessage : l10n.kycIncompleteMessage)),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(pilotOnlineProvider);
    // A ride is active (offer accepted, restored after restart…): make sure GPS is streaming.
    ref.listen(pilotOfferProvider, (_, next) {
      if (_activeRideStatuses.contains(next.valueOrNull?['status'])) {
        unawaited(_ensureLocation());
      }
    });
    final pages = [
      _RequestTab(
        online: online,
        toggling: _toggling,
        onToggle: _setOnline,
      ),
      const EarningsTab(),
      const ReviewsTab(),
    ];
    // The capsule stays out of the way while a trip is running (home tab shows the trip card).
    final rideStatus = ref.watch(pilotOfferProvider).valueOrNull?['status'] as String?;
    final tripRunning = online &&
        rideStatus != null &&
        const {'pilot_assigned', 'pilot_arriving', 'pilot_arrived', 'in_progress'}.contains(rideStatus);
    return Scaffold(
      extendBody: true,
      body: pages[_index],
      bottomNavigationBar: (tripRunning || (online && rideStatus == 'searching')) && _index == 0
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
              labels: [l10n.requestTab, l10n.earningTab, l10n.reviewTab, l10n.walletTab],
            ),
    );
  }
}

class _RequestTab extends ConsumerWidget {
  const _RequestTab({
    required this.online,
    required this.toggling,
    required this.onToggle,
  });
  final bool online;
  final bool toggling;
  final ValueChanged<bool> onToggle;

  String _inr(int? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final offerAsync = ref.watch(pilotOfferProvider);
    // Ring while a new ride request is waiting; stop once accepted / taken / expired.
    ref.listen(pilotOfferProvider, (prev, next) {
      final isNewOffer = next.valueOrNull?['status'] == 'searching';
      if (isNewOffer) {
        unawaited(RideAlertSound.instance.start());
      } else {
        unawaited(RideAlertSound.instance.stop());
      }
    });
    final ride = offerAsync.valueOrNull;
    final status = ride?['status'] as String?;
    final isOffer = status == 'searching';
    final isActive = status != null &&
        const {'pilot_assigned', 'pilot_arriving', 'pilot_arrived', 'in_progress'}.contains(status);
    final today = ref.watch(homeTodayEarningsProvider);
    final netLabel = today.maybeWhen(
      data: (d) => _inr((d['netPaise'] as num?)?.toInt()),
      orElse: () => '—',
    );
    final tripsLabel = today.maybeWhen(
      data: (d) => '${(d['trips'] as num?)?.toInt() ?? 0}',
      orElse: () => '—',
    );

    if (online && isOffer && ride != null) {
      return IncomingRequestView(
        key: ValueKey(ride['id']),
        ride: ride,
        onSkip: () async {
          final id = ride['id'] as String?;
          if (id == null) return;
          try {
            await ref.read(pilotRideRepositoryProvider).skip(id);
            await ref.read(pilotOfferProvider.notifier).refresh();
          } catch (e) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e is AppFailure ? e.message : e.toString())),
            );
          }
        },
        // true = accepted (slider stays locked while the trip screen opens); false = failed, retry.
        onAccept: () async {
          final id = ride['id'] as String?;
          if (id == null) return false;
          try {
            final accepted = await ref.read(pilotRideRepositoryProvider).accept(
                  id,
                  'accept-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 32)}',
                );
            await ref.read(pilotOfferProvider.notifier).refresh();
            final aid = accepted['id'] as String?;
            if (aid != null && context.mounted) context.push('/ride/$aid');
            return true;
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e is AppFailure ? e.message : e.toString())),
              );
            }
            return false;
          }
        },
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, kNavBottomSpace),
        children: [
          Row(
            children: [
              const PrilaWordmark(height: 26),
              const SizedBox(width: 8),
              const _PilotPill(),
              const Spacer(),
              _AvatarButton(onTap: () => context.push('/account')),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.helloPilot,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: colors.muted),
          ),
          const SizedBox(height: 16),
          PrilaCard(
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online ? colors.pickup : const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        online ? l10n.youAreOnline : l10n.youAreOffline,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: colors.primary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        online ? l10n.waitingOffers : l10n.goOnlineHint,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                if (toggling)
                  const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  Switch(value: online, onChanged: onToggle),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (online && isActive && ride != null)
            _ActiveRideCard(
              ride: ride,
              onResume: () {
                final id = ride['id'] as String?;
                if (id != null) context.push('/ride/$id');
              },
            ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatTile(
                    label: l10n.todaysEarnings,
                    value: netLabel,
                    onTap: () => ref.invalidate(homeTodayEarningsProvider),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: l10n.completedTrips,
                    value: tripsLabel,
                    onTap: () => ref.invalidate(homeTodayEarningsProvider),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Trip in progress: status in plain words, one big "Resume trip" button.
class _ActiveRideCard extends StatelessWidget {
  const _ActiveRideCard({required this.ride, required this.onResume});

  final Map<String, dynamic> ride;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final pickup = ride['pickup'] is Map ? placeName(ride['pickup'], '') : '';
    final drop = ride['drop'] is Map ? placeName(ride['drop'], '') : '';
    final preview = [pickup, drop].where((e) => e.isNotEmpty).join('  →  ');
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onResume,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.primary, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _PulsingDot(color: colors.pickup),
                  const SizedBox(width: 8),
                  Text(
                    l10n.activeRide.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: colors.pickup,
                    ),
                  ),
                  if (preview.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: colors.muted),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                formatRideStatus(l10n, ride['status'] as String?),
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: colors.primary),
              ),
              const SizedBox(height: 14),
              PrilaPrimaryButton(label: l10n.resumeTrip, height: 46, fontSize: 15, onPressed: onResume),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});
  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 8 + 6 * _c.value,
              height: 8 + 6 * _c.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.35 * (1 - _c.value)),
              ),
            ),
            Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color)),
          ],
        ),
      ),
    );
  }
}

/// Compact dark "PILOT" tag next to the wordmark.
class _PilotPill extends StatelessWidget {
  const _PilotPill();

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(999)),
      child: Text(
        'PILOT',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: colors.onPrimary,
        ),
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).pilotAccount,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surface,
            border: Border.all(color: colors.border),
          ),
          child: Icon(Icons.person_outline_rounded, size: 22, color: colors.primary),
        ),
      ),
    );
  }
}

class PilotAccountPage extends ConsumerWidget {
  const PilotAccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pilotAccount)),
      body: ListView(
        children: [
          SettingsTile(
            label: l10n.darkMode,
            leading: const Icon(Icons.dark_mode_outlined),
            trailing: Switch(
              value: mode == ThemeMode.dark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ),
          SettingsTile(label: l10n.language, leading: const Icon(Icons.language)),
          SettingsTile(
            label: l10n.logOut,
            danger: true,
            leading: Icon(Icons.logout, color: context.prilaColors.danger),
            onTap: () async {
              ref.read(pilotOfferProvider.notifier).stopPolling();
              await ref.read(authRepositoryProvider).logout();
              ref.invalidate(authSessionProvider);
              if (context.mounted) context.go('/login');
            },
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(foregroundColor: context.prilaColors.danger),
              child: Text(l10n.deleteAccount),
            ),
          ),
        ],
      ),
    );
  }
}
