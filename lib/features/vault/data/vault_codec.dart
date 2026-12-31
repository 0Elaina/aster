import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/vault_content_hasher.dart';
import '../domain/vault_custom_field.dart';
import '../domain/vault_item.dart';
import '../domain/vault_tag.dart';

/// 密码库数据表行与领域模型之间的编解码、规范化与指纹辅助工具
abstract final class VaultCodec {
  /// 规范化标签名称用于大小写不敏感去重
  static String normalizeTagName(String raw) => raw.trim().toLowerCase();

  /// 清理网址列表: 去除首尾空白、过滤空项并保序去重
  static List<String> sanitizeUrls(List<String> urls) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in urls) {
      final trimmed = raw.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        result.add(trimmed);
      }
    }
    return result;
  }

  /// 清理自定义字段: 保留字段值原文不裁剪空白, 仅过滤名称与原始值均为空的占位行并补全缺失 ID
  static List<VaultCustomField> sanitizeCustomFields(
    List<VaultCustomField> fields, {
    Uuid uuid = const Uuid(),
  }) {
    final result = <VaultCustomField>[];
    for (final field in fields) {
      final label = field.label.trim();
      final value = field.value;
      if (label.isEmpty && value.isEmpty) {
        continue;
      }
      result.add(
        VaultCustomField(
          id: field.id.trim().isEmpty ? uuid.v4() : field.id.trim(),
          label: label.isEmpty ? '未命名字段' : label,
          value: value,
          kind: field.kind,
        ),
      );
    }
    return result;
  }

  static String encodeUrls(List<String> urls) => jsonEncode(urls);

  static List<String> decodeUrls(String raw) {
    if (raw.isEmpty) {
      return const <String>[];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const <String>[];
    }
    return decoded.whereType<String>().toList(growable: false);
  }

  static String encodeCustomFields(List<VaultCustomField> fields) =>
      jsonEncode(fields.map((f) => f.toJson()).toList(growable: false));

  static List<VaultCustomField> decodeCustomFields(String raw) {
    if (raw.isEmpty) {
      return const <VaultCustomField>[];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const <VaultCustomField>[];
    }
    return decoded
        .whereType<Map<String, Object?>>()
        .map(VaultCustomField.fromJson)
        .toList(growable: false);
  }

  /// 基于既有数据库行与局部覆写字段计算规范内容指纹
  static String computeRowHash(
    VaultContentHasher hasher,
    VaultItemRow row, {
    required List<String> tagIds,
    String? password,
    bool? isFavorite,
    int? trashedAtMs,
    bool overrideTrashedAt = false,
  }) {
    return hasher.compute(
      itemType: row.itemType,
      title: row.title,
      username: row.username,
      password: password ?? row.password,
      urls: decodeUrls(row.urlsJson),
      notes: row.notes,
      customFields: decodeCustomFields(row.customFieldsJson),
      tagIds: tagIds,
      isFavorite: isFavorite ?? row.isFavorite,
      trashedAtMs: overrideTrashedAt
          ? trashedAtMs
          : (trashedAtMs ?? row.trashedAt),
      deletedAtMs: row.deletedAt,
    );
  }

  /// 将数据库条目行与已关联标签装配为领域对象
  static VaultItem toDomainItem(VaultItemRow row, List<VaultTag> tags) {
    return VaultItem(
      id: row.id,
      itemType: row.itemType,
      title: row.title,
      username: row.username,
      password: row.password,
      urls: decodeUrls(row.urlsJson),
      notes: row.notes,
      customFields: decodeCustomFields(row.customFieldsJson),
      tags: tags,
      isFavorite: row.isFavorite,
      revision: row.revision,
      contentHash: row.contentHash,
      updatedByDeviceId: row.updatedByDeviceId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
      trashedAt: row.trashedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.trashedAt!),
    );
  }
}
