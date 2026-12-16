import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/money/domain/earnings_series.dart';
import 'package:pilot/l10n/app_localizations.dart';

String _inr(int paise) => '₹${(paise / 100).toStringAsFixed(0)}';

/// Flat daily bar chart. Tap a bar to read that day; the summary line shows the selected day,
/// the best day and the daily average. Days without trips are drawn as a small stub.
class EarningsChart extends StatefulWidget {
  const EarningsChart({super.key, required this.series});
  final List<EarningsDay> series;

  @override
  State<EarningsChart> createState() => _EarningsChartState();
}

class _EarningsChartState extends State<EarningsChart> {
  int? _picked;

  @override
  void didUpdateWidget(EarningsChart old) {
    super.didUpdateWidget(old);
    // New range or new data: forget the old selection.
    if (old.series.length != widget.series.length) _picked = null;
  }

  static const double _barArea = 132;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final loc = AppLocalizations.of(context).localeName; // weekday / month names in the pilot's language
    final series = widget.series;
    if (series.length < 2) return const SizedBox.shrink();

    final total = series.fold<int>(0, (s, e) => s + e.paise);
    final maxPaise = series.fold<int>(0, (m, e) => e.paise > m ? e.paise : m);
    final bestIdx = maxPaise == 0 ? null : series.indexWhere((e) => e.paise == maxPaise);
    // Selected day: the tapped one, else the best day, else the latest day.
    final sel = _picked ?? bestIdx ?? series.length - 1;
    final avg = (total / series.length).round();
    final dense = series.length > 14;
    final green = colors.pickup;

    String labelFor(int i) {
      final d = series[i].day;
      if (!dense) return DateFormat('E', loc).format(d);
      // Month view: a label every 5th day, plus the first one.
      return (i == 0 || i % 5 == 0 || i == series.length - 1) ? DateFormat('d MMM', loc).format(d) : '';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEE, d MMM', loc).format(series[sel].day),
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.muted),
                  ),
                  Text(
                    _inr(series[sel].paise),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                      fontFeatures: PrilaTheme.tabular,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.avgPerDay,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.muted),
                ),
                Text(
                  _inr(avg),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                    fontFeatures: PrilaTheme.tabular,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: _barArea + 22,
          child: Stack(
            children: [
              // Gridlines: baseline and the top of the scale (the best day's amount).
              Positioned(left: 0, right: 0, top: 0, height: _barArea, child: _Grid(color: colors.border, topLabel: maxPaise == 0 ? null : _inr(maxPaise), labelColor: colors.muted)),
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < series.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _picked = i);
                          },
                          child: Semantics(
                            button: true,
                            selected: i == sel,
                            label: '${DateFormat('EEE, d MMM', loc).format(series[i].day)} ${_inr(series[i].paise)}',
                            child: Column(
                              children: [
                                SizedBox(
                                  height: _barArea,
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        end: maxPaise == 0 ? 0 : series[i].paise / maxPaise,
                                      ),
                                      duration: const Duration(milliseconds: 350),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, f, _) => Container(
                                        width: dense ? 6 : 22,
                                        // Empty days keep a 3px stub so the row still reads as a calendar.
                                        height: 3 + (_barArea - 3 - 18) * f,
                                        decoration: BoxDecoration(
                                          color: series[i].paise == 0
                                              ? colors.border
                                              : (i == sel ? green : green.withValues(alpha: 0.30)),
                                          borderRadius: BorderRadius.circular(dense ? 3 : 6),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 16,
                                  child: OverflowBox(
                                    maxWidth: 48,
                                    child: Text(
                                      labelFor(i),
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: i == sel ? FontWeight.w700 : FontWeight.w500,
                                        color: i == sel ? colors.primary : colors.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (bestIdx != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.emoji_events_outlined, size: 16, color: colors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${l10n.bestDay}: ${DateFormat('EEE, d MMM', loc).format(series[bestIdx].day)} • ${_inr(maxPaise)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: colors.muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.color, required this.topLabel, required this.labelColor});
  final Color color;
  final String? topLabel;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(left: 0, right: 0, top: 0, child: Divider(height: 1, color: color.withValues(alpha: 0.7))),
        Positioned(left: 0, right: 0, bottom: 0, child: Divider(height: 1, color: color)),
        if (topLabel != null)
          Positioned(
            left: 0,
            top: 3,
            child: Text(
              topLabel!,
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: labelColor, fontFeatures: PrilaTheme.tabular),
            ),
          ),
      ],
    );
  }
}
