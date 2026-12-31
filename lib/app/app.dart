import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/integrated_window_frame.dart';
import '../core/security/secure_clipboard_service.dart';
import '../core/theme/aster_theme.dart';
import 'router.dart';

/// Aster 根应用入口, 负责主题装配、一体化窗口壳层与前台恢复剪贴板补清
class AsterApp extends ConsumerStatefulWidget {
  const AsterApp({this.showDesktopTitleBar, super.key});

  final bool? showDesktopTitleBar;

  @override
  ConsumerState<AsterApp> createState() => _AsterAppState();
}

class _AsterAppState extends ConsumerState<AsterApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        unawaited(ref.read(secureClipboardServiceProvider).flushPendingClear());
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Aster',
      debugShowCheckedModeBanner: false,
      theme: AsterTheme.light(),
      darkTheme: AsterTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) => IntegratedWindowFrame(
        showDesktopTitleBar: widget.showDesktopTitleBar,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
