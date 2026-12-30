import 'dart:ui';

import 'package:flutter/material.dart';

/// 全局圆角、平滑曲率与动效时长常量
abstract final class AsterDesignConstants {
  static const double cornerSmoothing = 0.6;
  static const double cardRadius = 18;
  static const double dockRadius = 24;
  static const double controlRadius = 14;
  static const double chipRadius = 10;

  static const Duration motionFast = Duration(milliseconds: 160);
  static const Duration motionNormal = Duration(milliseconds: 260);
  static const Curve motionCurve = Curves.easeOutCubic;
}

/// Aster 专属视觉 Token(通过 Material ThemeExtension 注入)
@immutable
class AsterVisualTokens extends ThemeExtension<AsterVisualTokens> {
  const AsterVisualTokens({
    required this.canvasBase,
    required this.ambientGlowPrimary,
    required this.ambientGlowSecondary,
    required this.glassFillTop,
    required this.glassFillBottom,
    required this.glassTopHighlight,
    required this.glassBorder,
    required this.glassShadow,
    required this.glassBlurSigma,
    required this.surfaceCard,
    required this.surfaceCardBorder,
    required this.passwordLetter,
    required this.passwordDigit,
    required this.passwordSymbol,
  });

  /// 暗夜通透主题 Token
  static const AsterVisualTokens dark = AsterVisualTokens(
    canvasBase: Color(0xFF0B0E17),
    ambientGlowPrimary: Color(0x2E3B82F6),
    ambientGlowSecondary: Color(0x248B5CF6),
    glassFillTop: Color(0xCC1A2236),
    glassFillBottom: Color(0x99121827),
    glassTopHighlight: Color(0x4DFFFFFF),
    glassBorder: Color(0x1FFFFFFF),
    glassShadow: Color(0x66000000),
    glassBlurSigma: 20,
    surfaceCard: Color(0xCC141A29),
    surfaceCardBorder: Color(0x1AFFFFFF),
    passwordLetter: Color(0xFFF1F5F9),
    passwordDigit: Color(0xFF60A5FA),
    passwordSymbol: Color(0xFFC084FC),
  );

  /// 日间澄净主题 Token
  static const AsterVisualTokens light = AsterVisualTokens(
    canvasBase: Color(0xFFF3F6FC),
    ambientGlowPrimary: Color(0x2260A5FA),
    ambientGlowSecondary: Color(0x1CA78BFA),
    glassFillTop: Color(0xDEFFFFFF),
    glassFillBottom: Color(0xB8F8FAFF),
    glassTopHighlight: Color(0xFFFFFFFF),
    glassBorder: Color(0x241E293B),
    glassShadow: Color(0x180F172A),
    glassBlurSigma: 20,
    surfaceCard: Color(0xEBFFFFFF),
    surfaceCardBorder: Color(0x1A0F172A),
    passwordLetter: Color(0xFF0F172A),
    passwordDigit: Color(0xFF2563EB),
    passwordSymbol: Color(0xFF7C3AED),
  );

  final Color canvasBase;
  final Color ambientGlowPrimary;
  final Color ambientGlowSecondary;
  final Color glassFillTop;
  final Color glassFillBottom;
  final Color glassTopHighlight;
  final Color glassBorder;
  final Color glassShadow;
  final double glassBlurSigma;
  final Color surfaceCard;
  final Color surfaceCardBorder;
  final Color passwordLetter;
  final Color passwordDigit;
  final Color passwordSymbol;

  @override
  AsterVisualTokens copyWith({
    Color? canvasBase,
    Color? ambientGlowPrimary,
    Color? ambientGlowSecondary,
    Color? glassFillTop,
    Color? glassFillBottom,
    Color? glassTopHighlight,
    Color? glassBorder,
    Color? glassShadow,
    double? glassBlurSigma,
    Color? surfaceCard,
    Color? surfaceCardBorder,
    Color? passwordLetter,
    Color? passwordDigit,
    Color? passwordSymbol,
  }) {
    return AsterVisualTokens(
      canvasBase: canvasBase ?? this.canvasBase,
      ambientGlowPrimary: ambientGlowPrimary ?? this.ambientGlowPrimary,
      ambientGlowSecondary: ambientGlowSecondary ?? this.ambientGlowSecondary,
      glassFillTop: glassFillTop ?? this.glassFillTop,
      glassFillBottom: glassFillBottom ?? this.glassFillBottom,
      glassTopHighlight: glassTopHighlight ?? this.glassTopHighlight,
      glassBorder: glassBorder ?? this.glassBorder,
      glassShadow: glassShadow ?? this.glassShadow,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceCardBorder: surfaceCardBorder ?? this.surfaceCardBorder,
      passwordLetter: passwordLetter ?? this.passwordLetter,
      passwordDigit: passwordDigit ?? this.passwordDigit,
      passwordSymbol: passwordSymbol ?? this.passwordSymbol,
    );
  }

  @override
  AsterVisualTokens lerp(ThemeExtension<AsterVisualTokens>? other, double t) {
    if (other is! AsterVisualTokens) {
      return this;
    }
    return AsterVisualTokens(
      canvasBase: Color.lerp(canvasBase, other.canvasBase, t)!,
      ambientGlowPrimary: Color.lerp(
        ambientGlowPrimary,
        other.ambientGlowPrimary,
        t,
      )!,
      ambientGlowSecondary: Color.lerp(
        ambientGlowSecondary,
        other.ambientGlowSecondary,
        t,
      )!,
      glassFillTop: Color.lerp(glassFillTop, other.glassFillTop, t)!,
      glassFillBottom: Color.lerp(glassFillBottom, other.glassFillBottom, t)!,
      glassTopHighlight: Color.lerp(
        glassTopHighlight,
        other.glassTopHighlight,
        t,
      )!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassShadow: Color.lerp(glassShadow, other.glassShadow, t)!,
      glassBlurSigma: lerpDouble(glassBlurSigma, other.glassBlurSigma, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceCardBorder: Color.lerp(
        surfaceCardBorder,
        other.surfaceCardBorder,
        t,
      )!,
      passwordLetter: Color.lerp(passwordLetter, other.passwordLetter, t)!,
      passwordDigit: Color.lerp(passwordDigit, other.passwordDigit, t)!,
      passwordSymbol: Color.lerp(passwordSymbol, other.passwordSymbol, t)!,
    );
  }
}

extension AsterThemeContextX on BuildContext {
  AsterVisualTokens get asterTokens =>
      Theme.of(this).extension<AsterVisualTokens>() ?? AsterVisualTokens.dark;
}
