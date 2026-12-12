/// 每次 `open` 之前的 mpv 缓存/网络调参（§4.26，对齐 mpvRx `initOptions`）。
///
/// 抽成独立函数而不是留在播放页：**任何**打开媒体的地方（横屏播放页、
/// 听视频切歌……）都必须在 `open` 之前写一次——解封装缓存与重连参数只在
/// 打开文件时生效，漏写就会沿用上一首/上一档的参数（本地↔在线切换尤其明显）。
///
/// **同一次调用也会写入播放器级固定属性**（[applyPreOpenPlayerProperties]：
/// `hr-seek` / `gpu-api` / `profile`）——它们是同一类「必须早于 open」的属性，
/// 收口在一处就不会再出现「有的属性在 open 前、有的在 open 后」的竞速
/// （历史 bug：`gpu-api=vulkan` 落在 open 之后 → 播放中途重配视频输出）。
library;

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/frame_gen_settings.dart';
import 'package:moumou/services/player_renderer_settings.dart';
import 'package:moumou/services/tls_ca_bundle.dart';
import 'package:moumou/utils/decode_policy.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/utils/mpv_tuning.dart';

/// 把 [buildMpvTuning] 的结果写进 [player]；[path] 用于判定本地/在线档。
///
/// `demuxer-lavf-o`（含 ffmpeg 协议白名单）由 [buildDemuxerLavfO] **整串重建**：
/// 早期写法是「读 mpv 现值再合并」，但 mpv 读回来时方括号会丢，合并会把
/// `protocol_whitelist=[udp,rtp,…]` 切碎成只剩 `udp`，导致所有 http/https 被
/// ffmpeg 拒绝（在线播放全灭，本地不受影响）——2026-10 实测定位并改掉。
///
/// 失败一律静默（播放器未就绪 / 属性不支持）：调参是优化项，不该阻断起播。
Future<void> applyPlaybackTuning(Player player, String path) async {
  // 播放器级固定属性（渲染后端 / profile / 精确 seek）：与调参同一时机，
  // 保证在随后的 open 之前完成（见文件头说明）。
  //
  // ⚠️ 必须先 `ensureLoaded()`：DecodeSettings 在 main.dart 里是**异步**载入的，
  // 直接读会拿到默认值（gpuNext=false）→ 用户开了 GPU-next/Vulkan 却不生效。
  // 原先读它的地方在 initState 的更晚阶段，偶然避开了这个窗口；收口到这里后
  // 变成必然要等（本函数每次 open 前都会 await，成本仅首次一次读盘）。
  final decode = DecodeSettings.instance;
  await decode.ensureLoaded();
  // 帧生成：也在这里定一次（内核侧是 vo 子选项，open 前写入最稳）
  final frameGen = FrameGenSettings.instance;
  await frameGen.ensureLoaded();
  await applyPreOpenPlayerProperties(
    player,
    gpuNext: decode.gpuNext,
    useVulkan: decode.useVulkan,
    presetProfile: decode.preset.profile,
    frameGenValue: frameGen.mpvValue,
    // 解码链按「档位 + 渲染后端」在开播前定一次（不再事后读 hwdec-current 改设置）
    hwdecChain: preferredDecodeChain(
      decode.mode,
      usesVulkan: decode.gpuNext && decode.useVulkan,
    ),
  );

  try {
    final native = player.platform as NativePlayer;
    await native.waitForPlayerInitialization;
    // CA 证书库（首次从 assets 拷到沙盒；失败返回 null → 不写该属性）
    final tlsCaFile = await TlsCaBundle.ensurePath();
    final tuning = buildMpvTuning(
      isOnline: isOnlineMedia(path),
      tlsCaFile: tlsCaFile,
    );
    // 帧生成必须是 display-sync：内核里 `motion_interpolation_needed()` 与
    // `can_interpolate` 都要求 `frame->display_synced`，而默认的
    // `video-sync=audio` 会让它恒为 false（补帧永远不合成）。
    if (frameGen.enabled) {
      tuning['video-sync'] = 'display-resample';
      // Android 上 mpv 不一定能自己测出刷新率；测不出时 display-sync 不激活，
      // 补帧恒不合成。用 Flutter 侧读到的刷新率补上。
      // 本内核的选项名是 `display-fps-override`（FongMi 用它替换了上游的
      // `display-fps`，见 video/out/options.c）；写错名字会静默无效。
      if (frameGen.displayFps > 0) {
        tuning['display-fps-override'] =
            frameGen.displayFps.toStringAsFixed(3);
      }
    }
    for (final entry in tuning.entries) {
      await native.setProperty(entry.key, entry.value);
    }
  } catch (e) {
    // 播放器未就绪 / 属性不支持时静默失败，不影响播放
    debugPrint('applyPlaybackTuning: failed: $e');
  }
}
