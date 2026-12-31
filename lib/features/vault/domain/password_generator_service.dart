import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/error/app_error_code.dart';
import '../../../core/error/app_exception.dart';
import 'password_generator_config.dart';

/// 基于 libsodium 密码学安全随机源的自定义密码生成与强度参考评估服务
class PasswordGeneratorService {
  const PasswordGeneratorService(this._cryptoService);

  final CryptoService _cryptoService;

  /// 计算当前规则下实际生效的去重字符总数(规则无效时返回 0)
  int resolveEffectivePoolSize(PasswordGeneratorConfig config) {
    try {
      final pools = _buildActivePools(config);
      return _deduplicateAscii(pools.join()).length;
    } on AppException {
      return 0;
    }
  }

  /// 按指定规则生成无偏随机 ASCII 密码
  String generate(PasswordGeneratorConfig config) {
    if (config.length < PasswordGeneratorDefaults.minLength ||
        config.length > PasswordGeneratorDefaults.maxLength) {
      throw AppException(
        AppErrorCode.validationFailure,
        message:
            '密码长度需在 ${PasswordGeneratorDefaults.minLength}-${PasswordGeneratorDefaults.maxLength} 之间',
      );
    }

    final pools = _buildActivePools(config);
    if (pools.isEmpty) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '至少需要启用一种有效字符集',
      );
    }

    final combined = _deduplicateAscii(pools.join());
    if (combined.length < 2) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '当前规则下可用字符过少, 请至少保留 2 个不同字符',
      );
    }

    final chars = <String>[];
    if (config.length >= pools.length) {
      for (final pool in pools) {
        chars.add(pool[_cryptoService.generateRandomInt(pool.length)]);
      }
    }

    while (chars.length < config.length) {
      chars.add(combined[_cryptoService.generateRandomInt(combined.length)]);
    }

    // Fisher-Yates 无偏洗牌
    for (var i = chars.length - 1; i > 0; i--) {
      final swapIndex = _cryptoService.generateRandomInt(i + 1);
      final temp = chars[i];
      chars[i] = chars[swapIndex];
      chars[swapIndex] = temp;
    }

    return chars.join();
  }

  /// 估算密码强度参考分值(bits)并分级
  ///
  /// 生成器预览场景传入 [effectivePoolSize] 时直接按实际生效字符池计算;
  /// 任意输入密码则结合字符类别与去重字符分布做保守估算, 避免全重复串虚高
  PasswordStrengthResult evaluateStrength(
    String password, {
    int? effectivePoolSize,
  }) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        entropyBits: 0,
        level: PasswordStrengthLevel.weak,
      );
    }

    final double estimatedBits;
    if (effectivePoolSize != null) {
      estimatedBits = effectivePoolSize < 2
          ? 0
          : password.length * (math.log(effectivePoolSize) / math.ln2);
    } else {
      final uniqueCount = password.codeUnits.toSet().length;
      if (uniqueCount < 2) {
        estimatedBits = 0;
      } else {
        final classPool = _estimateClassPoolSize(password);
        final diversity = uniqueCount / password.length;
        final adjustedPool = uniqueCount <= 4
            ? uniqueCount.toDouble()
            : math.max(uniqueCount.toDouble(), classPool * diversity);
        estimatedBits = password.length * (math.log(adjustedPool) / math.ln2);
      }
    }

    final PasswordStrengthLevel level;
    if (estimatedBits < 36) {
      level = PasswordStrengthLevel.weak;
    } else if (estimatedBits < 52) {
      level = PasswordStrengthLevel.fair;
    } else if (estimatedBits < 72) {
      level = PasswordStrengthLevel.good;
    } else if (estimatedBits < 96) {
      level = PasswordStrengthLevel.strong;
    } else {
      level = PasswordStrengthLevel.excellent;
    }

    return PasswordStrengthResult(entropyBits: estimatedBits, level: level);
  }

  int _estimateClassPoolSize(String password) {
    var hasLower = false;
    var hasUpper = false;
    var hasDigit = false;
    var hasSymbol = false;

    for (var i = 0; i < password.length; i++) {
      final code = password.codeUnitAt(i);
      if (code >= 0x61 && code <= 0x7A) {
        hasLower = true;
      } else if (code >= 0x41 && code <= 0x5A) {
        hasUpper = true;
      } else if (code >= 0x30 && code <= 0x39) {
        hasDigit = true;
      } else {
        hasSymbol = true;
      }
    }

    var poolSize = 0;
    if (hasLower) poolSize += 26;
    if (hasUpper) poolSize += 26;
    if (hasDigit) poolSize += 10;
    if (hasSymbol) poolSize += 32;
    return math.max(poolSize, 1);
  }

  List<String> _buildActivePools(PasswordGeneratorConfig config) {
    final pools = <String>[];

    String filterAmbiguous(String raw) {
      if (!config.excludeAmbiguous) {
        return raw;
      }
      final buffer = StringBuffer();
      for (var i = 0; i < raw.length; i++) {
        final ch = raw[i];
        if (!PasswordGeneratorDefaults.ambiguousChars.contains(ch)) {
          buffer.write(ch);
        }
      }
      return buffer.toString();
    }

    if (config.includeUppercase) {
      final pool = filterAmbiguous(PasswordGeneratorDefaults.uppercaseChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeLowercase) {
      final pool = filterAmbiguous(PasswordGeneratorDefaults.lowercaseChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeDigits) {
      final pool = filterAmbiguous(PasswordGeneratorDefaults.digitChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeSymbols) {
      final cleaned = config.customSymbols.replaceAll(RegExp(r'\s+'), '');
      if (cleaned.isEmpty) {
        throw AppException(
          AppErrorCode.validationFailure,
          message: '已启用符号, 请填写可用符号或关闭符号选项',
        );
      }
      if (!_isPrintableAscii(cleaned)) {
        throw AppException(
          AppErrorCode.validationFailure,
          message: '自定义符号仅支持常见英文可见字符',
        );
      }
      final pool = _deduplicateAscii(filterAmbiguous(cleaned));
      if (pool.isEmpty) {
        throw AppException(
          AppErrorCode.validationFailure,
          message: '当前符号在排除易混淆字符后为空, 请补充符号或关闭符号选项',
        );
      }
      pools.add(pool);
    }
    return pools;
  }

  bool _isPrintableAscii(String text) {
    for (var i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code < 0x21 || code > 0x7E) {
        return false;
      }
    }
    return true;
  }

  String _deduplicateAscii(String raw) {
    final seen = <int>{};
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final code = raw.codeUnitAt(i);
      if (seen.add(code)) {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }
}

/// 会话级密码生成器偏好配置状态
class PasswordGeneratorConfigNotifier
    extends Notifier<PasswordGeneratorConfig> {
  @override
  PasswordGeneratorConfig build() => const PasswordGeneratorConfig.strong();

  void update(PasswordGeneratorConfig next) {
    state = next;
  }
}

final passwordGeneratorServiceProvider = Provider<PasswordGeneratorService>((
  ref,
) {
  return PasswordGeneratorService(ref.watch(cryptoServiceProvider));
});

final passwordGeneratorConfigProvider =
    NotifierProvider<PasswordGeneratorConfigNotifier, PasswordGeneratorConfig>(
      PasswordGeneratorConfigNotifier.new,
    );
