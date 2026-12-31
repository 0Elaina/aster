import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_tag.freezed.dart';

/// 密码库标签领域模型
@freezed
abstract class VaultTag with _$VaultTag {
  const factory VaultTag({
    required String id,
    required String name,
    @Default(0) int itemCount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _VaultTag;
}
