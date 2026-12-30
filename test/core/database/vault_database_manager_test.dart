import 'dart:convert';
import 'dart:io';

import 'package:aster/core/crypto/crypto_service.dart';
import 'package:aster/core/database/vault_database_manager.dart';
import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sodium/sodium_sumo.dart';

void main() {
  late SodiumSumo sodium;
  late CryptoService crypto;
  late Directory tempDir;

  setUpAll(() async {
    sodium = await SodiumSumoInit.init();
    crypto = CryptoService(sodium);
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('aster_db_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('未解锁时访问数据库抛出 vaultLocked', () {
    final manager = VaultDatabaseManager(cryptoService: crypto);
    expect(manager.isOpen, isFalse);
    expect(
      () => manager.requireDatabase,
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.vaultLocked,
        ),
      ),
    );
  });

  test(
    '默认后台 isolate 下 sqlite3mc 整库加密落盘、错密钥返回 invalidCredential、正确密钥重开可读',
    () async {
      final dbPath = p.join(tempDir.path, 'vault', 'aster.sqlite');
      final dek = crypto.generateVaultKey();
      final wrongDek = crypto.generateVaultKey();
      addTearDown(dek.dispose);
      addTearDown(wrongDek.dispose);

      final manager = VaultDatabaseManager(cryptoService: crypto);
      addTearDown(manager.close);

      // 1. 使用默认后台 isolate 创建并写入标记数据
      final db = await manager.open(filePath: dbPath, vaultKey: dek);
      expect(db, isNotNull);
      expect(manager.isOpen, isTrue);
      const sentinelValue = 'aster_top_secret_sentinel_9f8a7b';
      await db!.writeMeta('vault_id', sentinelValue);
      expect(await db.readMeta('vault_id'), sentinelValue);

      await manager.close();
      expect(manager.isOpen, isFalse);

      // 2. 验证磁盘文件确实已全盘加密, 无明文 SQLite 头与明文内容
      final rawBytes = await File(dbPath).readAsBytes();
      expect(rawBytes.length, greaterThan(0));
      final headerText = utf8.decode(
        rawBytes.sublist(0, 16),
        allowMalformed: true,
      );
      expect(headerText, isNot(startsWith('SQLite format 3')));
      final fullText = latin1.decode(rawBytes);
      expect(fullText, isNot(contains(sentinelValue)));
      expect(fullText, isNot(contains('app_meta')));

      // 3. 默认后台 isolate 路径下错密钥应正确拆包 DriftRemoteException 并返回 invalidCredential
      await expectLater(
        manager.open(filePath: dbPath, vaultKey: wrongDek),
        throwsA(
          isA<AppException>().having(
            (e) => e.errorCode,
            'errorCode',
            AppErrorCode.invalidCredential,
          ),
        ),
      );
      expect(manager.isOpen, isFalse);

      // 4. 正确密钥可重新在默认后台 isolate 打开并读出原数据
      final reopened = await manager.open(filePath: dbPath, vaultKey: dek);
      expect(reopened, isNotNull);
      expect(await reopened!.readMeta('vault_id'), sentinelValue);
      await manager.close();
    },
  );
}
