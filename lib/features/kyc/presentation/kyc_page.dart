import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/help_button.dart';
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
  /// Opens the capture flow for one document. On a successful save the status is refreshed at once and
  /// the pilot is told the document went for verification.
  Future<void> _openDoc(KycDoc doc) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).docSentForReview;
    final saved = await context.push<bool>('/kyc/doc/${doc.id}');
    ref.invalidate(kycStatusProvider);
    if (saved == true) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(kycStatusProvider);

    ref.listen(kycStatusProvider, (_, next) {
      final s = next.valueOrNull;
      if (s == null) return;
      if (s.isApproved) return context.go('/home');
      if (s.isPending) return context.go('/kyc-review');
      if (!s.profile.complete) context.go('/onboarding/details');
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.obHubTitle), actions: const [HelpIconButton(help: HelpContext.kyc())]),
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
                if (s.isRejected && (s.rejectReason ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _Banner(text: l10n.kycRejectReason(s.rejectReason!)),
                ],
                const SizedBox(height: 16),
                for (final (i, d) in s.documents.indexed)
                  _DocRow(
                    doc: d,
                    fallbackReason: s.rejectReason,
                    // While the application is rejected only flagged documents may change; the server
                    // answers 409 KYC_DOC_LOCKED for the rest.
                    locked: s.isRejected && !d.isRejectedDoc,
                    onTap: () => _openDoc(d),
                  ).prilaEnter(context, index: i),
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
  const _DocRow({
    required this.doc,
    required this.onTap,
    this.locked = false,
    this.fallbackReason,
  });
  final KycDoc doc;
  final VoidCallback onTap;

  /// Read-only: no edit / re-upload while another document is the one that was sent back.
  final bool locked;

  /// Application-level reason, used when the document carries none of its own.
  final String? fallbackReason;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    if (doc.isRejectedDoc) {
      final reason = [doc.rejectReason, fallbackReason]
          .whereType<String>()
          .map((e) => e.trim())
          .firstWhere((e) => e.isNotEmpty, orElse: () => l10n.defaultBlurryReason);
      return Container(
        key: ValueKey('kyc-doc-${doc.id}'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.danger.withValues(alpha: .06),
          border: Border.all(color: colors.danger.withValues(alpha: .6)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(doc.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                _StatusBadge(label: l10n.docBadgeRejected, color: colors.danger),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: colors.danger.withValues(alpha: .6)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rejectionReasonLabel, style: text.labelMedium?.copyWith(color: colors.danger, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(reason, style: text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 12),
            PrilaPrimaryButton(label: l10n.reuploadDocument, onPressed: onTap),
          ],
        ),
      );
    }
    final (icon, iconColor) = docStateIcon(context, doc.state);
    final Widget trailing;
    if (doc.isApprovedDoc) {
      trailing = _StatusBadge(label: l10n.obPillApproved, color: colors.pickup);
    } else if (doc.isPendingDoc) {
      trailing = _StatusBadge(label: l10n.docBadgeUnderReview, color: DocPill.amberOf(context));
    } else {
      trailing = DocPill(state: doc.state, optional: !doc.required);
    }
    return _SimpleRow(
      icon: icon,
      iconColor: iconColor,
      title: doc.label,
      trailing: trailing,
      onTap: locked ? null : onTap,
    );
  }
}

/// Flat status badge (tinted fill, no border).
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(999)),
    child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
  );
}

class _SimpleRow extends StatelessWidget {
  const _SimpleRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.subtitle,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: colors.border),
    );
    // Material (not a coloured DecoratedBox) so the tap ripple and tint stay visible.
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: iconColor),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!, style: TextStyle(color: colors.muted, fontWeight: FontWeight.w500)),
          trailing: trailing,
        ),
      ),
    );
  }
}
