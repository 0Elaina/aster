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
    final key = crypto.generateVaultKey();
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

    // 篡改密文字节应触发认证失败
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

    // 关联数据不匹配应触发认证失败
    expect(
      () => crypto.decryptAead(
        payload: restored,
        key: key,
        associatedData: Uint8List.fromList(utf8.encode('other-record')),
      ),
      throwsA(isA<AppException>()),
    );
  });

  test('两层信封密钥包裹、解包、错密码拦截与无损改主密码', () async {
    final fastParams = Argon2Params(
      opsLimit: sodium.crypto.pwhash.opsLimitMin,
      memLimit: sodium.crypto.pwhash.memLimitMin,
    );

    final originalDek = crypto.generateVaultKey();
    addTearDown(originalDek.dispose);

    final wrapped = await crypto.wrapVaultKey(
      vaultKey: originalDek,
      masterPassword: 'Master#Password1',
      kdfParams: fastParams,
    );

    // 序列化往返
    final restoredWrapped = WrappedVaultKey.fromJson(wrapped.toJson());

    // 正确主密码可解出一致 DEK
    final unwrappedDek = await crypto.unwrapVaultKey(
      wrapped: restoredWrapped,
      masterPassword: 'Master#Password1',
    );
    addTearDown(unwrappedDek.dispose);
    expect(crypto.toHexKey(unwrappedDek), equals(crypto.toHexKey(originalDek)));
    expect(crypto.toHexKey(unwrappedDek).length, 64);

    // 错误主密码返回 invalidCredential
    await expectLater(
      crypto.unwrapVaultKey(
        wrapped: restoredWrapped,
        masterPassword: 'Wrong#Password',
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.invalidCredential,
        ),
      ),
    );

    // 仅重包 DEK 即可完成主密码变更, 底层 DEK 保持不变
    final rewrapped = await crypto.wrapVaultKey(
      vaultKey: unwrappedDek,
      masterPassword: 'NewMaster#Password2',
      kdfParams: fastParams,
    );
    final dekAfterChange = await crypto.unwrapVaultKey(
      wrapped: rewrapped,
      masterPassword: 'NewMaster#Password2',
    );
    addTearDown(dekAfterChange.dispose);
    expect(
      crypto.toHexKey(dekAfterChange),
      equals(crypto.toHexKey(originalDek)),
    );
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
      crypto.toHexKey(clientSession.tx),
      equals(crypto.toHexKey(serverSession.rx)),
    );
    expect(
      crypto.toHexKey(clientSession.rx),
      equals(crypto.toHexKey(serverSession.tx)),
    );
  });
}
