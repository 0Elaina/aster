import 'dart:io';

import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:aster/core/storage/app_storage_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('aster_paths_test_');
  });

  tearDown(() async {
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('Windows Debug 模式优先解析至当前工作目录 data/', () async {
    final fallbackDir = Directory(p.join(tempRoot.path, 'fallback'));
    final resolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: true,
      currentDirectoryProvider: () => tempRoot,
      fallbackSupportDirProvider: () async => fallbackDir,
    );

    final paths = await resolver.resolve();
    await paths.ensureCreated();

    expect(paths.isPortable, isTrue);
    expect(paths.rootDir.path, p.join(tempRoot.path, 'data'));
    expect(paths.vaultDir.existsSync(), isTrue);
    expect(paths.logsDir.existsSync(), isTrue);
    expect(paths.configDir.existsSync(), isTrue);
    expect(
      paths.vaultFilePath,
      p.join(tempRoot.path, 'data', 'vault', 'aster.sqlite'),
    );
  });

  test('Windows Release 模式优先解析至可执行文件同级 data/', () async {
    final installDir = Directory(p.join(tempRoot.path, 'install'));
    await installDir.create(recursive: true);
    final fakeExePath = p.join(installDir.path, 'aster.exe');
    final fallbackDir = Directory(p.join(tempRoot.path, 'fallback'));

    final resolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: false,
      executablePathProvider: () => fakeExePath,
      fallbackSupportDirProvider: () async => fallbackDir,
    );

    final paths = await resolver.resolve();

    expect(paths.isPortable, isTrue);
    expect(paths.rootDir.path, p.join(installDir.path, 'data'));
  });

  test('非 Windows 平台始终使用系统应用私有目录', () async {
    final fallbackDir = Directory(p.join(tempRoot.path, 'android_support'));
    final resolver = AppStoragePathsResolver(
      isWindows: false,
      isDebugMode: false,
      fallbackSupportDirProvider: () async => fallbackDir,
    );

    final paths = await resolver.resolve();

    expect(paths.isPortable, isFalse);
    expect(paths.rootDir.path, fallbackDir.path);
  });

  test('显式自定义目录优先于默认策略, 且不可写时直接报错不静默切换', () async {
    final customDir = Directory(p.join(tempRoot.path, 'custom_vault_root'));
    final fallbackDir = Directory(p.join(tempRoot.path, 'fallback'));

    final okResolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: false,
      customRootDirOverride: customDir,
      fallbackSupportDirProvider: () async => fallbackDir,
    );
    final paths = await okResolver.resolve();
    expect(paths.isPortable, isTrue);
    expect(paths.rootDir.path, customDir.path);

    final readOnlyResolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: false,
      customRootDirOverride: customDir,
      canWriteDirectoryOverride: (_) async => false,
      fallbackSupportDirProvider: () async => fallbackDir,
    );
    await expectLater(
      readOnlyResolver.resolve(),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.storageFailure,
        ),
      ),
    );
  });

  test('Windows 便携目录已有库文件但临时不可写时报错保留归属, 无既有库才回退系统目录', () async {
    final installDir = Directory(p.join(tempRoot.path, 'readonly_install'));
    final fallbackDir = Directory(p.join(tempRoot.path, 'fallback'));
    final fakeExePath = p.join(installDir.path, 'aster.exe');

    // 1. 尚无便携库且目录不可写 -> 正常回退系统目录
    final freshResolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: false,
      executablePathProvider: () => fakeExePath,
      canWriteDirectoryOverride: (_) async => false,
      fallbackSupportDirProvider: () async => fallbackDir,
    );
    final fallbackPaths = await freshResolver.resolve();
    expect(fallbackPaths.isPortable, isFalse);
    expect(fallbackPaths.rootDir.path, fallbackDir.path);

    // 2. 便携目录已存在 aster.sqlite 但临时不可写 -> 报错不静默切走
    final existingVault = File(
      p.join(installDir.path, 'data', 'vault', 'aster.sqlite'),
    );
    await existingVault.parent.create(recursive: true);
    await existingVault.writeAsBytes([1, 2, 3]);

    final lockedResolver = AppStoragePathsResolver(
      isWindows: true,
      isDebugMode: false,
      executablePathProvider: () => fakeExePath,
      canWriteDirectoryOverride: (_) async => false,
      fallbackSupportDirProvider: () async => fallbackDir,
    );
    await expectLater(
      lockedResolver.resolve(),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.storageFailure,
        ),
      ),
    );
  });
}
