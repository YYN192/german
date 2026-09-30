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
        ),
        displayMedium: text.displayMedium?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: text.displaySmall?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: text.headlineLarge?.copyWith(
          fontFamily: StufeFonts.display,
          fontWeight: FontWeight.w600,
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
        color: tokens.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          side: BorderSide(color: tokens.rule),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.rule, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.paperRaised,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        height: 68,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, StufeTokens.tapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: StufeFonts.text,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, StufeTokens.tapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StufeTokens.radiusMd),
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
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
