import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/kyc/presentation/doc_pill.dart';
import 'package:pilot/features/rides/domain/wait_info.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Pickup wait pill. Free grace: a neutral "Free wait ends in mm:ss" countdown. After the grace: an
/// amber "Billable wait mm:ss · ₹rate/min" pill. Time is derived from the server's `arrivedAt` (then the
/// timeline entry), so a rebuild, reconnect or app restart never resets it to 00:00. Only when the
/// payload has no stamp at all does it count from the moment it first appeared.
class PickupWaitTimer extends StatefulWidget {
  const PickupWaitTimer({super.key, required this.ride, this.now = DateTime.now});

  final Map<String, dynamic> ride;

  /// Injectable clock (tests).
  final DateTime Function() now;

  @override
  State<PickupWaitTimer> createState() => _PickupWaitTimerState();
}

class _PickupWaitTimerState extends State<PickupWaitTimer> {
  late final DateTime _fallbackStart = widget.now();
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

  static String _mmss(int secs) =>
      '${(secs ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';

  static String _rupees(int paise) {
    final v = paise / 100;
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final info = WaitInfo.fromRide(widget.ride);
    final elapsed = widget.now().difference(info.arrivedAt ?? _fallbackStart).inSeconds;
    final secs = elapsed < 0 ? 0 : elapsed;
    final billable = secs >= info.freeSeconds;
    final amber = DocPill.amberOf(context);
    final fg = billable ? amber : colors.primary;
    final text = billable
        ? l10n.waitBillable(_mmss(secs), _rupees(info.perMinutePaise))
        : l10n.waitFreeEndsIn(_mmss(info.freeSeconds - secs));
    return Container(
      key: ValueKey(billable ? 'wait-billable' : 'wait-free'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: billable ? Color.alphaBlend(amber.withValues(alpha: 0.12), colors.surface) : colors.subtle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: billable ? amber : colors.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: fg,
          fontFeatures: PrilaTheme.tabular,
        ),
      ),
    );
  }
}
