import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// 注册全局 Flutter 框架与平台异步未捕获异常日志钩子
void installGlobalErrorHandlers(Logger logger) {
  FlutterError.onError = (details) {
    logger.e(
      '捕获到未处理的 Flutter 框架异常',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.f('捕获到未处理的平台异步异常', error: error, stackTrace: stackTrace);
    return true;
  };
}
