import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

/// 桌面窗口与一体化顶栏常量
abstract final class DesktopWindowDefaults {
  static const Size initialSize = Size(1080, 720);
  static const Size minimumSize = Size(720, 520);
  static const double titleBarHeight = 36;
  static const String windowTitle = 'Aster';
}

/// 当前是否运行在桌面平台(Windows/Linux/macOS)
bool get isDesktopPlatform =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

/// 初始化平台窗口与系统栏一体化配置
///
/// Windows/桌面端隐藏系统原生标题栏并保留系统圆角/阴影/缩放;
/// Android 开启 Edge-to-Edge 全面屏沉浸
Future<void> initPlatformWindow() async {
  if (!kIsWeb && Platform.isAndroid) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    return;
  }

  if (!isDesktopPlatform) {
    return;
  }

  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: DesktopWindowDefaults.initialSize,
    minimumSize: DesktopWindowDefaults.minimumSize,
    center: true,
    title: DesktopWindowDefaults.windowTitle,
    titleBarStyle: TitleBarStyle.hidden,
    windowButtonVisibility: false,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}
