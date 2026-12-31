import 'dart:convert';
import 'dart:typed_data';

import '../../../core/crypto/crypto_service.dart';
import 'vault_custom_field.dart';

/// 密码条目规范内容指纹计算器(供跨端同步检测单方变更与双端并发冲突)
class VaultContentHasher {
  const VaultContentHasher(this._cryptoService);

  final CryptoService _cryptoService;

  /// 基于规范化后的条目内容与有序标签集合计算 64 位十六进制 BLAKE2b 指纹
  String compute({
    required String itemType,
    required String title,
    required String username,
    required String password,
    required List<String> urls,
    required String notes,
    required List<VaultCustomField> customFields,
    required List<String> tagIds,
    required bool isFavorite,
    required int? trashedAtMs,
    required int? deletedAtMs,
  }) {
    final sortedTagIds = List<String>.from(tagIds)..sort();
    final canonical = <String, Object?>{
      'itemType': itemType,
      'title': title,
      'username': username,
      'password': password,
      'urls': urls,
      'notes': notes,
      'customFields': customFields.map((f) => f.toJson()).toList(),
      'tagIds': sortedTagIds,
      'isFavorite': isFavorite,
      'trashedAt': trashedAtMs,
      'deletedAt': deletedAtMs,
    };
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(canonical)));
    return _cryptoService.computeContentHash(bytes);
  }
}
