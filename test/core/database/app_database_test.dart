import 'dart:io';

import 'package:aster/core/database/app_database.dart';
import 'package:aster/core/database/local_database_opener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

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

    // 重新打开同一本地文件仍可读取原设备标识(验证标准 SQLite 便携迁移能力)
    final db2 = AppDatabase(
      opener.openFile(file: dbFile, runInBackground: false),
    );
    addTearDown(db2.close);
    expect(await db2.ensureDeviceId(), equals(id1));
  });
}
