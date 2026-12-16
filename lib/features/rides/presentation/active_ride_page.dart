import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/features/location/gps_warning_banner.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/core/maps/map_markers.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/otp_boxes.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/core/widgets/prila_map.dart';
import 'package:pilot/core/widgets/prila_slide_button.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/widgets/maps_consent_sheet.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/domain/trip_actions.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Pilot's trip screen: map on top, one instruction + one action below.
/// Stages: go to pickup → ask for OTP → drop the rider → collect cash.
class ActiveRidePage extends ConsumerStatefulWidget {
  const ActiveRidePage({super.key, required this.rideId});
  final String rideId;

  @override
  ConsumerState<ActiveRidePage> createState() => _ActiveRidePageState();
}

class _ActiveRidePageState extends ConsumerState<ActiveRidePage> {
  var _busy = false;
  var _loadFailed = false;
  var _leaving = false; // rider cancelled: already heading home
  var _otp = '';
  var _otpKey = 0;
  var _userMovedMap = false;
  var _fitting = false;
  var _settling = false; // rider dropped: showing the fare settlement
  var _rating = 0; // 0 = not rated
  var _cashTicked = false; // parcel paid at pickup: "I collected ₹X"
  Map<String, dynamic>? _ride;
  GoogleMapController? _map;
  List<LatLng> _route = const [];
  final Set<String> _tags = {};
  String? _routeFor;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final ride = await ref
          .read(pilotRideRepositoryProvider)
          .get(widget.rideId);
      if (mounted) _setRide(ride);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _setRide(Map<String, dynamic> ride) {
    final before = TripStage.fromStatus(_ride?['status'] as String?);
    final poly = ride['routePolyline'] as String?;
    if (poly != _routeFor) {
      _routeFor = poly;
      _route = (poly == null || poly.isEmpty)
          ? const []
          : Geo.decodePolyline(poly);
    }
    setState(() {
      _ride = ride;
      if (TripStage.fromStatus(ride['status'] as String?) != TripStage.onTrip)
        _settling = false;
    });
    if (TripStage.fromStatus(ride['status'] as String?) != before) {
      _userMovedMap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  /// Runs a ride action. Returns true when it worked, false when it failed (error already shown).
  Future<bool> _run(Future<Map<String, dynamic>> Function() action) async {
    setState(() => _busy = true);
    try {
      final ride = await action();
      if (!mounted) return true;
      _setRide(ride);
      unawaited(ref.read(pilotOfferProvider.notifier).refresh());
      final status = ride['status'] as String?;
      if ((status == 'completed' || status == 'paid') && mounted)
        context.go('/home');
      return true;
    } catch (e) {
      if (!mounted) return false;
      // 409 = the ride moved on without us (already started / completed / cancelled): show the real state.
      if (e is AppFailure && e.statusCode == 409) unawaited(_resync());
      if (TripStage.fromStatus(_ride?['status'] as String?) ==
          TripStage.atPickup) {
        setState(() {
          _otp = '';
          _otpKey++; // wrong OTP → clear the boxes for a fresh try
        });
      }
      _snack(_errorText(e));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Re-reads the ride after a 409 so the pilot is never stuck on a stale screen.
  Future<void> _resync() async {
    try {
      final ride = await ref.read(pilotRideRepositoryProvider).get(widget.rideId);
      if (!mounted) return;
      _setRide(ride);
      final status = ride['status'] as String?;
      if (status == 'completed' || status == 'paid') context.go('/home');
    } catch (_) {
      // Still offline: the 2 s poll keeps trying.
    }
  }

  /// Server codes → plain words in the pilot's language.
  String _errorText(Object e) {
    final l10n = AppLocalizations.of(context);
    if (e is! AppFailure) return l10n.errorGeneric;
    return switch (e.code) {
      'CASH_FIRST' => l10n.collectFromSender(_fareText),
      'RIDE_IN_PROGRESS' => l10n.tripStartedNoCancel,
      _ => e.message,
    };
  }

  String get _fareText => _inr((_ride?['fareTotalPaise'] as num?)?.toInt());

  Future<void> _cancel() async {
    final reasons = cancelReasonsFor(_stage, _ride);
    if (reasons.isEmpty) return;
    final picked = await showModalBottomSheet<(String, String?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CancelSheet(reasons: reasons),
    );
    if (picked == null || !mounted) return;
    final (code, text) = picked;
    setState(() => _busy = true);
    try {
      await ref
          .read(pilotRideRepositoryProvider)
          .cancel(widget.rideId, code, reasonText: text);
      unawaited(ref.read(pilotOfferProvider.notifier).refresh());
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      _snack(
        code == CancelReason.senderRefusedPayment
            ? l10n.parcelCancelled
            : l10n.rideCancelledReassign,
      );
      context.go('/home');
    } catch (e) {
      if (mounted) _snack(_errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _callSender() async {
    final l10n = AppLocalizations.of(context);
    try {
      final phone = await ref
          .read(pilotRideRepositoryProvider)
          .senderPhone(widget.rideId);
      final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
      if (!ok && mounted) _snack(l10n.callFailed);
    } catch (e) {
      if (mounted) _snack(e is AppFailure ? _errorText(e) : l10n.callFailed);
    }
  }

  /// SOS / Safety: the shared live-trip help sheet. "Customer unreachable" reuses the cancel flow
  /// (its reason list has "Rider not reachable") and is offered only while cancelling is allowed.
  void _help() => HelpRouter.open(
    context,
    HelpContext.activeRide(widget.rideId),
    onCustomerUnreachable: cancelReasonsFor(_stage, _ride).isEmpty || _busy ? null : _cancel,
  );

  Future<void> _receiverDidntPay() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.receiverDidntPay),
        content: Text(l10n.receiverDidntPayConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.completeWithoutCash),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(
      () => ref
          .read(pilotRideRepositoryProvider)
          .complete(
            widget.rideId,
            collectedCash: false,
            notCollectedReason: 'receiver_refused',
          ),
    );
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  // ── Map helpers ────────────────────────────────────────────────────────────

  TripStage get _stage => TripStage.fromStatus(_ride?['status'] as String?);
  LatLng? get _pickup => placeLatLng(_ride?['pickup']);
  LatLng? get _drop => placeLatLng(_ride?['drop']);
  LatLng? get _target => _stage.headsToDrop ? _drop : _pickup;

  /// Pickup leg: me + pickup. Trip leg: me + route (or pickup→drop).
  List<LatLng> _framePoints(LatLng? me) {
    final pts = <LatLng>[];
    if (me != null) pts.add(me);
    if (_stage.headsToDrop) {
      pts.addAll(
        _route.isNotEmpty ? _route : [_pickup, _drop].whereType<LatLng>(),
      );
    } else if (_pickup != null) {
      pts.add(_pickup!);
    }
    return pts;
  }

  Future<void> _fit() async {
    final map = _map;
    if (map == null || !mounted) return;
    final pts = _framePoints(ref.read(pilotPositionProvider).valueOrNull);
    if (pts.isEmpty) return;
    _fitting = true;
    try {
      await map.animateCamera(
        pts.length == 1
            ? CameraUpdate.newLatLngZoom(pts.first, 16)
            : CameraUpdate.newLatLngBounds(Geo.bounds(pts), 56),
      );
    } catch (_) {
      // Map not laid out yet — the next stage change / recenter tap fits again.
    } finally {
      _fitting = false;
    }
    if (mounted) setState(() => _userMovedMap = false);
  }

  Future<void> _navigate() async {
    final to = _target;
    if (to == null) return;
    // One-time, image-free consent before the first hand-off to the phone's maps app.
    final store = ref.read(secureStoreProvider);
    if (await store.read(SecureStore.mapsConsentKey) != '1') {
      if (!mounted) return;
      if (!await MapsConsentSheet.show(context)) return;
      await store.write(SecureStore.mapsConsentKey, '1');
    }
    final ok = await openNavigation(
      to,
      twoWheeler: isTwoWheeler(_ride?['serviceType'] as String?),
    );
    if (!ok && mounted) _snack(AppLocalizations.of(context).mapsAppMissing);
  }

  String _inr(int? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;

    // Keep the screen in sync with the 2 s active-ride poll (e.g. rider cancels).
    ref.listen(pilotOfferProvider, (_, next) {
      final r = next.valueOrNull;
      if (r != null &&
          r['id'] == widget.rideId &&
          r['status'] != _ride?['status'] &&
          !_busy) {
        _setRide(r);
      }
      // A confirmed "no ride" reply (200) while this trip was still running means the rider cancelled.
      // A failed poll never gets here: it keeps the previous value.
      final done = const {'completed', 'paid', 'cancelled'}.contains(_ride?['status']);
      if (r == null &&
          next.hasValue &&
          !next.hasError &&
          ref.read(pilotOfferProvider.notifier).confirmedEmpty &&
          _ride != null &&
          !done &&
          !_busy &&
          !_settling &&
          !_leaving) {
        _leaving = true;
        _snack(l10n.rideCancelledByRider);
        context.go('/home');
      }
    });
    final me = ref.watch(pilotPositionProvider).valueOrNull;
    final frame = _framePoints(me);
    final first = frame.isEmpty ? null : frame.first;
    final icons = ref
        .watch(
          mapMarkerIconsProvider(
            MarkerPalette(
              dpr: MediaQuery.devicePixelRatioOf(context),
              pickup: colors.pickup,
              drop: colors.drop,
              pilot: colors.primary,
            ),
          ),
        )
        .valueOrNull;

    if (_ride == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.activeRide)),
        body: _loadFailed
            ? ErrorState(message: l10n.errorGeneric, onRetry: _load)
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final stage = _stage;
    final markers = <Marker>{
      // Own pilot marker instead of the native blue dot, whose accuracy halo can fill the screen.
      if (icons != null && me != null)
        Marker(
          markerId: const MarkerId('me'),
          position: me,
          icon: icons.pilot,
          anchor: const Offset(.5, .5),
          flat: true,
          zIndexInt: 2,
        ),
      if (icons != null && _pickup != null && !stage.headsToDrop)
        Marker(
          markerId: const MarkerId('pickup'),
          position: _pickup!,
          icon: icons.pickup,
          anchor: const Offset(.5, 1),
        ),
      if (icons != null && _drop != null && stage.headsToDrop)
        Marker(
          markerId: const MarkerId('drop'),
          position: _drop!,
          icon: icons.drop,
          anchor: const Offset(.5, 1),
        ),
    };
    final polylines = <Polyline>{
      if (stage.headsToDrop && _route.length > 1)
        Polyline(
          polylineId: const PolylineId('route'),
          points: _route,
          color: colors.primary,
          width: 5,
        )
      else if (stage.headsToDrop && _pickup != null && _drop != null)
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_pickup!, _drop!],
          color: colors.primary.withValues(alpha: .7),
          width: 4,
          patterns: [PatternItem.dash(18), PatternItem.gap(12)],
        )
      else if (!stage.headsToDrop && me != null && _pickup != null)
        Polyline(
          polylineId: const PolylineId('to-pickup'),
          points: [me, _pickup!],
          color: colors.primary.withValues(alpha: .75),
          width: 4,
          patterns: [PatternItem.dash(18), PatternItem.gap(12)],
        ),
    };

    return Scaffold(
      body: Column(
        children: [
          // GPS off during the trip: flat warning only, the trip itself is never blocked.
          const SafeArea(bottom: false, child: GpsWarningBanner()),
          Expanded(
            // expand: the recenter button's SafeArea is the only non-positioned child, so without
            // this the Stack shrinks to that button's width (the "narrow strip" map).
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // The map runs 24px under the sheet's rounded corners; its padding keeps the
                // Google watermark and zoom UI clear of the sheet.
                // Fill the slot exactly: an overflowing platform view can render at a stale, narrow size.
                Positioned.fill(
                  child: PrilaMap(
                    initialTarget: first ?? kLaunchCityCenter,
                    markers: markers,
                    polylines: polylines,
                    padding: const EdgeInsets.only(bottom: 32),
                    myLocationEnabled: false,
                    onMapCreated: (c) {
                      _map = c;
                      Future.delayed(const Duration(milliseconds: 300), _fit);
                    },
                    onCameraMoveStarted: () {
                      // A camera move we didn't start ourselves = the pilot panned the map.
                      if (_map != null && !_fitting && !_userMovedMap)
                        setState(() => _userMovedMap = true);
                    },
                  ),
                ),
                // Recenter instead of a back arrow: one stray tap must not drop a live trip screen.
                // Positioned: under StackFit.expand a non-positioned child is forced to fill the
                // whole stack, which blew this button up into a screen-sized white circle.
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: _MapButton(
                    icon: Icons.my_location_rounded,
                    tooltip: l10n.showWholeRoute,
                    onTap: _fit,
                  ),
                ),
                // Instruction banner: what to do now + the landmark it is about.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: _InstructionBanner(
                      stage: stage,
                      ride: _ride!,
                      settling: _settling,
                    ),
                  ),
                ),
                if (!_settling && stage != TripStage.atPickup)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: _NavigatePill(
                      label: l10n.navigate,
                      onTap: _target == null ? null : _navigate,
                    ),
                  ),
              ],
            ),
          ),
          _TripPanel(
            stage: stage,
            ride: _ride!,
            me: me,
            busy: _busy,
            otp: _otp,
            otpKey: _otpKey,
            fareText: _fareText,
            cashTicked: _cashTicked,
            onCashTicked: (v) => setState(() => _cashTicked = v),
            onCancel: cancelReasonsFor(stage, _ride).isEmpty || _busy
                ? null
                : _cancel,
            onCallSender: canCallSender(stage, _ride) ? _callSender : null,
            onReceiverDidntPay: _busy ? null : _receiverDidntPay,
            onOtpChanged: (v) => setState(() => _otp = v),
            onArrived: () => _run(
              () =>
                  ref.read(pilotRideRepositoryProvider).arrived(widget.rideId),
            ),
            onStart: () => _run(
              () => ref
                  .read(pilotRideRepositoryProvider)
                  .start(
                    widget.rideId,
                    _otp,
                    cashCollected: paysAtPickup(_ride) ? _cashTicked : null,
                  ),
            ),
            settling: _settling,
            // Slide to Complete Ride only opens the settlement; the server call waits for "Done",
            // after the pilot has really collected the cash.
            onSettle: () async {
              setState(() => _settling = true);
              return true;
            },
            rating: _rating,
            onRating: (v) => setState(() => _rating = v),
            onSos: _help,
            tags: _tags,
            onTag: (t) => setState(() => _tags.contains(t) ? _tags.remove(t) : _tags.add(t)),
            onDone: () => _run(() async {
              final repo = ref.read(pilotRideRepositoryProvider);
              final ride = await repo.complete(
                widget.rideId,
                collectedCash: true,
              );
              if (_rating > 0) {
                try {
                  await repo.rate(widget.rideId, _rating, tags: _tags.toList());
                } catch (_) {
                  // The ride is already completed; a missed rating must not block the pilot.
                }
              }
              return ride;
            }),
            onExit: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}

class _TripPanel extends StatelessWidget {
  const _TripPanel({
    required this.stage,
    required this.ride,
    required this.me,
    required this.busy,
    required this.otp,
    required this.otpKey,
    required this.fareText,
    required this.cashTicked,
    required this.onCashTicked,
    required this.onCancel,
    required this.onCallSender,
    required this.onReceiverDidntPay,
    required this.onOtpChanged,
    required this.onArrived,
    required this.onStart,
    required this.settling,
    required this.onSettle,
    required this.rating,
    required this.onRating,
    required this.onSos,
    required this.tags,
    required this.onTag,
    required this.onDone,
    required this.onExit,
  });

