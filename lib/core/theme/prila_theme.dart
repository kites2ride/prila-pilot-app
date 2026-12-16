import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pilot/core/theme/prila_colors.dart';

class PrilaTheme {
  static const fontFamily = 'PlusJakartaSans';

  /// Fares, earnings, distances, OTPs and timers never jump around.
  static const tabular = [FontFeature.tabularFigures()];

  static ThemeData light() => _base(Brightness.light, PrilaColors.light);
  static ThemeData dark() => _base(Brightness.dark, PrilaColors.dark);

  /// Transparent status bar with icons that contrast with the current theme.
  static SystemUiOverlayStyle overlayFor(Brightness brightness) {
    final darkTheme = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: darkTheme ? Brightness.light : Brightness.dark,
      statusBarBrightness: darkTheme ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
    );
  }

  static TextTheme _withTabular(TextTheme t) => TextTheme(
        displayLarge: t.displayLarge?.copyWith(fontFeatures: tabular),
        displayMedium: t.displayMedium?.copyWith(fontFeatures: tabular),
        displaySmall: t.displaySmall?.copyWith(fontFeatures: tabular),
        headlineLarge: t.headlineLarge?.copyWith(fontFeatures: tabular),
        headlineMedium: t.headlineMedium?.copyWith(fontFeatures: tabular),
        headlineSmall: t.headlineSmall?.copyWith(fontFeatures: tabular),
        titleLarge: t.titleLarge?.copyWith(fontFeatures: tabular),
        titleMedium: t.titleMedium?.copyWith(fontFeatures: tabular),
        titleSmall: t.titleSmall?.copyWith(fontFeatures: tabular),
        bodyLarge: t.bodyLarge?.copyWith(fontFeatures: tabular),
        bodyMedium: t.bodyMedium?.copyWith(fontFeatures: tabular),
        bodySmall: t.bodySmall?.copyWith(fontFeatures: tabular),
        labelLarge: t.labelLarge?.copyWith(fontFeatures: tabular),
        labelMedium: t.labelMedium?.copyWith(fontFeatures: tabular),
        labelSmall: t.labelSmall?.copyWith(fontFeatures: tabular),
      );

  static ThemeData _base(Brightness brightness, PrilaColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onPrimary,
      error: colors.danger,
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.primary,
      outline: colors.border,
      outlineVariant: colors.border,
    );
    final typography = Typography.material2021(platform: TargetPlatform.android);
    final baseText = (brightness == Brightness.dark ? typography.white : typography.black)
        .apply(fontFamily: fontFamily, bodyColor: colors.primary, displayColor: colors.primary);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: _withTabular(baseText),
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.border,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 20, // same left edge as page content (20dp padding)
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colors.primary,
        ),
        systemOverlayStyle: overlayFor(brightness),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? colors.primary : colors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? colors.onPrimary : colors.primary,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: colors.border)),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primary,
        checkmarkColor: colors.onPrimary,
        side: BorderSide(color: colors.border),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, color: colors.primary),
        secondaryLabelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, color: colors.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? colors.pickup : colors.border,
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.secondary,
          side: BorderSide(color: colors.border),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 1.6),
        ),
      ),
    );
  }
}

extension PrilaColorsX on BuildContext {
  PrilaColors get prilaColors => Theme.of(this).extension<PrilaColors>() ?? PrilaColors.light;
}
