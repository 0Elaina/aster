import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import '../error/app_error_code.dart';
import '../error/app_exception.dart';

/// SQLite 常见密钥/非数据库文件错误码(SQLITE_NOTADB)
const int _sqliteNotADbCode = 26;

/// 基于 sqlite3mc 的加密 SQLite 连接打开器
class EncryptedDatabaseOpener {
  const EncryptedDatabaseOpener();

  /// 打开指定路径的加密数据库, 立即应用原始 256-bit 十六进制密钥并做可读性探针校验
  QueryExecutor openEncryptedFile({
    required File file,
    required String hexKey,
    bool runInBackground = true,
  }) {
    if (hexKey.length != 64 || !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hexKey)) {
      throw AppException(AppErrorCode.cryptoFailure, message: '数据库加密密钥格式无效');
    }

    void setupDatabase(Database rawDb) {
      rawDb
        ..execute("PRAGMA key = \"x'$hexKey'\";")
        ..execute('PRAGMA foreign_keys = ON;')
        ..execute('PRAGMA journal_mode = WAL;')
        ..select('SELECT count(*) FROM sqlite_master;');
    }

    if (runInBackground) {
      return NativeDatabase.createInBackground(file, setup: setupDatabase);
    }
    return NativeDatabase(file, setup: setupDatabase);
  }

  /// 创建纯内存数据库(仅用于单元测试)
  QueryExecutor openInMemory() => NativeDatabase.memory(
    setup: (rawDb) {
      rawDb.execute('PRAGMA foreign_keys = ON;');
    },
  );

  /// 将底层 SQLite 异常(含后台 isolate 包装的 DriftRemoteException)映射为统一受控异常
  AppException mapSqliteError(Object error, StackTrace stackTrace) {
    final unwrapped = error is DriftRemoteException ? error.remoteCause : error;
    if (unwrapped is AppException) {
      return unwrapped;
    }
    if (unwrapped is SqliteException &&
        unwrapped.resultCode == _sqliteNotADbCode) {
      return AppException(
        AppErrorCode.invalidCredential,
        message: '密码库密钥校验失败或文件已损坏',
        cause: error,
        stackTrace: stackTrace,
      );
    }
    return AppException(
      AppErrorCode.storageFailure,
      message: '加密数据库打开或读写失败',
      cause: error,
      stackTrace: stackTrace,
    );
  }
}
