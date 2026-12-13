import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/widgets/skeletons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_bottom_nav.dart' show kNavBottomSpace;
import 'package:pilot/core/widgets/prila_card.dart';
import 'package:pilot/features/money/data/money_repository.dart';
import 'package:pilot/features/money/domain/review_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

final reviewsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(moneyRepositoryProvider).reviews();
});

const _starAmber = Color(0xFFF59E0B);

class ReviewsTab extends ConsumerWidget {
  const ReviewsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final async = ref.watch(reviewsProvider);

    return SafeArea(
      bottom: false,
      child: async.when(
        loading: () => const ListSkeleton(),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(reviewsProvider),
        ),
        data: (data) {
          final items = (data['items'] as List?) ?? [];
          final avg = (data['average'] as num?)?.toDouble();
          final count = (data['count'] as num?)?.toInt() ?? 0;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(reviewsProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, kNavBottomSpace),
              children: [
                Text(
                  l10n.reviewTab,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                PrilaCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dark
                              ? _starAmber.withValues(alpha: 0.18)
                              : const Color(0xFFFEF3C7),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: _starAmber,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              avg != null ? avg.toStringAsFixed(1) : '—',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                                fontFeatures: PrilaTheme.tabular,
                              ),
                            ),
                            if (count > 0)
                              Text(
                                l10n.reviewsBasedOn(count),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: colors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty) EmptyState(message: l10n.noReviewsYet),
                for (final raw in items)
                  if (raw is Map)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ReviewCard(review: raw),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final Map review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final tags = ((review['tags'] as List?) ?? const [])
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty);
    final service = reviewServiceLabel(l10n, review['serviceType']);
    final when = reviewWhen(
      review['at'],
      locale: Localizations.localeOf(context).toString(),
    );
    final route = reviewRoute(review['pickup'], review['drop']);
    return PrilaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                Icon(
                  i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: i < rating ? _starAmber : colors.border,
                  size: 18,
                ),
              const Spacer(),
              if (service.isNotEmpty)
                _Pill(text: service, fg: colors.secondary, bg: colors.subtle),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in tags)
                  switch (reviewTagTone(t)) {
                    ReviewTagTone.positive => _Pill(
                      text: reviewTagLabel(l10n, t),
                      fg: colors.pickup,
                      bg: colors.pickup.withValues(alpha: 0.12),
                    ),
                    ReviewTagTone.negative => _Pill(
                      text: reviewTagLabel(l10n, t),
                      fg: colors.danger,
                      bg: colors.danger.withValues(alpha: 0.10),
                    ),
                    ReviewTagTone.neutral => _Pill(
                      text: reviewTagLabel(l10n, t),
                      fg: colors.secondary,
                      bg: colors.subtle,
                    ),
                  },
              ],
            ),
          ],
          if (route.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              route,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: colors.muted,
              ),
            ),
          ],
          if (when != null) ...[
            const SizedBox(height: 2),
            Text(
              when,
              style: TextStyle(
                fontSize: 12,
                color: colors.muted,
                fontFeatures: PrilaTheme.tabular,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.fg, required this.bg});
  final String text;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
