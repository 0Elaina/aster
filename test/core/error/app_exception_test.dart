import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppException 默认使用错误码自带文案, 空白覆盖文本自动回退默认文案', () {
    final defaultError = AppException(AppErrorCode.invalidCredential);
    final blankOverrideError = AppException(
      AppErrorCode.vaultLocked,
      message: '   ',
    );
    final customError = AppException(
      AppErrorCode.invalidFormat,
      message: '备份文件头部校验失败',
    );

    expect(defaultError.message, AppErrorCode.invalidCredential.defaultMessage);
    expect(blankOverrideError.message, AppErrorCode.vaultLocked.defaultMessage);
    expect(customError.message, '备份文件头部校验失败');
    expect(customError.toString(), 'AppException(INVALID_FORMAT): 备份文件头部校验失败');
  });

  test('resolveUserErrorMessage 对非受控异常统一脱敏为通用提示', () {
    final controlled = AppException(
      AppErrorCode.cryptoFailure,
      message: '解密校验失败',
      cause: StateError('secret internal detail'),
    );
    final rawError = StateError('sqlite internal path /secret/path');

    expect(resolveUserErrorMessage(controlled), '解密校验失败');
    expect(
      resolveUserErrorMessage(rawError),
      AppErrorCode.unknown.defaultMessage,
    );
  });
}
