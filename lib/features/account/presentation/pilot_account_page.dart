import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/features/referrals/presentation/pilot_referral_page.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/theme/theme_mode_controller.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart';
import 'package:pilot/features/account/presentation/kyc_badge_pill.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/rides/application/pilot_ride_session.dart';
import 'package:pilot/l10n/app_localizations.dart';

class PilotAccountPage extends ConsumerWidget {
  const PilotAccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final kyc = ref.watch(kycStatusProvider).valueOrNull;
    final payout = ref.watch(payoutProvider).valueOrNull;
    final helpline = ref.watch(supportConfigProvider).phone;
    final supportPhone = helpline.isEmpty ? '' : formatPilotPhone(helpline);
    final badge = KycBadge.of(kyc?.status);
    final kycRoute = badge.route;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pilotAccount)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _ProfileCard(
            name: kyc?.name ?? kyc?.profile.name,
            phone: ref.watch(pilotPhoneProvider).valueOrNull,
            vehicle: vehicleLine(
              l10n,
              kyc?.vehicleType ?? kyc?.profile.vehicleType,
              kyc?.vehicleNumber,
            ),
            badge: kyc == null ? null : badge,
            onBadgeTap: kycRoute == null ? null : () => context.push(kycRoute),
          ).prilaEnter(context),
          const SizedBox(height: 16),
          _Group(
            children: [
              _Row(
                icon: Icons.verified_user_outlined,
                title: l10n.kycAndDocuments,
                subtitle: kyc == null ? null : badge.label(l10n),
                // Approved pilots: /kyc and /kyc-review both bounce back to home, so no link.
                onTap: kycRoute == null ? null : () => context.push(kycRoute),
              ),
              _Row(
                icon: Icons.account_balance_outlined,
                title: l10n.payoutBankDetails,
                subtitle: payout == null
                    ? null
                    : (payout.set ? payout.label : l10n.payoutNotSet),
                onTap: () => context.push('/payout'),
              ),
              _Row(
                icon: LucideIcons.gift,
                title: l10n.referAndEarn,
                onTap: () => PilotReferralPage.open(context),
              ),
              _Row(
                icon: LucideIcons.headset,
                title: l10n.helpSupport,
                subtitle: supportPhone.isEmpty ? null : supportPhone,
                onTap: () => HelpRouter.open(context, const HelpContext.general()),
              ),
            ],
          ).prilaEnter(context, index: 1),
          const SizedBox(height: 12),
          _Group(
            children: [
              _Row(
                icon: Icons.dark_mode_outlined,
                title: l10n.darkMode,
                trailing: Switch(
                  value: mode == ThemeMode.dark,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
              ),
              _Row(
                icon: Icons.language,
                title: l10n.language,
                subtitle: locale?.languageCode == 'te' ? 'తెలుగు' : 'English',
                onTap: () => _pickLanguage(context, ref),
              ),
            ],
          ).prilaEnter(context, index: 2),
          const SizedBox(height: 12),
          _Group(
            children: [
              _Row(
                icon: Icons.logout,
                title: l10n.logOut,
                danger: true,
                trailing: const SizedBox.shrink(),
                onTap: () async {
                  ref.read(pilotOfferProvider.notifier).stopPolling();
                  await ref.read(authRepositoryProvider).logout();
                  ref.invalidate(authSessionProvider);
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ).prilaEnter(context, index: 3),
          const SizedBox(height: 20),
          Center(
            // Quiet on purpose: small, muted, away from Log Out. Behaviour unchanged from before (no handler yet).
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: colors.danger.withValues(alpha: 0.9),
              ),
              // Style on the label (inherits PlusJakartaSans); ButtonStyle.textStyle would replace the theme font.
              child: Text(
                l10n.deleteAccount,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const _VersionLabel(),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final current = ref.read(localeProvider)?.languageCode ?? 'en';
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.language,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
              ),
              for (final (code, label) in const [
                ('en', 'English'),
                ('te', 'తెలుగు'),
              ])
                ListTile(
                  title: Text(label),
                  trailing: code == current
                      ? Icon(Icons.check_circle, color: ctx.prilaColors.pickup)
                      : null,
                  onTap: () async {
                    await ref.read(localeProvider.notifier).choose(code);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.badge,
    required this.onBadgeTap,
  });
  final String? name;
  final String? phone;
  final String vehicle;
  final KycBadge? badge;
  final VoidCallback? onBadgeTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final initials = pilotInitials(name);
    final shownName = (name ?? '').trim().isEmpty
        ? l10n.pilotAccount
        : name!.trim();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
            ),
            child: initials.isEmpty
                ? Icon(
                    Icons.person_outline_rounded,
                    color: colors.onPrimary,
                    size: 26,
                  )
                : Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shownName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                if ((phone ?? '').isNotEmpty)
                  Text(
                    formatPilotPhone(phone),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.muted,
                      fontFeatures: PrilaTheme.tabular,
                    ),
                  ),
                if (vehicle.isNotEmpty)
                  Text(
                    vehicle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.muted,
                      fontFeatures: PrilaTheme.tabular,
                    ),
                  ),
                if (badge != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onBadgeTap,
                    borderRadius: BorderRadius.circular(999),
                    child: KycBadgePill(badge: badge!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Flat 16px card with a 1px border; rows are separated by an inset 1px hairline.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 64,
                endIndent: 16,
                color: colors.border,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final fg = danger ? colors.danger : colors.primary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.subtle,
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: danger ? colors.danger : colors.secondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionLabel extends StatelessWidget {
  const _VersionLabel();

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) {
        final v = snap.data?.version;
        return Center(
          child: Text(
            v == null
                ? 'Prila'
                : 'Prila · ${AppLocalizations.of(context).versionLabel(v)}',
            style: TextStyle(
              fontSize: 11.5,
              color: colors.muted.withValues(alpha: 0.8),
            ),
          ),
        );
      },
    );
  }
}
