import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/core/maps/map_markers.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/otp_boxes.dart';
import 'package:pilot/core/widgets/prila_gradient_button.dart';
import 'package:pilot/core/widgets/prila_map.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/data/ride_repository.dart';
import 'package:pilot/features/rides/domain/trip_actions.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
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
  var _otp = '';
  var _otpKey = 0;
  var _userMovedMap = false;
  var _fitting = false;
  var _cashTicked = false; // parcel paid at pickup: "I collected ₹X"
  Map<String, dynamic>? _ride;
  GoogleMapController? _map;
  List<LatLng> _route = const [];
  String? _routeFor;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final ride = await ref.read(pilotRideRepositoryProvider).get(widget.rideId);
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
      _route = (poly == null || poly.isEmpty) ? const [] : Geo.decodePolyline(poly);
    }
    setState(() => _ride = ride);
    if (TripStage.fromStatus(ride['status'] as String?) != before) {
      _userMovedMap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  Future<void> _run(Future<Map<String, dynamic>> Function() action) async {
    setState(() => _busy = true);
    try {
      final ride = await action();
      if (!mounted) return;
      _setRide(ride);
      unawaited(ref.read(pilotOfferProvider.notifier).refresh());
      final status = ride['status'] as String?;
      if ((status == 'completed' || status == 'paid') && mounted) context.go('/home');
    } catch (e) {
      if (!mounted) return;
      if (TripStage.fromStatus(_ride?['status'] as String?) == TripStage.atPickup) {
        setState(() {
          _otp = '';
          _otpKey++; // wrong OTP → clear the boxes for a fresh try
        });
      }
      _snack(_errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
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
      await ref.read(pilotRideRepositoryProvider).cancel(widget.rideId, code, reasonText: text);
      unawaited(ref.read(pilotOfferProvider.notifier).refresh());
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      _snack(code == CancelReason.senderRefusedPayment ? l10n.parcelCancelled : l10n.rideCancelledReassign);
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
      final phone = await ref.read(pilotRideRepositoryProvider).senderPhone(widget.rideId);
      final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
      if (!ok && mounted) _snack(l10n.callFailed);
    } catch (e) {
      if (mounted) _snack(e is AppFailure ? _errorText(e) : l10n.callFailed);
    }
  }

  Future<void> _receiverDidntPay() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.receiverDidntPay),
        content: Text(l10n.receiverDidntPayConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l10n.completeWithoutCash)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(
      () => ref.read(pilotRideRepositoryProvider).complete(
            widget.rideId,
            collectedCash: false,
            notCollectedReason: 'receiver_refused',
          ),
    );
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context)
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
      pts.addAll(_route.isNotEmpty ? _route : [_pickup, _drop].whereType<LatLng>());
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
        pts.length == 1 ? CameraUpdate.newLatLngZoom(pts.first, 16) : CameraUpdate.newLatLngBounds(Geo.bounds(pts), 56),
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
    final ok = await openNavigation(to, twoWheeler: isTwoWheeler(_ride?['serviceType'] as String?));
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
      if (r != null && r['id'] == widget.rideId && r['status'] != _ride?['status'] && !_busy) {
        _setRide(r);
      }
    });
    final me = ref.watch(pilotPositionProvider).valueOrNull;
    final frame = _framePoints(me);
    final first = frame.isEmpty ? null : frame.first;
    final icons = ref
        .watch(mapMarkerIconsProvider(MarkerPalette(
          dpr: MediaQuery.devicePixelRatioOf(context),
          pickup: colors.pickup,
          drop: colors.drop,
          pilot: colors.primary,
        )))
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
      if (icons != null && _pickup != null && !stage.headsToDrop)
        Marker(markerId: const MarkerId('pickup'), position: _pickup!, icon: icons.pickup, anchor: const Offset(.5, 1)),
      if (icons != null && _drop != null && stage.headsToDrop)
        Marker(markerId: const MarkerId('drop'), position: _drop!, icon: icons.drop, anchor: const Offset(.5, 1)),
    };
    final polylines = <Polyline>{
      if (stage.headsToDrop && _route.length > 1)
        Polyline(polylineId: const PolylineId('route'), points: _route, color: colors.primary, width: 5)
      else if (stage.headsToDrop && _pickup != null && _drop != null)
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_pickup!, _drop!],
          color: colors.primary.withValues(alpha: .7),
          width: 4,
          patterns: [PatternItem.dash(18), PatternItem.gap(12)],
        ),
    };

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PrilaMap(
                  initialTarget: first ?? kLaunchCityCenter,
                  markers: markers,
                  polylines: polylines,
                  myLocationEnabled: me != null,
                  onMapCreated: (c) {
                    _map = c;
                    Future.delayed(const Duration(milliseconds: 300), _fit);
                  },
                  onCameraMoveStarted: () {
                    // A camera move we didn't start ourselves = the pilot panned the map.
                    if (_map != null && !_fitting && !_userMovedMap) setState(() => _userMovedMap = true);
                  },
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _MapButton(
                      icon: Icons.arrow_back,
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onTap: () => context.canPop() ? context.pop() : context.go('/home'),
                    ),
                  ),
                ),
                if (_userMovedMap)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: _MapButton(icon: Icons.my_location, tooltip: l10n.showWholeRoute, onTap: _fit),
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
            onCancel: cancelReasonsFor(stage, _ride).isEmpty || _busy ? null : _cancel,
            onCallSender: canCallSender(stage, _ride) ? _callSender : null,
            onReceiverDidntPay: _busy ? null : _receiverDidntPay,
            onNavigate: _navigate,
            onOtpChanged: (v) => setState(() => _otp = v),
            onArrived: () => _run(() => ref.read(pilotRideRepositoryProvider).arrived(widget.rideId)),
            onStart: () => _run(
              () => ref.read(pilotRideRepositoryProvider).start(
                    widget.rideId,
                    _otp,
                    cashCollected: paysAtPickup(_ride) ? _cashTicked : null,
                  ),
            ),
            onComplete: () => _run(
              () => ref.read(pilotRideRepositoryProvider).complete(widget.rideId, collectedCash: true),
            ),
            onDone: () => context.go('/home'),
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
    required this.onNavigate,
    required this.onOtpChanged,
    required this.onArrived,
    required this.onStart,
    required this.onComplete,
    required this.onDone,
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
  final VoidCallback onNavigate;
  final ValueChanged<String> onOtpChanged;
  final VoidCallback onArrived;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.color?.withValues(alpha: .65);

    final toDrop = stage.headsToDrop;
    final place = toDrop ? ride['drop'] : ride['pickup'];
    final placePoint = placeLatLng(place);
    final name = placeName(place, toDrop ? l10n.drop : l10n.pickup);
    final address = place is Map ? place['address']?.toString() : null;
    final isCash = (ride['paymentMethod'] as String? ?? 'cash') == 'cash';
    final payLine = paymentLineFor(stage, ride);
    final parcel = isParcel(ride);

    String? distanceLine;
    if (stage == TripStage.toPickup && me != null && placePoint != null) {
      distanceLine = l10n.distanceToPickup(formatDistance(Geo.distanceM(me!, placePoint)));
    } else if (toDrop && ride['distanceM'] is num) {
      distanceLine = l10n.tripDistance(formatDistance((ride['distanceM'] as num).toDouble()));
    }

    final (headline, accent) = switch (stage) {
      TripStage.toPickup => (l10n.goToPickup, colors.pickup),
      TripStage.atPickup => (l10n.askRiderOtp, colors.pickup),
      TripStage.onTrip => (l10n.dropRider, colors.drop),
      TripStage.done => (ride['status']?.toString() ?? '', colors.primary),
    };

    return Material(
      color: colors.surface,
      elevation: 12,
      shadowColor: Colors.black26,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. What to do now
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(headline, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  if (distanceLine != null) Text(distanceLine, style: text.bodyMedium?.copyWith(color: muted)),
                ],
              ),
              if (stage != TripStage.done) ...[
                const SizedBox(height: 14),
                // 2. Where
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: toDrop ? BoxShape.rectangle : BoxShape.circle,
                          borderRadius: toDrop ? BorderRadius.circular(2) : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                          if (address != null && address.isNotEmpty && address != name)
                            Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall?.copyWith(color: muted)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 3. Navigate + fare
                Row(
                  children: [
                    if (stage != TripStage.atPickup)
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: placePoint == null ? null : onNavigate,
                            icon: const Icon(Icons.navigation_rounded),
                            label: Text(l10n.navigate, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(fareText, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        if (payLine == PaymentLine.paidAtPickup)
                          Text(l10n.paidAtPickup, style: text.bodySmall?.copyWith(color: colors.pickup, fontWeight: FontWeight.w600))
                        else if (isCash)
                          Text(l10n.cash, style: text.bodySmall?.copyWith(color: muted)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              // 4. The one action for this stage
              switch (stage) {
                TripStage.toPickup => PrilaGradientButton(label: l10n.iveArrived, loading: busy, onPressed: busy ? null : onArrived),
                TripStage.atPickup => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.enterRideOtp, style: text.bodyMedium?.copyWith(color: muted)),
                      const SizedBox(height: 8),
                      OtpBoxes(
                        key: ValueKey('otp-$otpKey'),
                        length: 4,
                        onChanged: onOtpChanged,
                        onCompleted: onOtpChanged,
                      ),
                      if (payLine == PaymentLine.collectFromSender) ...[
                        const SizedBox(height: 14),
                        Text(
                          l10n.collectFromSender(fareText),
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        CheckboxListTile(
                          value: cashTicked,
                          onChanged: busy ? null : (v) => onCashTicked(v ?? false),
                          title: Text(l10n.iCollectedAmount(fareText), style: const TextStyle(fontWeight: FontWeight.w600)),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          dense: false,
                        ),
                      ],
                      const SizedBox(height: 16),
                      PrilaGradientButton(
                        label: l10n.startTrip,
                        loading: busy,
                        onPressed: busy ||
                                otp.length != 4 ||
                                (payLine == PaymentLine.collectFromSender && !cashTicked)
                            ? null
                            : onStart,
                      ),
                    ],
                  ),
                TripStage.onTrip => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (payLine == PaymentLine.collectAtEnd || payLine == PaymentLine.collectFromReceiver) ...[
                        Text(
                          payLine == PaymentLine.collectFromReceiver
                              ? l10n.collectFromReceiver(fareText)
                              : l10n.collectCash(fareText),
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                      ],
                      PrilaGradientButton(
                        label: parcel ? l10n.completeDelivery : l10n.completeTrip,
                        loading: busy,
                        onPressed: busy ? null : onComplete,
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
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(l10n.receiverDidntPay, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ],
                  ),
                TripStage.done => Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: PrilaGradientButton(label: l10n.continueCta, onPressed: onDone),
                  ),
              },
              // 5. Secondary actions — small, out of the way of the main button.
              if (onCallSender != null || onCancel != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (onCallSender != null)
                      TextButton.icon(
                        onPressed: onCallSender,
                        icon: const Icon(Icons.call_outlined, size: 20),
                        label: Text(l10n.callSender),
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                      ),
                    const Spacer(),
                    if (onCancel != null)
                      TextButton(
                        onPressed: onCancel,
                        style: TextButton.styleFrom(foregroundColor: colors.danger, minimumSize: const Size(48, 48)),
                        child: Text(l10n.cancelRide),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Material(
      color: colors.surface,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black26,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon),
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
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
        _ => l10n.reasonOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final needsText = _code == CancelReason.other;
    final canConfirm = _code != null && (!needsText || _other.text.trim().length >= 3);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.cancelRideTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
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
              onPressed: canConfirm ? () => Navigator.of(context).pop((_code!, needsText ? _other.text.trim() : null)) : null,
              style: FilledButton.styleFrom(backgroundColor: colors.danger, minimumSize: const Size.fromHeight(52)),
              child: Text(l10n.cancelRide),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.keepRide),
            ),
          ],
        ),
      ),
    );
  }
}
