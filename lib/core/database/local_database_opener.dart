import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import '../error/app_error_code.dart';
import '../error/app_exception.dart';

/// 本地标准 SQLite 连接打开器
class LocalDatabaseOpener {
  const LocalDatabaseOpener();

  /// 打开本地 SQLite 数据库文件并启用外键约束与 WAL 模式
  QueryExecutor openFile({required File file, bool runInBackground = true}) {
    void setupDatabase(Database rawDb) {
      rawDb
        ..execute('PRAGMA foreign_keys = ON;')
        ..execute('PRAGMA journal_mode = WAL;');
    }

    if (runInBackground) {
      return NativeDatabase.createInBackground(file, setup: setupDatabase);
    }
    return NativeDatabase(file, setup: setupDatabase);
  }

  /// 创建纯内存数据库(用于单元测试)
  QueryExecutor openInMemory() => NativeDatabase.memory(
    setup: (rawDb) {
      rawDb.execute('PRAGMA foreign_keys = ON;');
    },
  );

  /// 将底层 SQLite 异常映射为统一受控异常
  AppException mapSqliteError(Object error, StackTrace stackTrace) {
    final unwrapped = error is DriftRemoteException ? error.remoteCause : error;
    if (unwrapped is AppException) {
      return unwrapped;
    }
    return AppException(
      AppErrorCode.storageFailure,
      message: '本地数据库打开或读写失败',
      cause: error,
      stackTrace: stackTrace,
    );
  }
}
