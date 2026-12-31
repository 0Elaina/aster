import 'dart:io';

import 'package:aster/core/database/app_database.dart';
import 'package:aster/core/database/local_database_opener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  test('ensureDeviceId 首次生成并持久化, 重复调用返回同一标识', () async {
    final tempDir = await Directory.systemTemp.createTemp('aster_db_test_');
    addTearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File(p.join(tempDir.path, 'aster.sqlite'));
    const opener = LocalDatabaseOpener();

    final db1 = AppDatabase(
      opener.openFile(file: dbFile, runInBackground: false),
    );
    final id1 = await db1.ensureDeviceId();
    final id2 = await db1.ensureDeviceId();
    expect(id1, isNotEmpty);
    expect(id2, equals(id1));
    await db1.close();

    final db2 = AppDatabase(
      opener.openFile(file: dbFile, runInBackground: false),
    );
    addTearDown(db2.close);
    expect(await db2.ensureDeviceId(), equals(id1));
  });

  test('v1 升 v2 迁移在索引已提前落盘但版本号未推进时可幂等重放成功', () async {
    final tempDir = await Directory.systemTemp.createTemp('aster_mig_test_');
    addTearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File(p.join(tempDir.path, 'aster.sqlite'));
    final raw = raw_sqlite.sqlite3.open(dbFile.path);
    raw
      ..execute('''
        CREATE TABLE app_meta (
          key TEXT NOT NULL PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        );
      ''')
      ..execute('''
        CREATE TABLE vault_items (
          id TEXT NOT NULL PRIMARY KEY,
          item_type TEXT NOT NULL DEFAULT 'login',
          title TEXT NOT NULL,
          username TEXT NOT NULL DEFAULT '',
          password TEXT NOT NULL DEFAULT '',
          urls_json TEXT NOT NULL DEFAULT '[]',
          notes TEXT NOT NULL DEFAULT '',
          custom_fields_json TEXT NOT NULL DEFAULT '[]',
          is_favorite INTEGER NOT NULL DEFAULT 0,
          revision INTEGER NOT NULL DEFAULT 1,
          content_hash TEXT NOT NULL,
          updated_by_device_id TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          trashed_at INTEGER NULL,
          deleted_at INTEGER NULL
        );
      ''')
      ..execute(
        'CREATE INDEX idx_vault_items_active_updated ON vault_items (deleted_at, trashed_at, updated_at);',
      )
      ..execute('PRAGMA user_version = 1;')
      ..close();

    const opener = LocalDatabaseOpener();
    final migrated = AppDatabase(
      opener.openFile(file: dbFile, runInBackground: false),
    );
    addTearDown(migrated.close);

    final deviceId = await migrated.ensureDeviceId();
    expect(deviceId, isNotEmpty);

    final versionRow = await migrated
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(versionRow.read<int>('user_version'), 2);
  });
}
