import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Flat loading block: one opacity fade (no gradient, no shader). Static under reduce-motion.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.height = 16, this.width, this.radius = 8});
  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final block = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: context.prilaColors.border, borderRadius: BorderRadius.circular(radius)),
    );
    if (PrilaMotion.reduced(context)) return block;
    return block
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 0.45, end: 1, duration: const Duration(milliseconds: 800), curve: Curves.easeInOut);
  }
}

/// Hero card block + [rows] list rows. Used by Earnings, Wallet / payouts and KYC while loading.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({
    super.key,
    this.rows = 5,
    this.hero = true,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 16),
  });
  final int rows;
  final bool hero;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        children: [
          if (hero) ...[const SkeletonBox(height: 120, radius: 20), const SizedBox(height: 20)],
          for (var i = 0; i < rows; i++) const SkeletonRow(),
        ],
      ),
    );
  }
}

/// One list row: round icon, two text lines, trailing amount / pill.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, radius: 20),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(widthFactor: 0.6, child: SkeletonBox(height: 14)),
                SizedBox(height: 8),
                FractionallySizedBox(widthFactor: 0.4, child: SkeletonBox(height: 11)),
              ],
            ),
          ),
          SizedBox(width: 12),
          SkeletonBox(width: 56, height: 16),
        ],
      ),
    );
  }
}
