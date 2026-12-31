import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_custom_field.freezed.dart';
part 'vault_custom_field.g.dart';

/// 自定义字段展示类型
enum VaultCustomFieldKind {
  /// 普通文本(如安全问题、备用邮箱、账号 ID)
  text,

  /// 隐藏遮罩(如恢复码、PIN、Access Token)
  hidden,
}

/// 密码条目的结构化自定义字段
@freezed
abstract class VaultCustomField with _$VaultCustomField {
  const factory VaultCustomField({
    required String id,
    required String label,
    required String value,
    @Default(VaultCustomFieldKind.text) VaultCustomFieldKind kind,
  }) = _VaultCustomField;

  factory VaultCustomField.fromJson(Map<String, Object?> json) =>
      _$VaultCustomFieldFromJson(json);
}
