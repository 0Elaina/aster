import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../core/layout/aster_adaptive_shell.dart';
import '../core/security/vault_session_controller.dart';
import '../core/theme/aster_glass_surface.dart';
import '../core/theme/aster_theme_tokens.dart';

/// 应用顶层路由路径常量
abstract final class AppRoutes {
  static const String setup = '/setup';
  static const String unlock = '/unlock';
  static const String vault = '/vault';
  static const String sync = '/sync';
  static const String settings = '/settings';
}

/// 全局路由提供者, 挂载三态锁定守卫
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(vaultSessionRefreshListenableProvider);

  final router = GoRouter(
    initialLocation: AppRoutes.vault,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final status = ref.read(vaultSessionProvider);
      final location = state.matchedLocation;

      switch (status) {
        case VaultLockStatus.uninitialized:
          return location == AppRoutes.setup ? null : AppRoutes.setup;
        case VaultLockStatus.locked:
          return location == AppRoutes.unlock ? null : AppRoutes.unlock;
        case VaultLockStatus.unlocked:
          if (location == AppRoutes.setup || location == AppRoutes.unlock) {
            return AppRoutes.vault;
          }
          return null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const _GatePlaceholderPage(
          title: '创建主密码',
          subtitle: '设置本地加密密码库的主密码',
          icon: PhosphorIconsDuotone.shieldCheck,
        ),
      ),
      GoRoute(
        path: AppRoutes.unlock,
        builder: (context, state) => const _GatePlaceholderPage(
          title: '解锁',
          subtitle: '输入主密码或使用生物识别继续',
          icon: PhosphorIconsDuotone.lockKeyOpen,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AsterAdaptiveShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.vault,
                builder: (context, state) =>
                    const _WorkspacePlaceholderPage(title: '密码'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sync,
                builder: (context, state) =>
                    const _WorkspacePlaceholderPage(title: '同步'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) =>
                    const _WorkspacePlaceholderPage(title: '设置'),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _GatePlaceholderPage extends StatelessWidget {
  const _GatePlaceholderPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final PhosphorDuotoneIconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AsterAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child:
                  AsterGlassSurface(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PhosphorIcon(
                              icon,
                              size: 40,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(title, style: theme.textTheme.headlineSmall),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(duration: AsterDesignConstants.motionNormal)
                      .scale(
                        begin: const Offset(0.96, 0.96),
                        end: const Offset(1, 1),
                        curve: AsterDesignConstants.motionCurve,
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspacePlaceholderPage extends StatelessWidget {
  const _WorkspacePlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
