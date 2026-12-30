import 'dart:convert';
import 'dart:typed_data';

import '../error/app_error_code.dart';
import '../error/app_exception.dart';

/// 密码学算法与参数常量
abstract final class CryptoConstants {
  static const int keyLengthBytes = 32;
  static const int saltLengthBytes = 16;
  static const int xChaChaNonceLengthBytes = 24;
  static const int xChaChaMacLengthBytes = 16;

  /// Argon2id13 默认档位(libsodium INTERACTIVE: 64 MiB 内存, 2 轮迭代)
  static const int defaultArgon2OpsLimit = 2;
  static const int defaultArgon2MemLimit = 64 * 1024 * 1024;

  /// 包裹主库密钥时的关联数据域隔离标识
  static const String vaultKeyWrapAad = 'aster.vault.dek.v1';
}

/// Argon2id 密钥派生参数
class Argon2Params {
  const Argon2Params({required this.opsLimit, required this.memLimit});

  const Argon2Params.interactive()
    : opsLimit = CryptoConstants.defaultArgon2OpsLimit,
      memLimit = CryptoConstants.defaultArgon2MemLimit;

  factory Argon2Params.fromJson(Map<String, Object?> json) {
    final opsLimit = json['opsLimit'];
    final memLimit = json['memLimit'];
    if (opsLimit is! int ||
        memLimit is! int ||
        opsLimit <= 0 ||
        memLimit <= 0) {
      throw AppException(AppErrorCode.invalidFormat, message: '密钥派生参数格式无效');
    }
    return Argon2Params(opsLimit: opsLimit, memLimit: memLimit);
  }

  final int opsLimit;
  final int memLimit;

  Map<String, Object?> toJson() => {'opsLimit': opsLimit, 'memLimit': memLimit};
}

/// XChaCha20-Poly1305 认证加密密文载荷
class EncryptedPayload {
  const EncryptedPayload({required this.nonce, required this.cipherText});

  factory EncryptedPayload.fromBytes(Uint8List bytes) {
    const minLength =
        CryptoConstants.xChaChaNonceLengthBytes +
        CryptoConstants.xChaChaMacLengthBytes;
    if (bytes.length < minLength) {
      throw AppException(AppErrorCode.invalidFormat, message: '密文载荷长度无效或已截断');
    }
    return EncryptedPayload(
      nonce: Uint8List.sublistView(
        bytes,
        0,
        CryptoConstants.xChaChaNonceLengthBytes,
      ),
      cipherText: Uint8List.sublistView(
        bytes,
        CryptoConstants.xChaChaNonceLengthBytes,
      ),
    );
  }

  factory EncryptedPayload.fromBase64(String encoded) {
    try {
      return EncryptedPayload.fromBytes(base64Decode(encoded));
    } on FormatException catch (e, st) {
      throw AppException(
        AppErrorCode.invalidFormat,
        message: '密文 Base64 解码失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  final Uint8List nonce;
  final Uint8List cipherText;

  /// 拼接为 [24 字节 nonce][密文 + 16 字节认证标签] 二进制格式
  Uint8List toBytes() {
    final result = Uint8List(nonce.length + cipherText.length)
      ..setRange(0, nonce.length, nonce)
      ..setRange(nonce.length, nonce.length + cipherText.length, cipherText);
    return result;
  }

  String toBase64() => base64Encode(toBytes());
}

/// 经主密码派生 KEK 加密包裹后的密码库主密钥(DEK)信封
class WrappedVaultKey {
  const WrappedVaultKey({
    required this.salt,
    required this.kdfParams,
    required this.encryptedDek,
  });

  factory WrappedVaultKey.fromJson(Map<String, Object?> json) {
    final saltStr = json['salt'];
    final kdfRaw = json['kdfParams'];
    final dekStr = json['encryptedDek'];
    if (saltStr is! String ||
        kdfRaw is! Map<String, Object?> ||
        dekStr is! String) {
      throw AppException(AppErrorCode.invalidFormat, message: '密钥信封数据结构无效');
    }
    try {
      final salt = base64Decode(saltStr);
      if (salt.length != CryptoConstants.saltLengthBytes) {
        throw AppException(AppErrorCode.invalidFormat, message: '密钥信封盐值长度无效');
      }
      return WrappedVaultKey(
        salt: salt,
        kdfParams: Argon2Params.fromJson(kdfRaw),
        encryptedDek: EncryptedPayload.fromBase64(dekStr),
      );
    } on FormatException catch (e, st) {
      throw AppException(
        AppErrorCode.invalidFormat,
        message: '密钥信封 Base64 解码失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  final Uint8List salt;
  final Argon2Params kdfParams;
  final EncryptedPayload encryptedDek;

  Map<String, Object?> toJson() => {
    'salt': base64Encode(salt),
    'kdfParams': kdfParams.toJson(),
    'encryptedDek': encryptedDek.toBase64(),
  };
}
