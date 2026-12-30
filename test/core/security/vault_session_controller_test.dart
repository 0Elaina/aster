import 'dart:async';
import 'dart:io';

import 'package:aster/core/crypto/crypto_service.dart';
import 'package:aster/core/database/vault_database_manager.dart';
import 'package:aster/core/security/secure_clipboard_service.dart';
import 'package:aster/core/security/vault_session_controller.dart';
import 'package:aster/core/storage/app_storage_paths.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sodium/sodium_sumo.dart';

void main() {
  late SodiumSumo sodium;
  late Directory tempDir;

  setUpAll(() async {
    sodium = await SodiumSumoInit.init();
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('aster_session_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('会话控制器原子执行开库解锁, lock 时关闭数据库并清空剪贴板', () async {
    var clipboardText = '';
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    await paths.ensureCreated();

    final clipboard = SecureClipboardService(
      sensitiveWriter: (t) async => clipboardText = t,
      reader: () async => clipboardText,
    );

    final container = ProviderContainer(
      overrides: [
        appStoragePathsProvider.overrideWithValue(paths),
        sodiumProvider.overrideWithValue(sodium),
        secureClipboardServiceProvider.overrideWithValue(clipboard),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(vaultSessionProvider), VaultLockStatus.uninitialized);

    final crypto = container.read(cryptoServiceProvider);
    final dek = crypto.generateVaultKey();
    addTearDown(dek.dispose);

    final db = await container
        .read(vaultSessionProvider.notifier)
        .unlockWithKey(vaultKey: dek);
    expect(db, isNotNull);
    expect(container.read(vaultSessionProvider), VaultLockStatus.unlocked);
    expect(container.read(vaultDatabaseManagerProvider).isOpen, isTrue);

    await clipboard.copySensitive('TempPassword!1', clearAfter: Duration.zero);
    expect(clipboardText, 'TempPassword!1');

    await container.read(vaultSessionProvider.notifier).lock();
    expect(container.read(vaultSessionProvider), VaultLockStatus.locked);
    expect(container.read(vaultDatabaseManagerProvider).isOpen, isFalse);
    expect(clipboardText, isEmpty);
  });

  test('剪贴板清理抛错时 lock 仍会同步撤销解锁态并关闭数据库', () async {
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    await paths.ensureCreated();

    final brokenClipboard = SecureClipboardService(
      sensitiveWriter: (_) async {},
      reader: () async => throw StateError('clipboard busy'),
    );

    final container = ProviderContainer(
      overrides: [
        appStoragePathsProvider.overrideWithValue(paths),
        sodiumProvider.overrideWithValue(sodium),
        secureClipboardServiceProvider.overrideWithValue(brokenClipboard),
      ],
    );
    addTearDown(container.dispose);

    final dek = container.read(cryptoServiceProvider).generateVaultKey();
    addTearDown(dek.dispose);

    await container
        .read(vaultSessionProvider.notifier)
        .unlockWithKey(vaultKey: dek);
    await brokenClipboard.copySensitive('Secret', clearAfter: Duration.zero);

    await container.read(vaultSessionProvider.notifier).lock();
    expect(container.read(vaultSessionProvider), VaultLockStatus.locked);
    expect(container.read(vaultDatabaseManagerProvider).isOpen, isFalse);
    expect(brokenClipboard.hasPendingClear, isTrue);
  });

  test('开库探针尚未完成时收到 lock(), 在途解锁失效并自动关闭连接不回跳 unlocked', () async {
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    await paths.ensureCreated();

    final probeStarted = Completer<void>();
    final releaseProbe = Completer<void>();
    final crypto = CryptoService(sodium);
    final manager = VaultDatabaseManager(
      cryptoService: crypto,
      probe: (db) async {
        probeStarted.complete();
        await releaseProbe.future;
        await db.customSelect('SELECT count(*) FROM sqlite_master').get();
      },
    );

    final container = ProviderContainer(
      overrides: [
        appStoragePathsProvider.overrideWithValue(paths),
        sodiumProvider.overrideWithValue(sodium),
        vaultDatabaseManagerProvider.overrideWithValue(manager),
      ],
    );
    addTearDown(container.dispose);

    final dek = crypto.generateVaultKey();
    addTearDown(dek.dispose);

    // 1. 发起异步解锁并暂停在探针阶段
    final unlockFuture = container
        .read(vaultSessionProvider.notifier)
        .unlockWithKey(vaultKey: dek);
    await probeStarted.future;

    // 2. 在解锁完成前调用 lock()
    await container.read(vaultSessionProvider.notifier).lock();
    expect(
      container.read(vaultSessionProvider),
      isNot(VaultLockStatus.unlocked),
    );

    // 3. 放行旧探针 -> 旧请求应识别代数过期, 自动关闭连接且返回 null, 状态绝不回跳 unlocked
    releaseProbe.complete();
    final staleResult = await unlockFuture;
    expect(staleResult, isNull);
    expect(manager.isOpen, isFalse);
    expect(
      container.read(vaultSessionProvider),
      isNot(VaultLockStatus.unlocked),
    );
  });

  test('并发双击解锁时仅保留最新连接, 旧请求完成后自动关闭不泄漏句柄', () async {
    final paths = AppStoragePaths(rootDir: tempDir, isPortable: true);
    await paths.ensureCreated();

    final firstStarted = Completer<void>();
    final releaseFirst = Completer<void>();
    var probeCalls = 0;

    final crypto = CryptoService(sodium);
    final manager = VaultDatabaseManager(
      cryptoService: crypto,
      probe: (db) async {
        final call = ++probeCalls;
        if (call == 1) {
          firstStarted.complete();
          await releaseFirst.future;
        }
        await db.customSelect('SELECT count(*) FROM sqlite_master').get();
      },
    );

    final container = ProviderContainer(
      overrides: [
        appStoragePathsProvider.overrideWithValue(paths),
        sodiumProvider.overrideWithValue(sodium),
        vaultDatabaseManagerProvider.overrideWithValue(manager),
      ],
    );
    addTearDown(container.dispose);

    final dek = crypto.generateVaultKey();
    addTearDown(dek.dispose);

    // 第一次点击解锁挂起在探针中
    final firstFuture = container
        .read(vaultSessionProvider.notifier)
        .unlockWithKey(vaultKey: dek);
    await firstStarted.future;

    // 第二次快速双击解锁先完成
    final secondDb = await container
        .read(vaultSessionProvider.notifier)
        .unlockWithKey(vaultKey: dek);
    expect(secondDb, isNotNull);
    expect(container.read(vaultSessionProvider), VaultLockStatus.unlocked);
    expect(manager.isOpen, isTrue);

    // 放行第一次旧请求 -> 返回 null 且不覆盖第二次的活跃连接
    releaseFirst.complete();
    final firstDb = await firstFuture;
    expect(firstDb, isNull);
    expect(identical(manager.requireDatabase, secondDb), isTrue);
    expect(container.read(vaultSessionProvider), VaultLockStatus.unlocked);

    await container.read(vaultSessionProvider.notifier).lock();
  });
}
