import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import 'desktop_window_bootstrap.dart';

/// 全局窗口一体化壳层
///
/// 桌面端在全画布顶部叠加 36px 全透明拖拽带与自适应明暗窗口控制按钮;
/// Android 端统一配置透明状态栏与手势导航栏的系统图标亮暗
class IntegratedWindowFrame extends StatelessWidget {
  const IntegratedWindowFrame({
    required this.child,
    this.showDesktopTitleBar,
    super.key,
  });

  final Widget child;
  final bool? showDesktopTitleBar;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final iconBrightness = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );

    final enableTitleBar = showDesktopTitleBar ?? isDesktopPlatform;
    final content = enableTitleBar
        ? Stack(
            fit: StackFit.expand,
            children: [
              child,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: DesktopWindowDefaults.titleBarHeight,
                child: _SeamlessDesktopTitleBar(brightness: brightness),
              ),
            ],
          )
        : child;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: content,
    );
  }
}

class _SeamlessDesktopTitleBar extends StatefulWidget {
  const _SeamlessDesktopTitleBar({required this.brightness});

  final Brightness brightness;

  @override
  State<_SeamlessDesktopTitleBar> createState() =>
      _SeamlessDesktopTitleBarState();
}

class _SeamlessDesktopTitleBarState extends State<_SeamlessDesktopTitleBar>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    unawaited(_syncMaximizedState());
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() {
    if (mounted) {
      setState(() => _isMaximized = true);
    }
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) {
      setState(() => _isMaximized = false);
    }
  }

  Future<void> _syncMaximizedState() async {
    try {
      final maximized = await windowManager.isMaximized();
      if (mounted && maximized != _isMaximized) {
        setState(() => _isMaximized = maximized);
      }
    } on MissingPluginException {
      // 测试环境未注册原生窗口插件时安全忽略
    }
  }

  Future<void> _runWindowAction(Future<void> Function() action) async {
    try {
      await action();
    } on MissingPluginException {
      // 测试环境安全忽略
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DragToMoveArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onDoubleTap: () => _runWindowAction(() async {
                if (_isMaximized) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              }),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        WindowCaptionButton.minimize(
          brightness: widget.brightness,
          onPressed: () => _runWindowAction(() async {
            final minimized = await windowManager.isMinimized();
            if (minimized) {
              await windowManager.restore();
            } else {
              await windowManager.minimize();
            }
          }),
        ),
        if (_isMaximized)
          WindowCaptionButton.unmaximize(
            brightness: widget.brightness,
            onPressed: () => _runWindowAction(windowManager.unmaximize),
          )
        else
          WindowCaptionButton.maximize(
            brightness: widget.brightness,
            onPressed: () => _runWindowAction(windowManager.maximize),
          ),
        WindowCaptionButton.close(
          brightness: widget.brightness,
          onPressed: () => _runWindowAction(windowManager.close),
        ),
      ],
    );
  }
}