  final TripStage stage;
  final Map<String, dynamic> ride;
  final LatLng? me;
  final bool busy;
  final String otp;
  final int otpKey;
  final String fareText;
  final bool cashTicked;
  final ValueChanged<bool> onCashTicked;
  final VoidCallback? onCancel;
  final VoidCallback? onCallSender;
  final VoidCallback? onReceiverDidntPay;
  final ValueChanged<String> onOtpChanged;

  /// Slide to Arrive: true = server accepted, false = failed (slider resets).
  final Future<bool> Function() onArrived;
  final VoidCallback onStart;

  /// On trip, rider dropped: showing the fare settlement instead of the drop view.
  final bool settling;

  /// Slide to Complete Ride: opens the settlement view (the server call happens on Done).
  final Future<bool> Function() onSettle;
  final int rating;
  final ValueChanged<int> onRating;
  final VoidCallback onSos;
  final Set<String> tags;
  final ValueChanged<String> onTag;

  /// Settlement "Done": completes the ride with the cash flag, then sends the rating.
  final VoidCallback onDone;

  /// Leaves a finished / cancelled ride.
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final toDrop = stage.headsToDrop;
    final place = toDrop ? ride['drop'] : ride['pickup'];
    final placePoint = placeLatLng(place);
    final name = placeName(place, toDrop ? l10n.drop : l10n.pickup);
    final address = place is Map
        ? cleanAddress(place['address']?.toString())
        : null;
    final isCash = (ride['paymentMethod'] as String? ?? 'cash') == 'cash';
    final payLine = paymentLineFor(stage, ride);
    final settle = settling && stage == TripStage.onTrip;
    final promoPaise =
        ((ride['fare'] is Map ? (ride['fare'] as Map)['discountPaise'] : null)
                as num?)
            ?.toInt() ??
        0;

