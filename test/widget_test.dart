import 'dart:io';

import 'package:aster/app/app.dart';
import 'package:aster/app/bootstrap_error_app.dart';
import 'package:aster/core/security/background_lock_tracker.dart';
import 'package:aster/core/security/vault_session_controller.dart';
import 'package:aster/core/storage/app_storage_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

class _TestVaultSessionController extends VaultSessionController {
  _TestVaultSessionController(this._initial);

  final VaultLockStatus _initial;

  @override
  VaultLockStatus build() => _initial;

  void setStatus(VaultLockStatus next) => state = next;

  @override
  Future<void> lock() async {
    state = VaultLockStatus.locked;
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('aster_widget_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('路由守卫按三态正确切换初始化、解锁与主工作区外壳', (tester) async {
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    late _TestVaultSessionController controller;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStoragePathsProvider.overrideWithValue(paths),
          vaultSessionProvider.overrideWith(() {
            controller = _TestVaultSessionController(
              VaultLockStatus.uninitialized,
            );
            return controller;
          }),
        ],
        child: const AsterApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('创建主密码'), findsOneWidget);

    controller.setStatus(VaultLockStatus.locked);
    await tester.pumpAndSettle();
    expect(find.text('解锁'), findsOneWidget);

    controller.setStatus(VaultLockStatus.unlocked);
    await tester.pumpAndSettle();
    expect(find.text('密码'), findsWidgets);
    expect(find.text('同步'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsWidgets);
  });

  testWidgets('窗口隐藏(onHide)超过超时时长后恢复前台自动触发锁定', (tester) async {
    var currentTime = DateTime(2026, 12, 30, 12, 0, 0);
    final tracker = BackgroundLockTracker(
      timeout: const Duration(minutes: 5),
      nowProvider: () => currentTime,
    );
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStoragePathsProvider.overrideWithValue(paths),
          vaultSessionProvider.overrideWith(
            () => _TestVaultSessionController(VaultLockStatus.unlocked),
          ),
        ],
        child: AsterApp(lockTracker: tracker),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('密码'), findsWidgets);

    // 模拟 Windows 最小化或 Android 切后台触发 hidden 生命周期
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    currentTime = currentTime.add(const Duration(minutes: 6));

    // 恢复窗口可见并获取焦点 -> 触发自动锁定并重定向至解锁页
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('解锁'), findsOneWidget);
  });

  testWidgets('锁态切后台期间后台完成解锁, 超时恢复前台仍会触发锁定', (tester) async {
    var currentTime = DateTime(2026, 12, 30, 12, 0, 0);
    final tracker = BackgroundLockTracker(
      timeout: const Duration(minutes: 5),
      nowProvider: () => currentTime,
    );
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    late _TestVaultSessionController controller;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStoragePathsProvider.overrideWithValue(paths),
          vaultSessionProvider.overrideWith(() {
            controller = _TestVaultSessionController(VaultLockStatus.locked);
            return controller;
          }),
        ],
        child: AsterApp(lockTracker: tracker),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('解锁'), findsOneWidget);

    // 尚在锁态(模拟开库探针挂起)时切后台 -> 依然记录离开时间
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);

    // 模拟后台探针完成切入 unlocked, 经过 6 分钟后回到前台
    controller.setStatus(VaultLockStatus.unlocked);
    currentTime = currentTime.add(const Duration(minutes: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('解锁'), findsOneWidget);
  });

  testWidgets('宽屏尺寸下渲染左侧悬浮窄轨、一体化窗口控制按钮与锁定入口', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStoragePathsProvider.overrideWithValue(paths),
          vaultSessionProvider.overrideWith(
            () => _TestVaultSessionController(VaultLockStatus.unlocked),
          ),
        ],
        child: const AsterApp(showDesktopTitleBar: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('锁定'), findsOneWidget);
    expect(find.text('同步'), findsOneWidget);
    expect(find.byType(WindowCaptionButton), findsNWidgets(3));
  });

  testWidgets('启动存储不可写时展示错误提示、原目录路径并支持点击重试', (tester) async {
    var retryCount = 0;
    await tester.pumpWidget(
      BootstrapErrorApp(
        message: '便携密码库目录当前不可写, 请检查权限: D:\\Apps\\Aster\\data',
        onRetry: () => retryCount++,
        showDesktopTitleBar: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('无法访问数据目录'), findsOneWidget);
    expect(find.textContaining('D:\\Apps\\Aster\\data'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pump();
    expect(retryCount, 1);
  });
}
