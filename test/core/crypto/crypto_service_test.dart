import 'dart:convert';
import 'dart:typed_data';

import 'package:aster/core/crypto/crypto_models.dart';
import 'package:aster/core/crypto/crypto_service.dart';
import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sodium/sodium_sumo.dart';

void main() {
  late SodiumSumo sodium;
  late CryptoService crypto;

  setUpAll(() async {
    sodium = await SodiumSumoInit.init();
    crypto = CryptoService(sodium);
  });

  test('XChaCha20-Poly1305 加解密、篡改校验与 AAD 绑定', () {
    final key = crypto.generateSymmetricKey();
    addTearDown(key.dispose);

    final plaintext = Uint8List.fromList(utf8.encode('aster-secret-payload'));
    final aad = Uint8List.fromList(utf8.encode('record-123'));

    final encrypted = crypto.encryptAead(
      plaintext: plaintext,
      key: key,
      associatedData: aad,
    );

    final serialized = encrypted.toBase64();
    final restored = EncryptedPayload.fromBase64(serialized);

    final decrypted = crypto.decryptAead(
      payload: restored,
      key: key,
      associatedData: aad,
    );
    expect(decrypted, equals(plaintext));

    final tamperedBytes = restored.toBytes();
    tamperedBytes[tamperedBytes.length - 1] ^= 0xFF;
    expect(
      () => crypto.decryptAead(
        payload: EncryptedPayload.fromBytes(tamperedBytes),
        key: key,
        associatedData: aad,
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.cryptoFailure,
        ),
      ),
    );

    expect(
      () => crypto.decryptAead(
        payload: restored,
        key: key,
        associatedData: Uint8List.fromList(utf8.encode('other-record')),
      ),
      throwsA(isA<AppException>()),
    );
  });

  test('Argon2id 口令派生确定性、无偏随机整数与 BLAKE2b 内容指纹', () async {
    final fastParams = Argon2Params(
      opsLimit: sodium.crypto.pwhash.opsLimitMin,
      memLimit: sodium.crypto.pwhash.memLimitMin,
    );
    final salt = crypto.generateRandomBytes(CryptoConstants.saltLengthBytes);

    final key1 = await crypto.deriveKeyFromPassphrase(
      passphrase: 'Export#Passphrase1',
      salt: salt,
      params: fastParams,
    );
    final key2 = await crypto.deriveKeyFromPassphrase(
      passphrase: 'Export#Passphrase1',
      salt: salt,
      params: fastParams,
    );
    addTearDown(key1.dispose);
    addTearDown(key2.dispose);

    expect(key1.extractBytes(), equals(key2.extractBytes()));

    for (var i = 0; i < 20; i++) {
      final value = crypto.generateRandomInt(10);
      expect(value, inInclusiveRange(0, 9));
    }
    expect(
      () => crypto.generateRandomInt(0),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );

    final hashA = crypto.computeContentHash(
      Uint8List.fromList(utf8.encode('payload-a')),
    );
    final hashB = crypto.computeContentHash(
      Uint8List.fromList(utf8.encode('payload-b')),
    );
    expect(hashA.length, 64);
    expect(hashA, isNot(equals(hashB)));
  });

  test('Ed25519 分离签名验签与 X25519 双向会话密钥协商', () {
    final signPair = crypto.generateSigningKeyPair();
    addTearDown(signPair.dispose);

    final msg = Uint8List.fromList(utf8.encode('aster-sync-handshake'));
    final sig = crypto.signDetached(
      message: msg,
      secretKey: signPair.secretKey,
    );
    expect(
      crypto.verifyDetached(
        message: msg,
        signature: sig,
        publicKey: signPair.publicKey,
      ),
      isTrue,
    );
    expect(
      crypto.verifyDetached(
        message: Uint8List.fromList(utf8.encode('tampered')),
        signature: sig,
        publicKey: signPair.publicKey,
      ),
      isFalse,
    );

    final clientPair = crypto.generateKeyExchangePair();
    final serverPair = crypto.generateKeyExchangePair();
    addTearDown(clientPair.dispose);
    addTearDown(serverPair.dispose);

    final clientSession = crypto.deriveClientSessionKeys(
      clientKeyPair: clientPair,
      serverPublicKey: serverPair.publicKey,
    );
    final serverSession = crypto.deriveServerSessionKeys(
      serverKeyPair: serverPair,
      clientPublicKey: clientPair.publicKey,
    );
    addTearDown(clientSession.dispose);
    addTearDown(serverSession.dispose);

    expect(
      clientSession.tx.extractBytes(),
      equals(serverSession.rx.extractBytes()),
    );
    expect(
      clientSession.rx.extractBytes(),
      equals(serverSession.tx.extractBytes()),
    );
  });
}
