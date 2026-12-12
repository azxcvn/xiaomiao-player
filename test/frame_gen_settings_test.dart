import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/frame_gen_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 帧生成设置测试：默认值、开关/帧率持久化、mpv 取值、「记忆」语义、损坏数据防御。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FrameGenSettings.instance.resetForTest();
  });

  final s = FrameGenSettings.instance;

  test('默认值：关闭 + 60fps + 不记忆，mpv 取值为 0', () async {
    await s.ensureLoaded();
    expect(s.enabled, isFalse);
    expect(s.targetFps, FrameGenSettings.defaultTargetFps);
    expect(s.remember, isFalse);
    expect(s.mpvValue, '0');
  });

  test('档位清单不含已移除的实验档 55', () {
    expect(FrameGenSettings.targetFpsOptions, isNot(contains(55)));
    expect(
      FrameGenSettings.targetFpsOptions,
      [48, 60, 72, 90, 96, 120, 144],
    );
  });

  test('开启后 mpv 取值等于目标帧率', () async {
    await s.setEnabled(true);
    expect(s.enabled, isTrue);
    expect(s.mpvValue, '60');

    await s.setTargetFps(120);
    expect(s.targetFps, 120);
    expect(s.mpvValue, '120');

    await s.setEnabled(false);
    expect(s.mpvValue, '0');
  });

  test('非法帧率档位被忽略（含已移除的 55）', () async {
    await s.setTargetFps(144);
    expect(s.targetFps, 144);
    await s.setTargetFps(61);
    expect(s.targetFps, 144);
    await s.setTargetFps(0);
    expect(s.targetFps, 144);
    await s.setTargetFps(55);
    expect(s.targetFps, 144);
  });

  test('不记忆时重启：开关不恢复，目标帧率仍恢复', () async {
    await s.setEnabled(true);
    await s.setTargetFps(90);
    FrameGenSettings.instance.resetForTest();
    await s.ensureLoaded();
    expect(s.enabled, isFalse, reason: '默认不记忆，重开必须从关闭开始');
    expect(s.targetFps, 90, reason: '目标帧率是纯偏好，与记忆无关');
    expect(s.mpvValue, '0');
  });

  test('记忆开启时重启：开关与目标帧率都恢复', () async {
    await s.setRemember(true);
    await s.setEnabled(true);
    await s.setTargetFps(90);
    FrameGenSettings.instance.resetForTest();
    await s.ensureLoaded();
    expect(s.remember, isTrue);
    expect(s.enabled, isTrue);
    expect(s.targetFps, 90);
    expect(s.mpvValue, '90');
  });

  test('enterPlayer：不记忆时把本次会话的开关关掉', () async {
    await s.setEnabled(true);
    expect(s.enabled, isTrue);
    s.enterPlayer();
    expect(s.enabled, isFalse);
    expect(s.mpvValue, '0');
  });

  test('enterPlayer：记忆时保留开关', () async {
    await s.setRemember(true);
    await s.setEnabled(true);
    s.enterPlayer();
    expect(s.enabled, isTrue);
    expect(s.mpvValue, '60');
  });

  test('enterPlayer：本来就关着时不变、不重复通知', () async {
    await s.ensureLoaded();
    var notified = 0;
    s.addListener(() => notified++);
    s.enterPlayer();
    expect(s.enabled, isFalse);
    expect(notified, 0);
  });

  test('关掉记忆不影响本次已生效的开关（退出再进来才关）', () async {
    await s.setRemember(true);
    await s.setEnabled(true);
    await s.setRemember(false);
    expect(s.remember, isFalse);
    expect(s.enabled, isTrue, reason: '只改「下次是否恢复」');
    s.enterPlayer();
    expect(s.enabled, isFalse);
  });

  test('损坏数据：未知帧率回落默认值，不抛异常', () async {
    SharedPreferences.setMockInitialValues({
      'frame_gen_remember': true,
      'frame_gen_enabled': true,
      'frame_gen_target_fps': 37,
    });
    FrameGenSettings.instance.resetForTest();
    await s.ensureLoaded();
    expect(s.enabled, isTrue);
    expect(s.targetFps, FrameGenSettings.defaultTargetFps);
  });
}
