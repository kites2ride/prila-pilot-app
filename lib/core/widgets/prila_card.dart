import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Flat card: white surface, 1px border, 16px radius, no shadow.
class PrilaCard extends StatelessWidget {
  const PrilaCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final radius = BorderRadius.circular(16);
    return Material(
      color: colors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: colors.border),
          ),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}
