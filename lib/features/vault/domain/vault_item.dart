import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_constants.dart';
import 'vault_custom_field.dart';
import 'vault_tag.dart';

part 'vault_item.freezed.dart';

/// 密码库浏览分区
enum VaultSection { all, favorites, trash }

/// 密码条目完整领域模型
@freezed
abstract class VaultItem with _$VaultItem {
  const VaultItem._();

  const factory VaultItem({
    required String id,
    @Default(VaultItemTypes.login) String itemType,
    required String title,
    @Default('') String username,
    @Default('') String password,
    @Default(<String>[]) List<String> urls,
    @Default('') String notes,
    @Default(<VaultCustomField>[]) List<VaultCustomField> customFields,
    @Default(<VaultTag>[]) List<VaultTag> tags,
    @Default(false) bool isFavorite,
    @Default(1) int revision,
    required String contentHash,
    required String updatedByDeviceId,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? trashedAt,
  }) = _VaultItem;

  bool get isTrashed => trashedAt != null;

  /// 主网址(供列表卡片副标题展示)
  String? get primaryUrl => urls.isEmpty ? null : urls.first;
}

/// 新建或编辑密码条目的输入载荷
@freezed
abstract class VaultItemDraft with _$VaultItemDraft {
  const factory VaultItemDraft({
    @Default(VaultItemTypes.login) String itemType,
    required String title,
    @Default('') String username,
    @Default('') String password,
    @Default(<String>[]) List<String> urls,
    @Default('') String notes,
    @Default(<VaultCustomField>[]) List<VaultCustomField> customFields,
    @Default(<String>[]) List<String> tagIds,
    @Default(false) bool isFavorite,
  }) = _VaultItemDraft;
}

/// 密码库筛选与检索条件
@freezed
abstract class VaultFilter with _$VaultFilter {
  const factory VaultFilter({
    @Default(VaultSection.all) VaultSection section,
    String? tagId,
    @Default('') String query,
  }) = _VaultFilter;
}
