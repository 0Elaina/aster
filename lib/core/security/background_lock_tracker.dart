import 'secure_clipboard_service.dart';

typedef ClockNowProvider = DateTime Function();

/// 轻量级后台超时锁定判定器
///
/// 仅在应用切入后台并超过设定宽限时长后建议锁定; 将 timeout 设为 null 即为仅手动锁定
class BackgroundLockTracker {
  BackgroundLockTracker({
    this.timeout = SecurityDefaults.backgroundLockTimeout,
    ClockNowProvider? nowProvider,
  }) : _now = nowProvider ?? DateTime.now;

  Duration? timeout;
  final ClockNowProvider _now;

  DateTime? _pausedAt;

  /// 记录应用进入后台的时间点
  void markBackgrounded() {
    _pausedAt ??= _now();
  }

  /// 应用回到前台时判定是否已超出后台宽限时长, 同时重置计时点
  bool consumeShouldLockOnResume() {
    final pausedAt = _pausedAt;
    _pausedAt = null;

    final limit = timeout;
    if (pausedAt == null || limit == null) {
      return false;
    }
    return _now().difference(pausedAt) >= limit;
  }

  void reset() {
    _pausedAt = null;
  }
}
