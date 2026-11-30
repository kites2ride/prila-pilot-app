import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/core/maps/map_markers.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/location_pair_tile.dart';
import 'package:pilot/core/widgets/prila_map.dart';
import 'package:pilot/core/widgets/prila_slide_button.dart';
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
    final payFill = dark ? colors.pickup.withValues(alpha: 0.18) : const Color(0xFFDCFCE7);
    final payInk = dark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
    final fareText = '₹${(((ride['fareTotalPaise'] as num?) ?? 0) / 100).toStringAsFixed(0)}';
    // The pilot's own cut when the server sends it, otherwise the fare itself (labelled as such).
    final rawNet = ride['pilotNetPaise'];
    final netPaise = rawNet is num ? rawNet.toInt() : (int.tryParse('${rawNet ?? ''}') ?? 0); // push sends it as a string
    final hasNet = netPaise > 0;
    final heroText = hasNet ? '₹${(netPaise / 100).toStringAsFixed(0)}' : fareText;
    final pickupKm = (me != null && pickup != null) ? formatDistance(Geo.distanceM(me, pickup)) : null;
    final tripKm = ride['distanceM'] is num ? formatDistance((ride['distanceM'] as num).toDouble()) : null;

    String? sub(Object? place) => place is Map ? cleanAddress(place['address']?.toString()) : null;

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
                  padding: const EdgeInsets.only(bottom: 32),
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
        _CountdownScope(
          deadlineIso: ride['acceptDeadlineAt'] as String?,
          builder: (context, left, fraction) {
            final secs = left == null ? null : (left.inMilliseconds / 1000).ceil().clamp(0, 999);
            final urgent = left != null && left.inSeconds < 5;
            return Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: colors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.35 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (fraction != null)
                        LinearProgressIndicator(
                          value: fraction,
                          minHeight: 4,
                          backgroundColor: colors.subtle,
                          color: urgent ? colors.drop : colors.pickup,
                        ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  _Pill(label: service, fill: colors.subtle, ink: colors.primary),
                                  const SizedBox(width: 6),
                                  _Pill(label: payLabel, fill: payFill, ink: payInk),
                                  const Spacer(),
                                  if (secs != null) ...[
                                    _Pill(
                                      label: '${secs}s',
                                      fill: urgent ? colors.drop.withValues(alpha: dark ? 0.22 : 0.12) : colors.subtle,
                                      ink: urgent ? colors.drop : colors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Semantics(
                                    button: true,
                                    label: l10n.skip,
                                    child: InkWell(
                                      onTap: _skipping ? null : _skip,
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: dark ? const Color(0xFF262629) : const Color(0xFFF1F5F9),
                                        ),
                                        child: _skipping
                                            ? const Padding(
                                                padding: EdgeInsets.all(11),
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : Icon(Icons.close_rounded, size: 20, color: colors.secondary),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          heroText,
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w700,
                                            color: colors.primary,
                                            fontFeatures: PrilaTheme.tabular,
                                          ),
                                        ),
                                        Text(
                                          hasNet ? l10n.youEarn : l10n.fare,
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.muted),
                                        ),
                                        if (hasNet)
                                          Text(
                                            l10n.afterPlatformFee(fareText),
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: colors.muted),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (pickupKm != null) _DistancePill(text: l10n.distanceToPickup(pickupKm)),
                                      if (pickupKm != null && tripKm != null) const SizedBox(height: 6),
                                      if (tripKm != null) _DistancePill(text: l10n.tripDistance(tripKm)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              LocationPairTile(
                                pickupLabel: l10n.pickup,
                                dropLabel: l10n.drop,
                                pickup: placeName(ride['pickup'], l10n.pickup),
                                drop: placeName(ride['drop'], l10n.drop),
                                pickupSubtitle: sub(ride['pickup']),
                                dropSubtitle: sub(ride['drop']),
                              ),
                              const SizedBox(height: 18),
                              PrilaSlideButton(
                                label: l10n.slideToAccept,
                                trackColor: colors.pickup,
                                onSlideComplete: widget.onAccept,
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

class _DistancePill extends StatelessWidget {
  const _DistancePill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: colors.subtle, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: colors.primary,
          fontFeatures: PrilaTheme.tabular,
        ),
      ),
    );
  }
}

/// Ticks four times a second toward the accept deadline and hands the time left to [builder].
/// Total = time left when the request first appeared (the REST poll has no separate timeout).
/// No deadline on the offer -> `left` and `fraction` are null and nothing counts down.
class _CountdownScope extends StatefulWidget {
  const _CountdownScope({required this.deadlineIso, required this.builder});
  final String? deadlineIso;
  final Widget Function(BuildContext context, Duration? left, double? fraction) builder;

  @override
  State<_CountdownScope> createState() => _CountdownScopeState();
}

class _CountdownScopeState extends State<_CountdownScope> {
  Timer? _tick;
  Duration? _total;

  DateTime? get _deadline => widget.deadlineIso == null ? null : DateTime.tryParse(widget.deadlineIso!)?.toLocal();

  @override
  void initState() {
    super.initState();
    final d = _deadline;
    if (d != null) {
      final left = d.difference(DateTime.now());
      if (left > Duration.zero) _total = left;
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) setState(() {});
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
