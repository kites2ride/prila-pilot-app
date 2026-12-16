import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/core/maps/map_markers.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/location_pair_tile.dart';
import 'package:pilot/core/widgets/prila_map.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// A new ride request: live map with pickup and drop on top, request sheet below.
/// Slide to accept, tap the round ✕ to skip. Flat, no gradients.
///
/// [onAccept] returns true when the ride was accepted (the screen then moves on) and false when it
/// failed, so the slider can reset and the pilot can try again.
class IncomingRequestView extends ConsumerStatefulWidget {
  const IncomingRequestView({
    super.key,
    required this.ride,
    required this.onSkip,
    required this.onAccept,
  });

  final Map<String, dynamic> ride;
  final Future<void> Function() onSkip;
  final Future<bool> Function() onAccept;

  @override
  ConsumerState<IncomingRequestView> createState() => _IncomingRequestViewState();
}

class _IncomingRequestViewState extends ConsumerState<IncomingRequestView> {
  GoogleMapController? _map;
  var _skipping = false;
  var _accepting = false;

  LatLng? get _pickup => placeLatLng(widget.ride['pickup']);
  LatLng? get _drop => placeLatLng(widget.ride['drop']);

  Future<void> _fit() async {
    final map = _map;
    final pts = [_pickup, _drop, ref.read(pilotPositionProvider).valueOrNull].whereType<LatLng>().toList();
    if (map == null || pts.isEmpty || !mounted) return;
    try {
      await map.animateCamera(
        pts.length == 1 ? CameraUpdate.newLatLngZoom(pts.first, 15) : CameraUpdate.newLatLngBounds(Geo.bounds(pts), 56),
      );
    } catch (_) {
      // Map not laid out yet; the user can still read the sheet.
    }
  }

  Future<void> _skip() async {
    if (_skipping) return;
    setState(() => _skipping = true);
    try {
      await widget.onSkip();
    } finally {
      if (mounted) setState(() => _skipping = false);
    }
  }

