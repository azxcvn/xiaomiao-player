import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/sleep_timer.dart';
import 'package:moumou/pages/player/player_session_state.dart';
import 'package:moumou/pages/player/views/player_sleep_panel.dart';
import 'package:moumou/widgets/player_option_chip.dart';

import 'l10n_test_helper.dart';

/// 定时关闭面板（视频横竖屏共用内容）测试。
///
/// 状态来自共享会话：面板内选中预设直接写回会话，剩余时长订阅会话语义实时
/// 刷新；「播完当前」不启动倒计时；自定义弹窗走 5–180 分钟滑杆。
void main() {
  Future<void> pumpPanel(WidgetTester tester, PlayerSessionState session) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: PlayerSleepPanel(session: session),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('预设胶囊：六个选项，选中 30 分钟并显示剩余时间', (tester) async {
    final session = PlayerSessionState(now: () => DateTime(2026, 1, 1, 12));
    try {
      await pumpPanel(tester, session);
      for (final label in ['关闭', '15 分钟', '30 分钟', '60 分钟', '自定义', '播完当前']) {
        expect(find.text(label), findsOneWidget, reason: '预设应包含 $label');
      }
      expect(find.textContaining('剩余'), findsNothing, reason: '未开启时不显示倒计时');

      await tester.tap(find.text('30 分钟'));
      await tester.pump();

      expect(session.sleepPreset, SleepTimerPreset.min30);
      expect(find.text('剩余 30:00'), findsOneWidget);
      final chip = tester.widget<PlayerOptionChip>(
        find.widgetWithText(PlayerOptionChip, '30 分钟'),
      );
      expect(chip.selected, isTrue);
    } finally {
      await tester.pumpWidget(const SizedBox());
      session.dispose();
    }
  });

  testWidgets('播完当前：显示固定提示且不启动倒计时', (tester) async {
    final session = PlayerSessionState(now: () => DateTime(2026, 1, 1, 12));
    try {
      await pumpPanel(tester, session);
      await tester.tap(find.text('播完当前'));
      await tester.pump();

      expect(session.sleepPreset, SleepTimerPreset.trackEnd);
      expect(session.sleepTrackEndPending, isTrue);
      expect(session.sleepRemaining.value, isNull);
      expect(find.text('将在当前视频播放结束后停止'), findsOneWidget);
      expect(find.textContaining('剩余'), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox());
      session.dispose();
    }
  });

  testWidgets('自定义：弹窗确定后写入 30 分钟并启动倒计时', (tester) async {
    final session = PlayerSessionState(now: () => DateTime(2026, 1, 1, 12));
    try {
      await pumpPanel(tester, session);
      await tester.tap(find.text('自定义'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('自定义定时关闭'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);

      await tester.tap(find.text('确定'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(session.sleepPreset, SleepTimerPreset.custom);
      expect(session.sleepRemaining.value, const Duration(minutes: 30));
      expect(find.text('剩余 30:00'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox());
      session.dispose();
    }
  });

  testWidgets('自定义弹窗滑杆：使用播放器暗色面板 Kazumi 主题', (tester) async {
    final session = PlayerSessionState(now: () => DateTime(2026, 1, 1, 12));
    try {
      await pumpPanel(tester, session);
      await tester.tap(find.text('自定义'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final theme = SliderTheme.of(tester.element(find.byType(Slider)));
      // 新式滑杆：不显示拖拽气泡（数值由弹窗标题下方读数展示）
      expect(theme.showValueIndicator, ShowValueIndicator.never);
      // 暗底面板专用主题：非活动轨道压暗为 white24
      expect(theme.inactiveTrackColor, Colors.white24);
    } finally {
      await tester.pumpWidget(const SizedBox());
      session.dispose();
    }
  });
}