    String? distanceLine;
    if (stage == TripStage.toPickup && me != null && placePoint != null) {
      distanceLine = l10n.distanceToPickup(
        formatDistance(Geo.distanceM(me!, placePoint)),
      );
    }

    final headline = switch (stage) {
      TripStage.toPickup => l10n.headingToPickup,
      TripStage.atPickup => l10n.waitingForRider,
      TripStage.onTrip => l10n.headingToDrop,
      TripStage.done => ride['status']?.toString() ?? '',
    };

    final moneyNote = payLine == PaymentLine.paidAtPickup
        ? Text(
            l10n.paidAtPickup,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: colors.pickup,
            ),
          )
        : isCash
        ? Text(
            l10n.cash,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: colors.muted,
            ),
          )
        : const SizedBox.shrink();

    final screenH = MediaQuery.sizeOf(context).height;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: colors.border),
      ),
      // Never taller than the screen allows once the keyboard is up; scrolls instead of overflowing.
      constraints: BoxConstraints(maxHeight: screenH * 0.72),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (settle)
                _SettlementBody(
                  fareText: fareText,
                  payLine: payLine,
                  promoPaise: promoPaise,
                  rating: rating,
                  onRating: onRating,
                  tags: tags,
                  onTag: onTag,
                  ride: ride,
                  busy: busy,
                  onDone: onDone,
                  onReceiverDidntPay: onReceiverDidntPay,
                )
              else ...[
                // 1. What to do now
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        headline,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    if (stage == TripStage.atPickup)
                      _WaitTimer(since: _arrivedAt(ride))
                    else if (stage == TripStage.onTrip)
                      _EtaPill(text: _dropEta(l10n))
                    else if (distanceLine != null)
                      Text(
                        distanceLine,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                // 2. Who / where
                if (stage == TripStage.toPickup || stage == TripStage.atPickup)
                  _RiderFareCard(
                    name: _riderName(ride) ?? l10n.riderFallback,
                    address: (address != null && address.isNotEmpty)
                        ? address
                        : name,
                    fareText: fareText,
                    moneyNote: moneyNote,
                    onCall: onCallSender,
                  )
                else if (stage == TripStage.onTrip)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors.drop,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: colors.primary,
                              ),
                            ),
                            if (address != null &&
                                address.isNotEmpty &&
                                address != name)
                              Text(
                                address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: colors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      TripSosButton(onPressed: onSos),
                    ],
                  ),
                const SizedBox(height: 16),
                // 3. The one action for this stage
                switch (stage) {
                  TripStage.toPickup => PrilaSlideButton(
                    label: l10n.slideToArrive,
                    trackColor: colors.pickup,
                    onSlideComplete: onArrived,
                  ),
                  TripStage.atPickup => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.enterRideOtp,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OtpBoxes(
                        key: ValueKey('otp-$otpKey'),
                        length: 4,
                        onChanged: onOtpChanged,
                        // Auto-verify on the 4th digit (a cash-first parcel still waits for the tick).
                        onCompleted: (v) {
                          onOtpChanged(v);
                          if (!busy && payLine != PaymentLine.collectFromSender) onStart();
                        },
                      ),
                      if (payLine == PaymentLine.collectFromSender) ...[
                        const SizedBox(height: 14),
                        Text(
                          l10n.collectFromSender(fareText),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        CheckboxListTile(
                          value: cashTicked,
                          onChanged: busy
                              ? null
                              : (v) => onCashTicked(v ?? false),
                          title: Text(
                            l10n.iCollectedAmount(fareText),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: false,
                        ),
                      ],
                      const SizedBox(height: 16),
                      PrilaPrimaryButton(
                        label: l10n.startTrip,
                        loading: busy,
                        onPressed:
                            busy ||
                                otp.length != 4 ||
                                (payLine == PaymentLine.collectFromSender &&
                                    !cashTicked)
                            ? null
                            : onStart,
                      ),
                    ],
                  ),
                  // Ink track: navy in light mode, white in dark mode (thumb and text flip with it).
                  TripStage.onTrip => PrilaSlideButton(
                    label: l10n.slideToComplete,
                    trackColor: colors.primary,
                    onSlideComplete: onSettle,
                  ),
                  TripStage.done => PrilaPrimaryButton(
                    label: l10n.continueCta,
                    onPressed: onExit,
                  ),
                },
                // 4. Secondary actions: small, centred, clear of the main control.
                if (stage == TripStage.onTrip && onCallSender != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: TextButton.icon(
                      onPressed: onCallSender,
                      icon: const Icon(Icons.call_outlined, size: 20),
                      label: Text(l10n.callSender),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: colors.secondary,
                      ),
                    ),
                  ),
                if (onCancel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.danger,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(
                        l10n.cancelRide,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// "6 min • 1.2 km" to the drop, from the pilot's live position. The time scales the trip's
  /// estimated duration by how much straight-line distance is left, so it is an estimate.
  String? _dropEta(AppLocalizations l10n) {
    final here = me;
    final drop = placeLatLng(ride['drop']);
    final pickup = placeLatLng(ride['pickup']);
    if (here == null || drop == null) return null;
    final remain = Geo.distanceM(here, drop);
    final km = formatDistance(remain);
    final dur = (ride['durationSec'] as num?)?.toDouble();
    if (dur == null || pickup == null) return km;
    final full = Geo.distanceM(pickup, drop);
    if (full < 50) return km;
    final minutes = (dur * (remain / full).clamp(0.0, 1.0) / 60).ceil().clamp(
      1,
      999,
    );
    return '${l10n.etaMinutes(minutes)} • $km';
  }

  /// Rider's first name when the server sends one; the caller falls back to "Prila Rider".
  static String? _riderName(Map<String, dynamic> ride) {
    final rider = ride['rider'];
    final raw = (rider is Map ? rider['name'] : null) ?? ride['riderName'];
    final name = raw?.toString().trim();
    return (name == null || name.isEmpty) ? null : name;
  }

  /// When the pilot marked "arrived" (from the ride timeline), if present.
  static DateTime? _arrivedAt(Map<String, dynamic> ride) {
    final tl = ride['timeline'];
    if (tl is! List) return null;
    for (final e in tl.reversed) {
      if (e is Map && e['to'] == 'pilot_arrived') {
        final at = DateTime.tryParse(e['at']?.toString() ?? '');
        if (at != null) return at.toLocal();
      }
    }
    return null;
  }
}

/// Rider name + optional Call + pickup address on the left, fare and payment on the right.
class _RiderFareCard extends StatelessWidget {
  const _RiderFareCard({
    required this.name,
    required this.address,
    required this.fareText,
    required this.moneyNote,
    required this.onCall,
  });

  final String name;
  final String address;
  final String fareText;
  final Widget moneyNote;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.subtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (onCall != null) ...[
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: l10n.call,
              child: InkWell(
                onTap: onCall,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.alphaBlend(
                      colors.pickup.withValues(alpha: 0.16),
                      colors.surface,
                    ),
                  ),
                  child: Icon(
                    Icons.call_rounded,
                    size: 22,
                    color: colors.pickup,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fareText,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                  fontFeatures: PrilaTheme.tabular,
                ),
              ),
              moneyNote,
            ],
          ),
        ],
      ),
    );
  }
}

