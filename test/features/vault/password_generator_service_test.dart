import 'package:aster/core/crypto/crypto_service.dart';
import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:aster/features/vault/domain/password_generator_config.dart';
import 'package:aster/features/vault/domain/password_generator_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sodium/sodium_sumo.dart';

void main() {
  late PasswordGeneratorService generator;

  setUpAll(() async {
    final sodium = await SodiumSumoInit.init();
    generator = PasswordGeneratorService(CryptoService(sodium));
  });

  test('默认强随机预设生成 16 位且覆盖全部四类字符', () {
    final pwd = generator.generate(const PasswordGeneratorConfig.strong());
    expect(pwd.runes.length, 16);
    expect(RegExp(r'[A-Z]').hasMatch(pwd), isTrue);
    expect(RegExp(r'[a-z]').hasMatch(pwd), isTrue);
    expect(RegExp(r'[0-9]').hasMatch(pwd), isTrue);
    expect(
      pwd.split('').any(PasswordGeneratorDefaults.defaultSymbolChars.contains),
      isTrue,
    );
  });

  test('支持 6 位纯数字 PIN、自定义符号集及含非 BMP 符号的完整码点抽取', () {
    final pin = generator.generate(const PasswordGeneratorConfig.pin());
    expect(pin.length, 6);
    expect(RegExp(r'^[0-9]{6}$').hasMatch(pin), isTrue);

    final emojiConfig = const PasswordGeneratorConfig(
      length: 12,
      includeUppercase: false,
      includeLowercase: false,
      includeDigits: false,
      includeSymbols: true,
      customSymbols: '🔑⭐',
    );
    final custom = generator.generate(emojiConfig);
    expect(custom.runes.length, 12);
    expect(custom.runes.every((r) => r == 0x1F511 || r == 0x2B50), isTrue);
    expect(generator.resolveEffectivePoolSize(emojiConfig), 2);
  });

  test('启用排除易混淆字符时不生成 0O1lI', () {
    for (var i = 0; i < 30; i++) {
      final pwd = generator.generate(
        const PasswordGeneratorConfig.alphanumeric(),
      );
      expect(pwd.length, 12);
      for (final ch in PasswordGeneratorDefaults.ambiguousChars.split('')) {
        expect(pwd.contains(ch), isFalse);
      }
    }
  });

  test('非法长度、全关闭字符集或去重后仅剩单字符时抛出校验异常', () {
    expect(
      () => generator.generate(const PasswordGeneratorConfig(length: 3)),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );

    expect(
      () => generator.generate(
        const PasswordGeneratorConfig(
          includeUppercase: false,
          includeLowercase: false,
          includeDigits: false,
          includeSymbols: false,
        ),
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );

    expect(
      () => generator.generate(
        const PasswordGeneratorConfig(
          length: 20,
          includeUppercase: false,
          includeLowercase: false,
          includeDigits: false,
          includeSymbols: true,
          customSymbols: '!!!',
        ),
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );
  });

  test('强度评估抑制重复字符虚高, 并支持按实际生效字符池计算', () {
    final repeated = generator.evaluateStrength('!!!!!!!!!!!!!!!!!!!!');
    final alternating = generator.evaluateStrength('!@!@!@!@!@!@!@!@!@!@');
    final tinyPool = generator.evaluateStrength(
      '!!@@!!@@!!@@!!@@!!@@',
      effectivePoolSize: 2,
    );
    final good = generator.evaluateStrength('Abcdef123456');
    final strong = generator.evaluateStrength('K9#mP2\$xL8!qR4@v');

    expect(repeated.level, PasswordStrengthLevel.weak);
    expect(repeated.entropyBits, 0);
    expect(alternating.level, PasswordStrengthLevel.weak);
    expect(tinyPool.level, PasswordStrengthLevel.weak);
    expect(good.entropyBits, greaterThan(alternating.entropyBits));
    expect(
      strong.level == PasswordStrengthLevel.strong ||
          strong.level == PasswordStrengthLevel.excellent,
      isTrue,
    );
  });
}
