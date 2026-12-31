import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/error/app_error_code.dart';
import '../../../core/error/app_exception.dart';
import '../domain/vault_constants.dart';
import '../domain/vault_content_hasher.dart';
import '../domain/vault_custom_field.dart';
import 'vault_codec.dart';
import 'vault_password_history_store.dart';

/// 密码条目生命周期仓储(回收站、同步墓碑彻底删除、历史密码恢复)
class VaultItemLifecycleRepository {
  VaultItemLifecycleRepository({
    required this._db,
    required this._contentHasher,
    required this._historyStore,
    required this._deviceId,
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  final AppDatabase _db;
  final VaultContentHasher _contentHasher;
  final VaultPasswordHistoryStore _historyStore;
  final String _deviceId;
  final DateTime Function() _now;

  /// 从历史记录一键恢复密码(恢复前自动归档当前密码)
  Future<void> restorePasswordFromHistory({
    required String itemId,
    required String historyId,
  }) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await _requireLiveItem(itemId);
      final history = await _historyStore.findEntry(
        itemId: itemId,
        historyId: historyId,
      );
      if (history == null) {
        throw AppException(AppErrorCode.notFound, message: '历史密码记录不存在');
      }
      if (existing.password == history.password) {
        return;
      }

      if (existing.password.isNotEmpty) {
        await _historyStore.archivePassword(
          itemId: itemId,
          oldPassword: existing.password,
          changedAtMs: nowMs,
          source: PasswordHistorySources.restore,
        );
      }

      final tagIds = await _readItemTagIds(itemId);
      final hash = VaultCodec.computeRowHash(
        _contentHasher,
        existing,
        tagIds: tagIds,
        password: history.password,
      );

      await (_db.update(
        _db.vaultItems,
      )..where((t) => t.id.equals(itemId))).write(
        VaultItemsCompanion(
          password: Value(history.password),
          revision: Value(existing.revision + 1),
          contentHash: Value(hash),
          updatedByDeviceId: Value(_deviceId),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  /// 移入回收站
  Future<void> moveToTrash(String itemId) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await _requireLiveItem(itemId);
      if (existing.trashedAt != null) {
        return;
      }
      final tagIds = await _readItemTagIds(itemId);
      final hash = VaultCodec.computeRowHash(
        _contentHasher,
        existing,
        tagIds: tagIds,
        trashedAtMs: nowMs,
      );

      await (_db.update(
        _db.vaultItems,
      )..where((t) => t.id.equals(itemId))).write(
        VaultItemsCompanion(
          trashedAt: Value(nowMs),
          revision: Value(existing.revision + 1),
          contentHash: Value(hash),
          updatedByDeviceId: Value(_deviceId),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  /// 从回收站恢复条目
  Future<void> restoreFromTrash(String itemId) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await _requireLiveItem(itemId);
      if (existing.trashedAt == null) {
        return;
      }
      final tagIds = await _readItemTagIds(itemId);
      final hash = VaultCodec.computeRowHash(
        _contentHasher,
        existing,
        tagIds: tagIds,
        trashedAtMs: null,
        overrideTrashedAt: true,
      );

      await (_db.update(
        _db.vaultItems,
      )..where((t) => t.id.equals(itemId))).write(
        VaultItemsCompanion(
          trashedAt: const Value(null),
          revision: Value(existing.revision + 1),
          contentHash: Value(hash),
          updatedByDeviceId: Value(_deviceId),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  /// 彻底删除单条回收站条目: 清空全部敏感明文、删除历史与标签关联, 仅留同步墓碑
  Future<void> purgeItem(String itemId) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await _requireLiveItem(itemId);
      if (existing.trashedAt == null) {
        throw AppException(
          AppErrorCode.validationFailure,
          message: '请先将条目移入回收站后再彻底删除',
        );
      }
      await _purgeRawItem(existing, nowMs);
    });
  }

  /// 清空回收站(批量 SQL 清除关联与历史, 并按条目类型批量写入同步墓碑)
  Future<int> emptyTrash() async {
    final nowMs = _now().millisecondsSinceEpoch;
    return _db.transaction(() async {
      final typeRows = await _db
          .customSelect(
            '''
            SELECT DISTINCT item_type
            FROM vault_items
            WHERE deleted_at IS NULL AND trashed_at IS NOT NULL
            ''',
            readsFrom: {_db.vaultItems},
          )
          .get();
      if (typeRows.isEmpty) {
        return 0;
      }

      await _db.customUpdate(
        '''
        DELETE FROM vault_item_tags
        WHERE item_id IN (
          SELECT id FROM vault_items
          WHERE deleted_at IS NULL AND trashed_at IS NOT NULL
        )
        ''',
        updates: {_db.vaultItemTags},
        updateKind: UpdateKind.delete,
      );

      await _db.customUpdate(
        '''
        DELETE FROM vault_password_history
        WHERE item_id IN (
          SELECT id FROM vault_items
          WHERE deleted_at IS NULL AND trashed_at IS NOT NULL
        )
        ''',
        updates: {_db.vaultPasswordHistories},
        updateKind: UpdateKind.delete,
      );

      var totalPurged = 0;
      for (final typeRow in typeRows) {
        final itemType = typeRow.read<String>('item_type');
        final tombstoneHash = _computeTombstoneHash(itemType, nowMs);
        totalPurged += await _db.customUpdate(
          '''
          UPDATE vault_items
          SET title = '',
              username = '',
              password = '',
              urls_json = '[]',
              notes = '',
              custom_fields_json = '[]',
              is_favorite = 0,
              revision = revision + 1,
              content_hash = ?,
              updated_by_device_id = ?,
              updated_at = ?,
              trashed_at = NULL,
              deleted_at = ?
          WHERE deleted_at IS NULL
            AND trashed_at IS NOT NULL
            AND item_type = ?
          ''',
          variables: [
            Variable.withString(tombstoneHash),
            Variable.withString(_deviceId),
            Variable.withInt(nowMs),
            Variable.withInt(nowMs),
            Variable.withString(itemType),
          ],
          updates: {_db.vaultItems},
          updateKind: UpdateKind.update,
        );
      }
      return totalPurged;
    });
  }

  Future<void> _purgeRawItem(VaultItemRow row, int nowMs) async {
    await (_db.delete(
      _db.vaultItemTags,
    )..where((t) => t.itemId.equals(row.id))).go();
    await _historyStore.deleteByItem(row.id);

    final tombstoneHash = _computeTombstoneHash(row.itemType, nowMs);

    await (_db.update(_db.vaultItems)..where((t) => t.id.equals(row.id))).write(
      VaultItemsCompanion(
        title: const Value(''),
        username: const Value(''),
        password: const Value(''),
        urlsJson: const Value('[]'),
        notes: const Value(''),
        customFieldsJson: const Value('[]'),
        isFavorite: const Value(false),
        revision: Value(row.revision + 1),
        contentHash: Value(tombstoneHash),
        updatedByDeviceId: Value(_deviceId),
        updatedAt: Value(nowMs),
        trashedAt: const Value(null),
        deletedAt: Value(nowMs),
      ),
    );
  }

  String _computeTombstoneHash(String itemType, int deletedAtMs) {
    return _contentHasher.compute(
      itemType: itemType,
      title: '',
      username: '',
      password: '',
      urls: const <String>[],
      notes: '',
      customFields: const <VaultCustomField>[],
      tagIds: const <String>[],
      isFavorite: false,
      trashedAtMs: null,
      deletedAtMs: deletedAtMs,
    );
  }

  Future<VaultItemRow> _requireLiveItem(String itemId) async {
    final row =
        await (_db.select(_db.vaultItems)
              ..where((t) => t.id.equals(itemId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) {
      throw AppException(AppErrorCode.notFound, message: '密码条目不存在');
    }
    return row;
  }

  Future<List<String>> _readItemTagIds(String itemId) async {
    final rows = await (_db.select(
      _db.vaultItemTags,
    )..where((t) => t.itemId.equals(itemId))).get();
    return rows.map((r) => r.tagId).toList(growable: false);
  }
}
