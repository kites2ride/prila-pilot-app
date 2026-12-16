import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart' show vehicleTypeLabel;
import 'package:pilot/features/rides/domain/ride_details_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Text-only rate card: the fare rules this trip was priced with (its own snapshot, so it is
/// already specific to the pilot's city and vehicle).
class RateCardSheet extends StatelessWidget {
  const RateCardSheet({super.key, required this.view});
  final RideDetailsView view;

  static Future<void> show(BuildContext context, RideDetailsView view) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => RateCardSheet(view: view),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final rows = <(String, String)>[
      if (view.baseFarePaise > 0) (l10n.rateBaseFare, inrText(view.baseFarePaise)),
      if (view.ratePerKmPaise > 0) (l10n.ratePerKm, inrText(view.ratePerKmPaise)),
      if (view.ratePerMinPaise > 0) (l10n.ratePerMin, inrText(view.ratePerMinPaise)),
      if (view.minimumFarePaise > 0) (l10n.rateMinimumFare, inrText(view.minimumFarePaise)),
      (
        l10n.rateWaiting,
        view.waitingPaise > 0 ? l10n.rateWaitingOnTrip(inrText(view.waitingPaise)) : l10n.rateWaitingNone,
      ),
      (
        l10n.ratePlatformFee,
        view.commissionPercent > 0
            ? l10n.ratePlatformFeePercent('${view.commissionPercent}')
            : l10n.ratePlatformFeeNone,
      ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.rateCardTitle,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.primary),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.rateCardFor(vehicleTypeLabel(l10n, view.serviceType)),
              style: TextStyle(fontSize: 13.5, color: colors.muted),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  for (final (i, r) in rows.indexed) ...[
                    if (i > 0) Divider(height: 1, color: colors.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(
                              r.$1,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: colors.secondary),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 6,
                            child: Text(
                              r.$2,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                                fontFeatures: PrilaTheme.tabular,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.rateCardFootnote, style: TextStyle(fontSize: 12.5, height: 1.4, color: colors.muted)),
          ],
        ),
      ),
    );
  }
}
