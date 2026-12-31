import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_password_history_entry.freezed.dart';

/// 密码修改历史领域模型
@freezed
abstract class VaultPasswordHistoryEntry with _$VaultPasswordHistoryEntry {
  const factory VaultPasswordHistoryEntry({
    required String id,
    required String itemId,
    required String password,
    required DateTime changedAt,
    required String source,
  }) = _VaultPasswordHistoryEntry;
}
