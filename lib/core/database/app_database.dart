import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// 基础设施级键值对元数据表(仅存库标识、格式版本、同步游标等非业务凭证元数据)
class AppMetaEntries extends Table {
  @override
  String get tableName => 'app_meta';

  TextColumn get key => text()();

  TextColumn get value => text()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Aster 本地加密 SQLite 数据库底座(具体业务表待数据模型确认后再挂载)
@DriftDatabase(tables: [AppMetaEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// 读取基础元数据项
  Future<String?> readMeta(String key) async {
    final row = await (select(
      appMetaEntries,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// 写入或更新基础元数据项
  Future<void> writeMeta(String key, String value) async {
    await into(appMetaEntries).insertOnConflictUpdate(
      AppMetaEntriesCompanion.insert(
        key: key,
        value: value,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
