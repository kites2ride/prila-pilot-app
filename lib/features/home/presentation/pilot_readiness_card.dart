import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/account/presentation/kyc_badge_pill.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Home, below today's stats: vehicle + plate and the KYC pill (opens KYC only while incomplete).
/// Read-only; no business logic. Wallet lives in its own bottom-nav tab, not here.
class PilotReadinessCard extends ConsumerWidget {
  const PilotReadinessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final kyc = ref.watch(kycStatusProvider).valueOrNull;
    final badge = KycBadge.of(kyc?.status);
    final route = badge.route;
    final vehicle = vehicleLine(
      l10n,
      kyc?.vehicleType ?? kyc?.profile.vehicleType,
      kyc?.vehicleNumber,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.subtle,
                ),
                child: Icon(
                  LucideIcons.bike,
                  size: 20,
                  color: colors.secondary,
                ),
              ),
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
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: KycBadgePill(badge: badge),
                ),
              ],
            ],
          ),
        ),
      ),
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
