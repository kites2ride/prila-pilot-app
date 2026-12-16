import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/kyc/presentation/doc_pill.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// KYC state from the server: under review / rejected (reason + contact admin + re-upload) /
/// approved → home. Pull to refresh; refreshes when the app comes back to the front.
class KycReviewPage extends ConsumerStatefulWidget {
  const KycReviewPage({super.key});

  @override
  ConsumerState<KycReviewPage> createState() => _KycReviewPageState();
}

class _KycReviewPageState extends ConsumerState<KycReviewPage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(kycStatusProvider);
  }

  Future<void> _refresh() async {
    ref.invalidate(kycStatusProvider);
    await ref.read(kycStatusProvider.future).catchError((_) => const KycStatus(status: 'unknown'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(kycStatusProvider);

    ref.listen(kycStatusProvider, (_, next) {
      final s = next.valueOrNull;
      if (s == null) return;
      if (s.isApproved) context.go('/home');
      if (s.status == 'not_started') context.go('/kyc');
    });

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const ListSkeleton(rows: 4),
          error: (_, _) => ErrorState(message: l10n.errorGeneric, onRetry: _refresh),
          data: (s) => RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(24),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (s.isRejected) _Rejected(status: s) else _Pending(status: s),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({required this.status});
  final KycStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final sent = status.submittedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Icon(Icons.hourglass_top_rounded, size: 56, color: colors.primary),
        const SizedBox(height: 16),
        Text(l10n.obTrackerTitle, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(l10n.obTrackerSub, style: text.bodyLarge),
        if (sent != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.kycSentOn(DateFormat('d MMM, h:mm a', l10n.localeName).format(sent)),
            style: text.bodyMedium?.copyWith(color: text.bodyMedium?.color?.withValues(alpha: .65)),
          ),
        ],
        const SizedBox(height: 20),
        _Tracker(docs: status.documents),
        const SizedBox(height: 24),
        Consumer(
          builder: (context, ref, _) => OutlinedButton.icon(
            onPressed: () => ref.invalidate(kycStatusProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.checkAgain),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        ),
      ],
    );
  }
}

class _Rejected extends ConsumerWidget {
  const _Rejected({required this.status});
  final KycStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.danger.withValues(alpha: .08),
            border: Border.all(color: colors.danger.withValues(alpha: .5)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.error_outline, color: colors.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.rejectedTitle,
                      style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: colors.danger),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.kycRejectedBody, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              if (status.rejectReason != null && status.rejectReason!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l10n.kycRejectReason(status.rejectReason!), style: text.bodyLarge),
              ],
              const SizedBox(height: 8),
              Text(l10n.kycContactAdminHint, style: text.bodyLarge),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          key: const Key('kyc-contact-admin'),
          onPressed: () => HelpRouter.open(context, const HelpContext.kyc()),
          icon: const Icon(LucideIcons.headset),
          label: Text(l10n.contactAdmin),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 12),
        // Only the documents sent back get a red re-upload card; the rest stay green.
        for (final d in status.documents.where((d) => d.needsAction))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            // Material (not a coloured DecoratedBox) so the tap ripple stays visible.
            child: Material(
              color: colors.danger.withValues(alpha: .06),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.danger.withValues(alpha: .6)),
              ),
              child: ListTile(
                onTap: () => context.push('/kyc/doc/${d.id}'),
                leading: Icon(Icons.error_outline, color: colors.danger),
                title: Text(l10n.obReupload(d.label), style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: d.rejectReason == null ? null : Text(d.rejectReason!, style: TextStyle(color: colors.danger)),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        const SizedBox(height: 8),
        _Tracker(docs: status.documents.where((d) => !d.needsAction).toList()),
        const SizedBox(height: 16),
        PrilaPrimaryButton(label: l10n.reuploadDocuments, onPressed: () => context.go('/kyc')),
      ],
    );
  }
}

/// Every document with its status pill (in review / approved).
class _Tracker extends StatelessWidget {
  const _Tracker({required this.docs});
  final List<KycDoc> docs;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return Column(
      children: [
        for (final d in docs.where((d) => d.uploaded))
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(border: Border.all(color: colors.border), borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              leading: Icon(docStateIcon(context, d.state).$1, color: docStateIcon(context, d.state).$2),
              title: Text(d.label, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: DocPill(state: d.state),
            ),
          ),
      ],
    );
  }
}
