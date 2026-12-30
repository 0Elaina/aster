import 'app_error_code.dart';

/// 应用统一受控异常
class AppException implements Exception {
  AppException(this.errorCode, {String? message, this.cause, this.stackTrace})
    : message = (message != null && message.trim().isNotEmpty)
          ? message.trim()
          : errorCode.defaultMessage;

  final AppErrorCode errorCode;
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException(${errorCode.code}): $message';
}

/// 将任意异常映射为面向用户的安全提示文案, 不向界面暴露底层堆栈或原始异常详情
String resolveUserErrorMessage(Object error) {
  if (error is AppException) {
    return error.message;
  }
  return AppErrorCode.unknown.defaultMessage;
}
