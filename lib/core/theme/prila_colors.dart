import 'package:flutter/material.dart';

/// Flat, zero-gradient palette shared with the Prila Customer app.
@immutable
class PrilaColors extends ThemeExtension<PrilaColors> {
  const PrilaColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.muted,
    required this.pickup,
    required this.drop,
    required this.danger,
    required this.background,
    required this.surface,
    required this.raised,
    required this.subtle,
    required this.border,
  });

  /// Ink colour: headings, solid CTAs, selected states (navy in light, white in dark).
  final Color primary;

  /// Text / icon colour on top of [primary].
  final Color onPrimary;

  /// Body text that is secondary but still readable.
  final Color secondary;

  /// Captions, labels, inactive icons.
  final Color muted;

  /// Online / Accept / pickup green.
  final Color pickup;

  /// Drop / danger rose.
  final Color drop;
  final Color danger;
  final Color background;
  final Color surface;
  final Color raised;

  /// Quiet fill for pills and inset cards.
  final Color subtle;
  final Color border;

  static const light = PrilaColors(
    primary: Color(0xFF0F172A),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF475569),
    muted: Color(0xFF64748B),
    pickup: Color(0xFF16A34A),
    drop: Color(0xFFE11D48),
    danger: Color(0xFFE11D48),
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    subtle: Color(0xFFF1F5F9),
    border: Color(0xFFE5E7EB),
  );

  static const dark = PrilaColors(
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF0F172A),
    secondary: Color(0xFFD1D5DB),
    muted: Color(0xFF9CA3AF),
    pickup: Color(0xFF16A34A),
    drop: Color(0xFFE11D48),
    // Lighter rose than light mode: E11D48 is only ~3.8:1 on the dark background (too low for 12-14px text).
    danger: Color(0xFFF43F5E),
    background: Color(0xFF0B0F17),
    surface: Color(0xFF161618),
    raised: Color(0xFF1C1C1E),
    subtle: Color(0xFF1C1C1E),
    border: Color(0xFF2C2C2E),
  );

  @override
  PrilaColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? muted,
    Color? pickup,
    Color? drop,
    Color? danger,
    Color? background,
    Color? surface,
    Color? raised,
    Color? subtle,
    Color? border,
  }) {
    return PrilaColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      muted: muted ?? this.muted,
      pickup: pickup ?? this.pickup,
      drop: drop ?? this.drop,
      danger: danger ?? this.danger,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      subtle: subtle ?? this.subtle,
      border: border ?? this.border,
    );
  }

  @override
  PrilaColors lerp(ThemeExtension<PrilaColors>? other, double t) {
    if (other is! PrilaColors) return this;
    return PrilaColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      pickup: Color.lerp(pickup, other.pickup, t)!,
      drop: Color.lerp(drop, other.drop, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}
