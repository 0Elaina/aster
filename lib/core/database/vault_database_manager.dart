import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sodium/sodium_sumo.dart';

import '../crypto/crypto_service.dart';
import '../error/app_error_code.dart';
import '../error/app_exception.dart';
import 'app_database.dart';
import 'encrypted_database_opener.dart';

typedef DatabaseProbe = Future<void> Function(AppDatabase db);

/// 密码库数据库会话托管器
///
/// 锁定态下不持有打开的数据库句柄; 通过单调递增代数(_epoch)防止在途开库与关闭/并发开库竞态
class VaultDatabaseManager {
  VaultDatabaseManager({
    required this._cryptoService,
    this._opener = const EncryptedDatabaseOpener(),
    DatabaseProbe? probe,
  }) : _probe = probe ?? _defaultProbe;

  final CryptoService _cryptoService;
  final EncryptedDatabaseOpener _opener;
  final DatabaseProbe _probe;

  AppDatabase? _database;
  int _epoch = 0;

  static Future<void> _defaultProbe(AppDatabase db) async {
    await db.customSelect('SELECT count(*) FROM sqlite_master').get();
  }

  bool get isOpen => _database != null;

  /// 获取当前已解锁的数据库实例, 未解锁时直接抛出 vaultLocked
  AppDatabase get requireDatabase {
    final db = _database;
    if (db == null) {
      throw AppException(AppErrorCode.vaultLocked);
    }
    return db;
  }

  /// 使用 256-bit DEK 打开加密数据库并触发首条探针查询
  ///
  /// 若在途期间收到新的 open() 或 close() 请求, 立即关闭本次新建连接并返回 null
  Future<AppDatabase?> open({
    required String filePath,
    required SecureKey vaultKey,
    bool runInBackground = true,
  }) async {
    final myEpoch = ++_epoch;
    await _closeActiveDatabase();
    if (myEpoch != _epoch) {
      return null;
    }

    final file = File(filePath);
    await file.parent.create(recursive: true);
    if (myEpoch != _epoch) {
      return null;
    }

    final hexKey = _cryptoService.toHexKey(vaultKey);
    final executor = _opener.openEncryptedFile(
      file: file,
      hexKey: hexKey,
      runInBackground: runInBackground,
    );

    final db = AppDatabase(executor);
    try {
      await _probe(db);
    } catch (e, st) {
      await db.close();
      if (myEpoch != _epoch) {
        return null;
      }
      throw _opener.mapSqliteError(e, st);
    }

    if (myEpoch != _epoch) {
      await db.close();
      return null;
    }

    _database = db;
    return db;
  }

  /// 关闭当前加密数据库并使所有在途 open() 失效
  Future<void> close() async {
    ++_epoch;
    await _closeActiveDatabase();
  }

  Future<void> _closeActiveDatabase() async {
    final db = _database;
    _database = null;
    if (db != null) {
      await db.close();
    }
  }
}

/// 全局加密数据库会话托管提供者
final vaultDatabaseManagerProvider = Provider<VaultDatabaseManager>((ref) {
  final manager = VaultDatabaseManager(
    cryptoService: ref.watch(cryptoServiceProvider),
  );
  ref.onDispose(() {
    manager.close();
  });
  return manager;
});
