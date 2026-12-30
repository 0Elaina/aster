import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 安全交互默认参数常量
abstract final class SecurityDefaults {
  static const Duration clipboardClearDelay = Duration(seconds: 30);
  static const Duration backgroundLockTimeout = Duration(minutes: 5);
  static const String clipboardChannelName = 'io.github.elaina.aster/clipboard';
  static const String writeSensitiveMethod = 'writeSensitiveText';
}

typedef ClipboardWriter = Future<void> Function(String text);
typedef ClipboardReader = Future<String?> Function();

/// 安全剪贴板服务
///
/// 写入敏感内容时优先走平台原生通道附加敏感/排除历史标记;
/// 仅在新写入成功后才替换旧清理任务, 跨 await 清理前校验代际防止误清最新密码
class SecureClipboardService {
  SecureClipboardService({
    ClipboardWriter? sensitiveWriter,
    ClipboardWriter? clearWriter,
    ClipboardReader? reader,
  }) : _sensitiveWriter = sensitiveWriter ?? _defaultSensitiveWrite,
       _clearWriter = clearWriter ?? sensitiveWriter ?? _defaultClearWrite,
       _reader = reader ?? _defaultRead;

  static const MethodChannel _channel = MethodChannel(
    SecurityDefaults.clipboardChannelName,
  );

  final ClipboardWriter _sensitiveWriter;
  final ClipboardWriter _clearWriter;
  final ClipboardReader _reader;

  Timer? _clearTimer;
  String? _lastCopiedSecret;
  bool _clearPending = false;
  int _copyToken = 0;

  bool get hasPendingClear => _clearPending;

  static Future<void> _defaultSensitiveWrite(String text) async {
    try {
      await _channel.invokeMethod<void>(
        SecurityDefaults.writeSensitiveMethod,
        <String, Object?>{'text': text},
      );
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  static Future<void> _defaultClearWrite(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  static Future<String?> _defaultRead() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  }

  /// 复制敏感文本到剪贴板; 仅写入成功后才替换上一条的自动清理任务
  Future<void> copySensitive(
    String text, {
    Duration clearAfter = SecurityDefaults.clipboardClearDelay,
  }) async {
    await _sensitiveWriter(text);

    _clearTimer?.cancel();
    _clearTimer = null;
    _lastCopiedSecret = text;
    _clearPending = false;
    final token = ++_copyToken;

    if (clearAfter > Duration.zero) {
      _clearTimer = Timer(clearAfter, () {
        if (token == _copyToken) {
          _clearPending = true;
          unawaited(clearIfUnchanged());
        }
      });
    }
  }

  /// 应用恢复前台时重放因后台失焦被延迟的剪贴板清理任务
  Future<bool> flushPendingClear() async {
    if (!_clearPending) {
      return false;
    }
    return clearIfUnchanged();
  }

  /// 仅当剪贴板内容仍为最近一次写入的敏感值时才执行清空
  Future<bool> clearIfUnchanged() async {
    final token = _copyToken;
    final expected = _lastCopiedSecret;
    if (expected == null) {
      _clearPending = false;
      return false;
    }

    _clearTimer?.cancel();
    _clearTimer = null;

    final String? current;
    try {
      current = await _reader();
    } catch (_) {
      if (token == _copyToken) {
        _clearPending = true;
      }
      return false;
    }

    if (token != _copyToken) {
      return false;
    }

    if (current == null) {
      _clearPending = true;
      return false;
    }

    if (current == expected) {
      try {
        await _clearWriter('');
      } catch (_) {
        if (token == _copyToken) {
          _clearPending = true;
        }
        return false;
      }
      if (token == _copyToken) {
        _lastCopiedSecret = null;
        _clearPending = false;
      }
      return true;
    }

    // 剪贴板已为空或被用户替换为其他内容, 结束本次清理任务
    _lastCopiedSecret = null;
    _clearPending = false;
    return false;
  }

  void dispose() {
    _clearTimer?.cancel();
    _clearTimer = null;
    _lastCopiedSecret = null;
    _clearPending = false;
    ++_copyToken;
  }
}

/// 全局安全剪贴板服务提供者
final secureClipboardServiceProvider = Provider<SecureClipboardService>((ref) {
  final service = SecureClipboardService();
  ref.onDispose(service.dispose);
  return service;
});
