import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sodium/sodium_sumo.dart';

import '../database/app_database.dart';
import '../database/vault_database_manager.dart';
import '../logging/app_logger.dart';
import '../storage/app_storage_paths.dart';
import 'secure_clipboard_service.dart';

/// 密码库全局会话状态
enum VaultLockStatus {
  /// 首次运行, 本地尚未创建密码库
  uninitialized,

  /// 密码库已存在, 当前处于锁定状态
  locked,

  /// 密码库已解锁, 加密数据库连接可用
  unlocked,
}

/// 密码库全局锁定状态控制器
///
/// 统一托管开库解锁与锁库回收, 底层连接代际由 VaultDatabaseManager 单一维护
class VaultSessionController extends Notifier<VaultLockStatus> {
  @override
  VaultLockStatus build() => _resolveLockedStatus();

  /// 使用 256-bit DEK 打开加密数据库并原子切换至已解锁态
  ///
  /// 若开库途中收到 lock() 或更新的开库请求, 底层返回 null 且不切回 unlocked
  Future<AppDatabase?> unlockWithKey({
    required SecureKey vaultKey,
    bool runInBackground = true,
  }) async {
    final paths = ref.read(appStoragePathsProvider);
    final db = await ref
        .read(vaultDatabaseManagerProvider)
        .open(
          filePath: paths.vaultFilePath,
          vaultKey: vaultKey,
          runInBackground: runInBackground,
        );
    if (db == null) {
      return null;
    }
    state = VaultLockStatus.unlocked;
    return db;
  }

  /// 锁定密码库: 先同步撤销工作区访问权限, 再分别回收数据库句柄与剪贴板敏感内容
  Future<void> lock() async {
    state = _resolveLockedStatus();

    final logger = ref.read(appLoggerProvider);
    try {
      await ref.read(vaultDatabaseManagerProvider).close();
    } catch (e, st) {
      logger.w('锁定密码库时关闭数据库句柄失败', error: e, stackTrace: st);
    }

    try {
      await ref.read(secureClipboardServiceProvider).clearIfUnchanged();
    } catch (e, st) {
      logger.w('锁定密码库时清理剪贴板失败', error: e, stackTrace: st);
    }
  }

  VaultLockStatus _resolveLockedStatus() {
    final vaultFile = File(ref.read(appStoragePathsProvider).vaultFilePath);
    return vaultFile.existsSync()
        ? VaultLockStatus.locked
        : VaultLockStatus.uninitialized;
  }
}

/// 全局密码库锁定状态提供者
final vaultSessionProvider =
    NotifierProvider<VaultSessionController, VaultLockStatus>(
      VaultSessionController.new,
    );

/// 供 go_router 使用的锁定状态变更通知桥接器
final vaultSessionRefreshListenableProvider = Provider<Listenable>((ref) {
  final notifier = ValueNotifier<VaultLockStatus>(
    ref.read(vaultSessionProvider),
  );
  ref.listen<VaultLockStatus>(vaultSessionProvider, (_, next) {
    notifier.value = next;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});
