import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/maps/geo.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/home/presentation/offer_countdown_scope.dart';
import 'package:pilot/features/push/ride_alarm_service.dart';
import 'package:pilot/features/rides/data/navigation_launcher.dart';
import 'package:pilot/features/rides/domain/trip_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// One incoming ride request in the Requests feed (Rapido-style order card): fare + vehicle + payment,
/// pickup and drop rows, then Skip and Accept Ride with the offer countdown. Flat, 1dp border, no map.
///
/// [onAccept] returns true when the ride was accepted (the card stays locked while the trip screen opens)
/// and false when it failed, so the pilot can try again.
class OrderCard extends ConsumerStatefulWidget {
  const OrderCard({
    super.key,
    required this.ride,
    required this.onSkip,
    required this.onAccept,
  });

  final Map<String, dynamic> ride;
  final Future<void> Function() onSkip;
  final Future<bool> Function() onAccept;

  @override
  ConsumerState<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends ConsumerState<OrderCard> {
  var _skipping = false;
  var _accepting = false;

  Future<void> _skip() async {
    if (_skipping || _accepting) return;
    setState(() => _skipping = true);
    try {
      await widget.onSkip();
    } finally {
      if (mounted) setState(() => _skipping = false);
    }
  }

  Future<void> _accept() async {
    if (_accepting || _skipping) return;
    setState(() => _accepting = true);
    var ok = false;
    try {
      ok = await widget.onAccept();
    } finally {
      // true = accepted: stay locked while the trip screen opens. false = failed: allow a retry.
      if (mounted && !ok) setState(() => _accepting = false);
    }
  }

  String _vehicle(AppLocalizations l10n, String? type) => switch (type) {
    'bike' => l10n.vehicleBike,
    'auto' => l10n.vehicleAuto,
    null || '' => l10n.vehicleBike,
    final other => other[0].toUpperCase() + other.substring(1),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final ride = widget.ride;
    final me = ref.watch(pilotPositionProvider).valueOrNull;
    final pickup = placeLatLng(ride['pickup']);

    final method = (ride['paymentMethod'] as String? ?? 'cash').toLowerCase();
    final payLabel = method == 'cash'
        ? l10n.cash
        : (method == 'upi' ? l10n.upi : method.toUpperCase());
    final fareText =
        '₹${(((ride['fareTotalPaise'] as num?) ?? 0) / 100).toStringAsFixed(0)}';
    // The pilot's own cut when the server sends it (push sends it as a string).
    final rawNet = ride['pilotNetPaise'];
    final netPaise = rawNet is num
        ? rawNet.toInt()
        : (int.tryParse('${rawNet ?? ''}') ?? 0);
    final shakthi = ride['shakthiRequested'] == true || ride['shakthi'] == true;

    var pickupLabel = l10n.pickup;
    if (me != null && pickup != null) {
      final m = Geo.distanceM(me, pickup);
      pickupLabel = l10n.pickupLine(
        formatDistance(m),
        l10n.etaMinutes(math.max(1, (m / 417).ceil())),
      );
    }
    final tripM = ride['distanceM'] is num
        ? (ride['distanceM'] as num).toDouble()
        : null;
    final durSec = ride['durationSec'];
    final dropLabel = tripM == null
        ? l10n.drop
        : l10n.dropLine(
            formatDistance(tripM),
            l10n.etaMinutes(
              durSec is num
                  ? math.max(1, (durSec / 60).ceil())
                  : math.max(1, (tripM / 417).ceil()),
            ),
          );

    String addressOf(Object? place, String fallback) {
      if (place is Map) {
        final a = cleanAddress(place['address']?.toString());
        if (a.isNotEmpty) return a;
      }
      return placeName(place, fallback);
    }

    return OfferCountdownScope(
      deadlineIso: ride['acceptDeadlineAt'] as String?,
      onExpired: () => ref.read(rideAlarmServiceProvider).stop(),
      builder: (context, left, fraction) {
        final secs = left == null
            ? null
            : (left.inMilliseconds / 1000).ceil().clamp(0, 999);
        final urgent = left != null && left.inSeconds < 5;
        // At zero the offer is dead server-side too: lock Accept instead of letting a late tap fail.
        final expired = left != null && left == Duration.zero;
        return Container(
          key: const Key('order_card'),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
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
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          fareText,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: colors.primary,
                            fontFeatures: PrilaTheme.tabular,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _Pill(
                                label: _vehicle(
                                  l10n,
                                  ride['serviceType'] as String?,
                                ),
                                fill: colors.subtle,
                                ink: colors.primary,
                                border: colors.border,
                              ),
                              _Pill(
                                label: payLabel,
                                fill: colors.surface,
                                ink: colors.primary,
                                border: colors.border,
                              ),
                              if (shakthi)
                                _Pill(
                                  label: l10n.shakthiBadge,
                                  fill: colors.primary,
                                  ink: colors.onPrimary,
                                  border: colors.primary,
                                ),
                            ],
                          ),
                        ),
                        if (secs != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${secs}s',
                            key: const ValueKey('offer-countdown'),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: urgent ? colors.drop : colors.primary,
                              fontFeatures: PrilaTheme.tabular,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (netPaise > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.youEarn} ₹${(netPaise / 100).toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.muted,
                          fontFeatures: PrilaTheme.tabular,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _RouteRow(
                      dot: colors.pickup,
                      label: pickupLabel,
                      address: addressOf(ride['pickup'], l10n.pickup),
                    ),
                    const SizedBox(height: 10),
                    _RouteRow(
                      dot: colors.drop,
                      label: dropLabel,
                      address: addressOf(ride['drop'], l10n.drop),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Semantics(
                          button: true,
                          label: l10n.skip,
                          excludeSemantics: true,
                          child: Material(
                            color: colors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: colors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: const Key('skip_ride_button'),
                              onTap: _skipping || _accepting ? null : _skip,
                              child: SizedBox(
                                height: 48,
                                width: 96,
                                child: Center(
                                  child: _skipping
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          l10n.skip,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: colors.primary,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrilaPrimaryButton(
                            key: const Key('accept_ride_button'),
                            label: expired
                                ? l10n.offerExpired
                                : l10n.acceptRide,
                            height: 52,
                            color: colors.pickup,
                            loading: _accepting,
                            onPressed: expired || _skipping ? null : _accept,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.dot,
    required this.label,
    required this.address,
  });
  final Color dot;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: colors.muted,
                  fontFeatures: PrilaTheme.tabular,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.fill,
    required this.ink,
    required this.border,
  });
  final String label;
  final Color fill;
  final Color ink;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    );
  }
}