  Future<void> _accept() async {
    if (_accepting) return;
    setState(() => _accepting = true);
    var ok = false;
    try {
      ok = await widget.onAccept();
    } finally {
      // true = accepted: stay locked while the trip screen opens. false = failed: allow a retry.
      if (mounted && !ok) setState(() => _accepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ride = widget.ride;
    final me = ref.watch(pilotPositionProvider).valueOrNull;
    final pickup = _pickup;
    final drop = _drop;

    final icons = ref
        .watch(mapMarkerIconsProvider(MarkerPalette(
          dpr: MediaQuery.devicePixelRatioOf(context),
          pickup: colors.pickup,
          drop: colors.drop,
          pilot: colors.primary,
        )))
        .valueOrNull;
    final markers = <Marker>{
      if (icons != null && me != null)
        Marker(markerId: const MarkerId('me'), position: me, icon: icons.pilot, anchor: const Offset(.5, .5), flat: true, zIndexInt: 2),
      if (icons != null && pickup != null)
        Marker(markerId: const MarkerId('pickup'), position: pickup, icon: icons.pickup, anchor: const Offset(.5, 1)),
      if (icons != null && drop != null)
        Marker(markerId: const MarkerId('drop'), position: drop, icon: icons.drop, anchor: const Offset(.5, 1)),
    };

    final service = (ride['serviceType'] as String? ?? 'ride').toUpperCase();
    final method = (ride['paymentMethod'] as String? ?? 'cash').toLowerCase();
    final payLabel = method == 'cash' ? l10n.cash : (method == 'upi' ? l10n.upi : method.toUpperCase());
    final payFill = Color.alphaBlend(colors.pickup.withValues(alpha: 0.14), colors.surface);
    final fareText = '₹${(((ride['fareTotalPaise'] as num?) ?? 0) / 100).toStringAsFixed(0)}';
    // The pilot's own cut when the server sends it, otherwise the fare itself (labelled as such).
    final rawNet = ride['pilotNetPaise'];
    final netPaise = rawNet is num ? rawNet.toInt() : (int.tryParse('${rawNet ?? ''}') ?? 0); // push sends it as a string
    final hasNet = netPaise > 0;
    final heroText = hasNet ? '₹${(netPaise / 100).toStringAsFixed(0)}' : fareText;
    final shakthi = ride['shakthiRequested'] == true || ride['shakthi'] == true;

    // Distance + rough ETA (city speed ~25 km/h) for the two route rows.
    String pickupLabel = l10n.pickup;
    String dropLabel = l10n.drop;
    if (me != null && pickup != null) {
      final m = Geo.distanceM(me, pickup);
      pickupLabel = l10n.pickupLine(formatDistance(m), l10n.etaMinutes(math.max(1, (m / 417).ceil())));
    }
    final tripM = ride['distanceM'] is num ? (ride['distanceM'] as num).toDouble() : null;
    if (tripM != null) {
      final sec = ride['durationSec'];
      final mins = sec is num ? math.max(1, (sec / 60).ceil()) : math.max(1, (tripM / 417).ceil());
      dropLabel = l10n.dropLine(formatDistance(tripM), l10n.etaMinutes(mins));
    }

    String? sub(Object? place) => place is Map ? cleanAddress(place['address']?.toString()) : null;

    final poly = ride['routePolyline'] as String?;
    final routePts = (poly == null || poly.isEmpty) ? const <LatLng>[] : Geo.decodePolyline(poly);
    final polylines = <Polyline>{
      if (routePts.length > 1)
        Polyline(polylineId: const PolylineId('route'), points: routePts, color: colors.primary, width: 5)
      else if (pickup != null && drop != null)
        Polyline(
          polylineId: const PolylineId('route'),
          points: [pickup, drop],
          color: colors.primary.withValues(alpha: .7),
          width: 4,
          patterns: [PatternItem.dash(18), PatternItem.gap(12)],
        ),
    };

    return Column(
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: PrilaMap(
                  initialTarget: pickup ?? kLaunchCityCenter,
                  markers: markers,
                  polylines: polylines,
                  padding: const EdgeInsets.only(bottom: 8),
                  myLocationEnabled: false,
                  onMapCreated: (c) {
                    _map = c;
                    Future.delayed(const Duration(milliseconds: 300), _fit);
                  },
                ),
              ),
            ],
          ),
        ),
        OfferCountdownScope(
          deadlineIso: ride['acceptDeadlineAt'] as String?,
          onExpired: () => ref.read(rideAlarmServiceProvider).stop(),
          builder: (context, left, fraction) {
            final secs = left == null ? null : (left.inMilliseconds / 1000).ceil().clamp(0, 999);
            final urgent = left != null && left.inSeconds < 5;
            // At zero the offer is dead server-side too: lock Accept at once instead of letting a late
            // tap run a request that can only fail.
            final expired = left != null && left == Duration.zero;
            return Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border.all(color: colors.border),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (fraction != null)
                        LinearProgressIndicator(
                          value: fraction,
                          minHeight: 6,
                          backgroundColor: colors.subtle,
                          color: urgent ? colors.drop : colors.pickup,
                        ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Badges + countdown.
                              Row(
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        _Pill(label: service, fill: colors.subtle, ink: colors.primary),
                                        _Pill(label: payLabel, fill: payFill, ink: colors.primary),
                                        if (shakthi) _Pill(label: l10n.shakthiBadge, fill: colors.primary, ink: colors.onPrimary),
                                      ],
                                    ),
                                  ),
                                  if (secs != null) ...[
                                    const SizedBox(width: 8),
                                    _CountdownBadge(secs: secs, urgent: urgent, dark: dark),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 14),
                              // Hero: net earnings.
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    heroText,
                                    style: TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800,
                                      color: colors.primary,
                                      fontFeatures: PrilaTheme.tabular,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    hasNet ? l10n.youEarn : l10n.fare,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.muted),
                                  ),
                                ],
                              ),
                              if (hasNet) ...[
                                const SizedBox(height: 2),
                                Text(
                                  l10n.afterPlatformFee(fareText),
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.muted),
                                ),
                              ],
                              const SizedBox(height: 16),
                              LocationPairTile(
                                pickupLabel: pickupLabel,
                                dropLabel: dropLabel,
                                pickup: placeName(ride['pickup'], l10n.pickup),
                                drop: placeName(ride['drop'], l10n.drop),
                                pickupSubtitle: sub(ride['pickup']),
                                dropSubtitle: sub(ride['drop']),
                              ),
                              const SizedBox(height: 18),
                              // Skip (round) + wide Accept.
                              Row(
                                children: [
                                  Semantics(
                                    button: true,
                                    label: l10n.skip,
                                    child: Tooltip(
                                      message: l10n.skip,
                                      child: InkWell(
                                        key: const ValueKey('skip-offer'),
                                        onTap: _skipping || _accepting ? null : _skip,
                                        customBorder: const CircleBorder(),
                                        child: Container(
                                          width: 54,
                                          height: 54,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: colors.subtle,
                                            border: Border.all(color: colors.border),
                                          ),
                                          child: _skipping
                                              ? const Padding(
                                                  padding: EdgeInsets.all(16),
                                                  child: CircularProgressIndicator(strokeWidth: 2),
                                                )
                                              : Icon(Icons.close_rounded, size: 26, color: colors.primary),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: PrilaPrimaryButton(
                                      key: const ValueKey('accept-button'),
                                      label: expired ? l10n.offerExpired : l10n.accept,
                                      loading: _accepting,
                                      color: colors.pickup,
                                      foreground: colors.onPrimary,
                                      onPressed: expired || _skipping ? null : _accept,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.fill, required this.ink});
  final String label;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ink, fontFeatures: PrilaTheme.tabular),
      ),
    );
  }
}

