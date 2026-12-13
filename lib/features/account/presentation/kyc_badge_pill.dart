import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Flat tinted status pill: `KYC Approved` (green), `KYC in review` (neutral), rejected / `Complete KYC` (rose).
class KycBadgePill extends StatelessWidget {
  const KycBadgePill({super.key, required this.badge});
  final KycBadge badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final (fg, bg) = switch (badge) {
      KycBadge.approved => (
        colors.pickup,
        colors.pickup.withValues(alpha: 0.12),
      ),
      KycBadge.inReview => (colors.secondary, colors.subtle),
      KycBadge.rejected || KycBadge.incomplete => (
        colors.danger,
        colors.danger.withValues(alpha: 0.10),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        badge.label(AppLocalizations.of(context)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
