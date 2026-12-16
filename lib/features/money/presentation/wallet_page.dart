import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/account/domain/pilot_profile_view.dart' show humanizeKey;
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/l10n/app_localizations.dart';

final walletProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(moneyRepositoryProvider).wallet();
});

final payoutsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(moneyRepositoryProvider).payouts();
});

class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  final _upi = TextEditingController();
  final _amount = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _upi.dispose();
    _amount.dispose();
    super.dispose();
  }

  String _inr(int? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  Future<void> _request() async {
    final rupees = int.tryParse(_amount.text.trim());
    if (rupees == null || rupees <= 0) return;
    setState(() => _busy = true);
    try {
      await ref.read(moneyRepositoryProvider).requestPayout(
            amountPaise: rupees * 100,
            upiId: _upi.text.trim().isEmpty ? null : _upi.text.trim(),
          );
      ref.invalidate(walletProvider);
      ref.invalidate(payoutsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).payoutRequested)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(actionErrorText(AppLocalizations.of(context), e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Server payout status in the pilot's language; an unknown status is humanised, never shown raw.
  static String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'paid' || 'completed' || 'success' => l10n.payoutStatusPaid,
    'processing' => l10n.payoutStatusProcessing,
    'pending' || 'requested' => l10n.payoutStatusPending,
    'failed' || 'rejected' => l10n.payoutStatusFailed,
    _ => humanizeKey(status),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final wallet = ref.watch(walletProvider);
    final payouts = ref.watch(payoutsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.walletTab)),
      body: wallet.when(
        loading: () => const ListSkeleton(rows: 3),
        error: (e, _) => ErrorState(message: loadErrorText(l10n, e), onRetry: () => ref.invalidate(walletProvider)),
        data: (w) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PrilaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.withdrawableBalance, style: TextStyle(color: colors.muted, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(
                      _inr((w['balancePaise'] as num?)?.toInt()),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, fontFeatures: PrilaTheme.tabular),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l10n.platformDues}: ${_inr((w['duesPaise'] as num?)?.toInt())}',
                      style: TextStyle(color: colors.danger, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${l10n.lifetimeNet}: ${_inr((w['lifetimeNetPaise'] as num?)?.toInt())}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ).prilaEnter(context),
              const SizedBox(height: 16),
              Text(l10n.requestPayout, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(controller: _amount, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.amountInr)),
              const SizedBox(height: 12),
              TextField(controller: _upi, decoration: InputDecoration(labelText: l10n.upiId)),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.push('/payout'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 44), foregroundColor: colors.secondary),
                  icon: const Icon(Icons.account_balance_outlined, size: 18),
                  label: Text(l10n.obPayoutTitle),
                ),
              ),
              const SizedBox(height: 8),
              PrilaPrimaryButton(label: l10n.requestPayout, loading: _busy, onPressed: _busy ? null : _request),
              const SizedBox(height: 24),
              Text(l10n.payoutHistory, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              payouts.when(
                loading: () => const Column(children: [SkeletonRow(), SkeletonRow(), SkeletonRow()]),
                error: (e, _) => Column(
                  children: [
                    Text(loadErrorText(l10n, e), textAlign: TextAlign.center),
                    TextButton(onPressed: () => ref.invalidate(payoutsProvider), child: Text(l10n.retry)),
                  ],
                ),
                data: (p) {
                  final items = (p['items'] as List?) ?? [];
                  if (items.isEmpty) return Text(l10n.emptyGeneric);
                  return Column(
                    children: [
                      for (final (i, raw) in items.indexed)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            _inr(((raw as Map)['amountPaise'] as num?)?.toInt()),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: PrilaTheme.tabular),
                          ),
                          subtitle: Text(
                            _statusLabel(l10n, raw['status']?.toString() ?? ''),
                            style: TextStyle(color: colors.muted, fontWeight: FontWeight.w500),
                          ),
                          trailing: Text(
                            (raw['method']?.toString() ?? '').toUpperCase(),
                            style: TextStyle(color: colors.secondary, fontWeight: FontWeight.w600, fontSize: 12.5),
                          ),
                        ).prilaEnter(context, index: i),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
