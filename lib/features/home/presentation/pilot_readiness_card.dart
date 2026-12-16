import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/account/presentation/kyc_badge_pill.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/money/presentation/wallet_page.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Home, below today's stats: vehicle + plate, KYC pill (opens KYC only while incomplete) and a
/// wallet / cash-dues row that opens the Wallet. Read-only; no business logic.
class PilotReadinessCard extends ConsumerWidget {
  const PilotReadinessCard({super.key});

  String _inr(num? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final kycAsync = ref.watch(kycStatusProvider);
    final wallet = ref.watch(walletProvider).valueOrNull;
    final kyc = kycAsync.valueOrNull;
    final badge = KycBadge.of(kyc?.status);
    final route = badge.route;
    final vehicle = vehicleLine(
      l10n,
      kyc?.vehicleType ?? kyc?.profile.vehicleType,
      kyc?.vehicleNumber,
    );
    final dues = (wallet?['duesPaise'] as num?) ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: route == null
                ? null
                : () async {
                    await context.push(route);
                    ref.invalidate(kycStatusProvider);
                  },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _IconDisc(icon: Icons.two_wheeler_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourVehicle,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: colors.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          vehicle.isEmpty ? '—' : vehicle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                            fontFeatures: PrilaTheme.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (kyc != null) ...[
                    const SizedBox(width: 8),
                    // Capped, not Flexible: a Flexible pill took half the row and cut the plate number.
                    ConstrainedBox(constraints: const BoxConstraints(maxWidth: 150), child: KycBadgePill(badge: badge)),
                  ],
                ],
              ),
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: colors.border,
          ),
          InkWell(
            onTap: () async {
              await context.push('/wallet');
              ref.invalidate(walletProvider);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _IconDisc(icon: Icons.account_balance_wallet_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.walletTab,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                        if (wallet != null)
                          Text(
                            dues > 0
                                ? l10n.cashDuesAmount(_inr(dues))
                                : l10n.noCashDues,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: dues > 0 ? colors.danger : colors.muted,
                              fontFeatures: PrilaTheme.tabular,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (wallet != null)
                    Text(
                      _inr(wallet['balancePaise'] as num?),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                        fontFeatures: PrilaTheme.tabular,
                      ),
                    ),
                  Icon(Icons.chevron_right_rounded, color: colors.muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconDisc extends StatelessWidget {
  const _IconDisc({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.subtle),
      child: Icon(icon, size: 20, color: colors.secondary),
    );
  }
}

/// Flat typographic footer, muted and low-contrast (same idea as the Customer app's version footer).
class PilotBrandFooter extends StatelessWidget {
  const PilotBrandFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) {
        final v = snap.data?.version;
        return Center(
          child: Text(
            v == null ? 'Prila Pilot' : 'Prila Pilot · v$v',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
              color: colors.muted.withValues(alpha: 0.7),
            ),
          ),
        );
      },
    );
  }
}
