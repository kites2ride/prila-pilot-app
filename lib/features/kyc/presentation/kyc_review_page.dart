import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_gradient_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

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
          loading: () => const Center(child: CircularProgressIndicator()),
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
        Text(l10n.underReviewTitle, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(l10n.underReviewBody, style: text.bodyLarge),
        if (sent != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.kycSentOn(DateFormat('d MMM, h:mm a').format(sent)),
            style: text.bodyMedium?.copyWith(color: text.bodyMedium?.color?.withValues(alpha: .65)),
          ),
        ],
        const SizedBox(height: 32),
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
    final phone = ref.watch(bootstrapProvider).valueOrNull?.supportPhone;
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
        if (phone != null) ...[
          OutlinedButton.icon(
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
            icon: const Icon(Icons.call_outlined),
            label: Text(l10n.contactAdmin),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          const SizedBox(height: 12),
        ],
        PrilaGradientButton(label: l10n.reuploadDocuments, onPressed: () => context.go('/kyc')),
      ],
    );
  }
}