/// Seconds left to accept, readable at a glance: 22sp bold tabular numerals in a flat pill that turns
/// red in the last 5 seconds. [secs] is whole seconds, never negative.
class _CountdownBadge extends StatelessWidget {
  const _CountdownBadge({required this.secs, required this.urgent, required this.dark});
  final int secs;
  final bool urgent;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final ink = urgent ? colors.drop : colors.primary;
    return Container(
      constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: urgent ? colors.drop.withValues(alpha: dark ? 0.22 : 0.12) : colors.subtle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: urgent ? colors.drop : colors.border, width: urgent ? 1.5 : 1),
      ),
      child: Text(
        '${secs}s',
        key: const ValueKey('offer-countdown'),
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.1, color: ink, fontFeatures: PrilaTheme.tabular),
      ),
    );
  }
}

/// Ticks four times a second toward the accept deadline and hands the time left to [builder].
/// Total = time left when the request first appeared (the REST poll has no separate timeout).
/// No deadline on the offer -> `left` and `fraction` are null and nothing counts down.
class OfferCountdownScope extends StatefulWidget {
  const OfferCountdownScope({super.key, required this.deadlineIso, required this.builder, this.onExpired});
  final String? deadlineIso;

  /// Called once when the countdown reaches zero.
  final VoidCallback? onExpired;
  final Widget Function(BuildContext context, Duration? left, double? fraction) builder;

  @override
  State<OfferCountdownScope> createState() => OfferCountdownScopeState();
}

class OfferCountdownScopeState extends State<OfferCountdownScope> {
  Timer? _tick;
  Duration? _total;
  var _expiredFired = false;

  DateTime? get _deadline => widget.deadlineIso == null ? null : DateTime.tryParse(widget.deadlineIso!)?.toLocal();

  @override
  void initState() {
    super.initState();
    final d = _deadline;
    if (d != null) {
      final left = d.difference(DateTime.now());
      if (left > Duration.zero) _total = left;
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        if (!_expiredFired && !d.isAfter(DateTime.now())) {
          _expiredFired = true;
          widget.onExpired?.call();
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deadline = _deadline;
    final total = _total;
    if (deadline == null || total == null) return widget.builder(context, null, null);
    final left = deadline.difference(DateTime.now());
    final clamped = left.isNegative ? Duration.zero : left;
    final fraction = (clamped.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    return widget.builder(context, clamped, fraction);
  }
}
