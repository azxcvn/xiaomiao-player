import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 帧率联动：把补帧的目标帧率告诉系统。
///
/// 为什么需要：补帧只是让 mpv「按目标帧率产出画面」，屏幕那边由系统决定。
/// 厂商的帧率调度会在没有提示时把视频类 App 压在低帧率档（实测 OPPO：
/// 图层刷新周期 18.18ms = 55 Hz），于是 144 帧里大半上不了屏，观感就是
/// 「补了跟没补一样」。参考项目 Mpv∞ 也是主动发 `surface_frame_rate_hint`
/// 才在同一台机上顺的。
///
/// 失败一律静默：ROM 不认、面板没有该档位都不影响播放。
class DisplayFrameRateService {
  DisplayFrameRateService._();

  static const MethodChannel _channel = MethodChannel('moumou/video_info');

  /// [fps] 目标帧率；传 null 或 <= 0 表示恢复系统默认。
  static Future<void> apply(int? fps) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final target = (fps == null || fps <= 0) ? 0.0 : fps.toDouble();
      await _channel.invokeMethod<bool>('setSurfaceFrameRate', {
        'fps': target,
      });
      debugPrint('[帧率联动] 请求=${target <= 0 ? '系统默认' : '${target.toInt()} Hz'}');
    } catch (e) {
      debugPrint('[帧率联动] 请求失败: $e');
    }
  }
}
