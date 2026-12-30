import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:sodium/sodium_sumo.dart';

import '../crypto/crypto_service.dart';
import '../error/app_error_code.dart';
import '../error/app_exception.dart';

/// 系统安全凭据存储键名常量
abstract final class BiometricStorageKeys {
  static const String vaultDekKey = 'aster_vault_dek_v1';
}

/// 生物识别与系统安全存储密钥保管底座
///
/// 仅托管随机 256-bit 库密钥(DEK), 绝不向系统持久化用户主密码;
/// Android 严格仅允许已录入生物特征(biometricOnly: true), 不接受退回锁屏 PIN/图案;
/// Windows 保持 Windows Hello 原生平台认证语义
class BiometricKeyStore {
  BiometricKeyStore({
    required this._cryptoService,
    LocalAuthentication? localAuth,
    FlutterSecureStorage? secureStorage,
    bool? isAndroidOverride,
  }) : _localAuth = localAuth ?? LocalAuthentication(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _isAndroid = isAndroidOverride ?? (!kIsWeb && Platform.isAndroid);

  final CryptoService _cryptoService;
  final LocalAuthentication _localAuth;
  final FlutterSecureStorage _secureStorage;
  final bool _isAndroid;

  /// 检测当前设备是否支持并已启用可用的本地生物识别/Hello 解锁
  Future<bool> isAvailable() async {
    try {
      if (_isAndroid) {
        final canCheck = await _localAuth.canCheckBiometrics;
        if (!canCheck) {
          return false;
        }
        final enrolled = await _localAuth.getAvailableBiometrics();
        return enrolled.isNotEmpty;
      }
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck || isSupported;
    } catch (_) {
      return false;
    }
  }

  /// 是否已在系统凭据库中托管 DEK
  Future<bool> hasSavedVaultKey() async {
    try {
      return await _secureStorage.containsKey(
        key: BiometricStorageKeys.vaultDekKey,
      );
    } catch (e, st) {
      throw AppException(
        AppErrorCode.storageFailure,
        message: '检查系统安全存储状态失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 将 256-bit DEK 存入系统凭据保护区(Android Keystore / Windows Credential Manager)
  Future<void> saveVaultKey(SecureKey vaultKey) async {
    try {
      final encoded = vaultKey.runUnlockedSync(base64Encode);
      await _secureStorage.write(
        key: BiometricStorageKeys.vaultDekKey,
        value: encoded,
      );
    } catch (e, st) {
      throw AppException(
        AppErrorCode.storageFailure,
        message: '保存生物识别密钥失败',
        cause: e,
        stackTrace: st,
      );
    }
  }

  /// 触发本地生物识别/Windows Hello 认证, 通过后读取托管 DEK
  Future<SecureKey?> authenticateAndReadVaultKey({
    String localizedReason = '验证身份以解锁 Aster 密码库',
  }) async {
    final bool authenticated;
    try {
      authenticated = await _localAuth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: _isAndroid,
        persistAcrossBackgrounding: true,
      );
    } catch (e, st) {
      throw AppException(
        AppErrorCode.invalidCredential,
        message: '本地身份验证不可用或已被中断',
        cause: e,
        stackTrace: st,
      );
    }

    if (!authenticated) {
      throw AppException(AppErrorCode.invalidCredential, message: '身份验证未通过');
    }

    Uint8List? rawBytes;
    try {
      final encoded = await _secureStorage.read(
        key: BiometricStorageKeys.vaultDekKey,
      );
      if (encoded == null || encoded.isEmpty) {
        return null;
      }
      rawBytes = base64Decode(encoded);
      return _cryptoService.importSecureKey(rawBytes);
    } on FormatException catch (e, st) {
      throw AppException(
        AppErrorCode.invalidFormat,
        message: '系统安全存储中的密钥数据已损坏',
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AppException(
        AppErrorCode.storageFailure,
        message: '读取生物识别密钥失败',
        cause: e,
        stackTrace: st,
      );
    } finally {
      if (rawBytes != null) {
        rawBytes.fillRange(0, rawBytes.length, 0);
      }
    }
  }

  /// 清除系统安全存储中的托管 DEK
  Future<void> clearSavedVaultKey() async {
    try {
      await _secureStorage.delete(key: BiometricStorageKeys.vaultDekKey);
    } catch (e, st) {
      throw AppException(
        AppErrorCode.storageFailure,
        message: '清除生物识别密钥失败',
        cause: e,
        stackTrace: st,
      );
    }
  }
}

/// 全局生物识别密钥保管提供者
final biometricKeyStoreProvider = Provider<BiometricKeyStore>((ref) {
  return BiometricKeyStore(cryptoService: ref.watch(cryptoServiceProvider));
});
