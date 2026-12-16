import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Outlined (inactive) / filled (active) icon pair per tab: Requests, Earnings, Reviews, Wallet.
const _tabIcons = <({IconData outlined, IconData filled})>[
  (outlined: CupertinoIcons.house, filled: CupertinoIcons.house_fill),
  (outlined: CupertinoIcons.chart_bar, filled: CupertinoIcons.chart_bar_fill),
  (outlined: CupertinoIcons.star, filled: CupertinoIcons.star_fill),
  (outlined: CupertinoIcons.creditcard, filled: CupertinoIcons.creditcard_fill),
];

/// Space scrollable tab bodies leave at the bottom so nothing hides behind the nav.
const double kNavBottomSpace = 88;

/// Flat bottom navigation docked flush to the screen edge: solid `surface`, a 1dp top divider, no blur,
/// no shadow, no floating gap (map text can never bleed through). Icon stacked over label; the active
/// tab gets a quiet `subtle` pill. Pair it with `Scaffold(extendBody: true)` so screens can read the
/// nav height from `MediaQuery.padding.bottom`.
class PrilaBottomNav extends StatelessWidget {
  const PrilaBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    required this.labels,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: _tabIcons[i],
                      label: labels[i],
                      selected: i == index,
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final ({IconData outlined, IconData filled}) icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final color = selected ? colors.primary : colors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? colors.subtle : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(selected ? icon.filled : icon.outlined, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: PrilaTheme.fontFamily,
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