class _EtaPill extends StatelessWidget {
  const _EtaPill({required this.text});
  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.subtle,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text!,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: colors.primary,
          fontFeatures: PrilaTheme.tabular,
        ),
      ),
    );
  }
}

/// Fare settlement: what to collect, optional promo note, rate the rider, finish.
/// Nothing has been sent to the server yet: "Done" completes the ride (with the cash flag the
/// pilot just confirmed) and then submits the rating, which the server only accepts afterwards.
class _SettlementBody extends StatelessWidget {
  const _SettlementBody({
    required this.fareText,
    required this.payLine,
    required this.promoPaise,
    required this.rating,
    required this.onRating,
    required this.tags,
    required this.onTag,
    required this.ride,
    required this.busy,
    required this.onDone,
    required this.onReceiverDidntPay,
  });

  final String fareText;
  final PaymentLine payLine;
  final int promoPaise;
  final int rating;
  final ValueChanged<int> onRating;
  final Set<String> tags;
  final ValueChanged<String> onTag;
  final Map<String, dynamic> ride;
  final bool busy;
  final VoidCallback onDone;
  final VoidCallback? onReceiverDidntPay;

  static String _rs(num paise) => '₹${(paise / 100).toStringAsFixed(0)}';

  void _showBreakdown(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final total = (ride['fareTotalPaise'] as num?) ?? 0;
    final rawNet = ride['pilotNetPaise'];
    final net = rawNet is num ? rawNet : (num.tryParse('${rawNet ?? ''}') ?? 0);
    Widget line(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? colors.primary : colors.secondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: colors.primary,
              fontFeatures: PrilaTheme.tabular,
            ),
          ),
        ],
      ),
    );
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: colors.border),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.fareBreakdown,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: colors.primary),
              ),
              const SizedBox(height: 8),
              line(l10n.riderPays, _rs(total)),
              if (promoPaise > 0) line(l10n.promoLabel, '-${_rs(promoPaise)}'),
              if (net > 0 && total > net) line(l10n.platformFee, '-${_rs(total - net)}'),
              Divider(color: colors.border),
              line(l10n.youEarn, net > 0 ? _rs(net) : _rs(total), bold: true),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final cashDue =
        payLine == PaymentLine.collectAtEnd ||
        payLine == PaymentLine.collectFromReceiver;
    final title = switch (payLine) {
      PaymentLine.collectFromReceiver => l10n.collectFromReceiver(fareText),
      PaymentLine.collectAtEnd => l10n.collectCashBig(fareText),
      _ => l10n.tripCompleteTitle,
    };
    final tagLabels = <(String, String)>[
      ('polite', l10n.tagPolite),
      ('on_time', l10n.tagOnTime),
      ('friendly', l10n.tagFriendly),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: colors.primary,
            fontFeatures: PrilaTheme.tabular,
          ),
        ),
        if (payLine == PaymentLine.paidAtPickup) ...[
          const SizedBox(height: 4),
          Text(
            l10n.paidAtPickup,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: colors.pickup),
          ),
        ],
        // Tappable fare breakdown.
        Center(
          child: TextButton.icon(
            onPressed: () => _showBreakdown(context),
            icon: Icon(Icons.chevron_right_rounded, size: 20, color: colors.secondary),
            iconAlignment: IconAlignment.end,
            label: Text(
              l10n.fareBreakdown,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colors.secondary),
            ),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
        ),
        if (promoPaise > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Color.alphaBlend(colors.pickup.withValues(alpha: 0.14), colors.surface),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.pickup.withValues(alpha: 0.5)),
            ),
            child: Text(
              l10n.promoApplied(_rs(promoPaise)),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: colors.primary),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          l10n.rateRider,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colors.muted),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              Semantics(
                button: true,
                selected: i <= rating,
                label: '$i',
                child: InkWell(
                  onTap: () => onRating(i),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 38,
                      color: i <= rating ? colors.primary : colors.border,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (key, label) in tagLabels)
              Semantics(
                button: true,
                selected: tags.contains(key),
                child: InkWell(
                  onTap: () => onTag(key),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tags.contains(key) ? colors.primary : colors.subtle,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: tags.contains(key) ? colors.primary : colors.border),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: tags.contains(key) ? colors.onPrimary : colors.primary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        PrilaPrimaryButton(
          label: cashDue ? l10n.cashCollectedDone : l10n.doneCta,
          loading: busy,
          onPressed: busy ? null : onDone,
        ),
        if (payLine == PaymentLine.collectFromReceiver) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: busy ? null : onReceiverDidntPay,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.danger,
                side: BorderSide(color: colors.danger.withValues(alpha: .5)),
                shape: const StadiumBorder(),
              ),
              child: Text(
                l10n.receiverDidntPay,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Top-of-map instruction: what to do now and the landmark it is about (Uber / Rapido style).
class _InstructionBanner extends StatelessWidget {
  const _InstructionBanner({
    required this.stage,
    required this.ride,
    required this.settling,
  });
  final TripStage stage;
  final Map<String, dynamic> ride;
  final bool settling;

  @override
  Widget build(BuildContext context) {
    if (settling || stage == TripStage.done) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final toDrop = stage.headsToDrop;
    final title = switch (stage) {
      TripStage.toPickup => l10n.headingToPickup,
      TripStage.atPickup => l10n.waitingForRider,
      TripStage.onTrip => l10n.headingToDrop,
      TripStage.done => '',
    };
    final landmark = placeName(toDrop ? ride['drop'] : ride['pickup'], toDrop ? l10n.drop : l10n.pickup);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: toDrop ? colors.drop : colors.pickup,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: colors.muted),
                ),
                Text(
                  landmark,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: colors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "00:42" — how long the pilot has been waiting at the pickup.
class _WaitTimer extends StatefulWidget {
  const _WaitTimer({required this.since});
  final DateTime? since;

  @override
  State<_WaitTimer> createState() => _WaitTimerState();
}

class _WaitTimerState extends State<_WaitTimer> {
  late final DateTime _fallbackStart = DateTime.now();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final elapsed = DateTime.now().difference(widget.since ?? _fallbackStart);
    final secs = elapsed.isNegative ? 0 : elapsed.inSeconds;
    final text =
        '${(secs ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.subtle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: colors.primary,
          fontFeatures: PrilaTheme.tabular,
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Material(
      color: colors.surface,
      shape: CircleBorder(side: BorderSide(color: colors.border)),
      elevation: 2,
      shadowColor: Colors.black26,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: colors.primary),
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      ),
    );
  }
}

