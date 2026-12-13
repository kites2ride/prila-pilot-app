import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/kyc/presentation/doc_pill.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// The document checklist hub. One row per document (from the server, per vehicle), each with a
/// status pill. Every upload is saved on the server straight away, so progress survives a closed app.
class KycPage extends ConsumerStatefulWidget {
  const KycPage({super.key});

  @override
  ConsumerState<KycPage> createState() => _KycPageState();
}

class _KycPageState extends ConsumerState<KycPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(kycStatusProvider);

    ref.listen(kycStatusProvider, (_, next) {
      final s = next.valueOrNull;
      if (s == null) return;
      if (s.isApproved) context.go('/home');
      if (s.isPending) context.go('/kyc-review');
      if (!s.profile.complete) context.go('/onboarding/details');
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.obHubTitle)),
      body: async.when(
        loading: () => const ListSkeleton(hero: false, rows: 6, padding: EdgeInsets.all(20)),
        error: (_, _) => ErrorState(message: l10n.errorGeneric, onRetry: () => ref.invalidate(kycStatusProvider)),
        data: (s) {
          final payout = s.payoutSet;
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(kycStatusProvider),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(l10n.obHubSub, style: text.bodyMedium?.copyWith(color: colors.muted)),
                if (s.isRejected && s.rejectReason != null) ...[
                  const SizedBox(height: 12),
                  _Banner(text: l10n.kycRejectReason(s.rejectReason!)),
                ],
                const SizedBox(height: 16),
                for (final (i, d) in s.documents.indexed)
                  _DocRow(doc: d, onTap: () => context.push('/kyc/doc/${d.id}')).prilaEnter(context, index: i),
                const SizedBox(height: 8),
                _SimpleRow(
                  icon: Icons.account_balance_outlined,
                  title: l10n.obPayoutTitle,
                  subtitle: l10n.obPayoutSub,
                  trailing: payout ? DocPill(state: 'uploaded') : DocPill(state: 'pending', optional: true),
                  onTap: () => context.push('/payout'),
                ),
                const SizedBox(height: 20),
                PrilaPrimaryButton(label: l10n.obSubmit, onPressed: s.canSubmit ? () => context.push('/kyc/rules') : null),
                if (!s.canSubmit) ...[
                  const SizedBox(height: 8),
                  Text(l10n.obSubmitHint, textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: colors.muted)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.danger.withValues(alpha: .08),
        border: Border.all(color: colors.danger.withValues(alpha: .5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: colors.danger, fontWeight: FontWeight.w600)),
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({required this.doc, required this.onTap});
  final KycDoc doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return _SimpleRow(
      icon: switch (doc.state) {
        'action_needed' => Icons.error_outline,
        'pending' => Icons.upload_file_outlined,
        _ => Icons.check_circle,
      },
      iconColor: switch (doc.state) {
        'action_needed' => colors.danger,
        'pending' => null,
        _ => colors.pickup,
      },
      title: doc.label,
      subtitle: doc.needsAction && doc.rejectReason != null ? l10n.obSentBack(doc.rejectReason!) : null,
      subtitleColor: colors.danger,
      danger: doc.needsAction,
      trailing: DocPill(state: doc.state, optional: !doc.required),
      onTap: onTap,
    );
  }
}

class _SimpleRow extends StatelessWidget {
  const _SimpleRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.subtitle,
    this.iconColor,
    this.subtitleColor,
    this.danger = false,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget trailing;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: danger ? colors.danger.withValues(alpha: .06) : null,
        border: Border.all(color: danger ? colors.danger.withValues(alpha: .6) : colors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!, style: TextStyle(color: subtitleColor, fontWeight: FontWeight.w600)),
        trailing: trailing,
      ),
    );
  }
}
