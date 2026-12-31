import 'package:flutter/foundation.dart';

/// 密码生成器公开常量与默认字符集
abstract final class PasswordGeneratorDefaults {
  static const int minLength = 4;
  static const int maxLength = 64;
  static const int defaultLength = 16;

  static const String uppercaseChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
  static const String digitChars = '0123456789';
  static const String defaultSymbolChars = r'!@#$%^&*-_+=';
  static const String ambiguousChars = '0O1lI';
}

/// 密码强度等级
enum PasswordStrengthLevel {
  weak('弱', 0.2),
  fair('一般', 0.4),
  good('良好', 0.65),
  strong('强', 0.85),
  excellent('极强', 1.0);

  const PasswordStrengthLevel(this.label, this.progress);

  final String label;
  final double progress;
}

/// 密码强度评估结果
@immutable
class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.entropyBits,
    required this.level,
  });

  final double entropyBits;
  final PasswordStrengthLevel level;
}

/// 密码生成规则配置(默认强随机, 同时允许按站点要求自由放宽或定制字符集)
@immutable
class PasswordGeneratorConfig {
  const PasswordGeneratorConfig({
    this.length = PasswordGeneratorDefaults.defaultLength,
    this.includeUppercase = true,
    this.includeLowercase = true,
    this.includeDigits = true,
    this.includeSymbols = true,
    this.customSymbols = PasswordGeneratorDefaults.defaultSymbolChars,
    this.excludeAmbiguous = false,
  });

  /// 默认强随机预设(16 位, 四类字符齐全)
  const PasswordGeneratorConfig.strong()
    : length = 16,
      includeUppercase = true,
      includeLowercase = true,
      includeDigits = true,
      includeSymbols = true,
      customSymbols = PasswordGeneratorDefaults.defaultSymbolChars,
      excludeAmbiguous = false;

  /// 纯字母与数字预设(适配不支持特殊符号的站点)
  const PasswordGeneratorConfig.alphanumeric()
    : length = 12,
      includeUppercase = true,
      includeLowercase = true,
      includeDigits = true,
      includeSymbols = false,
      customSymbols = PasswordGeneratorDefaults.defaultSymbolChars,
      excludeAmbiguous = true;

  /// 6 位纯数字 PIN 预设(适配银行卡/设备 PIN 码)
  const PasswordGeneratorConfig.pin()
    : length = 6,
      includeUppercase = false,
      includeLowercase = false,
      includeDigits = true,
      includeSymbols = false,
      customSymbols = PasswordGeneratorDefaults.defaultSymbolChars,
      excludeAmbiguous = false;

  final int length;
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeDigits;
  final bool includeSymbols;
  final String customSymbols;
  final bool excludeAmbiguous;

  PasswordGeneratorConfig copyWith({
    int? length,
    bool? includeUppercase,
    bool? includeLowercase,
    bool? includeDigits,
    bool? includeSymbols,
    String? customSymbols,
    bool? excludeAmbiguous,
  }) {
    return PasswordGeneratorConfig(
      length: length ?? this.length,
      includeUppercase: includeUppercase ?? this.includeUppercase,
      includeLowercase: includeLowercase ?? this.includeLowercase,
      includeDigits: includeDigits ?? this.includeDigits,
      includeSymbols: includeSymbols ?? this.includeSymbols,
      customSymbols: customSymbols ?? this.customSymbols,
      excludeAmbiguous: excludeAmbiguous ?? this.excludeAmbiguous,
    );
  }
}
