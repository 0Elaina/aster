import 'package:aster/core/security/background_lock_tracker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('后台时长未超宽限期不锁定, 超过宽限期触发锁定并重置计时', () {
    var current = DateTime(2026, 12, 30, 12, 0, 0);
    final tracker = BackgroundLockTracker(
      timeout: const Duration(minutes: 5),
      nowProvider: () => current,
    );

    // 切后台 2 分钟回到前台 -> 不锁定
    tracker.markBackgrounded();
    current = current.add(const Duration(minutes: 2));
    expect(tracker.consumeShouldLockOnResume(), isFalse);

    // 再次切后台 5 分钟 -> 触发锁定
    tracker.markBackgrounded();
    current = current.add(const Duration(minutes: 5));
    expect(tracker.consumeShouldLockOnResume(), isTrue);

    // 已消费后再次调用不重复锁定
    expect(tracker.consumeShouldLockOnResume(), isFalse);
  });

  test('timeout 设为 null(仅手动锁定) 时永不自动锁定', () {
    var current = DateTime(2026, 12, 30, 12, 0, 0);
    final tracker = BackgroundLockTracker(
      timeout: null,
      nowProvider: () => current,
    );

    tracker.markBackgrounded();
    current = current.add(const Duration(hours: 12));
    expect(tracker.consumeShouldLockOnResume(), isFalse);
  });
}