/// SOS in the trip header: 48x48 round tap target (one-handed, in a moving vehicle), 12sp bold label.
class TripSosButton extends StatelessWidget {
  const TripSosButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: l10n.sos,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.danger.withValues(alpha: dark ? 0.22 : 0.12),
          ),
          child: Center(
            child: Text(
              l10n.sos,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: colors.danger),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating dark "Navigate" pill, docked just above the sheet.
class _NavigatePill extends StatelessWidget {
  const _NavigatePill({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    // Ink-coloured in both themes: navy in light, white in dark (text flips with it).
    return Material(
      color: colors.primary,
      shape: StadiumBorder(side: BorderSide(color: colors.border)),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Center(
            widthFactor: 1,
            child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.navigation_rounded, size: 18, color: colors.onPrimary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: colors.onPrimary,
                ),
              ),
            ],
          ),
          ),
        ),
        ),
      ),
    );
  }
}

/// One-tap reasons; "Other" needs a few words. Returns (code, text) or null.
class _CancelSheet extends StatefulWidget {
  const _CancelSheet({required this.reasons});
  final List<String> reasons;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  String? _code;
  final _other = TextEditingController();

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, String code) => switch (code) {
    CancelReason.vehicleProblem => l10n.reasonVehicleProblem,
    CancelReason.pickupTooFar => l10n.reasonPickupTooFar,
    CancelReason.riderNotReachable => l10n.reasonRiderNotReachable,
    CancelReason.personalEmergency => l10n.reasonPersonalEmergency,
    CancelReason.senderRefusedPayment => l10n.reasonSenderRefused,
    CancelReason.malePassengerOnShakthi => l10n.reasonMalePassengerShakthi,
    _ => l10n.reasonOther,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final needsText = _code == CancelReason.other;
    final canConfirm =
        _code != null && (!needsText || _other.text.trim().length >= 3);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        // Scrollable: with 5 reasons + the "Other" box + keyboard, the Confirm button used to be pushed off-screen.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.cancelRideTitle,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _code,
                onChanged: (v) => setState(() => _code = v),
                child: Column(
                  children: [
                    for (final code in widget.reasons)
                      RadioListTile<String>(
                        value: code,
                        title: Text(_label(l10n, code)),
                        subtitle: code == CancelReason.malePassengerOnShakthi
                            ? Text(
                                l10n.reasonNoPenalty,
                                style: TextStyle(color: colors.pickup, fontWeight: FontWeight.w600),
                              )
                            : null,
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
              if (needsText)
                TextField(
                  controller: _other,
                  autofocus: true,
                  maxLength: 200,
                  decoration: InputDecoration(hintText: l10n.reasonOtherHint),
                  onChanged: (_) => setState(() {}),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: canConfirm
                    ? () => Navigator.of(context)
                          .pop((_code!, needsText ? _other.text.trim() : null))
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.danger,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(l10n.cancelRide),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(l10n.keepRide),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
