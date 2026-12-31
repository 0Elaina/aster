import 'package:aster/app/app.dart';
import 'package:aster/app/bootstrap_error_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

void main() {
  testWidgets('启动直达主工作区外壳并支持在密码、同步、设置间切换', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AsterApp()));
    await tester.pumpAndSettle();

    expect(find.text('密码'), findsWidgets);
    expect(find.text('同步'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsWidgets);
  });

  testWidgets('宽屏尺寸下渲染左侧悬浮窄轨与一体化窗口控制按钮', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: AsterApp(showDesktopTitleBar: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('密码'), findsWidgets);
    expect(find.text('同步'), findsOneWidget);
    expect(find.byType(WindowCaptionButton), findsNWidgets(3));
  });

  testWidgets('启动存储不可写时展示错误提示、原目录路径并支持点击重试', (tester) async {
    var retryCount = 0;
    await tester.pumpWidget(
      BootstrapErrorApp(
        message: '便携密码库目录当前不可写, 请检查权限: D:\\Apps\\Aster\\data',
        onRetry: () => retryCount++,
        showDesktopTitleBar: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('无法访问数据目录'), findsOneWidget);
    expect(find.textContaining('D:\\Apps\\Aster\\data'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pump();
    expect(retryCount, 1);
  });
}
