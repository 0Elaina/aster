import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/error/app_error_code.dart';
import '../../../core/error/app_exception.dart';
import 'password_generator_config.dart';

/// 基于 libsodium 密码学安全随机源的自定义密码生成与强度评估服务
class PasswordGeneratorService {
  const PasswordGeneratorService(this._cryptoService);

  final CryptoService _cryptoService;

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

    final combined = _deduplicateChars(pools.join());
    if (combined.isEmpty) {
      throw AppException(
        AppErrorCode.validationFailure,
        message: '当前规则下没有可用字符, 请检查符号集设置',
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

  /// 基于字符集空间大小与长度估算密码信息熵(bits)并分级
  PasswordStrengthResult evaluateStrength(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        entropyBits: 0,
        level: PasswordStrengthLevel.weak,
      );
    }

    var hasLower = false;
    var hasUpper = false;
    var hasDigit = false;
    var hasSymbol = false;
    var hasNonAscii = false;

    for (final rune in password.runes) {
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

    final effectivePool = math.max(poolSize, 1);
    final entropy = password.length * (math.log(effectivePool) / math.ln2);

    final PasswordStrengthLevel level;
    if (entropy < 36) {
      level = PasswordStrengthLevel.weak;
    } else if (entropy < 52) {
      level = PasswordStrengthLevel.fair;
    } else if (entropy < 72) {
      level = PasswordStrengthLevel.good;
    } else if (entropy < 96) {
      level = PasswordStrengthLevel.strong;
    } else {
      level = PasswordStrengthLevel.excellent;
    }

    return PasswordStrengthResult(entropyBits: entropy, level: level);
  }

  List<String> _buildActivePools(PasswordGeneratorConfig config) {
    final pools = <String>[];
    String filterAmbiguous(String raw) {
      if (!config.excludeAmbiguous) {
        return raw;
      }
      final buffer = StringBuffer();
      for (final rune in raw.runes) {
        final char = String.fromCharCode(rune);
        if (!PasswordGeneratorDefaults.ambiguousChars.contains(char)) {
          buffer.write(char);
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
      final cleanedSymbols = _deduplicateChars(
        filterAmbiguous(config.customSymbols.replaceAll(RegExp(r'\s+'), '')),
      );
      if (cleanedSymbols.isNotEmpty) pools.add(cleanedSymbols);
    }
    return pools;
  }

  String _deduplicateChars(String raw) {
    final seen = <int>{};
    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      if (seen.add(rune)) {
        buffer.writeCharCode(rune);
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
