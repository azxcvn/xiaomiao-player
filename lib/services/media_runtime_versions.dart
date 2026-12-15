import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';

/// libmpv / FFmpeg / libplacebo 的运行时版本（设备信息页展示用）。
///
/// 三个版本号由 libmpv 自己的属性（`mpv-version` / `ffmpeg-version` /
/// `libplacebo-version`）提供，不是 Android 系统 API。项目平时只在播放页
/// 创建 media_kit 的 Player；这里为了在设备信息页也能读取，临时创建一个
/// 无视频输出、不加载媒体的 libmpv 实例，读完即销毁，并将结果缓存。
class MediaRuntimeVersions {
  final String mpv;
  final String ffmpeg;
  final String libplacebo;

  const MediaRuntimeVersions({
    this.mpv = '',
    this.ffmpeg = '',
    this.libplacebo = '',
  });

  /// 是否三个版本都没读到（用于测试与降级判断）
  bool get isEmpty =>
      mpv.trim().isEmpty && ffmpeg.trim().isEmpty && libplacebo.trim().isEmpty;

  static Future<MediaRuntimeVersions>? _cached;

  /// 读取一次并缓存；失败或非 Android 平台返回空值，不抛异常。
  static Future<MediaRuntimeVersions> load() => _cached ??= _probe();

  static Future<MediaRuntimeVersions> _probe() async {
    if (!Platform.isAndroid) return const MediaRuntimeVersions();
    NativePlayer? probe;
    try {
      MediaKit.ensureInitialized();
      // vo 默认 null：不挂画面、不初始化视频输出；不加载媒体。
      probe = NativePlayer(configuration: const PlayerConfiguration());
      await probe.waitForPlayerInitialization;
      final mpv = (await probe.getProperty('mpv-version')).trim();
      final ffmpeg = (await probe.getProperty('ffmpeg-version')).trim();
      final libplacebo = (await probe.getProperty('libplacebo-version')).trim();
      return MediaRuntimeVersions(
        mpv: mpv,
        ffmpeg: ffmpeg,
        libplacebo: libplacebo,
      );
    } catch (_) {
      // 读版本失败不影响设备信息页其余内容，展示占位符即可。
      return const MediaRuntimeVersions();
    } finally {
      try {
        await probe?.dispose();
      } catch (_) {}
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _cached = null;
  }
}
