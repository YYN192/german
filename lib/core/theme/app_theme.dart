import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';

/// Bundled font families (see pubspec.yaml; no runtime fetching).
abstract final class StufeFonts {
  /// Body text and IPA: Noto Sans covers Latin Extended + IPA Extensions.
  static const text = 'NotoSans';

  /// Display face for the big German prompt word.
  static const display = 'Fraunces';
}

abstract final class AppTheme {
  static ThemeData light({bool genderColors = true}) => _build(
    Brightness.light,
    StufeTokens.light.copyWith(genderColorsEnabled: genderColors),
  );

  static ThemeData dark({bool genderColors = true}) => _build(
    Brightness.dark,
    StufeTokens.dark.copyWith(genderColorsEnabled: genderColors),
  );

  static ThemeData _build(Brightness brightness, StufeTokens tokens) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: StufeTokens.seed,
          brightness: brightness,
        ).copyWith(
          // Ink on paper: the primary action is printed, not coloured, so
          // the gender colours and the saffron accent stay the only hues.
          primary: tokens.ink,
          onPrimary: tokens.paper,
          secondaryContainer: tokens.accentContainer,
          onSecondaryContainer: tokens.ink,
          tertiary: tokens.accent,
          surface: tokens.paper,
          onSurface: tokens.ink,
          onSurfaceVariant: tokens.inkMuted,
          surfaceContainerLowest: tokens.paperRaised,
          surfaceContainerLow: tokens.paperRaised,
          outlineVariant: tokens.rule,
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: StufeFonts.text,
      scaffoldBackgroundColor: tokens.paper,
      extensions: [tokens],
    );
    final text = base.textTheme.apply(
      bodyColor: tokens.ink,
      displayColor: tokens.ink,
    );
    return base.copyWith(
      textTheme: text.copyWith(
        displayLarge: text.displayLarge?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.5,
          height: 1.05,
        ),
        displayMedium: text.displayMedium?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
          letterSpacing: -1,
          height: 1.1,
        ),
        displaySmall: text.displaySmall?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: text.headlineLarge?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
        labelLarge: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.paper,
        foregroundColor: tokens.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
          color: tokens.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.paperShade,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusLg),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.rule, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.paper,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.accentContainer,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.paper,
        indicatorColor: tokens.accentContainer,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tokens.accent,
        linearTrackColor: tokens.paperShade,
        linearMinHeight: 10,
        borderRadius: BorderRadius.circular(StufeTokens.radiusSm),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, StufeTokens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StufeTokens.radiusLg),
          ),
          textStyle: const TextStyle(
            fontFamily: StufeFonts.text,
            fontWeight: FontWeight.w700,
            fontSize: 17,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, StufeTokens.tapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StufeTokens.radiusLg),
          ),
          side: BorderSide(color: tokens.rule, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, StufeTokens.tapTarget),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.paperRaised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          borderSide: BorderSide(color: tokens.rule),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          borderSide: BorderSide(color: tokens.rule, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: tokens.rule),
        backgroundColor: tokens.paperRaised,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.paperRaised,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      // Without these Material derives a pink track from the seed; ink on
      // paper keeps sliders and switches in the same voice as the buttons.
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.ink,
        inactiveTrackColor: tokens.rule,
        thumbColor: tokens.ink,
        activeTickMarkColor: tokens.paper,
        inactiveTickMarkColor: tokens.inkMuted,
        overlayColor: tokens.ink.withValues(alpha: 0.12),
        valueIndicatorColor: tokens.ink,
        valueIndicatorTextStyle: TextStyle(color: tokens.paper),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? tokens.paper : tokens.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? tokens.ink : tokens.paperShade,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? tokens.ink : tokens.rule,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
