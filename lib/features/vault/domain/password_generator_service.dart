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

  /// 计算当前规则下实际生效的去重字符总数(按完整 Unicode 码点统计)
  int resolveEffectivePoolSize(PasswordGeneratorConfig config) {
    final pools = _buildActivePools(config);
    return _deduplicateCodePoints(pools.expand((p) => p)).length;
  }

  /// 按指定规则生成无偏随机密码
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

    final combined = _deduplicateCodePoints(pools.expand((p) => p));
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
  /// 任意用户手输密码则结合字符类别与去重字符分布做保守估算, 避免全重复串虚高
  PasswordStrengthResult evaluateStrength(
    String password, {
    int? effectivePoolSize,
  }) {
    final runes = password.runes.toList(growable: false);
    if (runes.isEmpty) {
      return const PasswordStrengthResult(
        entropyBits: 0,
        level: PasswordStrengthLevel.weak,
      );
    }

    final double estimatedBits;
    if (effectivePoolSize != null) {
      if (effectivePoolSize < 2) {
        estimatedBits = 0;
      } else {
        estimatedBits = runes.length * (math.log(effectivePoolSize) / math.ln2);
      }
    } else {
      final uniqueCount = runes.toSet().length;
      if (uniqueCount < 2) {
        estimatedBits = 0;
      } else {
        final classPool = _estimateClassPoolSize(runes);
        final diversity = uniqueCount / runes.length;
        final adjustedPool = uniqueCount <= 4
            ? uniqueCount.toDouble()
            : (classPool * diversity).clamp(
                uniqueCount.toDouble(),
                classPool.toDouble(),
              );
        estimatedBits = runes.length * (math.log(adjustedPool) / math.ln2);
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

  int _estimateClassPoolSize(List<int> runes) {
    var hasLower = false;
    var hasUpper = false;
    var hasDigit = false;
    var hasSymbol = false;
    var hasNonAscii = false;

    for (final rune in runes) {
      if (rune >= 0x61 && rune <= 0x7A) {
        hasLower = true;
      } else if (rune >= 0x41 && rune <= 0x5A) {
        hasUpper = true;
      } else if (rune >= 0x30 && rune <= 0x39) {
        hasDigit = true;
      } else if (rune <= 0x7F) {
        hasSymbol = true;
      } else {
        hasNonAscii = true;
      }
    }

    var poolSize = 0;
    if (hasLower) poolSize += 26;
    if (hasUpper) poolSize += 26;
    if (hasDigit) poolSize += 10;
    if (hasSymbol) poolSize += 32;
    if (hasNonAscii) poolSize += 64;
    return math.max(poolSize, 1);
  }

  List<List<String>> _buildActivePools(PasswordGeneratorConfig config) {
    final pools = <List<String>>[];
    final ambiguousRunes = PasswordGeneratorDefaults.ambiguousChars.runes
        .toSet();

    List<String> toPool(String raw) {
      final chars = <String>[];
      final seen = <int>{};
      for (final rune in raw.runes) {
        if (config.excludeAmbiguous && ambiguousRunes.contains(rune)) {
          continue;
        }
        if (seen.add(rune)) {
          chars.add(String.fromCharCode(rune));
        }
      }
      return chars;
    }

    if (config.includeUppercase) {
      final pool = toPool(PasswordGeneratorDefaults.uppercaseChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeLowercase) {
      final pool = toPool(PasswordGeneratorDefaults.lowercaseChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeDigits) {
      final pool = toPool(PasswordGeneratorDefaults.digitChars);
      if (pool.isNotEmpty) pools.add(pool);
    }
    if (config.includeSymbols) {
      final pool = toPool(config.customSymbols.replaceAll(RegExp(r'\s+'), ''));
      if (pool.isNotEmpty) pools.add(pool);
    }
    return pools;
  }

  List<String> _deduplicateCodePoints(Iterable<String> chars) {
    final seen = <String>{};
    final result = <String>[];
    for (final ch in chars) {
      if (seen.add(ch)) {
        result.add(ch);
      }
    }
    return result;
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
