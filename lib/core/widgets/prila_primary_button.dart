import 'package:flutter/material.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Flat pill CTA. Solid ink fill by default; pass [color] for the green Accept button.
/// Disabled state keeps readable text (never white on pale grey).
class PrilaPrimaryButton extends StatelessWidget {
  const PrilaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color,
    this.foreground,
    this.height = 54,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w700,
    this.disabledFill,
    this.disabledInk,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  /// Fill override (e.g. green for Accept). Text defaults to white on it.
  final Color? color;
  final Color? foreground;
  final double height;
  final double fontSize;
  final FontWeight fontWeight;

  /// Overrides for the disabled state (defaults keep text readable on the pale fill).
  final Color? disabledFill;
  final Color? disabledInk;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null || loading;
    final fill = enabled ? (color ?? colors.primary) : (disabledFill ?? (dark ? const Color(0xFF2C2C2E) : const Color(0xFFE2E8F0)));
    final ink = enabled
        ? (foreground ?? (color != null ? Colors.white : colors.onPrimary))
        : (disabledInk ?? (dark ? const Color(0xFF9CA3AF) : const Color(0xFF64748B)));
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: fill,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: loading ? null : onPressed,
          child: Center(
            child: loading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: ink),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: ink,
                      fontWeight: fontWeight,
                      fontSize: fontSize,
                      fontFeatures: PrilaTheme.tabular,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
