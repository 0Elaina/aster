import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/error/app_error_code.dart';
import '../../../core/error/app_exception.dart';
import '../domain/vault_constants.dart';
import '../domain/vault_content_hasher.dart';
import '../domain/vault_tag.dart';
import 'vault_codec.dart';

/// 标签仓储: 管理纯多标签生命周期、有效条目计数与删标签同步指纹一致性
class VaultTagRepository {
  VaultTagRepository({
    required this._db,
    required this._contentHasher,
    required this._deviceId,
    this._uuid = const Uuid(),
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  final AppDatabase _db;
  final VaultContentHasher _contentHasher;
  final String _deviceId;
  final Uuid _uuid;
  final DateTime Function() _now;

  /// 响应式监听所有未删除标签及各自关联的活跃条目数
  Stream<List<VaultTag>> watchTags() =>
      _tagsWithCountQuery().watch().map(_mapTagRows);

  /// 查询全部未删除标签(附活跃条目计数, 按名称升序)
  Future<List<VaultTag>> listTags() async =>
      _mapTagRows(await _tagsWithCountQuery().get());

  Selectable<QueryRow> _tagsWithCountQuery() {
    return _db.customSelect(
      '''
      SELECT t.id, t.name, t.created_at, t.updated_at,
             COUNT(vi.id) AS item_count
      FROM tags t
      LEFT JOIN vault_item_tags vit ON vit.tag_id = t.id
      LEFT JOIN vault_items vi
        ON vi.id = vit.item_id
       AND vi.deleted_at IS NULL
       AND vi.trashed_at IS NULL
      WHERE t.deleted_at IS NULL
      GROUP BY t.id
      ORDER BY t.normalized_name ASC
      ''',
      readsFrom: {_db.tags, _db.vaultItemTags, _db.vaultItems},
    );
  }

  List<VaultTag> _mapTagRows(List<QueryRow> rows) {
    return rows
        .map(
          (row) => VaultTag(
            id: row.read<String>('id'),
            name: row.read<String>('name'),
            itemCount: row.read<int>('item_count'),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('created_at'),
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('updated_at'),
            ),
          ),
        )
        .toList(growable: false);
  }

  /// 创建或复用同名标签(大小写不敏感); 优先返回活跃标签, 否则复活最近软删同名标签
  Future<VaultTag> createOrGetTag(String rawName) async {
    final name = _validateTagName(rawName);
    final normalized = VaultCodec.normalizeTagName(name);
    final nowMs = _now().millisecondsSinceEpoch;

    return _db.transaction(() async {
      final matches =
          await (_db.select(_db.tags)
                ..where((t) => t.normalizedName.equals(normalized))
                ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
              .get();

      for (final row in matches) {
        if (row.deletedAt == null) {
          return VaultTag(
            id: row.id,
            name: row.name,
            createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
          );
        }
      }

      if (matches.isNotEmpty) {
        final target = matches.first;
        await (_db.update(
          _db.tags,
        )..where((t) => t.id.equals(target.id))).write(
          TagsCompanion(
            name: Value(name),
            updatedAt: Value(nowMs),
            deletedAt: const Value(null),
          ),
        );
        return VaultTag(
          id: target.id,
          name: name,
          createdAt: DateTime.fromMillisecondsSinceEpoch(target.createdAt),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
        );
      }

      final id = _uuid.v4();
      await _db
          .into(_db.tags)
          .insert(
            TagsCompanion.insert(
              id: id,
              name: name,
              normalizedName: normalized,
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
      return VaultTag(
        id: id,
        name: name,
        createdAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
      );
    });
  }

  /// 重命名标签并校验活跃重名冲突
  Future<void> renameTag(String tagId, String rawName) async {
    final name = _validateTagName(rawName);
    final normalized = VaultCodec.normalizeTagName(name);
    final nowMs = _now().millisecondsSinceEpoch;

    await _db.transaction(() async {
      final current =
          await (_db.select(_db.tags)
                ..where((t) => t.id.equals(tagId) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (current == null) {
        throw AppException(AppErrorCode.notFound, message: '标签不存在');
      }

      final conflicts =
          await (_db.select(_db.tags)..where(
                (t) =>
                    t.normalizedName.equals(normalized) &
                    t.deletedAt.isNull() &
                    t.id.equals(tagId).not(),
              ))
              .get();
      if (conflicts.isNotEmpty) {
        throw AppException(
          AppErrorCode.validationFailure,
          message: '标签 "$name" 已存在',
        );
      }

      await (_db.update(_db.tags)..where((t) => t.id.equals(tagId))).write(
        TagsCompanion(
          name: Value(name),
          normalizedName: Value(normalized),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  /// 删除标签: 软删标签、解除绑定并批量刷新全部关联条目(含回收站)的内容指纹与版本号
  Future<void> deleteTag(String tagId) async {
    final nowMs = _now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final affectedBindings = await (_db.select(
        _db.vaultItemTags,
      )..where((t) => t.tagId.equals(tagId))).get();
      final affectedItemIds = affectedBindings
          .map((b) => b.itemId)
          .toSet()
          .toList(growable: false);

      await (_db.delete(
        _db.vaultItemTags,
      )..where((t) => t.tagId.equals(tagId))).go();
      await (_db.update(_db.tags)..where((t) => t.id.equals(tagId))).write(
        TagsCompanion(updatedAt: Value(nowMs), deletedAt: Value(nowMs)),
      );

      if (affectedItemIds.isEmpty) {
        return;
      }

      final affectedItems = await (_db.select(
        _db.vaultItems,
      )..where((t) => t.id.isIn(affectedItemIds) & t.deletedAt.isNull())).get();
      if (affectedItems.isEmpty) {
        return;
      }

      final remainingBindings = await (_db.select(
        _db.vaultItemTags,
      )..where((t) => t.itemId.isIn(affectedItemIds))).get();
      final remainingByItem = <String, List<String>>{};
      for (final binding in remainingBindings) {
        remainingByItem
            .putIfAbsent(binding.itemId, () => <String>[])
            .add(binding.tagId);
      }

      await _db.batch((batch) {
        for (final item in affectedItems) {
          final nextHash = VaultCodec.computeRowHash(
            _contentHasher,
            item,
            tagIds: remainingByItem[item.id] ?? const <String>[],
          );
          batch.update(
            _db.vaultItems,
            VaultItemsCompanion(
              revision: Value(item.revision + 1),
              contentHash: Value(nextHash),
              updatedByDeviceId: Value(_deviceId),
              updatedAt: Value(nowMs),
            ),
            where: (t) => t.id.equals(item.id),
          );
        }
      });
    });
  }

  String _validateTagName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw AppException(AppErrorCode.validationFailure, message: '标签名称不能为空');
    }
    if (trimmed.length > VaultConstants.maxTagNameLength) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '标签名称不能超过 ${VaultConstants.maxTagNameLength} 个字符',
      );
    }
    return trimmed;
  }
}
