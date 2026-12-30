import 'dart:ui';

import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';

import 'aster_theme_tokens.dart';

/// 全局通透氛围背景画布(底层微冷底色 + 克制柔光景深)
class AsterAmbientBackground extends StatelessWidget {
  const AsterAmbientBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.asterTokens;

    return ColoredBox(
      color: tokens.canvasBase,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.85, -0.9),
                  radius: 1.15,
                  colors: [tokens.ambientGlowPrimary, Colors.transparent],
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.9, 0.85),
                  radius: 1.1,
                  colors: [tokens.ambientGlowSecondary, Colors.transparent],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 液态玻璃质感容器(原生高斯模糊 + 连续平滑圆角 + 镜面高光细边)
///
/// 仅克制用于悬浮导航、锁屏主面板与重点浮层, 普通列表项直接使用 Material Card
class AsterGlassSurface extends StatelessWidget {
  const AsterGlassSurface({
    required this.child,
    this.radius = AsterDesignConstants.dockRadius,
    this.padding,
    super.key,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.asterTokens;
    final borderRadius = SmoothBorderRadius(
      cornerRadius: radius,
      cornerSmoothing: AsterDesignConstants.cornerSmoothing,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: SmoothRectangleBorder(borderRadius: borderRadius),
        shadows: [
          BoxShadow(
            color: tokens.glassShadow,
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipSmoothRect(
        radius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: tokens.glassBlurSigma,
            sigmaY: tokens.glassBlurSigma,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tokens.glassFillTop, tokens.glassFillBottom],
              ),
              shape: SmoothRectangleBorder(
                borderRadius: borderRadius,
                side: BorderSide(color: tokens.glassBorder),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: radius * 0.6,
                  right: radius * 0.6,
                  top: 0,
                  height: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          tokens.glassTopHighlight,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: padding ?? EdgeInsets.zero, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
