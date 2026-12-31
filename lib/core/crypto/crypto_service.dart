import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sodium/sodium_sumo.dart';

import '../error/app_error_code.dart';
import '../error/app_exception.dart';
import 'crypto_models.dart';

/// 基于 libsodium 的底层密码学原语服务
///
/// 负责密码学安全随机源、离机端到端 AEAD 加解密(XChaCha20-Poly1305)、
/// 离机导出包口令派生(Argon2id)、Ed25519 设备签名与 X25519 会话密钥协商
class CryptoService {
  const CryptoService(this._sodium);

  final SodiumSumo _sodium;

  /// 生成指定长度的密码学安全随机字节
  Uint8List generateRandomBytes(int length) => _sodium.randombytes.buf(length);

  /// 生成 [0, upperBound) 区间内的无偏密码学安全随机整数
  int generateRandomInt(int upperBound) {
    if (upperBound <= 0) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '随机数上界必须大于 0',
      );
    }
    return _sodium.randombytes.uniform(upperBound);
  }

  /// 计算指定字节的 BLAKE2b 十六进制摘要(用于同步内容指纹与变更比对)
  String computeContentHash(Uint8List data) {
    final digest = _sodium.crypto.genericHash(
      message: data,
      outLen: CryptoConstants.keyLengthBytes,
    );
    final buffer = StringBuffer();
    for (final byte in digest) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  /// 生成高熵 256-bit 对称密钥
  SecureKey generateSymmetricKey() =>
      _sodium.secureRandom(CryptoConstants.keyLengthBytes);

  /// 从字节数组创建受 libsodium 管理的敏感密钥副本
  SecureKey importSecureKey(Uint8List bytes) => _sodium.secureCopy(bytes);

  /// 在后台 Isolate 执行 Argon2id13 密钥派生, 避免阻塞 UI 渲染
  Future<SecureKey> deriveKeyFromPassphrase({
    required String passphrase,
    required Uint8List salt,
    Argon2Params params = const Argon2Params.interactive(),
  }) async {
    if (salt.length != _sodium.crypto.pwhash.saltBytes) {
      throw AppException(AppErrorCode.invalidFormat, message: '密钥派生盐值长度无效');
    }

    final saltCopy = Uint8List.fromList(salt);
    final opsLimit = params.opsLimit;
    final memLimit = params.memLimit;

    try {
      final transferrableKey = await Isolate.run(() async {
        final isoSodium = await SodiumSumoInit.init();
        final passwordBytes = Int8List.fromList(utf8.encode(passphrase));
        SecureKey? derived;
        try {
          derived = isoSodium.crypto.pwhash(
            outLen: CryptoConstants.keyLengthBytes,
            password: passwordBytes,
            salt: saltCopy,
            opsLimit: opsLimit,
            memLimit: memLimit,
            alg: CryptoPwhashAlgorithm.argon2id13,
          );
          return isoSodium.createTransferrableSecureKey(derived);
        } finally {
          passwordBytes.fillRange(0, passwordBytes.length, 0);
          derived?.dispose();
        }
      });

      return _sodium.materializeTransferrableSecureKey(transferrableKey);
    } on AppException {
      rethrow;
    } catch (e, st) {
      throw AppException(
        AppErrorCode.cryptoFailure,
        message: '口令密钥派生失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 使用 XChaCha20-Poly1305 对称认证加密, 每次自动生成随机 24 字节 nonce
  EncryptedPayload encryptAead({
    required Uint8List plaintext,
    required SecureKey key,
    Uint8List? associatedData,
  }) {
    try {
      final nonce = _sodium.randombytes.buf(
        _sodium.crypto.aeadXChaCha20Poly1305IETF.nonceBytes,
      );
      final cipherText = _sodium.crypto.aeadXChaCha20Poly1305IETF.encrypt(
        message: plaintext,
        nonce: nonce,
        key: key,
        additionalData: associatedData,
      );
      return EncryptedPayload(nonce: nonce, cipherText: cipherText);
    } catch (e, st) {
      throw AppException(
        AppErrorCode.cryptoFailure,
        message: '数据加密失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 使用 XChaCha20-Poly1305 校验并解密密文载荷
  Uint8List decryptAead({
    required EncryptedPayload payload,
    required SecureKey key,
    Uint8List? associatedData,
  }) {
    try {
      return _sodium.crypto.aeadXChaCha20Poly1305IETF.decrypt(
        cipherText: payload.cipherText,
        nonce: payload.nonce,
        key: key,
        additionalData: associatedData,
      );
    } catch (e, st) {
      throw AppException(
        AppErrorCode.cryptoFailure,
        message: '数据解密或完整性校验失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 生成 Ed25519 设备身份签名密钥对
  KeyPair generateSigningKeyPair() => _sodium.crypto.sign.keyPair();

  /// 对消息生成 Ed25519 分离签名
  Uint8List signDetached({
    required Uint8List message,
    required SecureKey secretKey,
  }) => _sodium.crypto.sign.detached(message: message, secretKey: secretKey);

  /// 校验 Ed25519 分离签名
  bool verifyDetached({
    required Uint8List message,
    required Uint8List signature,
    required Uint8List publicKey,
  }) => _sodium.crypto.sign.verifyDetached(
    message: message,
    signature: signature,
    publicKey: publicKey,
  );

  /// 生成 X25519 密钥协商密钥对(用于局域网配对会话)
  KeyPair generateKeyExchangePair() => _sodium.crypto.kx.keyPair();

  /// 作为发起端(客户端)计算双向会话密钥(rx/tx)
  SessionKeys deriveClientSessionKeys({
    required KeyPair clientKeyPair,
    required Uint8List serverPublicKey,
  }) => _sodium.crypto.kx.clientSessionKeys(
    clientPublicKey: clientKeyPair.publicKey,
    clientSecretKey: clientKeyPair.secretKey,
    serverPublicKey: serverPublicKey,
  );

  /// 作为响应端(服务端)计算双向会话密钥(rx/tx)
  SessionKeys deriveServerSessionKeys({
    required KeyPair serverKeyPair,
    required Uint8List clientPublicKey,
  }) => _sodium.crypto.kx.serverSessionKeys(
    serverPublicKey: serverKeyPair.publicKey,
    serverSecretKey: serverKeyPair.secretKey,
    clientPublicKey: clientPublicKey,
  );
}

/// 全局 SodiumSumo 原生实例提供者, 在启动入口初始化并注入
final sodiumProvider = Provider<SodiumSumo>((ref) {
  throw UnimplementedError('sodiumProvider 必须在应用启动时通过 override 注入');
});

/// 全局密码学原语服务提供者
final cryptoServiceProvider = Provider<CryptoService>((ref) {
  return CryptoService(ref.watch(sodiumProvider));
});
