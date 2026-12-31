import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/error/app_error_code.dart';
import '../../../core/error/app_exception.dart';
import '../domain/vault_constants.dart';
import '../domain/vault_content_hasher.dart';
import '../domain/vault_custom_field.dart';
import '../domain/vault_item.dart';
import '../domain/vault_tag.dart';
import 'vault_codec.dart';
import 'vault_password_history_store.dart';

/// 密码条目核心读写仓储(列表查询、新建、更新、复制与收藏)
class VaultItemRepository {
  VaultItemRepository({
    required this._db,
    required this._contentHasher,
    required this._historyStore,
    required this._deviceId,
    this._uuid = const Uuid(),
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  final AppDatabase _db;
  final VaultContentHasher _contentHasher;
  final VaultPasswordHistoryStore _historyStore;
  final String _deviceId;
  final Uuid _uuid;
  final DateTime Function() _now;

  /// 响应式监听全部未彻底删除条目(单条 LEFT JOIN 原子快照, 避免跨提交拼装)
  Stream<List<VaultItem>> watchAllVisibleItems() =>
      _visibleItemsJoinedQuery().watch().map(_assembleJoinedRows);

  /// 查询全部未彻底删除条目(收藏置顶, 按更新时间倒序)
  Future<List<VaultItem>> listAllVisibleItems() async =>
      _assembleJoinedRows(await _visibleItemsJoinedQuery().get());

  Selectable<QueryRow> _visibleItemsJoinedQuery() {
    return _db.customSelect(
      '''
      SELECT vi.id, vi.item_type, vi.title, vi.username, vi.password,
             vi.urls_json, vi.notes, vi.custom_fields_json, vi.is_favorite,
             vi.revision, vi.content_hash, vi.updated_by_device_id,
             vi.created_at, vi.updated_at, vi.trashed_at,
             t.id AS tag_id, t.name AS tag_name,
             t.created_at AS tag_created_at, t.updated_at AS tag_updated_at
      FROM vault_items vi
      LEFT JOIN vault_item_tags vit ON vit.item_id = vi.id
      LEFT JOIN tags t ON t.id = vit.tag_id AND t.deleted_at IS NULL
      WHERE vi.deleted_at IS NULL
      ORDER BY vi.is_favorite DESC, vi.updated_at DESC, vi.id ASC, t.normalized_name ASC
      ''',
      readsFrom: {_db.vaultItems, _db.vaultItemTags, _db.tags},
    );
  }

  List<VaultItem> _assembleJoinedRows(List<QueryRow> rows) {
    if (rows.isEmpty) {
      return const <VaultItem>[];
    }

    final itemRowsById = <String, VaultItemRow>{};
    final tagsByItem = <String, List<VaultTag>>{};

    for (final row in rows) {
      final itemId = row.read<String>('id');
      itemRowsById.putIfAbsent(
        itemId,
        () => VaultItemRow(
          id: itemId,
          itemType: row.read<String>('item_type'),
          title: row.read<String>('title'),
          username: row.read<String>('username'),
          password: row.read<String>('password'),
          urlsJson: row.read<String>('urls_json'),
          notes: row.read<String>('notes'),
          customFieldsJson: row.read<String>('custom_fields_json'),
          isFavorite: row.read<bool>('is_favorite'),
          revision: row.read<int>('revision'),
          contentHash: row.read<String>('content_hash'),
          updatedByDeviceId: row.read<String>('updated_by_device_id'),
          createdAt: row.read<int>('created_at'),
          updatedAt: row.read<int>('updated_at'),
          trashedAt: row.readNullable<int>('trashed_at'),
          deletedAt: null,
        ),
      );

      final tagId = row.readNullable<String>('tag_id');
      if (tagId != null) {
        tagsByItem
            .putIfAbsent(itemId, () => <VaultTag>[])
            .add(
              VaultTag(
                id: tagId,
                name: row.read<String>('tag_name'),
                createdAt: DateTime.fromMillisecondsSinceEpoch(
                  row.read<int>('tag_created_at'),
                ),
                updatedAt: DateTime.fromMillisecondsSinceEpoch(
                  row.read<int>('tag_updated_at'),
                ),
              ),
            );
      }
    }

    return itemRowsById.entries
        .map(
          (entry) => VaultCodec.toDomainItem(
            entry.value,
            List.unmodifiable(tagsByItem[entry.key] ?? const <VaultTag>[]),
          ),
        )
        .toList(growable: false);
  }

  /// 创建新密码条目
  Future<VaultItem> createItem(VaultItemDraft draft) async {
    final title = _validateTitle(draft.title);
    final urls = VaultCodec.sanitizeUrls(draft.urls);
    final customFields = VaultCodec.sanitizeCustomFields(
      draft.customFields,
      uuid: _uuid,
    );
    final nowMs = _now().millisecondsSinceEpoch;
    final id = _uuid.v4();

    return _db.transaction(() async {
      final validTagIds = await _filterExistingTagIds(draft.tagIds);
      final hash = _contentHasher.compute(
        itemType: draft.itemType,
        title: title,
        username: draft.username.trim(),
        password: draft.password,
        urls: urls,
        notes: draft.notes,
        customFields: customFields,
        tagIds: validTagIds,
        isFavorite: draft.isFavorite,
        trashedAtMs: null,
        deletedAtMs: null,
      );

      await _db
          .into(_db.vaultItems)
          .insert(
            VaultItemsCompanion.insert(
              id: id,
              itemType: Value(draft.itemType),
              title: title,
              username: Value(draft.username.trim()),
              password: Value(draft.password),
              urlsJson: Value(VaultCodec.encodeUrls(urls)),
              notes: Value(draft.notes),
              customFieldsJson: Value(
                VaultCodec.encodeCustomFields(customFields),
              ),
              isFavorite: Value(draft.isFavorite),
              revision: const Value(1),
              contentHash: hash,
              updatedByDeviceId: _deviceId,
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );

      await _replaceItemTags(id, validTagIds, nowMs);
      return _requireVisibleItemById(id);
    });
  }

  /// 更新密码条目; 原密码非空且发生变更时自动归档至修改历史
  Future<VaultItem> updateItem(String itemId, VaultItemDraft draft) async {
    final title = _validateTitle(draft.title);
    final urls = VaultCodec.sanitizeUrls(draft.urls);
    final customFields = VaultCodec.sanitizeCustomFields(
      draft.customFields,
      uuid: _uuid,
    );
    final nowMs = _now().millisecondsSinceEpoch;

    return _db.transaction(() async {
      final existing = await _requireRawItem(itemId);
      final validTagIds = await _filterExistingTagIds(draft.tagIds);

      if (existing.password.isNotEmpty && existing.password != draft.password) {
        await _historyStore.archivePassword(
          itemId: itemId,
          oldPassword: existing.password,
          changedAtMs: nowMs,
          source: PasswordHistorySources.localEdit,
        );
      }

      final hash = _contentHasher.compute(
        itemType: draft.itemType,
        title: title,
        username: draft.username.trim(),
        password: draft.password,
        urls: urls,
        notes: draft.notes,
        customFields: customFields,
        tagIds: validTagIds,
        isFavorite: draft.isFavorite,
        trashedAtMs: existing.trashedAt,
        deletedAtMs: null,
      );

      await (_db.update(
        _db.vaultItems,
      )..where((t) => t.id.equals(itemId))).write(
        VaultItemsCompanion(
          itemType: Value(draft.itemType),
          title: Value(title),
          username: Value(draft.username.trim()),
          password: Value(draft.password),
          urlsJson: Value(VaultCodec.encodeUrls(urls)),
          notes: Value(draft.notes),
          customFieldsJson: Value(VaultCodec.encodeCustomFields(customFields)),
          isFavorite: Value(draft.isFavorite),
          revision: Value(existing.revision + 1),
          contentHash: Value(hash),
          updatedByDeviceId: Value(_deviceId),
          updatedAt: Value(nowMs),
        ),
      );

      await _replaceItemTags(itemId, validTagIds, nowMs);
      return _requireVisibleItemById(itemId);
    });
  }

  /// 复制为新条目(便于快速录入同站点多账号)
  Future<VaultItem> duplicateItem(String itemId) async {
    final source = await _requireVisibleItemById(itemId);
    final duplicatedTitle = '${source.title} (副本)';
    final trimmedTitle = duplicatedTitle.length > VaultConstants.maxTitleLength
        ? duplicatedTitle.substring(0, VaultConstants.maxTitleLength)
        : duplicatedTitle;

    return createItem(
      VaultItemDraft(
        itemType: source.itemType,
        title: trimmedTitle,
        username: source.username,
        password: source.password,
        urls: source.urls,
        notes: source.notes,
        customFields: source.customFields
            .map(
              (f) => VaultCustomField(
                id: _uuid.v4(),
                label: f.label,
                value: f.value,
                kind: f.kind,
              ),
            )
            .toList(growable: false),
        tagIds: source.tags.map((t) => t.id).toList(growable: false),
        isFavorite: false,
      ),
    );
  }

  /// 切换收藏状态
  Future<void> toggleFavorite(String itemId) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await _requireRawItem(itemId);
      final tagIds = await _readItemTagIds(itemId);
      final nextFav = !existing.isFavorite;
      final hash = VaultCodec.computeRowHash(
        _contentHasher,
        existing,
        tagIds: tagIds,
        isFavorite: nextFav,
      );

      await (_db.update(
        _db.vaultItems,
      )..where((t) => t.id.equals(itemId))).write(
        VaultItemsCompanion(
          isFavorite: Value(nextFav),
          revision: Value(existing.revision + 1),
          contentHash: Value(hash),
          updatedByDeviceId: Value(_deviceId),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  Future<VaultItemRow> _requireRawItem(String itemId) async {
    final row =
        await (_db.select(_db.vaultItems)
              ..where((t) => t.id.equals(itemId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) {
      throw AppException(AppErrorCode.notFound, message: '密码条目不存在');
    }
    return row;
  }

  Future<VaultItem> _requireVisibleItemById(String itemId) async {
    final row = await _requireRawItem(itemId);
    final tagIds = await _readItemTagIds(itemId);
    if (tagIds.isEmpty) {
      return VaultCodec.toDomainItem(row, const <VaultTag>[]);
    }
    final tagRows =
        await (_db.select(_db.tags)
              ..where((t) => t.id.isIn(tagIds) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.normalizedName)]))
            .get();
    final tags = tagRows
        .map(
          (t) => VaultTag(
            id: t.id,
            name: t.name,
            createdAt: DateTime.fromMillisecondsSinceEpoch(t.createdAt),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(t.updatedAt),
          ),
        )
        .toList(growable: false);
    return VaultCodec.toDomainItem(row, tags);
  }

  Future<List<String>> _readItemTagIds(String itemId) async {
    final rows = await (_db.select(
      _db.vaultItemTags,
    )..where((t) => t.itemId.equals(itemId))).get();
    return rows.map((r) => r.tagId).toList(growable: false);
  }

  Future<List<String>> _filterExistingTagIds(List<String> tagIds) async {
    final distinct = tagIds.toSet().toList(growable: false);
    if (distinct.isEmpty) {
      return const <String>[];
    }
    final existing = await (_db.select(
      _db.tags,
    )..where((t) => t.id.isIn(distinct) & t.deletedAt.isNull())).get();
    return existing.map((e) => e.id).toList(growable: false);
  }

  Future<void> _replaceItemTags(
    String itemId,
    List<String> tagIds,
    int nowMs,
  ) async {
    await (_db.delete(
      _db.vaultItemTags,
    )..where((t) => t.itemId.equals(itemId))).go();
    if (tagIds.isEmpty) {
      return;
    }
    await _db.batch((batch) {
      batch.insertAll(
        _db.vaultItemTags,
        tagIds
            .map(
              (tagId) => VaultItemTagsCompanion.insert(
                itemId: itemId,
                tagId: tagId,
                createdAt: nowMs,
              ),
            )
            .toList(growable: false),
      );
    });
  }

  String _validateTitle(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw AppException(AppErrorCode.validationFailure, message: '标题不能为空');
    }
    if (trimmed.length > VaultConstants.maxTitleLength) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '标题不能超过 ${VaultConstants.maxTitleLength} 个字符',
      );
    }
    return trimmed;
  }
}
