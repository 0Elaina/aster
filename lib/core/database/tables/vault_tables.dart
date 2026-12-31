import 'package:drift/drift.dart';

/// 密码条目主表(含回收站与跨端同步预留字段)
@DataClassName('VaultItemRow')
@TableIndex(
  name: 'idx_vault_items_active_updated',
  columns: {#deletedAt, #trashedAt, #updatedAt},
)
@TableIndex(
  name: 'idx_vault_items_favorite',
  columns: {#deletedAt, #trashedAt, #isFavorite},
)
@TableIndex(name: 'idx_vault_items_updated_at', columns: {#updatedAt})
class VaultItems extends Table {
  @override
  String get tableName => 'vault_items';

  TextColumn get id => text()();

  TextColumn get itemType => text().withDefault(const Constant('login'))();

  TextColumn get title => text()();

  TextColumn get username => text().withDefault(const Constant(''))();

  TextColumn get password => text().withDefault(const Constant(''))();

  TextColumn get urlsJson => text().withDefault(const Constant('[]'))();

  TextColumn get notes => text().withDefault(const Constant(''))();

  TextColumn get customFieldsJson => text().withDefault(const Constant('[]'))();

  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  IntColumn get revision => integer().withDefault(const Constant(1))();

  TextColumn get contentHash => text()();

  TextColumn get updatedByDeviceId => text()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get trashedAt => integer().nullable()();

  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 标签表(纯多标签组织模型, 含同步软删墓碑)
@DataClassName('TagRow')
@TableIndex(
  name: 'idx_tags_normalized_name',
  columns: {#deletedAt, #normalizedName},
)
class Tags extends Table {
  @override
  String get tableName => 'tags';

  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get normalizedName => text()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 密码条目与标签多对多关联表
@DataClassName('VaultItemTagRow')
@TableIndex(name: 'idx_vault_item_tags_tag_id', columns: {#tagId})
class VaultItemTags extends Table {
  @override
  String get tableName => 'vault_item_tags';

  TextColumn get itemId =>
      text().references(VaultItems, #id, onDelete: KeyAction.cascade)();

  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {itemId, tagId};
}

/// 密码修改历史表(追加式留档, 支持查看、复制与一键恢复)
@DataClassName('VaultPasswordHistoryRow')
@TableIndex(
  name: 'idx_vault_password_history_item_changed',
  columns: {#itemId, #changedAt},
)
class VaultPasswordHistories extends Table {
  @override
  String get tableName => 'vault_password_history';

  TextColumn get id => text()();

  TextColumn get itemId =>
      text().references(VaultItems, #id, onDelete: KeyAction.cascade)();

  TextColumn get password => text()();

  IntColumn get changedAt => integer()();

  TextColumn get source => text().withDefault(const Constant('local_edit'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
