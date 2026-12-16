import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart' show kNavBottomSpace;
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/features/money/domain/earnings_series.dart';
import 'package:pilot/features/money/domain/transaction_view.dart';
import 'package:pilot/features/money/presentation/earnings_chart.dart';
import 'package:pilot/features/rides/presentation/ride_details_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/l10n/app_localizations.dart';

final earningsRangeProvider = StateProvider<String>((ref) => 'today');

final earningsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) {
  final range = ref.watch(earningsRangeProvider);
  return ref.watch(moneyRepositoryProvider).earnings(range);
});

class EarningsTab extends ConsumerWidget {
  const EarningsTab({super.key});

  String _inr(int? paise) => '₹${((paise ?? 0) / 100).toStringAsFixed(0)}';

  static String _rupees(double v) => '₹${v.toStringAsFixed(0)}';
  static String _plain(double v) => v.toStringAsFixed(0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final range = ref.watch(earningsRangeProvider);
    final async = ref.watch(earningsProvider);
    final colors = context.prilaColors;

    return SafeArea(
      bottom: false,
      child: async.when(
        // Changing range keeps the old figures on screen (dimmed) and animates them to the new ones.
        skipLoadingOnReload: true,
        skipLoadingOnRefresh: true,
        loading: () => const ListSkeleton(),
        error: (e, _) => ErrorState(
          message: loadErrorText(l10n, e),
          onRetry: () => ref.invalidate(earningsProvider),
        ),
        data: (data) {
          final series = earningsSeries(data);
          final tx = (data['transactions'] as List?) ?? [];
          final rows = tx
              .whereType<Map>()
              .map((t) => txView(l10n, t))
              .whereType<TxView>()
              .toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(earningsProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, kNavBottomSpace),
              children: [
                Text(
                  l10n.earningTab,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                _RangeSwitcher(
                  value: range,
                  options: [
                    ('today', l10n.rangeToday),
                    ('week', l10n.rangeWeek),
                    ('month', l10n.rangeMonth),
                  ],
                  onChanged: (v) =>
                      ref.read(earningsRangeProvider.notifier).state = v,
                ),
                const SizedBox(height: 16),
                // Hero summary: one dark card, net on top, trips + fee inline below.
                AnimatedOpacity(
                  duration: PrilaMotion.fast,
                  opacity: async.isLoading ? 0.6 : 1,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(20),
                      border: Theme.of(context).brightness == Brightness.dark
                          ? Border.all(color: const Color(0xFF2C2C2E))
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.netEarnings,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _CountText(
                          value:
                              ((data['netPaise'] as num?)?.toInt() ?? 0) / 100,
                          format: _rupees,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFeatures: PrilaTheme.tabular,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: Colors.white12),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _HeroMetric(
                                label: l10n.completedTrips,
                                value: (data['trips'] as num?)?.toDouble() ?? 0,
                                format: _plain,
                              ),
                            ),
                            Expanded(
                              child: _HeroMetric(
                                label: l10n.platformFee,
                                value:
                                    ((data['commissionPaise'] as num?)
                                            ?.toInt() ??
                                        0) /
                                    100,
                                format: _rupees,
                                alignEnd: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ).prilaEnter(context),
                if (series.length > 1) ...[
                  const SizedBox(height: 20),
                  Text(
                    l10n.earningsChart,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrilaCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: EarningsChart(
                      key: ValueKey('chart-$range'),
                      series: series,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  l10n.transactions,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                if (rows.isEmpty)
                  PrilaCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.subtle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              size: 24,
                              color: colors.muted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.noTransactionsYet,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.noTransactionsHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final (i, row) in rows.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PrilaCard(
                      onTap: row.rideId == null
                          ? null
                          : () => RideDetailsPage.open(context, row.rideId!),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: row.isCredit
                                  ? colors.pickup.withValues(alpha: 0.12)
                                  : colors.subtle,
                            ),
                            child: Icon(
                              row.isCredit
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              size: 18,
                              color: row.isCredit
                                  ? colors.pickup
                                  : colors.muted,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                                if (row.subtitle.isNotEmpty)
                                  Text(
                                    row.subtitle,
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
                          const SizedBox(width: 8),
                          Text(
                            '${row.isCredit ? '+' : '−'}${_inr(row.signedPaise.abs())}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: row.isCredit
                                  ? colors.pickup
                                  : colors.primary,
                              fontFeatures: PrilaTheme.tabular,
                            ),
                          ),
                          if (row.rideId != null) ...[
                            const SizedBox(width: 6),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: colors.muted,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ).prilaEnter(context, index: i),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.format,
    this.alignEnd = false,
  });
  final String label;
  final double value;
  final String Function(double) format;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFFCBD5E1),
          ),
        ),
        const SizedBox(height: 3),
        _CountText(
          value: value,
          format: format,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFeatures: PrilaTheme.tabular,
          ),
        ),
      ],
    );
  }
}

/// Number that counts to its new value when the range changes (tabular figures, so digits do not jitter).
/// Instant under reduce-motion.
class _CountText extends StatelessWidget {
  const _CountText({
    required this.value,
    required this.format,
    required this.style,
  });
  final double value;
  final String Function(double) format;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: PrilaMotion.reduced(context) ? Duration.zero : PrilaMotion.slow,
      curve: PrilaMotion.curve,
      builder: (_, v, _) => Text(format(v), style: style),
    );
  }
}

/// Flat pill-track switcher (replaces Material's SegmentedButton): no tint, no checkmark.
class _RangeSwitcher extends StatelessWidget {
  const _RangeSwitcher({
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final track = dark ? const Color(0xFF1C1C1E) : const Color(0xFFE2E8F0);
    final active = dark ? const Color(0xFF2C2C2E) : Colors.white;
    final index = options
        .indexWhere((o) => o.$1 == value)
        .clamp(0, options.length - 1);
    final n = options.length;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: PrilaMotion.reduced(context)
                ? Duration.zero
                : PrilaMotion.fast,
            curve: PrilaMotion.curve,
            alignment: Alignment(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: active,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (id, label) in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: id == value,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (id == value) return;
                        HapticFeedback.selectionClick();
                        onChanged(id);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: PrilaMotion.fast,
                          style: TextStyle(
                            fontFamily: PrilaTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: id == value
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: id == value ? colors.primary : colors.muted,
                          ),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
