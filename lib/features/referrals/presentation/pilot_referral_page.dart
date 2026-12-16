import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart'
    show UriLauncher;
import 'package:pilot/features/referrals/data/referral_repository.dart';
import 'package:pilot/features/referrals/domain/referral_view.dart';
import 'package:pilot/features/rides/domain/ride_details_view.dart'
    show inrText;
import 'package:pilot/features/support/presentation/support_contact_buttons.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Account -> Refer & Earn. Fetches GET /pilot/referrals/me (the server auto-generates the code) and
/// shows the code card (Copy / Share), Invited / Qualified / Earned, and the invited pilots with
/// their trip progress. Loading: skeleton. Failure: ErrorState with Retry.
/// Opened with [open] (plain Navigator route), like Help & Support.
class PilotReferralPage extends ConsumerStatefulWidget {
  const PilotReferralPage({
    super.key,
    this.launch = SupportContactButtons.defaultLaunch,
  });

  /// Opens the WhatsApp link; returns whether it launched. Injectable for tests.
  final UriLauncher launch;

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const PilotReferralPage()));

  @override
  ConsumerState<PilotReferralPage> createState() => _PilotReferralPageState();
}

class _PilotReferralPageState extends ConsumerState<PilotReferralPage> {
  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _copy(String code) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) _snack(l10n.referCopied);
  }

  Future<void> _share(PilotReferralView v) async {
    final l10n = AppLocalizations.of(context);
    final message = v.shareMessage(
      Localizations.localeOf(context).languageCode,
    );
    final uri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );
    final ok = await widget.launch(uri);
    if (ok) return;
    // No WhatsApp (or the link would not open): keep the message so it can be pasted anywhere.
    await Clipboard.setData(ClipboardData(text: message));
    if (mounted) _snack(l10n.referShareFallback);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(pilotReferralProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.referAndEarn),
      ),
      body: SafeArea(
        child: state.when(
          loading: () => const ListSkeleton(rows: 3),
          error: (e, _) => ErrorState(
            message: loadErrorText(l10n, e),
            onRetry: () => ref.invalidate(pilotReferralProvider),
          ),
          // The server always returns a code; an empty one is treated as a failed load (Retry).
          data: (v) => !v.hasCode
              ? ErrorState(
                  message: l10n.errorLoadFailed,
                  onRetry: () => ref.invalidate(pilotReferralProvider),
                )
              : RefreshIndicator(
            onRefresh: () => ref.refresh(pilotReferralProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: _withCode(context, v),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _withCode(BuildContext context, PilotReferralView v) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final s = v.stats;
    return [
      if (v.referredByCode != null) ...[
        Container(
          key: const Key('refer-referred-badge'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.badgeCheck, size: 18, color: colors.secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.referReferredWith(v.referredByCode!),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                    fontFeatures: PrilaTheme.tabular,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      PrilaCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.referYourCode,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                v.referralCode!.toUpperCase(),
                key: const Key('refer-code'),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: colors.primary,
                  fontFeatures: PrilaTheme.tabular,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.referIntro(inrText(v.rewardPaise), v.requiredTrips),
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: colors.secondary,
              ),
            ),
            const SizedBox(height: 16),
            _OutlineButton(
              key: const Key('refer-copy'),
              icon: LucideIcons.copy,
              label: l10n.referCopy,
              onTap: () => _copy(v.referralCode!),
            ),
            const SizedBox(height: 10),
            PrilaPrimaryButton(
              key: const Key('refer-share'),
              label: l10n.referShare,
              onPressed: () => _share(v),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Stat(
                key: const Key('stat-invited'),
                label: l10n.referStatInvited,
                value: '${s.totalInvited}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(
                key: const Key('stat-qualified'),
                label: l10n.referStatQualified,
                value: '${s.qualifiedCount}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(
                key: const Key('stat-earned'),
                label: l10n.referStatEarned,
                value: inrText(s.totalEarnedPaise),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        l10n.referInvitedTitle,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: colors.primary,
        ),
      ),
      const SizedBox(height: 10),
      if (v.referrals.isEmpty)
        PrilaCard(
          key: const Key('refer-empty'),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(LucideIcons.users, size: 28, color: colors.muted),
              const SizedBox(height: 10),
              Text(
                l10n.referEmptyTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.referEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colors.muted),
              ),
            ],
          ),
        )
      else
        for (final r in v.referrals)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _InviteRow(entry: r),
          ),
    ];
  }
}

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return PrilaCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colors.primary,
                fontFeatures: PrilaTheme.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.entry});
  final ReferralEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final label = switch (entry.status) {
      ReferralStatus.pending => l10n.referStatusPending,
      ReferralStatus.qualified => l10n.referStatusQualified,
      ReferralStatus.credited => l10n.referStatusCredited,
      ReferralStatus.rejected => l10n.referStatusRejected,
    };
    final dot = switch (entry.status) {
      ReferralStatus.pending => colors.muted,
      ReferralStatus.qualified || ReferralStatus.credited => colors.pickup,
      ReferralStatus.rejected => colors.danger,
    };
    return PrilaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name ?? l10n.referInvitedPilot,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.referProgress(entry.completedTrips, entry.requiredTrips),
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.muted,
                    fontFeatures: PrilaTheme.tabular,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: BorderSide(color: colors.border),
    );
    return Material(
      color: colors.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: colors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
