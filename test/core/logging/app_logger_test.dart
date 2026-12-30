import 'dart:io';

import 'package:aster/core/logging/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempLogsDir;

  setUp(() async {
    tempLogsDir = await Directory.systemTemp.createTemp('aster_logs_test_');
  });

  tearDown(() async {
    if (tempLogsDir.existsSync()) {
      await tempLogsDir.delete(recursive: true);
    }
  });

  test('createAppLogger 能在 Release 模式下将告警日志立即写入 latest.log', () async {
    final logger = await createAppLogger(
      logsDir: tempLogsDir,
      isDebugMode: false,
    );

    logger.d('不应出现在 Release 文件中的调试日志');
    logger.w('应立即刷盘的告警日志');
    await logger.close();

    final latestFile = File(
      p.join(tempLogsDir.path, AppLogConstants.latestFileName),
    );
    expect(latestFile.existsSync(), isTrue);

    final content = await latestFile.readAsString();
    expect(content, contains('应立即刷盘的告警日志'));
    expect(content, isNot(contains('不应出现在 Release 文件中的调试日志')));
  });
}
