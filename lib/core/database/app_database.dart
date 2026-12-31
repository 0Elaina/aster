import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'tables/vault_tables.dart';

part 'app_database.g.dart';

/// 基础设施元数据键名常量
abstract final class AppMetaKeys {
  static const String deviceId = 'device_id';
}

/// 基础设施级键值对元数据表(存设备唯一标识、格式版本、同步游标等)
class AppMetaEntries extends Table {
  @override
  String get tableName => 'app_meta';

  TextColumn get key => text()();

  TextColumn get value => text()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Aster 本地 SQLite 数据库底座
@DriftDatabase(
  tables: [
    AppMetaEntries,
    VaultItems,
    Tags,
    VaultItemTags,
    VaultPasswordHistories,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await transaction(() async {
          await m.createTable(vaultItems);
          await m.createTable(tags);
          await m.createTable(vaultItemTags);
          await m.createTable(vaultPasswordHistories);
          await _createIndexIfNotExists(idxVaultItemsActiveUpdated);
          await _createIndexIfNotExists(idxVaultItemsFavorite);
          await _createIndexIfNotExists(idxVaultItemsUpdatedAt);
          await _createIndexIfNotExists(idxTagsNormalizedName);
          await _createIndexIfNotExists(idxVaultItemTagsTagId);
          await _createIndexIfNotExists(idxVaultPasswordHistoryItemChanged);
        });
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexIfNotExists(Index index) {
    final rawStmt = index.createStatementsByDialect[SqlDialect.sqlite]!;
    final stmt = rawStmt.replaceFirst(
      'CREATE INDEX ',
      'CREATE INDEX IF NOT EXISTS ',
    );
    return customStatement(stmt);
  }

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

  /// 确保当前库实例拥有持久化标识(UUID v4), 通过 insertOrIgnore 避免并发首启互相覆盖
  Future<String> ensureDeviceId({Uuid uuid = const Uuid()}) async {
    final existing = await readMeta(AppMetaKeys.deviceId);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final candidate = uuid.v4();
    await into(appMetaEntries).insert(
      AppMetaEntriesCompanion.insert(
        key: AppMetaKeys.deviceId,
        value: candidate,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
      mode: InsertMode.insertOrIgnore,
    );
    return (await readMeta(AppMetaKeys.deviceId)) ?? candidate;
  }
}

/// 全局本地数据库实例提供者, 在启动入口注入并在销毁时关闭连接
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider 必须在应用启动时通过 override 注入');
});

/// 本机永久设备标识提供者
final deviceIdProvider = Provider<String>((ref) {
  throw UnimplementedError('deviceIdProvider 必须在应用启动时通过 override 注入');
});
