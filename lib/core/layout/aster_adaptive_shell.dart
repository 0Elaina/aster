import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../platform/desktop_window_bootstrap.dart';
import '../theme/aster_glass_surface.dart';
import '../theme/aster_theme_tokens.dart';

/// 响应式布局宽度断点常量
abstract final class AsterBreakpoints {
  static const double compactMaxWidth = 600;
  static const double expandedMinWidth = 1024;
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final PhosphorDuotoneIconData activeIcon;
}

const List<_NavDestination> _destinations = [
  _NavDestination(
    label: '密码',
    icon: PhosphorIconsRegular.key,
    activeIcon: PhosphorIconsDuotone.key,
  ),
  _NavDestination(
    label: '同步',
    icon: PhosphorIconsRegular.arrowsLeftRight,
    activeIcon: PhosphorIconsDuotone.arrowsLeftRight,
  ),
  _NavDestination(
    label: '设置',
    icon: PhosphorIconsRegular.slidersHorizontal,
    activeIcon: PhosphorIconsDuotone.slidersHorizontal,
  ),
];

/// 主工作区响应式外壳
///
/// Android 窄屏使用底部悬浮玻璃导航胶囊;
/// Windows/平板宽屏使用左侧悬浮窄轨并挂载 Ctrl+K 全局快捷检索钩子
class AsterAdaptiveShell extends StatelessWidget {
  const AsterAdaptiveShell({
    required this.navigationShell,
    this.onCommandPaletteRequested,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final VoidCallback? onCommandPaletteRequested;

  void _onSelectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact =
        MediaQuery.sizeOf(context).width < AsterBreakpoints.compactMaxWidth;

    final shellBody = isCompact
        ? _CompactScaffold(
            selectedIndex: navigationShell.currentIndex,
            onSelect: _onSelectBranch,
            body: navigationShell,
          )
        : _WideScaffold(
            selectedIndex: navigationShell.currentIndex,
            onSelect: _onSelectBranch,
            onCommandPaletteRequested: onCommandPaletteRequested,
            body: navigationShell,
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
          onCommandPaletteRequested?.call();
        },
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () {
          onCommandPaletteRequested?.call();
        },
      },
      child: Focus(
        autofocus: true,
        child: AsterAmbientBackground(child: shellBody),
      ),
    );
  }
}

class _CompactScaffold extends StatelessWidget {
  const _CompactScaffold({
    required this.selectedIndex,
    required this.onSelect,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child:
                  AsterGlassSurface(
                        radius: AsterDesignConstants.dockRadius,
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < _destinations.length; i++)
                              _DockTabButton(
                                destination: _destinations[i],
                                selected: i == selectedIndex,
                                onTap: () => onSelect(i),
                              ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(duration: AsterDesignConstants.motionNormal)
                      .slideY(
                        begin: 0.12,
                        end: 0,
                        curve: AsterDesignConstants.motionCurve,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: SmoothRectangleBorder(
            borderRadius: SmoothBorderRadius(
              cornerRadius: AsterDesignConstants.controlRadius + 4,
              cornerSmoothing: AsterDesignConstants.cornerSmoothing,
            ),
          ),
          child: AnimatedContainer(
            duration: AsterDesignConstants.motionFast,
            curve: AsterDesignConstants.motionCurve,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: ShapeDecoration(
              color: selected
                  ? colorScheme.primary.withValues(alpha: 0.14)
                  : Colors.transparent,
              shape: SmoothRectangleBorder(
                borderRadius: SmoothBorderRadius(
                  cornerRadius: AsterDesignConstants.controlRadius + 4,
                  cornerSmoothing: AsterDesignConstants.cornerSmoothing,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 20,
                  color: foreground,
                ),
                const SizedBox(width: 8),
                Text(
                  destination.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WideScaffold extends StatelessWidget {
  const _WideScaffold({
    required this.selectedIndex,
    required this.onSelect,
    required this.onCommandPaletteRequested,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback? onCommandPaletteRequested;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: isDesktopPlatform ? DesktopWindowDefaults.titleBarHeight : 0,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 0, 16),
                child: AsterGlassSurface(
                  radius: AsterDesignConstants.dockRadius,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: PhosphorIcon(
                          PhosphorIconsDuotone.asterisk,
                          size: 26,
                          color: colorScheme.primary,
                        ),
                      ),
                      for (var i = 0; i < _destinations.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RailItemButton(
                            destination: _destinations[i],
                            selected: i == selectedIndex,
                            onTap: () => onSelect(i),
                          ),
                        ),
                      const Spacer(),
                      if (onCommandPaletteRequested != null)
                        Tooltip(
                          message: '快捷搜索 (Ctrl+K)',
                          child: IconButton(
                            onPressed: onCommandPaletteRequested,
                            icon: Icon(
                              PhosphorIconsRegular.magnifyingGlass,
                              size: 20,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItemButton extends StatelessWidget {
  const _RailItemButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Tooltip(
      message: destination.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: SmoothRectangleBorder(
            borderRadius: SmoothBorderRadius(
              cornerRadius: AsterDesignConstants.controlRadius,
              cornerSmoothing: AsterDesignConstants.cornerSmoothing,
            ),
          ),
          child: AnimatedContainer(
            duration: AsterDesignConstants.motionFast,
            curve: AsterDesignConstants.motionCurve,
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: ShapeDecoration(
              color: selected
                  ? colorScheme.primary.withValues(alpha: 0.14)
                  : Colors.transparent,
              shape: SmoothRectangleBorder(
                borderRadius: SmoothBorderRadius(
                  cornerRadius: AsterDesignConstants.controlRadius,
                  cornerSmoothing: AsterDesignConstants.cornerSmoothing,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 22,
                  color: foreground,
                ),
                const SizedBox(height: 4),
                Text(
                  destination.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
