import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../error/app_error_code.dart';
import '../error/app_exception.dart';

/// 存储目录相关公开常量
abstract final class StorageConstants {
  static const String portableDataDirName = 'data';
  static const String vaultDirName = 'vault';
  static const String logsDirName = 'logs';
  static const String configDirName = 'config';
  static const String vaultFileName = 'aster.sqlite';
}

/// 应用核心运行目录集合
class AppStoragePaths {
  const AppStoragePaths({required this.rootDir, required this.isPortable});

  final Directory rootDir;
  final bool isPortable;

  Directory get vaultDir =>
      Directory(p.join(rootDir.path, StorageConstants.vaultDirName));

  Directory get logsDir =>
      Directory(p.join(rootDir.path, StorageConstants.logsDirName));

  Directory get configDir =>
      Directory(p.join(rootDir.path, StorageConstants.configDirName));

  String get vaultFilePath =>
      p.join(vaultDir.path, StorageConstants.vaultFileName);

  /// 确保核心运行子目录均已创建
  Future<void> ensureCreated() async {
    await rootDir.create(recursive: true);
    await Future.wait([
      vaultDir.create(recursive: true),
      logsDir.create(recursive: true),
      configDir.create(recursive: true),
    ]);
  }
}

/// 跨平台运行目录解析器
///
/// 显式自定义目录不可写时直接报错, 不静默切换路径;
/// Windows 优先使用便携目录(Release 用可执行文件同级 data/, Debug 用当前工程 ./data/),
/// 若便携目录已存在密码库文件但当前不可写则报错保留归属, 仅无既有便携库时自动回退至系统应用数据目录;
/// Android 始终使用应用私有目录
class AppStoragePathsResolver {
  const AppStoragePathsResolver({
    this.isWindows,
    this.isDebugMode = kDebugMode,
    this.executablePathProvider,
    this.currentDirectoryProvider,
    this.fallbackSupportDirProvider,
    this.customRootDirOverride,
    this.canWriteDirectoryOverride,
  });

  final bool? isWindows;
  final bool isDebugMode;
  final String Function()? executablePathProvider;
  final Directory Function()? currentDirectoryProvider;
  final Future<Directory> Function()? fallbackSupportDirProvider;
  final Directory? customRootDirOverride;
  final Future<bool> Function(Directory dir)? canWriteDirectoryOverride;

  Future<AppStoragePaths> resolve() async {
    final customRoot = customRootDirOverride;
    if (customRoot != null) {
      if (await _canWriteDirectory(customRoot)) {
        return AppStoragePaths(rootDir: customRoot, isPortable: true);
      }
      throw AppException(
        AppErrorCode.storageFailure,
        message: '自定义数据目录不可写: ${customRoot.path}',
      );
    }

    final runningOnWindows = isWindows ?? Platform.isWindows;
    if (runningOnWindows) {
      final candidate = _resolveWindowsPortableDir();
      if (await _canWriteDirectory(candidate)) {
        return AppStoragePaths(rootDir: candidate, isPortable: true);
      }
      final existingPortableVault = File(
        p.join(
          candidate.path,
          StorageConstants.vaultDirName,
          StorageConstants.vaultFileName,
        ),
      );
      if (existingPortableVault.existsSync()) {
        throw AppException(
          AppErrorCode.storageFailure,
          message: '便携密码库目录当前不可写, 请检查权限: ${candidate.path}',
        );
      }
    }

    final fallbackProvider =
        fallbackSupportDirProvider ?? getApplicationSupportDirectory;
    final fallbackDir = await fallbackProvider();
    return AppStoragePaths(rootDir: fallbackDir, isPortable: false);
  }

  Directory _resolveWindowsPortableDir() {
    if (isDebugMode) {
      final currentDir =
          (currentDirectoryProvider ?? () => Directory.current)();
      return Directory(
        p.join(currentDir.path, StorageConstants.portableDataDirName),
      );
    }
    final exePath =
        (executablePathProvider ?? () => Platform.resolvedExecutable)();
    return Directory(
      p.join(p.dirname(exePath), StorageConstants.portableDataDirName),
    );
  }

  Future<bool> _canWriteDirectory(Directory dir) async {
    final override = canWriteDirectoryOverride;
    if (override != null) {
      return override(dir);
    }
    try {
      await dir.create(recursive: true);
      final probe = File(
        p.join(
          dir.path,
          '.aster_write_probe_${pid}_${DateTime.now().microsecondsSinceEpoch}',
        ),
      );
      await probe.writeAsString('', flush: true);
      await probe.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}

/// 全局存储路径提供者, 在应用启动入口通过 override 注入实际解析结果
final appStoragePathsProvider = Provider<AppStoragePaths>((ref) {
  throw UnimplementedError('appStoragePathsProvider 必须在应用启动时通过 override 注入');
});
