import 'dart:async';

import 'package:aster/core/security/secure_clipboard_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('复制敏感文本后到期自动清空', () async {
    var clipboardText = '';
    final service = SecureClipboardService(
      sensitiveWriter: (text) async => clipboardText = text,
      reader: () async => clipboardText,
    );
    addTearDown(service.dispose);

    await service.copySensitive(
      'MySecret!123',
      clearAfter: const Duration(milliseconds: 40),
    );
    expect(clipboardText, 'MySecret!123');

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(clipboardText, isEmpty);
    expect(service.hasPendingClear, isFalse);
  });

  test('用户在到期前复制了其他内容时, 不误清空新剪贴板内容', () async {
    var clipboardText = '';
    final service = SecureClipboardService(
      sensitiveWriter: (text) async => clipboardText = text,
      reader: () async => clipboardText,
    );
    addTearDown(service.dispose);

    await service.copySensitive(
      'OldSecret!123',
      clearAfter: const Duration(milliseconds: 50),
    );
    clipboardText = '普通聊天文字';

    await Future<void>.delayed(const Duration(milliseconds: 90));
    expect(clipboardText, '普通聊天文字');
    expect(service.hasPendingClear, isFalse);
  });

  test('再次复制失败时不取消上一条密码的自动清理定时器', () async {
    var clipboardText = '';
    var shouldFailWrite = false;
    final service = SecureClipboardService(
      sensitiveWriter: (text) async {
        if (shouldFailWrite) {
          throw StateError('clipboard busy');
        }
        clipboardText = text;
      },
      clearWriter: (text) async => clipboardText = text,
      reader: () async => clipboardText,
    );
    addTearDown(service.dispose);

    await service.copySensitive(
      'SecretA',
      clearAfter: const Duration(milliseconds: 60),
    );
    expect(clipboardText, 'SecretA');

    // 模拟 Windows 剪贴板短暂被占用, 复制 B 失败
    shouldFailWrite = true;
    await expectLater(
      service.copySensitive(
        'SecretB',
        clearAfter: const Duration(milliseconds: 60),
      ),
      throwsStateError,
    );

    // A 仍在剪贴板, 且原定时器未被取消, 到期后应自动清空 A
    expect(clipboardText, 'SecretA');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(clipboardText, isEmpty);
  });

  test('旧清理跨 await 期间有新复制成功时, 旧清理检测到代际过期直接放弃且不误清 B', () async {
    var clipboardText = '';
    final readStarted = Completer<void>();
    final releaseRead = Completer<void>();

    final service = SecureClipboardService(
      sensitiveWriter: (text) async => clipboardText = text,
      clearWriter: (text) async => clipboardText = text,
      reader: () async {
        if (!readStarted.isCompleted) {
          readStarted.complete();
          await releaseRead.future;
        }
        return clipboardText;
      },
    );
    addTearDown(service.dispose);

    await service.copySensitive('SecretA', clearAfter: Duration.zero);

    // 启动旧清理并阻塞在读取阶段
    final clearFuture = service.clearIfUnchanged();
    await readStarted.future;

    // 期间新复制 B 成功写入并推进代际
    await service.copySensitive('SecretB', clearAfter: Duration.zero);
    expect(clipboardText, 'SecretB');

    // 放行旧读取 -> 旧清理识别代际已过期, 返回 false 且绝不误清 B
    releaseRead.complete();
    expect(await clearFuture, isFalse);
    expect(clipboardText, 'SecretB');
  });

  test('Android 10+ 后台失焦读取返回 null 时保留待清理状态, 恢复前台后补清', () async {
    var clipboardText = '';
    var inForeground = false;
    final service = SecureClipboardService(
      sensitiveWriter: (text) async => clipboardText = text,
      reader: () async => inForeground ? clipboardText : null,
    );
    addTearDown(service.dispose);

    await service.copySensitive(
      'BgSecret!99',
      clearAfter: const Duration(milliseconds: 40),
    );

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(clipboardText, 'BgSecret!99');
    expect(service.hasPendingClear, isTrue);

    inForeground = true;
    final cleared = await service.flushPendingClear();
    expect(cleared, isTrue);
    expect(clipboardText, isEmpty);
    expect(service.hasPendingClear, isFalse);
  });

  test('clearAfter 为 Duration.zero 时不自动清空, 但手动 clearIfUnchanged 仍生效', () async {
    var clipboardText = '';
    final service = SecureClipboardService(
      sensitiveWriter: (text) async => clipboardText = text,
      reader: () async => clipboardText,
    );
    addTearDown(service.dispose);

    await service.copySensitive('KeepMe', clearAfter: Duration.zero);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(clipboardText, 'KeepMe');

    final cleared = await service.clearIfUnchanged();
    expect(cleared, isTrue);
    expect(clipboardText, isEmpty);
  });
}
