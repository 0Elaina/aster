import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// 应用日志滚动与容量常量
abstract final class AppLogConstants {
  static const int maxFileSizeKB = 1024;
  static const int maxRotatedFilesCount = 5;
  static const String latestFileName = 'latest.log';
}

/// 创建基于 logger 内置滚动能力的持久化日志实例
///
/// 严禁向日志写入主密码, 派生密钥, 解密明文或剪贴板敏感内容
Future<Logger> createAppLogger({
  required Directory logsDir,
  bool isDebugMode = kDebugMode,
}) async {
  await logsDir.create(recursive: true);

  final fileOutput = AdvancedFileOutput(
    path: logsDir.path,
    maxFileSizeKB: AppLogConstants.maxFileSizeKB,
    maxRotatedFilesCount: AppLogConstants.maxRotatedFilesCount,
    latestFileName: AppLogConstants.latestFileName,
  );

  final output = isDebugMode
      ? MultiOutput([ConsoleOutput(), fileOutput])
      : fileOutput;

  final logger = Logger(
    filter: ProductionFilter(),
    level: isDebugMode ? Level.debug : Level.info,
    printer: SimplePrinter(printTime: true, colors: false),
    output: output,
  );

  await logger.init;
  return logger;
}

/// 全局日志提供者, 启动入口注入持久化实例, 测试环境默认回退控制台输出
final appLoggerProvider = Provider<Logger>((ref) {
  final logger = Logger(
    filter: ProductionFilter(),
    level: Level.warning,
    printer: SimplePrinter(printTime: true, colors: false),
    output: ConsoleOutput(),
  );
  ref.onDispose(logger.close);
  return logger;
});
