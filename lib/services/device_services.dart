import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:moumou/models/storage_root.dart';
import 'package:moumou/models/subtitle_dir.dart';
import 'package:moumou/services/fast_thumbnails.dart';
import 'package:moumou/services/video_scanner.dart';
import 'package:path_provider/path_provider.dart';

/// 设备能力服务：系统音量 / 窗口亮度 / 任意时刻视频抓帧（本地文件）/ 画中画（PiP）。
///
/// - 音量/亮度/电池/画中画：走 [MethodChannel]（`moumou/video_info`，原生见 `MainActivity.kt`）；
/// - 抓帧：**FFmpeg 快速引擎**（自建 libmpv.so 内核的 `mk_thumbnail_grab`，
///   独立解码实例 + MediaCodec 硬解，与播放内核完全并行，单帧 ~85ms）。
///   RGBA 直通内存缓存与 UI，无磁盘缓存、无旧链路降级。
///
/// 纯数据层（无 UI），所有方法失败时返回 null / false，调用方自行降级。
class DeviceServices {
  DeviceServices._();

  static const MethodChannel _channel = MethodChannel('moumou/video_info');

  // ── 画中画（PiP）──────────────────────────────────────

  /// 设备是否支持画中画（API 26+ 且系统具备该特性），失败返回 false
  static Future<bool> isPipSupported() async {
    try {
      final ok = await _channel.invokeMethod<bool>('isPipSupported');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 进入画中画小窗；[aspectWidth]/[aspectHeight] 为约分后的整数宽高比
  /// （如 16/9，见 `utils/pip_aspect.dart` 的 [pipAspectRatio]）。
  /// 已在画中画时返回 true；不支持/失败返回 false。
  static Future<bool> enterPip({
    required int aspectWidth,
    required int aspectHeight,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'enterPip',
        {'aspectWidth': aspectWidth, 'aspectHeight': aspectHeight},
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 设置「返回桌面/上滑手势时自动进入画中画」（仅 API 31+ 生效，
  /// 旧系统静默忽略）。
  ///
  /// ⚠️ **本项目设计上不使用自动进小窗，全仓零调用点（勿擅自调用）**：
  /// 按 Home 一律「退后台 + 暂停」（用户明确要求，见播放页
  /// `didChangeAppLifecycleState` 的说明）；画中画只有一个入口——顶栏槽位／
  /// 「更多」里的**显式**「画中画」按钮（[enterPip]）。
  /// 上方注释「播放页进入时置 true、退出时置 false」是旧实现残留，已不成立。
  static Future<void> setAutoPipEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(
        'setAutoPipEnabled',
        {'enabled': enabled},
      );
    } catch (_) {
      // 旧系统/不支持时静默忽略
    }
  }

  /// 读取系统媒体音量，返回 0 – 100（百分比），失败返回 null
  static Future<double?> getSystemVolume() async {
    try {
      final v = await _channel.invokeMethod<double>('getSystemVolume');
      if (v == null) return null;
      return v.clamp(0.0, 100.0);
    } catch (_) {
      return null;
    }
  }

  /// 写入系统媒体音量（0 – 100），失败返回 false
  static Future<bool> setSystemVolume(double percent) async {
    try {
      await _channel.invokeMethod<void>(
        'setSystemVolume',
        {'volume': percent.clamp(0.0, 100.0)},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 动态色（壁纸取色，Material You）：返回系统壁纸主色 ARGB int。
  /// 需 Android 12+（但原生侧最小 API 27 也尝试取色）；失败返回 null。
  static Future<int?> getWallpaperPrimaryColor() async {
    try {
      final map = await _channel
          .invokeMapMethod<String, dynamic>('getWallpaperColors');
      if (map == null) return null;
      final v = map['primary'];
      if (v is int) return v;
      if (v is num) return v.toInt();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// 读取当前有效亮度（窗口已设亮度优先，否则系统亮度），0 – 1，失败返回 null
  static Future<double?> getBrightness() async {
    try {
      final v = await _channel.invokeMethod<double>('getBrightness');
      if (v == null || v < 0) return null;
      return v.clamp(0.0, 1.0);
    } catch (_) {
      return null;
    }
  }

  /// 设置窗口亮度（0 – 1）；传 null 恢复系统默认（-1）。
  /// 失败返回 false（如无窗口亮度权限的环境）。
  static Future<bool> setWindowBrightness(double? value) async {
    try {
      await _channel.invokeMethod<void>(
        'setWindowBrightness',
        {'brightness': value ?? -1.0},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 读取当前电池电量百分比（0 – 100，播放界面顶部信息行用）；
  /// 失败/不支持返回 null（调用方隐藏电量显示）。
  static Future<int?> getBatteryLevel() async {
    try {
      final v = await _channel.invokeMethod<int>('getBatteryLevel');
      if (v == null || v < 0) return null;
      return v.clamp(0, 100);
    } catch (_) {
      return null;
    }
  }

  /// 读取当前网络类型（播放界面顶部信息行「数据类型」图标用，工作.md 阶段1 第 1 点）。
  /// 返回 'wifi' / 'cellular' / 'ethernet' / 'none'；失败/无网络返回 'none'。
  static Future<String> getNetworkType() async {
    try {
      final v = await _channel.invokeMethod<String>('getNetworkType');
      return v ?? 'none';
    } catch (_) {
      return 'none';
    }
  }

  // ── 系统「自动旋转」开关（播放界面跟随手机方向）──────────
  //
  // 播放页进入时要**同步**决定初始方向（等一次通道往返会先闪一帧错误方向），
  // 故这里缓存一份：启动（`main()`）刷新一次，每次进播放页再刷新一次纠正
  //（用户可能在通知栏快捷开关里改过它，那不会触发 App 生命周期回调）。

  static bool? _cachedAutoRotateEnabled;

  /// 缓存的系统「自动旋转」状态（默认 true = 跟随；读不到时按跟随处理，
  /// 与 App 默认「不指定方向」的行为一致）
  static bool get cachedAutoRotateEnabled => _cachedAutoRotateEnabled ?? true;

  /// 读取系统「自动旋转」是否开启；读取失败返回 null（区分「关闭」与「读不到」）
  static Future<bool?> readAutoRotateEnabled() async {
    try {
      final v = await _channel.invokeMethod<int>('isAutoRotateEnabled');
      if (v == null || v < 0) return null;
      return v == 1;
    } catch (_) {
      return null;
    }
  }

  /// 刷新 [cachedAutoRotateEnabled]；读不到时保留上一次的值（首次保持默认 true）
  static Future<void> refreshAutoRotate() async {
    final v = await readAutoRotateEnabled();
    if (v != null) _cachedAutoRotateEnabled = v;
  }

  /// 请求本地网络权限（Android 16+ ACCESS_LOCAL_NETWORK，访问局域网 NAS/
  /// 自建弹幕服务器前调用）。Android 16 以下或已授权返回 true；拒绝返回 false。
  static Future<bool> requestLocalNetworkPermission() async {
    try {
      final granted =
          await _channel.invokeMethod<bool>('requestLocalNetworkPermission');
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  // ── 听视频后台播放（前台服务保活，工作.md 阶段1 第 2 点）────

  /// 启动后台播放前台服务：保活进程，使音频在退到后台后继续播放（像音乐播放器）。
  /// [title] 为通知标题（当前曲目名）。进入听视频界面时调用。
  static Future<void> startBackgroundPlayback({String title = ''}) async {
    try {
      await _channel.invokeMethod<void>(
        'startBackgroundPlayback',
        {'title': title},
      );
    } catch (_) {
      // 非 Android / 服务不可用时静默忽略（退后台可能暂停，不影响前台使用）
    }
  }

  /// 停止后台播放前台服务。退出听视频界面时调用。
  static Future<void> stopBackgroundPlayback() async {
    try {
      await _channel.invokeMethod<void>('stopBackgroundPlayback');
    } catch (_) {
      // 静默忽略
    }
  }

  // ── 字幕功能（工作.md 阶段1 第 3 点）──────────────────

  /// 当前 Android SDK 版本（外挂字幕按版本选文件选择器：≤11 系统选择器，>11 自建）
  static Future<int> getSdkInt() async {
    try {
      final v = await _channel.invokeMethod<int>('getSdkInt');
      return v ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// 主 ABI（原生 `Build.SUPPORTED_ABIS[0]`，如 `arm64-v8a`）。
  ///
  /// 更新弹窗按它标「推荐」的分包；拿不到返回空串（调用方不标推荐，不猜）。
  static Future<String> getPrimaryAbi() async {
    try {
      final abi = await _channel.invokeMethod<String>('getPrimaryAbi');
      return abi ?? '';
    } catch (_) {
      return '';
    }
  }

  /// 列举目录内容（自建文件选择器用）；**目录不存在 / 不可读返回 null**
  /// （区别于真实存在的空目录，供选择器识别死路径并向上回退），
  /// 成功返回条目列表（可能为空）。异常返回 null。
  static Future<List<SubtitleDirEntry>?> listDirectory(String path) async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>(
        'listDirectory',
        {'path': path},
      );
      if (list == null) return null;
      return [
        for (final item in list)
          if (item is Map)
            SubtitleDirEntry(
              name: (item['name'] as String?) ?? '',
              path: (item['path'] as String?) ?? '',
              isDirectory: (item['isDirectory'] as bool?) ?? false,
              size: ((item['size'] as num?) ?? 0).toInt(),
              modifiedMs: ((item['modifiedMs'] as num?) ?? 0).toInt(),
            ),
      ];
    } catch (_) {
      return null;
    }
  }

  /// 已挂载的存储卷根列表（内部存储 + SD 卡 / U 盘，内部存储恒排第一）；
  /// 枚举失败/非 Android 返回空列表。
  ///
  /// 自建文件选择器的「卷跳转」靠它：`/storage` 目录在 Android 11+ 上列不出来
  /// （「所有文件访问」只授权到各卷根），不枚举卷就永远发现不了外置卡
  /// （用户反馈 issue #3「媒体扫描与过滤返回上级，无法去往 TF 卡」）。
  /// 原生实现见 `MainActivity.getStorageRoots`。
  static Future<List<StorageRoot>> getStorageRoots() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getStorageRoots');
      if (list == null) return const [];
      return [
        for (final item in list)
          if (item is Map)
            StorageRoot(
              name: (item['name'] as String?) ?? '',
              path: (item['path'] as String?) ?? '',
              isPrimary: (item['isPrimary'] as bool?) ?? false,
              isRemovable: (item['isRemovable'] as bool?) ?? false,
            ),
      ].where((r) => r.path.isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }

  /// 系统字体列表（字幕字体设置用）；失败返回空列表。
  static Future<List<String>> getSystemFonts() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getSystemFonts');
      if (list == null) return const [];
      return [for (final f in list) if (f is String) f];
    } catch (_) {
      return const [];
    }
  }

  /// 把 content:// 字幕 uri 拷贝为应用内真实路径（libmpv 无法直接读 content://）；
  /// 返回真实绝对路径，失败返回 null。
  static Future<String?> copySubtitleFromUri(String uri, String name) async {
    try {
      return await _channel.invokeMethod<String>(
        'copySubtitleFromUri',
        {'uri': uri, 'name': name},
      );
    } catch (_) {
      return null;
    }
  }

  /// 把 content:// 弹幕 uri 拷贝为应用内真实路径（弹幕 XML 解析走 dart:io，
  /// 无法直接读 content://）；返回真实绝对路径，失败返回 null。
  static Future<String?> copyDanmakuFromUri(String uri, String name) async {
    try {
      return await _channel.invokeMethod<String>(
        'copyDanmakuFromUri',
        {'uri': uri, 'name': name},
      );
    } catch (_) {
      return null;
    }
  }

  /// 系统文件选择器分派的 SDK 上限：**Android 10（API 29）**。
  ///
  /// `sdk <= 29` 必须用系统 SAF 选择器，Android 11（API 30）起才用自建选择器：
  /// App 是 targetSdk 36 且没有 `requestLegacyExternalStorage`，Android 10 起是
  /// 分区存储，**非媒体文件**（字幕 .ass/.srt、弹幕 .xml、外挂音轨）拿不到真实
  /// 路径读取权；而「所有文件访问」（`MANAGE_EXTERNAL_STORAGE`）API 30 才有。
  /// 自建选择器走 `listDirectory` 真实路径，在 Android 10 及以下列不出/读不了
  /// 这些文件（参考项目小喵 player 同款边界：`isAndroid10OrBelow = SDK <= 29`）。
  ///
  /// 原先写的是 `<= 30`，把 Android 11 也算进了系统选择器那一档——而 Android 11
  /// 已经有「所有文件访问」、自建选择器完全可用，白白多受一份系统选择器的限制
  ///（用户反馈：Android 11 上 XML 弹幕被置灰）。
  static const int systemPickerMaxSdk = 29;

  /// 该 SDK 版本是否必须走系统文件选择器（见 [systemPickerMaxSdk]）
  static bool shouldUseSystemPicker(int sdkInt) =>
      sdkInt > 0 && sdkInt <= systemPickerMaxSdk;

  /// 打开系统文件选择器（ACTION_OPEN_DOCUMENT）：返回所选 content:// uri；
  /// 用户取消/不可用返回 null。
  ///
  /// MIME 白名单是**字幕**那一档（`text/*` / `application/*` / `*/*`）：
  /// 弹幕（.xml）走 [openDanmakuPicker]，音频走 [openAudioPicker]
  /// ——白名单窄了系统选择器会把文件置灰，用户点不动。
  static Future<String?> openDocumentPicker() async {
    try {
      return await _channel.invokeMethod<String>('openDocumentPicker');
    } catch (_) {
      return null;
    }
  }

  /// 打开「本地弹幕」系统文件选择器。
  ///
  /// ⚠️ 不能复用 [openDocumentPicker]：那条走的是字幕白名单，里面没有
  /// `text/xml` / `application/xml`，而 `.xml` 的 MIME 正是 `text/xml`——
  /// 系统选择器（DocumentsUI）会把不在 `EXTRA_MIME_TYPES` 里的文件**置灰**，
  /// 于是 Android 10 及以下的用户根本选不中 XML 弹幕（用户反馈的根因）。
  static Future<String?> openDanmakuPicker() async {
    try {
      return await _channel.invokeMethod<String>('openDanmakuPicker');
    } catch (_) {
      return null;
    }
  }

  /// 打开「音频」系统文件选择器（MIME 含 audio/*，.mp3/.m4a 等不再置灰）。
  static Future<String?> openAudioPicker() async {
    try {
      return await _channel.invokeMethod<String>('openAudioPicker');
    } catch (_) {
      return null;
    }
  }

  /// 把 content:// 音轨 uri 拷贝为应用内真实路径（libmpv 无法直接读 content://）；
  /// 返回真实绝对路径，失败返回 null。
  static Future<String?> copyAudioFromUri(String uri, String name) async {
    try {
      return await _channel.invokeMethod<String>(
        'copyAudioFromUri',
        {'uri': uri, 'name': name},
      );
    } catch (_) {
      return null;
    }
  }

  /// 选一张壁纸图片：调用**系统选择器**，原生侧按候选链挑第一个有承接方的
  /// （Android 13+ 的 Photo Picker → SAF → `ACTION_GET_CONTENT`），随即把图拷进
  /// 应用私有目录，返回**真实绝对路径**；取消返回 null。
  ///
  /// 这台设备连系统选择器都没有时抛 `PlatformException(code: NO_PICKER)`——
  /// 调用方要能区分「用户取消」和「没得选」，否则点了没反应会像卡死。
  static Future<String?> pickWallpaperImage() async {
    try {
      return await _channel.invokeMethod<String>('pickWallpaperImage');
    } on PlatformException catch (e) {
      if (e.code == 'NO_PICKER') rethrow;
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── 播放页方向预读（本地文件）──────────────────────────

  /// 预读本地视频的**编码宽高 + 旋转角**（原生 `MediaMetadataRetriever` 只读
  /// 文件头）：播放页一进去就能定好横/竖屏，不必等 mpv 上报 `videoParams`
  /// （那条要 0.5–1s，用户会看到「先横屏再转竖屏」）。
  ///
  /// 返回 null 表示「不知道」，调用方回落到原路径：
  /// - 非本地路径（含 `://` 的网络存储 / B 站在线流）：不发起通道调用；
  /// - 原生读不到（不支持的容器等）：宽高为 0 时也返回 null。
  static Future<({int width, int height, int rotation})?>
      probeVideoOrientation(String path) async {
    if (path.contains('://')) return null;
    final Map<Object?, Object?>? map;
    try {
      map = await _channel.invokeMapMethod<Object?, Object?>(
        'probeVideoOrientation',
        {'path': path},
      );
    } catch (_) {
      return null;
    }
    if (map == null) return null;
    final width = (map['width'] as num?)?.toInt() ?? 0;
    final height = (map['height'] as num?)?.toInt() ?? 0;
    if (width <= 0 || height <= 0) return null;
    return (
      width: width,
      height: height,
      rotation: (map['rotation'] as num?)?.toInt() ?? 0,
    );
  }

  /// 打开「字体」系统文件选择器：MIME 含 font/*（.ttf/.otf 不再置灰）。
  static Future<String?> openFontPicker() async {    try {
      return await _channel.invokeMethod<String>('openFontPicker');
    } catch (_) {
      return null;
    }
  }

  /// 打开哔哩哔哩客户端自动扫码（`bilibili://browser` 深链直接拉起，未安装返回 false）。
  static Future<bool> openBilibiliScan(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openBilibiliScan', {'url': url}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  // ── 外部打开视频（注册为系统播放器，工作.md）────────────

  /// 外部打开视频通知（原生 onNewIntent 推送 `onExternalVideo` 触发；
  /// App 顶层注册：收到后走 takeExternalVideo → resolveVideoUri → 播放）。
  static void Function()? onExternalVideo;

  /// 原生 → Dart 推送 handler 是否已安装（只装一次）
  static bool _nativeHandlerInstalled = false;

  /// `moumou/video_info` 的推送统一入口：一条通道只能装一个 handler，
  /// 所以外部打开视频与媒体库整盘补扫的增量推送都在这里分发。
  static void _ensureNativeCallHandler() {
    if (_nativeHandlerInstalled) return;
    _nativeHandlerInstalled = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onExternalVideo') {
        onExternalVideo?.call();
        return;
      }
      VideoScanner.handleNativeCall(call);
    });
  }

  /// 取走待处理的外部视频（冷启动 intent 暂存于原生侧；取后即清）。
  /// 返回 `{uri, title}`（title 可能为空串），无待处理返回 null。
  static Future<Map<String, String>?> takeExternalVideo() async {
    _ensureNativeCallHandler();
    try {
      final result =
          await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'takeExternalVideo',
      );
      if (result == null) return null;
      return {
        'uri': (result['uri'] as String?) ?? '',
        'title': (result['title'] as String?) ?? '',
      };
    } catch (_) {
      return null;
    }
  }

  /// 解析外部视频 uri 为可播放路径：content:// → 真实路径或拷贝缓存
  /// （后台线程，可能耗时）；file:// → 文件路径；http(s)/rtmp/rtsp 等
  /// 流媒体直链 → 原样返回。失败返回 null（调用方提示「无法打开」）。
  static Future<({String path, String title})?> resolveVideoUri(
    String uri,
  ) async {
    try {
      final result =
          await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'resolveVideoUri',
        {'uri': uri},
      );
      if (result == null) return null;
      final path = result['path'] as String?;
      if (path == null || path.isEmpty) return null;
      return (path: path, title: (result['title'] as String?) ?? '');
    } catch (_) {
      return null;
    }
  }

  /// 把 B 站 DASH 的 video.m4s + audio.m4s 合并成单个 mp4（原生 MediaMuxer 流直拷，
  /// 不重编码）。返回是否成功；成功会删除两个临时 m4s。
  static Future<bool> mergeM4s(
    String videoPath,
    String audioPath,
    String outputPath,
  ) async {
    try {
      return await _channel.invokeMethod<bool>('mergeM4s', {
            'video': videoPath,
            'audio': audioPath,
            'output': outputPath,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// 触发系统媒体库扫描单个文件（下载产物写盘后调用，工作.md 第 5 点）。
  /// 让 MediaStore 立即抽取时长/分辨率，避免列表里 duration=0 导致进度不显示。
  static Future<void> scanMediaFile(String path) async {
    try {
      await _channel.invokeMethod<void>('scanMediaFile', {'path': path});
    } catch (_) {
      // 扫描失败不阻断下载流程（getVideos 另有 MediaMetadataRetriever 时长兜底）
    }
  }

  /// 把字体 content:// uri 拷贝到应用私有 fonts/ 目录（libass 需真实路径），
  /// 返回真实绝对路径，失败返回 null。
  static Future<String?> copyFontFromUri(String uri, String name) async {
    try {
      return await _channel.invokeMethod<String>(
        'copyFontFromUri',
        {'uri': uri, 'name': name},
      );
    } catch (_) {
      return null;
    }
  }

  /// 读取字体文件内部家族名（libass 的 sub-font 按家族名匹配，非文件名）。
  /// 失败返回空串。
  static Future<String> getFontFamilyName(String path) async {
    try {
      return await _channel.invokeMethod<String>('getFontFamilyName', {
        'path': path,
      }) ?? '';
    } catch (_) {
      return '';
    }
  }

  /// 获取应用内部字体目录路径
  static Future<String> getFontsDirectory() async {
    try {
      final dir = await _channel.invokeMethod<String>('getFontsDirectory');
      if (dir != null && dir.isNotEmpty) return dir;
    } catch (_) {}
    try {
      final appDir = await getApplicationSupportDirectory();
      final fontDir = Directory('${appDir.path}/fonts');
      if (!await fontDir.exists()) {
        await fontDir.create(recursive: true);
      }
      return fontDir.path;
    } catch (_) {
      return '';
    }
  }

  /// 确保应用内部字体目录可用（路线 C：直通系统字库 /system/fonts）
  static Future<String> ensureDefaultFontCopied() async => '';

  /// 打开系统目录选择器（ACTION_OPEN_DOCUMENT_TREE）：返回所选目录 tree uri；
  /// 用户取消/不可用返回 null。
  static Future<String?> openFontDirectoryPicker() async {
    try {
      return await _channel.invokeMethod<String>('openFontDirectoryPicker');
    } catch (_) {
      return null;
    }
  }

  /// 把用户选中目录里所有 .ttf/.otf/.ttc/.otc 字体一次性拷贝到应用私有
  /// fonts/ 目录，返回成功拷贝的文件数（失败返回 0）。
  static Future<int> copyFontsFromDirectory(String uri) async {
    try {
      final n = await _channel.invokeMethod<int>(
        'copyFontsFromDirectory',
        {'uri': uri},
      );
      return n ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// 列出应用私有 fonts/ 目录内可用的字体（族名 + 文件名，按族名去重排序）。
  static Future<List<SubtitleFontEntry>> listFontEntries() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('listFontEntries');
      if (list == null) return const [];
      return [
        for (final item in list)
          if (item is Map)
            SubtitleFontEntry(
              family: (item['family'] as String?) ?? '',
              file: (item['file'] as String?) ?? '',
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// 清空应用私有 fonts/ 目录（清除已导入的字体文件）。
  static Future<void> clearFontsDirectory() async {
    try {
      await _channel.invokeMethod<void>('clearFontsDirectory');
    } catch (_) {}
  }

  // ── 任意时刻抓帧（FFmpeg 快速引擎，RGBA 直通）────────

  /// 抓帧缓存的时间桶（毫秒）：**四舍五入到整秒**，负值归零。
  ///
  /// 这是「缩略图缓存键」与「松手 seek 目标」共用的**唯一真值**——两者必须落在
  /// 同一时刻，否则「缩略图看到的画面」与「松手后落到的画面」会差最多 1 秒
  /// （截断分桶时恒定偏后，表现为松手后画面往前跳了一帧以上、再也看不到
  /// 刚才预览的那一帧）。
  ///
  /// 取四舍五入（而非截断）是为了让落点离手指位置最多偏 0.5 秒，手感更准；
  /// 抓帧走自建内核的 FFmpeg 独立解码实例、时间帧级精确，因此 seek 到这个
  /// 整数秒后屏幕上出现的正是该桶对应的那一帧。
  static int thumbnailBucketMs(int timeMs) {
    if (timeMs <= 0) return 0;
    return ((timeMs + 500) ~/ 1000) * 1000;
  }

  /// 提取本地视频 [path] 在 [timeMs] 时刻的画面（RGBA 帧，最长边约 [maxWidth]）。
  ///
  /// 按秒分桶 + 内存 LRU + 在飞去重；引擎不可用或被新请求顶掉时返回 null，
  /// 由调用方显示占位或邻近帧（[peekNearestFrame]）。
  static Future<FastThumbFrame?> getVideoFrameAt(
    String path,
    int timeMs, {
    int maxWidth = 320,
  }) async {
    if (timeMs < 0) return null;
    // 按秒分桶
    final bucketMs = thumbnailBucketMs(timeMs);
    final key = '$path|$bucketMs|$maxWidth';
    final cached = _frameCache[key];
    if (cached != null) {
      // LRU：读取时移到尾部 = 最近使用，淘汰时删头部最久未用
      _frameCache
        ..remove(key)
        ..[key] = cached;
      return cached;
    }
    final inflight = _inflight[key];
    if (inflight != null) return inflight;

    // 失败冷却：同 key 近期真实解码失败（非被顶掉）→ 直接返回 null，
    // 避免同一失败位置被反复拖动反复重解（对齐 mpvRx 10s 冷却）。
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastFail = _frameFailAt[key];
    if (lastFail != null) {
      if (now - lastFail < _frameFailCooldownMs) {
        return null;
      }
      // 已过冷却期，清除过期记录（P2-4）
      _frameFailAt.remove(key);
    }

    final future = _fetchFrame(path, bucketMs, maxWidth).then((result) {
      if (result.frame != null) {
        _frameCache[key] = result.frame!;
        _frameCacheBytes += result.frame!.rgba.lengthInBytes;
        _trimCache();
        _frameFailAt.remove(key);
      } else if (!result.stale) {
        // 真实解码失败（引擎不可用 / 解码失败）→ 记冷却时间戳（带过期清理与容量上限，P2-4）
        _recordFrameFailure(key, DateTime.now().millisecondsSinceEpoch);
      }
      return result.frame;
    });
    _inflight[key] = future;
    try {
      return await future;
    } finally {
      _inflight.remove(key);
    }
  }

  /// 内存缓存中查找精确秒桶的已生成帧（不触发任何解码）。
  /// 命中即**刷新 LRU 位置**（B4/P2-3：拖动热路径上的帧同样算「最近使用」，
  /// 否则来回拖动时刚看过的帧反被先淘汰，下一帧又要重解码 63–134ms）。
  static FastThumbFrame? peekFrame(
    String path,
    int timeMs, {
    int maxWidth = 320,
  }) {
    if (timeMs < 0) return null;
    final bucketMs = thumbnailBucketMs(timeMs);
    final key = '$path|$bucketMs|$maxWidth';
    final cached = _frameCache[key];
    if (cached == null) return null;
    _touchLru(key, cached);
    return cached;
  }

  /// 内存缓存中查找与 [timeMs] 最近且间隔不超过 [maxGapMs] 的已生成帧。
  /// 快速拖动时先显示最近帧（秒显），精确帧异步补齐。
  /// 命中即刷新 LRU 位置（B4/P2-3，同 [peekFrame]）。
  static ({FastThumbFrame frame, int bucketMs})? peekNearestFrame(
    String path,
    int timeMs, {
    int maxWidth = 320,
    int maxGapMs = 3000,
  }) {
    if (timeMs < 0) return null;
    final bucketMs = thumbnailBucketMs(timeMs);
    final prefix = '$path|';
    final suffix = '|$maxWidth';
    ({FastThumbFrame frame, int bucketMs})? best;
    String? bestKey;
    var bestGap = maxGapMs + 1;
    for (final entry in _frameCache.entries) {
      if (!entry.key.startsWith(prefix) || !entry.key.endsWith(suffix)) {
        continue;
      }
      final b = int.tryParse(
        entry.key.substring(prefix.length, entry.key.length - suffix.length),
      );
      if (b == null) continue;
      final gap = (b - bucketMs).abs();
      if (gap < bestGap) {
        bestGap = gap;
        best = (frame: entry.value, bucketMs: b);
        bestKey = entry.key;
      }
    }
    if (best != null && bestKey != null) _touchLru(bestKey, best.frame);
    return best;
  }

  /// 测试用：向内存缓存注入一帧（模拟预生成/已解码）
  @visibleForTesting
  static void debugPutFrame(String path, int timeMs, FastThumbFrame frame) {
    final bucketMs = thumbnailBucketMs(timeMs);
    final key = '$path|$bucketMs|320';
    _frameCache[key] = frame;
    _frameCacheBytes += frame.rgba.lengthInBytes;
    _trimCache();
  }

  /// 测试用：清空内存缓存
  @visibleForTesting
  static void debugClearFrames() {
    _frameCache.clear();
    _frameCacheBytes = 0;
    _inflight.clear();
    _frameFailAt.clear();
  }

  /// 抓帧实现：FFmpeg 快速引擎（独立 isolate 解码，RGBA 直出，无编码往返）。
  /// 引擎不可用（内核未替换/非 Android）/失败/被新请求顶掉 → frame null。
  /// [GrabOutcome.stale] 区分「被顶掉」与「真实失败」。
  static Future<GrabOutcome> _fetchFrame(
    String path,
    int timeMs,
    int maxWidth,
  ) async {
    final sw = Stopwatch()..start();
    final result = await FastThumbnails.grab(
      path,
      timeMs / 1000.0,
      dimension: maxWidth.clamp(64, 4096),
      useHwdec: true,
    );
    sw.stop();
    final frame = result.frame;
    if (frame != null) {
      debugPrint('[Thumb] fast OK ${frame.rgba.lengthInBytes}B '
          '${frame.width}x${frame.height} ${sw.elapsedMilliseconds}ms');
    } else {
      debugPrint('[Thumb] fast ${result.stale ? 'stale' : 'null'} '
          '${sw.elapsedMilliseconds}ms');
    }
    return result;
  }

  /// Dart 侧缩略图 LRU（约 32 MB，按 RGBA 字节计，对齐 mpvRx 32MB LruCache）
  /// LinkedHashMap 按插入序维护：新帧插尾部，命中时 remove+put 移到尾部，
  /// 淘汰时删头部（最久未用，risk_audit #7 修复——原先按「最早插入」删，
  /// 快速来回拖动时可能淘汰掉马上要用的帧）。
  static const int _frameCacheMaxBytes = 32 * 1024 * 1024;
  static final Map<String, FastThumbFrame> _frameCache = {};
  static final Map<String, Future<FastThumbFrame?>> _inflight = {};

  /// 失败冷却（毫秒）：同 key 真实解码失败后，此窗口内不再重发引擎请求。
  static const int _frameFailCooldownMs = 10 * 1000;

  /// 真实解码失败时间戳（epoch ms）：被顶掉（stale）不计入。
  static final Map<String, int> _frameFailAt = {};

  /// 失败冷却表容量上限（防无上限内存增长，P2-4）
  static const int _frameFailMaxEntries = 256;

  /// 记录真实解码失败：先清理过期条目，若仍超限则淘汰最旧条目（LinkedHashMap 保持插入序）。
  static void _recordFrameFailure(String key, int now) {
    _frameFailAt.removeWhere((_, time) => now - time >= _frameFailCooldownMs);
    while (_frameFailAt.length >= _frameFailMaxEntries) {
      _frameFailAt.remove(_frameFailAt.keys.first);
    }
    _frameFailAt[key] = now;
  }

  @visibleForTesting
  static int get debugFrameFailCount => _frameFailAt.length;

  @visibleForTesting
  static void debugPutFrameFailure(String key, int timestamp) {
    _recordFrameFailure(key, timestamp);
  }

  @visibleForTesting
  static bool debugHasFrameFailure(String key) => _frameFailAt.containsKey(key);

  static int _frameCacheBytes = 0;

  static void _trimCache() {
    while (_frameCacheBytes > _frameCacheMaxBytes &&
        _frameCache.isNotEmpty) {
      final key = _frameCache.keys.first;
      _frameCacheBytes -= _frameCache.remove(key)!.rgba.lengthInBytes;
    }
  }

  /// LRU「访问即刷新」：命中时把该 key 移到尾部（最近使用），
  /// [_trimCache] 淘汰时删头部最久未用（B4/P2-3）
  static void _touchLru(String key, FastThumbFrame frame) {
    if (_frameCache.remove(key) == null) return;
    _frameCache[key] = frame;
  }

  /// 清空 Dart 内存缓存（「清除所有缓存」时调用）
  static void clearFrameCache() {
    debugClearFrames();
  }

  // ── 设备硬件与编解码能力检测（工作.md 迁移功能）────────────

  /// 读取设备硬件与编解码能力（屏幕 HDR / 关键编码器 / 解码器清单）。
  /// 返回原生结构化 Map（见 `DeviceCapabilities.kt`）；失败返回 null。
  static Future<Map<String, dynamic>?> getDeviceCapabilities() async {
    try {
      return await _channel
          .invokeMapMethod<String, dynamic>('getDeviceCapabilities');
    } catch (_) {
      return null;
    }
  }

  /// 整应用重启（解码配置修改后一键重启，工作.md 迁移功能）。
  /// 触发原生 `restartApp`（拉新 Task 清栈 + 结束进程）。
  static Future<void> restartApp() async {
    try {
      await _channel.invokeMethod<void>('restartApp');
    } catch (_) {
      // 重启失败静默（调用方已弹确认框）
    }
  }
}

/// 已导入的自定义字体条目（字幕字体选择列表用，工作.md 第 1 点）。
class SubtitleFontEntry {
  /// libass `sub-font` 匹配用的家族名（truetypeparser 解析，非文件名）。
  final String family;

  /// 私有 fonts/ 目录内的字体文件名（展示用）。
  final String file;

  const SubtitleFontEntry({required this.family, required this.file});
}
