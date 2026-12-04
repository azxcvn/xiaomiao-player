import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/pages/player/player_session_state.dart';
import 'package:moumou/pages/player/views/player_gesture_indicator.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 横竖屏共享会话状态测试（B4 / 决策 D2 治本方案）。
///
/// 覆盖四类原先「两页各一份实现」导致的漂移（体检报告 P1-1/P1-2/P1-4 +
/// 决策 D6）：
/// - P1-1 音量增强段（系统音量满 100% 后接管 mpv 增益、指示器不再谎报响度）；
/// - P1-2 倍速唯一真值（临时倍速不改用户选定倍速，恢复时回到用户值）；
/// - P1-4 滑动被双指打断必须撤销已发生的 seek；
/// - 滑动 seek 的进度跟手（目标预览）与 seek 合并（一次只发一个）；
/// - D6 缩放边界（0.75–4x、可禁缩小、平移不露黑边）。
///
/// ⚠️ 不构造 media_kit `Player`（原生库在单测环境不可用，会抛异常），
/// 会话状态对播放器/系统的副作用全部经注入回调，位置/时长也由注入读取器提供。
void main() {
  late PlayerControlsSettings settings;
  late List<String> calls;
  late double fakeSystemVolume;
  late double fakeMpvVolume;
  late Duration fakePosition;
  late Duration fakeDuration;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = PlayerControlsSettings.instance;
    settings.reset();
    await settings.load();
    calls = [];
    fakeSystemVolume = 50;
    fakeMpvVolume = 100;
    fakePosition = Duration.zero;
    fakeDuration = const Duration(minutes: 10);
  });

  /// 建一个会话状态并走一次设备初始化（读系统音量/亮度在单测环境返回 null，
  /// 会话状态回落到「系统音量 50」，并据设置算出音量增强上限——与真机
  /// 进入播放器时同一条初始化路径）。
  Future<PlayerSessionState> build() async {
    final s = PlayerSessionState(
      settings: settings,
      setSystemVolume: (v) async {
        fakeSystemVolume = v;
        calls.add('sys:${v.toStringAsFixed(1)}');
      },
      setWindowBrightness: (v) async => calls.add('bright:$v'),
      setMpvVolume: (v) async {
        fakeMpvVolume = v;
        calls.add('mpv:${v.toStringAsFixed(1)}');
      },
      setPlaybackRate: (v) async => calls.add('rate:${v.toStringAsFixed(2)}'),
      seek: (p) async => calls.add('seek:${p.inMilliseconds}'),
      readPosition: () => fakePosition,
      readDuration: () => fakeDuration,
    );
    await s.initFromDevice();
    calls.clear();
    return s;
  }

  /// 垂直滑动 [steps] 次、每次 [dy]，返回最后一次的指示器事件
  ({GestureIndicatorKind kind, double value, bool boosting})? swipe(
    PlayerSessionState s,
    double dy,
    int steps, {
    bool isLeftHalf = false,
    double height = 1000,
  }) {
    ({GestureIndicatorKind kind, double value, bool boosting})? last;
    for (var i = 0; i < steps; i++) {
      final e = s.verticalSwipe(dy, isLeftHalf, height);
      if (e != null) last = e;
    }
    return last;
  }

  group('音量手势（P1-1 音量增强，横竖屏共用同一实现）', () {
    test('增强关闭：上滑只抬系统音量，最高 100%', () async {
      final s = await build();
      final e = swipe(s, -100, 20); // 每次 10（100/1000*100）
      expect(e, isNotNull);
      expect(e!.boosting, isFalse);
      expect(e.value, 100);
      expect(fakeSystemVolume, 100);
      // 增强关闭时不会动 mpv 增益
      expect(calls.where((c) => c.startsWith('mpv:')), isEmpty);
      expect(fakeMpvVolume, 100);
    });

    test('增强开启：系统音量满 100% 后上滑接管 mpv 增益，指示器显示 >100%', () async {
      await settings.setVolumeBoostEnabled(true);
      await settings.setVolumeBoostCap(60); // 上限 160%
      final s = await build();
      // 起点系统 50，每档 +10：5 档刚好把系统音量推到 100（还没有溢出）
      swipe(s, -100, 5);
      expect(fakeSystemVolume, 100);
      expect(fakeMpvVolume, 100, reason: '跨过 100% 的那一档不产生增益溢出');
      // 第 6 档起溢出转 mpv 增益
      final e = swipe(s, -100, 1);
      expect(fakeMpvVolume, 110);
      expect(e!.boosting, isTrue);
      expect(e.value, 110);
      expect(e.kind, GestureIndicatorKind.volume);
    });

    test('增强段下滑：先退 mpv 增益，触底后转回系统音量段', () async {
      await settings.setVolumeBoostEnabled(true);
      await settings.setVolumeBoostCap(60);
      final s = await build();
      swipe(s, -100, 5); // 系统 100
      swipe(s, -100, 2); // mpv 120
      expect(fakeMpvVolume, 120);
      // 下滑 1 档：mpv 120 → 110，仍在增强段
      final boosted = swipe(s, 100, 1);
      expect(fakeMpvVolume, 110);
      expect(boosted!.boosting, isTrue);
      // 再下滑 1 档：mpv 触底 100，同档继续降系统音量（100 → 90）
      final back = swipe(s, 100, 1);
      expect(fakeMpvVolume, 100);
      expect(fakeSystemVolume, 90);
      expect(back!.boosting, isFalse);
      expect(back.value, 90);
    });

    test('增强上限封顶：不会超过 100+cap', () async {
      await settings.setVolumeBoostEnabled(true);
      await settings.setVolumeBoostCap(20); // 最高 120%
      final s = await build();
      swipe(s, -100, 10);
      swipe(s, -100, 10);
      expect(fakeMpvVolume, 120);
    });

    test('亮度手势：左半屏只调窗口亮度，不动音量', () async {
      final s = await build();
      // 初始亮度 1.0（最亮）→ 下滑 3 档降低（每档 0.1）
      final e = swipe(s, 100, 3, isLeftHalf: true);
      expect(e!.kind, GestureIndicatorKind.brightness);
      expect(e.value, closeTo(0.7, 0.0001));
      expect(calls.where((c) => c.startsWith('sys:')), isEmpty);
    });
  });

  group('杜比引导去重（B4/P1-6：横竖屏两条触发路径）', () {
    test('同一路径只认领一次（横屏检测过，竖屏 push 时不再重复弹窗）', () async {
      final s = await build();
      expect(s.claimDolbyCheck('/media/dv.mkv'), isTrue);
      expect(s.claimDolbyCheck('/media/dv.mkv'), isFalse);
      expect(s.dolbyCheckedPath, '/media/dv.mkv');
    });

    test('切到新媒体会重新认领（切走再切回同样重新检测）', () async {
      final s = await build();
      expect(s.claimDolbyCheck('/a.mkv'), isTrue);
      expect(s.claimDolbyCheck('/b.mkv'), isTrue);
      // 只记住「最后一次认领的路径」：作用是同一媒体在横竖屏两条触发路径
      // 之间去重（横屏 open 认领过 → 竖屏 push 不再重复弹）。
      // 切回旧媒体会重新检测一次——与修复前横屏页「切集即重新检测」一致，
      // 用户已勾「不再提示」时由 DolbyVisionSettings.suppressed 持久拦下。
      expect(s.claimDolbyCheck('/a.mkv'), isTrue);
      expect(s.claimDolbyCheck('/a.mkv'), isFalse);
    });

    test('空路径不认领（避免把「无媒体」记成已检测）', () async {
      final s = await build();
      expect(s.claimDolbyCheck(''), isFalse);
      expect(s.dolbyCheckedPath, isNull);
    });
  });

  group('倍速唯一真值（P1-2）', () {
    test('setRate 写入播放器并通知监听者；remember 时写入设置', () async {
      final s = await build();
      var notifierHits = 0;
      var sessionHits = 0;
      s.rateListenable.addListener(() => notifierHits++);
      s.addListener(() => sessionHits++);
      s.setRate(2.0);
      s.setRate(2.0, remember: false);
      expect(s.rate, 2.0);
      // ValueNotifier 只在值变化时通知（两次 2.0 → 1 次）；ChangeNotifier 每次都通知
      expect(notifierHits, 1);
      expect(sessionHits, 2);
      expect(calls.where((c) => c == 'rate:2.00').length, 2);
      // 写记忆是异步的（unawaited(_settings.setSpeed)）
      await Future.delayed(const Duration(milliseconds: 10));
      expect(settings.lastSpeed, 2.0);
    });

    test('临时倍速（长按）不改用户选定倍速，恢复时回到用户值', () async {
      final s = await build();
      s.setRate(2.0);
      s.applyTemporaryRate(3.5);
      expect(s.rate, 2.0, reason: '长按期间面板/恢复基准仍是用户选定倍速');
      s.restoreRateAfterTemporary();
      expect(calls.last, 'rate:2.00');
    });

    test('倍速记忆开启时按上次倍速初始化', () async {
      await settings.setRememberSpeed(true);
      await settings.setSpeed(1.5);
      final s = await build();
      expect(s.rate, 1.5);
    });
  });

  group('水平滑动 seek（P1-4 撤销 + 跟手/合并）', () {
    test('updateSwipe 产生浮层数据并立即 seek 最新目标', () async {
      final s = await build();
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(400, 800); // 满屏 90 秒 → 400px = 45 秒
      expect(s.swipeSeekVisible, isTrue);
      expect(s.swipeSeekData!.target, const Duration(minutes: 1, seconds: 45));
      expect(s.swipeSeekData!.delta, const Duration(seconds: 45));
      expect(calls.last, 'seek:105000');
    });

    test('拖动中预览位置每帧跟手，不等 seek 落地', () async {
      final requested = <Duration>[];
      final gates = <Completer<void>>[];
      final s = PlayerSessionState(
        settings: settings,
        setSystemVolume: (v) async {},
        setWindowBrightness: (v) async {},
        setMpvVolume: (v) async {},
        setPlaybackRate: (v) async {},
        // seek 永不主动完成：模拟真机上 mpv 一次 seek 需要几百毫秒
        seek: (p) {
          requested.add(p);
          final gate = Completer<void>();
          gates.add(gate);
          return gate.future;
        },
        readPosition: () => fakePosition,
        readDuration: () => fakeDuration,
      );
      addTearDown(s.dispose);
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(80, 800); // +9 秒
      expect(s.swipeSeekPreview.value, const Duration(minutes: 1, seconds: 9));
      s.updateSwipe(160, 800); // +18 秒
      expect(s.swipeSeekPreview.value, const Duration(minutes: 1, seconds: 18));
      s.updateSwipe(240, 800); // +27 秒
      expect(s.swipeSeekPreview.value, const Duration(minutes: 1, seconds: 27));

      // 合并：三次拖动只发了一个 seek（第一个目标），其余只更新预览
      expect(requested, [const Duration(minutes: 1, seconds: 9)]);
      // 第一个落地后补发**最新**目标，中间目标被丢掉（不排队队形）
      gates.single.complete();
      await Future<void>.delayed(Duration.zero);
      expect(requested.last, const Duration(minutes: 1, seconds: 27));
      gates.last.complete();
    });

    test('cancelSwipe 撤销已发生的 seek 并清掉浮层（竖屏原先空实现）', () async {
      final s = await build();
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(400, 800);
      calls.clear();
      s.cancelSwipe();
      expect(calls, contains('seek:60000'), reason: '落点必须回到滑动起点');
      expect(s.swipeSeekData, isNull);
      expect(s.swipeSeekVisible, isFalse);
      expect(s.swipeSeekPreview.value, isNull);
    });

    test('cancelSwipe 未滑动过时不 seek（点按缩放不产生副作用）', () async {
      final s = await build();
      s.beginSwipe();
      calls.clear();
      s.cancelSwipe();
      expect(calls, isEmpty);
    });

    test('endSwipe 保留浮层数据 250ms 让淡出动画播完', () async {
      final s = await build();
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(80, 800);
      s.endSwipe();
      expect(s.swipeSeekVisible, isFalse);
      expect(s.swipeSeekData, isNotNull);
      await Future.delayed(const Duration(milliseconds: 300));
      expect(s.swipeSeekData, isNull);
    });

    test('endSwipe 补一次最终落点，预览随后交还给真实位置', () async {
      final s = await build();
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(80, 800);
      await Future<void>.delayed(Duration.zero); // 让拖动中的那次 seek 落地
      calls.clear();
      s.endSwipe();
      await Future<void>.delayed(Duration.zero);
      // 松手再发一次最终目标：拖动中最后一次可能还没轮到
      expect(calls, ['seek:69000']);
      expect(s.swipeSeekPreview.value, const Duration(minutes: 1, seconds: 9));
      // seek 落地后再让出预览，进度条由 mpv 真实位置接管
      await Future.delayed(const Duration(milliseconds: 250));
      expect(s.swipeSeekPreview.value, isNull);
    });

    test('discardSwipe 清掉预览与排队目标（切集不残留）', () async {
      final s = await build();
      fakePosition = const Duration(minutes: 1);
      s.beginSwipe();
      s.updateSwipe(80, 800);
      s.discardSwipe();
      expect(s.swipeSeekData, isNull);
      expect(s.swipeSeekPreview.value, isNull);
    });

    test('时长未知时不产生浮层（不 seek）', () async {
      final s = await build();
      fakeDuration = Duration.zero;
      s.beginSwipe();
      s.updateSwipe(400, 800);
      expect(s.swipeSeekData, isNull);
      expect(s.swipeSeekPreview.value, isNull);
      expect(calls, isEmpty);
    });
  });

  group('双指缩放 / 平移（D6 竖屏与横屏同口径）', () {
    ScaleUpdateDetails update({
      required double scale,
      double focalX = 400,
      double focalY = 300,
      Offset delta = Offset.zero,
    }) =>
        ScaleUpdateDetails(
          scale: scale,
          localFocalPoint: Offset(focalX, focalY),
          focalPointDelta: delta,
        );

    test('缩放区间 0.75–4.0（允许缩小时）', () async {
      final s = await build();
      expect(settings.enableShrinkVideo, isTrue);
      s.zoomStart();
      s.zoomUpdate(update(scale: 0.1), viewportWidth: 800, viewportHeight: 600);
      expect(s.zoomScale, 0.75);
      s.zoomStart();
      s.zoomUpdate(update(scale: 100), viewportWidth: 800, viewportHeight: 600);
      expect(s.zoomScale, 4.0);
    });

    test('禁止缩小时下限为 1.0', () async {
      await settings.setEnableShrinkVideo(false);
      final s = await build();
      s.zoomStart();
      s.zoomUpdate(update(scale: 0.2), viewportWidth: 800, viewportHeight: 600);
      expect(s.zoomScale, 1.0);
    });

    test('平移被钳制在画面内（不露黑边）', () async {
      final s = await build();
      s.zoomStart();
      s.zoomUpdate(update(scale: 2.0, delta: const Offset(9999, 9999)), viewportWidth: 800, viewportHeight: 600);
      // 2 倍时最大平移 = (2-1)*800/2 = 400，(2-1)*600/2 = 300
      expect(s.zoomOffset.dx, 400);
      expect(s.zoomOffset.dy, 300);
      final m = s.zoomMatrix(800, 600);
      expect(m.storage[0], 2.0); // 缩放分量
    });

    test('缩放回 1.0 时归中并视为未缩放（隐藏「还原画面」）', () async {
      final s = await build();
      s.zoomStart();
      s.zoomUpdate(update(scale: 2.0), viewportWidth: 800, viewportHeight: 600);
      s.zoomStart();
      s.zoomUpdate(update(scale: 0.5), viewportWidth: 800, viewportHeight: 600);
      s.zoomEnd();
      expect(s.zoomScale, 1.0);
      expect(s.zoomOffset, Offset.zero);
      expect(s.zoomed, isFalse);
    });

    test('resetZoom 立即还原', () async {
      final s = await build();
      s.zoomStart();
      s.zoomUpdate(update(scale: 3.0), viewportWidth: 800, viewportHeight: 600);
      expect(s.zoomed, isTrue);
      s.resetZoom();
      expect(s.zoomed, isFalse);
    });
  });

  group('AB 循环与画面翻转', () {
    late List<String> properties;

    /// 不带播放器、把 mpv 写入换成记录回调（与 [build] 同一思路）
    PlayerSessionState buildWithMpv() {
      properties = [];
      return PlayerSessionState(
        settings: settings,
        setSystemVolume: (_) async {},
        setWindowBrightness: (_) async {},
        setMpvVolume: (_) async {},
        setPlaybackRate: (_) async {},
        seek: (_) async {},
        setMpvProperty: (name, value) async => properties.add('$name=$value'),
      );
    }

    test('设置 A/B 点写入 mpv 属性（秒，三位小数）', () async {
      final s = buildWithMpv();
      await s.setAbLoopA(const Duration(milliseconds: 12345));
      await s.setAbLoopB(const Duration(seconds: 90));

      expect(s.abLoopA, const Duration(milliseconds: 12345));
      expect(s.abLoopB, const Duration(seconds: 90));
      expect(s.hasAbLoop, isTrue);
      expect(properties, ['ab-loop-a=12.345', 'ab-loop-b=90.000']);
    });

    test('单独清除端点只复位对应属性，另一个保留', () async {
      final s = buildWithMpv();
      await s.setAbLoopA(const Duration(seconds: 10));
      await s.setAbLoopB(const Duration(seconds: 20));
      properties.clear();

      await s.clearAbLoopA();
      expect(s.abLoopA, isNull);
      expect(s.abLoopB, const Duration(seconds: 20));
      expect(properties, ['ab-loop-a=no']);

      properties.clear();
      await s.clearAbLoopB();
      expect(s.hasAbLoop, isFalse);
      expect(properties, ['ab-loop-b=no']);
    });

    test('清除 AB 循环两端一起复位（切集走同一条）', () async {
      final s = buildWithMpv();
      await s.setAbLoopA(const Duration(seconds: 5));
      await s.setAbLoopB(const Duration(seconds: 8));
      properties.clear();

      await s.resetAbLoopForNewMedia();
      expect(s.abLoopA, isNull);
      expect(s.abLoopB, isNull);
      expect(properties, ['ab-loop-a=no', 'ab-loop-b=no']);
    });

    test('没设过端点时切集不写 mpv 属性', () async {
      final s = buildWithMpv();
      await s.resetAbLoopForNewMedia();
      expect(properties, isEmpty);
    });

    test('水平/垂直翻转只改共享状态（由播放页 Transform 生效）', () async {
      final s = buildWithMpv();

      s.setFlipHorizontal(true);
      expect(s.flipHorizontal, isTrue);
      expect(s.flipVertical, isFalse);

      s.setFlipVertical(true);
      expect(s.flipVertical, isTrue);

      s.setFlipHorizontal(false);
      expect(s.flipHorizontal, isFalse);
      expect(s.flipVertical, isTrue);

      // 翻转不写任何 mpv 属性/命令
      expect(properties, isEmpty);
    });
  });
}
