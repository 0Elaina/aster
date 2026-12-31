// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_custom_field.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultCustomField _$VaultCustomFieldFromJson(Map<String, dynamic> json) =>
    _VaultCustomField(
      id: json['id'] as String,
      label: json['label'] as String,
      value: json['value'] as String,
      kind:
          $enumDecodeNullable(_$VaultCustomFieldKindEnumMap, json['kind']) ??
          VaultCustomFieldKind.text,
    );

Map<String, dynamic> _$VaultCustomFieldToJson(_VaultCustomField instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'value': instance.value,
      'kind': _$VaultCustomFieldKindEnumMap[instance.kind]!,
    };

const _$VaultCustomFieldKindEnumMap = {
  VaultCustomFieldKind.text: 'text',
  VaultCustomFieldKind.hidden: 'hidden',
};
