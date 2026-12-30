import 'package:animations/animations.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'aster_theme_tokens.dart';

/// 基于 Material 3 与 flex_color_scheme 的全局明暗主题工厂
abstract final class AsterTheme {
  static const FlexSchemeColor _lightColors = FlexSchemeColor(
    primary: Color(0xFF2563EB),
    primaryContainer: Color(0xFFDBEAFE),
    secondary: Color(0xFF7C3AED),
    secondaryContainer: Color(0xFFEDE9FE),
    tertiary: Color(0xFF0EA5E9),
    tertiaryContainer: Color(0xFFE0F2FE),
    error: Color(0xFFDC2626),
  );

  static const FlexSchemeColor _darkColors = FlexSchemeColor(
    primary: Color(0xFF60A5FA),
    primaryContainer: Color(0xFF1E3A5F),
    secondary: Color(0xFFA78BFA),
    secondaryContainer: Color(0xFF2E2356),
    tertiary: Color(0xFF38BDF8),
    tertiaryContainer: Color(0xFF12364C),
    error: Color(0xFFF87171),
  );

  static ThemeData light() => _buildTheme(
    base: FlexThemeData.light(
      colors: _lightColors,
      useMaterial3: true,
      scaffoldBackground: AsterVisualTokens.light.canvasBase,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 6,
      subThemesData: _subThemesData,
      visualDensity: VisualDensity.standard,
    ),
    tokens: AsterVisualTokens.light,
  );

  static ThemeData dark() => _buildTheme(
    base: FlexThemeData.dark(
      colors: _darkColors,
      useMaterial3: true,
      scaffoldBackground: AsterVisualTokens.dark.canvasBase,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 10,
      subThemesData: _subThemesData,
      visualDensity: VisualDensity.standard,
    ),
    tokens: AsterVisualTokens.dark,
  );

  static const FlexSubThemesData _subThemesData = FlexSubThemesData(
    defaultRadius: AsterDesignConstants.controlRadius,
    cardRadius: AsterDesignConstants.cardRadius,
    dialogRadius: AsterDesignConstants.dockRadius,
    bottomSheetRadius: AsterDesignConstants.dockRadius,
    inputDecoratorBorderType: FlexInputBorderType.outline,
    inputDecoratorRadius: AsterDesignConstants.controlRadius,
    inputDecoratorIsFilled: true,
    interactionEffects: true,
    tintedDisabledControls: true,
    useMaterial3Typography: true,
  );

  static SmoothRectangleBorder _squircleShape(
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    return SmoothRectangleBorder(
      side: side,
      borderRadius: SmoothBorderRadius(
        cornerRadius: radius,
        cornerSmoothing: AsterDesignConstants.cornerSmoothing,
      ),
    );
  }

  static ThemeData _buildTheme({
    required ThemeData base,
    required AsterVisualTokens tokens,
  }) {
    final controlShape = _squircleShape(AsterDesignConstants.controlRadius);
    final cardShape = _squircleShape(
      AsterDesignConstants.cardRadius,
      side: BorderSide(color: tokens.surfaceCardBorder),
    );
    final dialogShape = _squircleShape(
      AsterDesignConstants.dockRadius,
      side: BorderSide(color: tokens.glassBorder),
    );

    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [tokens],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.windows: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.linux: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        },
      ),
      cardTheme: base.cardTheme.copyWith(
        color: tokens.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      dialogTheme: base.dialogTheme.copyWith(shape: dialogShape, elevation: 0),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          side: BorderSide(color: tokens.glassBorder),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: tokens.surfaceCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            AsterDesignConstants.controlRadius,
          ),
          borderSide: BorderSide(color: tokens.surfaceCardBorder),
        ),
      ),
    );
  }
}
