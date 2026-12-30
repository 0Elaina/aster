import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../core/platform/integrated_window_frame.dart';
import '../core/theme/aster_glass_surface.dart';
import '../core/theme/aster_theme.dart';

/// 启动阶段本地存储初始化失败时的轻量恢复界面
///
/// 用于原有便携库或自定义目录临时不可写时, 向用户明确展示原因并提供重试入口, 不静默切库
class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({
    required this.message,
    required this.onRetry,
    this.showDesktopTitleBar,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;
  final bool? showDesktopTitleBar;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aster',
      debugShowCheckedModeBanner: false,
      theme: AsterTheme.light(),
      darkTheme: AsterTheme.dark(),
      themeMode: ThemeMode.system,
      builder: (context, child) => IntegratedWindowFrame(
        showDesktopTitleBar: showDesktopTitleBar,
        child: child ?? const SizedBox.shrink(),
      ),
      home: _BootstrapErrorScreen(message: message, onRetry: onRetry),
    );
  }
}

class _BootstrapErrorScreen extends StatelessWidget {
  const _BootstrapErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AsterAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AsterGlassSurface(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsDuotone.warningCircle,
                      size: 42,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text('无法访问数据目录', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton(onPressed: onRetry, child: const Text('重试')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
