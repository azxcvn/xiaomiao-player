import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/sleep_timer.dart';
import 'package:moumou/pages/player/player_session_state.dart';

/// 定时关闭共享状态测试（横屏 / 竖屏 / 听视频共用同一份）。
///
/// 用注入的挂钟 + testWidgets 的假定时器驱动每秒 tick：
/// - 倒计时按截止时间算（不是每秒减一），后台挂起回来也能校准；
/// - 到点只回调一次并清空预设；
/// - 重新设置预设会取消旧倒计时；
/// - 「播完当前」不启动计时器，由各页 EOF 处理读取。
void main() {
  testWidgets('15 分钟预设：按截止时间校准剩余时长', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var now = DateTime(2026, 1, 1, 12);
    final session = PlayerSessionState(now: () => now);
    try {
      expect(session.sleepPreset, SleepTimerPreset.off);
      expect(session.sleepRemaining.value, isNull);

      session.setSleepPreset(SleepTimerPreset.min15);
      expect(session.sleepPreset, SleepTimerPreset.min15);
      expect(session.sleepRemaining.value, const Duration(minutes: 15));

      // 挂钟走了 5 分钟，面板每秒 tick 一次后剩余应为 10 分钟
      now = now.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(session.sleepRemaining.value, const Duration(minutes: 10));
    } finally {
      session.dispose();
    }
  });

  testWidgets('倒计时到点：回调一次并清空预设', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var now = DateTime(2026, 1, 1, 12);
    var expired = 0;
    final session = PlayerSessionState(now: () => now);
    session.onSleepTimerExpired = () => expired++;
    try {
      session.setSleepPreset(SleepTimerPreset.min15);
      now = now.add(const Duration(minutes: 15));
      await tester.pump(const Duration(seconds: 1));

      expect(expired, 1);
      expect(session.sleepPreset, SleepTimerPreset.off);
      expect(session.sleepRemaining.value, isNull);

      // 清空后不再重复触发
      await tester.pump(const Duration(minutes: 5));
      expect(expired, 1);
    } finally {
      session.dispose();
    }
  });

  testWidgets('重新设置预设：旧倒计时作废，只按新截止时间走', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var now = DateTime(2026, 1, 1, 12);
    var expired = 0;
    final session = PlayerSessionState(now: () => now);
    session.onSleepTimerExpired = () => expired++;
    try {
      session.setSleepPreset(SleepTimerPreset.min15);
      now = now.add(const Duration(minutes: 10));
      session.setSleepPreset(SleepTimerPreset.min30);
      // 距新的 30 分钟截止时间还有 20 分钟
      now = now.add(const Duration(minutes: 20));
      await tester.pump(const Duration(seconds: 1));

      expect(expired, 0);
      expect(session.sleepPreset, SleepTimerPreset.min30);
      expect(session.sleepRemaining.value, const Duration(minutes: 10));
    } finally {
      session.dispose();
    }
  });

  testWidgets('自定义时长与播完当前', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var now = DateTime(2026, 1, 1, 12);
    var expired = 0;
    final session = PlayerSessionState(now: () => now);
    session.onSleepTimerExpired = () => expired++;
    try {
      session.setSleepPreset(
        SleepTimerPreset.custom,
        custom: const Duration(minutes: 45),
      );
      expect(session.sleepPreset, SleepTimerPreset.custom);
      expect(session.sleepRemaining.value, const Duration(minutes: 45));

      // 播完当前：不启动倒计时，也不随挂钟到点触发
      session.setSleepPreset(SleepTimerPreset.trackEnd);
      expect(session.sleepTrackEndPending, isTrue);
      expect(session.sleepRemaining.value, isNull);
      now = now.add(const Duration(hours: 1));
      await tester.pump(const Duration(seconds: 5));
      expect(expired, 0);
      expect(session.sleepTrackEndPending, isTrue);

      session.setSleepPreset(SleepTimerPreset.off);
      expect(session.sleepTrackEndPending, isFalse);
    } finally {
      session.dispose();
    }
  });

  testWidgets('关闭与销毁：定时器不再触发', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var now = DateTime(2026, 1, 1, 12);
    var expired = 0;
    final session = PlayerSessionState(now: () => now);
    session.onSleepTimerExpired = () => expired++;
    session.setSleepPreset(SleepTimerPreset.min15);
    session.setSleepPreset(SleepTimerPreset.off);
    now = now.add(const Duration(minutes: 15));
    await tester.pump(const Duration(seconds: 5));
    expect(expired, 0, reason: '关闭后不应再触发');

    session.setSleepPreset(SleepTimerPreset.min15);
    session.dispose();
    now = now.add(const Duration(minutes: 15));
    await tester.pump(const Duration(seconds: 5));
    expect(expired, 0, reason: '销毁后不应再触发');
  });
}
