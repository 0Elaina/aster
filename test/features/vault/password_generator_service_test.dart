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
    expect(pwd.length, 16);
    expect(RegExp(r'[A-Z]').hasMatch(pwd), isTrue);
    expect(RegExp(r'[a-z]').hasMatch(pwd), isTrue);
    expect(RegExp(r'[0-9]').hasMatch(pwd), isTrue);
    expect(
      pwd.split('').any(PasswordGeneratorDefaults.defaultSymbolChars.contains),
      isTrue,
    );
  });

  test('支持 6 位纯数字 PIN 与自定义符号集规则', () {
    final pin = generator.generate(const PasswordGeneratorConfig.pin());
    expect(pin.length, 6);
    expect(RegExp(r'^[0-9]{6}$').hasMatch(pin), isTrue);

    final custom = generator.generate(
      const PasswordGeneratorConfig(
        length: 10,
        includeUppercase: false,
        includeLowercase: false,
        includeDigits: false,
        includeSymbols: true,
        customSymbols: '_-#',
      ),
    );
    expect(custom.length, 10);
    expect(RegExp(r'^[_#-]{10}$').hasMatch(custom), isTrue);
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

  test('非法长度或全关闭字符集时抛出参数校验异常', () {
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
  });

  test('强度评估随字符复杂度与长度合理递增', () {
    final weak = generator.evaluateStrength('123456');
    final good = generator.evaluateStrength('Abcdef123456');
    final strong = generator.evaluateStrength('K9#mP2\$xL8!qR4@v');

    expect(weak.level, PasswordStrengthLevel.weak);
    expect(good.entropyBits, greaterThan(weak.entropyBits));
    expect(strong.entropyBits, greaterThan(good.entropyBits));
    expect(
      strong.level == PasswordStrengthLevel.strong ||
          strong.level == PasswordStrengthLevel.excellent,
      isTrue,
    );
  });
}
