import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/rides/domain/wait_info.dart';
import 'package:pilot/l10n/app_localizations.dart';

String _rs(num paise) => '₹${(paise / 100).toStringAsFixed(0)}';

/// One label/value line shared by the breakdown sheet and the settlement summary.
class _FareLine extends StatelessWidget {
  const _FareLine(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Padding(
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
  }
}

/// Fare breakdown for the pilot: rider fare, promo, dedicated waiting charge (only when > 0),
/// platform fee and "You earn". The earning row is hidden when the server sent no `pilotNetPaise`:
/// the rider's fare must never be shown as the pilot's earning.
class FareBreakdownContent extends StatelessWidget {
  const FareBreakdownContent({super.key, required this.ride, required this.promoPaise});
  final Map<String, dynamic> ride;
  final int promoPaise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final total = (ride['fareTotalPaise'] as num?) ?? 0;
    final rawNet = ride['pilotNetPaise'];
    final net = rawNet is num ? rawNet : num.tryParse('${rawNet ?? ''}');
    final waiting = waitingChargePaise(ride);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.fareBreakdown,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: colors.primary),
        ),
        const SizedBox(height: 8),
        _FareLine(l10n.riderPays, _rs(total)),
        if (waiting > 0) _FareLine(l10n.waitingCharge, _rs(waiting)),
        if (promoPaise > 0) _FareLine(l10n.promoLabel, '-${_rs(promoPaise)}'),
        if (net != null && net > 0 && total > net) _FareLine(l10n.platformFee, '-${_rs(total - net)}'),
        if (net != null) ...[
          Divider(color: colors.border),
          _FareLine(l10n.youEarn, _rs(net), bold: true),
        ],
      ],
    );
  }
}

/// Flat 1dp-bordered "Waiting charge ₹X" row for the drop-off settlement; renders nothing at 0.
class WaitingChargeRow extends StatelessWidget {
  const WaitingChargeRow({super.key, required this.ride});
  final Map<String, dynamic> ride;

  @override
  Widget build(BuildContext context) {
    final waiting = waitingChargePaise(ride);
    if (waiting <= 0) return const SizedBox.shrink();
    final colors = context.prilaColors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.subtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: _FareLine(AppLocalizations.of(context).waitingCharge, _rs(waiting)),
    );
  }
}
