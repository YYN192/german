// ignore: deprecated_member_use, material_ui move is #88
import 'package:flutter/material.dart';

import 'package:stufe/core/theme/stufe_tokens.dart';
import 'package:stufe/core/theme/stufe_type.dart';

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
      fontFamily: StufeFonts.sans,
      scaffoldBackgroundColor: tokens.paper,
      extensions: [tokens, StufeText.build(tokens, brightness)],
    );
    final text = StufeTypeScale.textTheme(tokens, brightness);
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.paper,
        foregroundColor: tokens.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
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
          // Colour and the indicator show the state, so labels never shift.
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected)
                ? tokens.ink
                : tokens.inkMuted,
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
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, StufeTokens.tapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(StufeTokens.radiusLg),
          ),
          side: BorderSide(color: tokens.rule, width: 1.5),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.labelLarge,
          minimumSize: const Size(48, StufeTokens.tapTarget),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: text.bodyMedium?.copyWith(color: tokens.inkMuted),
        hintStyle: text.bodyMedium?.copyWith(color: tokens.inkMuted),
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
      tabBarTheme: TabBarThemeData(
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        labelColor: tokens.ink,
        unselectedLabelColor: tokens.inkMuted,
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: text.labelMedium,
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
        valueIndicatorTextStyle: text.labelMedium?.copyWith(
          color: tokens.paper,
        ),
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
