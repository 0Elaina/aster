import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/integrated_window_frame.dart';
import '../core/security/background_lock_tracker.dart';
import '../core/security/secure_clipboard_service.dart';
import '../core/security/vault_session_controller.dart';
import '../core/theme/aster_theme.dart';
import 'router.dart';

/// Aster 根应用入口, 负责主题装配、一体化窗口壳层与前后台生命周期监听
class AsterApp extends ConsumerStatefulWidget {
  const AsterApp({this.lockTracker, this.showDesktopTitleBar, super.key});

  final BackgroundLockTracker? lockTracker;
  final bool? showDesktopTitleBar;

  @override
  ConsumerState<AsterApp> createState() => _AsterAppState();
}

class _AsterAppState extends ConsumerState<AsterApp> {
  late final BackgroundLockTracker _lockTracker;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lockTracker = widget.lockTracker ?? BackgroundLockTracker();
    _lifecycleListener = AppLifecycleListener(
      // 桌面端最小化与移动端切后台均会触发 onHide(桌面端不会触发 onPause)
      onHide: _lockTracker.markBackgrounded,
      onResume: () {
        unawaited(ref.read(secureClipboardServiceProvider).flushPendingClear());
        if (_lockTracker.consumeShouldLockOnResume()) {
          unawaited(ref.read(vaultSessionProvider.notifier).lock());
        }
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
