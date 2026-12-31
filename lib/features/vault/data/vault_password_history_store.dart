import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/vault_constants.dart';
import '../domain/vault_password_history_entry.dart';

/// 密码修改历史存储辅助类(供条目编辑与历史恢复共用)
class VaultPasswordHistoryStore {
  const VaultPasswordHistoryStore({
    required this._db,
    this._uuid = const Uuid(),
  });

  final AppDatabase _db;
  final Uuid _uuid;

  /// 响应式监听单条密码的历史变更列表(最新在前)
  Stream<List<VaultPasswordHistoryEntry>> watchByItem(String itemId) {
    final query = _db.select(_db.vaultPasswordHistories)
      ..where((t) => t.itemId.equals(itemId))
      ..orderBy([(t) => OrderingTerm.desc(t.changedAt)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => VaultPasswordHistoryEntry(
              id: row.id,
              itemId: row.itemId,
              password: row.password,
              changedAt: DateTime.fromMillisecondsSinceEpoch(row.changedAt),
              source: row.source,
            ),
          )
          .toList(growable: false),
    );
  }

  /// 查询指定条目下的单条历史记录
  Future<VaultPasswordHistoryRow?> findEntry({
    required String itemId,
    required String historyId,
  }) {
    return (_db.select(_db.vaultPasswordHistories)
          ..where((t) => t.id.equals(historyId) & t.itemId.equals(itemId)))
        .getSingleOrNull();
  }

  /// 追加一条历史密码并按单条上限裁剪最旧记录
  Future<void> archivePassword({
    required String itemId,
    required String oldPassword,
    required int changedAtMs,
    required String source,
  }) async {
    await _db
        .into(_db.vaultPasswordHistories)
        .insert(
          VaultPasswordHistoriesCompanion.insert(
            id: _uuid.v4(),
            itemId: itemId,
            password: oldPassword,
            changedAt: changedAtMs,
            source: Value(source),
          ),
        );

    final allHistory =
        await (_db.select(_db.vaultPasswordHistories)
              ..where((t) => t.itemId.equals(itemId))
              ..orderBy([(t) => OrderingTerm.desc(t.changedAt)]))
            .get();
    if (allHistory.length > VaultConstants.maxPasswordHistoryPerItem) {
      final staleIds = allHistory
          .skip(VaultConstants.maxPasswordHistoryPerItem)
          .map((e) => e.id)
          .toList(growable: false);
      await (_db.delete(
        _db.vaultPasswordHistories,
      )..where((t) => t.id.isIn(staleIds))).go();
    }
  }

  /// 清空指定条目的全部密码历史(彻底删除转墓碑时调用)
  Future<void> deleteByItem(String itemId) {
    return (_db.delete(
      _db.vaultPasswordHistories,
    )..where((t) => t.itemId.equals(itemId))).go();
  }
}
