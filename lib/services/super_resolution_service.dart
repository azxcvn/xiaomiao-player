import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:media_kit/media_kit.dart';
import 'package:moumou/models/super_resolution_mode.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/player_shader_pipeline.dart';
import 'package:moumou/utils/anime4k_patch.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 超分辨率服务：管理模式与质量选择 + 线条滤镜 + 记忆开关（持久化）+
/// 把 Anime4K 着色器从 assets 拷贝到应用目录 + 通过 mpv glsl-shaders
/// 应用到播放器。
///
/// 4K/8K 视频硬性禁用超分（[isAnime4kResolutionBlocked]），不再提供开关；
/// GPU-Next 渲染下同样不可用（[DecodeSettings.gpuNext]）。
///
/// 全局单例（同 [PlayerControlsSettings] 模式），ChangeNotifier + shared_preferences
/// 持久化；播放页的超分面板与设置页共同监听。
///
/// 记忆语义（参考 mpv-android-anime4k）：
/// - 「记忆超分模式」默认关闭：每次启动播放器都从关闭/均衡开始；
/// - 开启后：自动应用上次设置的超分模式与超分质量到所有视频；
/// - 无论开关状态，最近一次手动设置的「模式/质量」都会记录为 last，
///   供开启记忆时恢复。
///
/// 着色器必须以「文件绝对路径」交给 mpv（libmpv 不支持直接读 assets），
/// 所以首次使用前把 assets/shaders 下的 .glsl **优化后**拷贝到应用支持目录，
/// 之后直接复用（优化逻辑见 `utils/anime4k_patch.dart`，§4.25）。
class SuperResolutionService extends ChangeNotifier {
  static final SuperResolutionService instance = SuperResolutionService._();

  SuperResolutionService._();

  static const _keyLastMode = 'super_resolution_last_mode';
  static const _keyLastQuality = 'super_resolution_last_quality';
  static const _keyRemember = 'super_resolution_remember';
  static const _keyDarken = 'super_resolution_darken';
  static const _keyThin = 'super_resolution_thin';
  static const _keyDeblur = 'super_resolution_deblur';

  SuperResolutionMode _mode = SuperResolutionMode.off;
  SuperResolutionQuality _quality = SuperResolutionQuality.balanced;
  SuperResolutionMode _lastMode = SuperResolutionMode.off;
  SuperResolutionQuality _lastQuality = SuperResolutionQuality.balanced;
  bool _remember = false;
  bool _darken = false;
  bool _thin = false;
  bool _deblur = false;
  Directory? _shadersDirectory;

  /// 读盘 Future（[ensureLoaded] 缓存；null = 尚未开始加载）
  Future<void>? _loadFuture;

  /// 当前超分模式
  SuperResolutionMode get mode => _mode;

  /// 当前超分质量档（流畅/均衡/高清，默认均衡）
  SuperResolutionQuality get quality => _quality;

  /// 是否记忆超分模式（默认关闭；开启后自动应用上次设置到所有视频）
  bool get remember => _remember;

  /// 线条加深（默认关闭；全局持久化，不受「记忆超分模式」影响）
  bool get darken => _darken;

  /// 线条细化（默认关闭；全局持久化）
  bool get thin => _thin;

  /// 去模糊（默认关闭；全局持久化）
  bool get deblur => _deblur;

  /// 着色器所在目录（[apply] 内部保证已就绪；拷贝失败时为 null）
  Directory? get shadersDirectory => _shadersDirectory;

  /// 确保已从磁盘加载。
  ///
  /// setter 首行与 `main.dart` 共享同一 load Future：防止「启动读盘尚未完成、
  /// 用户刚在超分面板选的档位被 [load] 覆盖」（§4.1/§7「设置单例 load 竞态 →
  /// `ensureLoaded()` + 全部 setter 首行 await」约定；本服务此前是全仓唯一
  /// 绕过该约定的单例）。
  Future<void> ensureLoaded() => _loadFuture ??= load();

  /// 启动时加载（main.dart 调用）。
  /// 记忆开启 → 恢复上次的模式+质量；关闭 → 回到关闭/均衡。
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _lastMode = SuperResolutionMode.byId(prefs.getString(_keyLastMode));
    _lastQuality = SuperResolutionQuality.fromIndex(prefs.getInt(_keyLastQuality));
    _remember = prefs.getBool(_keyRemember) ?? false;
    _darken = prefs.getBool(_keyDarken) ?? false;
    _thin = prefs.getBool(_keyThin) ?? false;
    _deblur = prefs.getBool(_keyDeblur) ?? false;
    if (_remember) {
      _mode = _lastMode;
      _quality = _lastQuality;
    } else {
      _mode = SuperResolutionMode.off;
      _quality = SuperResolutionQuality.balanced;
    }
    notifyListeners();
  }

  /// 切换模式；总是记录为「上次设置」（供记忆开启时恢复），
  /// [player] 非空时立即应用到播放器。
  Future<void> setMode(SuperResolutionMode mode, {Player? player}) async {
    await ensureLoaded();
    _mode = mode;
    _lastMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastMode, mode.id);
    if (player != null) {
      await apply(player);
    }
  }

  /// 切换质量档（流畅/均衡/高清）；总是记录为「上次设置」，
  /// 非关闭且 [player] 非空时用新质量重建着色器链并重新应用。
  Future<void> setQuality(SuperResolutionQuality quality,
      {Player? player}) async {
    await ensureLoaded();
    _quality = quality;
    _lastQuality = quality;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastQuality, quality.index);
    if (player != null && _mode != SuperResolutionMode.off) {
      await apply(player);
    }
  }

  /// 线条加深开关（全局持久化）；[player] 非空且当前开着超分时立即重建链。
  Future<void> setDarken(bool darken, {Player? player}) async {
    await ensureLoaded();
    if (_darken == darken) return;
    _darken = darken;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarken, darken);
    if (player != null && _mode != SuperResolutionMode.off) {
      await apply(player);
    }
  }

  /// 线条细化开关（全局持久化）
  Future<void> setThin(bool thin, {Player? player}) async {
    await ensureLoaded();
    if (_thin == thin) return;
    _thin = thin;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyThin, thin);
    if (player != null && _mode != SuperResolutionMode.off) {
      await apply(player);
    }
  }

  /// 去模糊开关（全局持久化）
  Future<void> setDeblur(bool deblur, {Player? player}) async {
    await ensureLoaded();
    if (_deblur == deblur) return;
    _deblur = deblur;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDeblur, deblur);
    if (player != null && _mode != SuperResolutionMode.off) {
      await apply(player);
    }
  }

  /// 记忆超分模式开关（默认关闭）。
  /// 开启：立即恢复上次的模式+质量；关闭：当前会话回到关闭/均衡。
  /// [player] 非空时把变化立即应用到播放器（关闭记忆 → 清除着色器）。
  Future<void> setRemember(bool remember, {Player? player}) async {
    await ensureLoaded();
    if (_remember == remember) return;
    _remember = remember;
    if (remember) {
      _mode = _lastMode;
      _quality = _lastQuality;
    } else {
      _mode = SuperResolutionMode.off;
      _quality = SuperResolutionQuality.balanced;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemember, remember);
    if (player != null) {
      await apply(player);
    }
  }

  /// 进入播放器时调用（播放页 initState）：未开启记忆时，本次会话
  /// 从「关闭 / 均衡」开始 —— 无论上次会话/上次视频设置过什么，
  /// 退出播放或重启后都回到默认关闭（记忆开启时保持上次设置）。
  void enterPlayer() {
    if (!_remember) {
      _mode = SuperResolutionMode.off;
      _quality = SuperResolutionQuality.balanced;
      notifyListeners();
    }
  }

  /// 把当前模式应用到 [player]（打开媒体后调用；切档/下一集后重放）。
  ///
  /// 链路统一交给 [PlayerShaderPipeline]（拼 超分 → 后处理 的完整链），
  /// 避免与后处理互相覆盖 `glsl-shaders`。
  ///
  /// 三道闸门，任一不满足都只清空超分链（后处理链仍由 pipeline 保留）：
  /// 1. **GPU-Next 渲染下不可用**（设置页「启用 GPU-Next」弹窗即此承诺）；
  /// 2. 超分模式为「关闭」；
  /// 3. **4K/8K 硬性禁用**——必须在分辨率已知时判定，见 [_waitVideoSize]。
  Future<void> apply(Player player) async {
    try {
      // ⚠️ 取原生实例也要在 try 内：`as NativePlayer` 在非原生平台会抛
      // TypeError，落在 try 外就逃出本方法「失败即静默」的契约，把调用方
      // （打开媒体 / 切歌）的后续流程一起打断（P3）。
      final native = player.platform as NativePlayer;
      await native.waitForPlayerInitialization;
      await native.waitForVideoControllerInitializationIfAttached;
      // GPU-Next 渲染器下超分不可用
      if (!shouldApplySuperResolution(
        gpuNext: DecodeSettings.instance.gpuNext,
        mode: _mode,
        width: 0, // 分辨率未知：下面等 videoParams 到齐后单独判定
        height: 0,
        allowUnknownSize: true,
      )) {
        await PlayerShaderPipeline.instance.setAnime(player, const []);
        return;
      }
      // 纯音频（有音轨、无视频轨）等分辨率也等不到，直接跳过，避免白等超时
      final tracks = player.state.tracks;
      if (tracks.video.isEmpty && tracks.audio.isNotEmpty) {
        await PlayerShaderPipeline.instance.setAnime(player, const []);
        return;
      }
      // 4K/8K 硬性禁用。
      // ⚠️ 不能读 `state.width/height`：mpv 要到视频解码器出第一帧才上报，
      // `open` 之后这段时间它们是 0，而 0 会被 [isAnime4kResolutionBlocked]
      // 放行（避免误杀未知尺寸）——「记忆超分模式」重开 4K/8K 时正是踩在这里，
      // 限制被绕过。所以先等 videoParams 到齐再判定；仍未知则不加载（宁可不开）。
      final (width, height) = await _waitVideoSize(player);
      if (!shouldApplySuperResolution(
        gpuNext: false,
        mode: _mode,
        width: width,
        height: height,
      )) {
        await PlayerShaderPipeline.instance.setAnime(player, const []);
        return;
      }
      final dir = await _ensureShadersCopied();
      final chain = buildAnime4KChain(
        _mode,
        _quality,
        darken: _darken,
        thin: _thin,
        deblur: _deblur,
      );
      final paths = chain.map((s) => p.join(dir.path, s)).toList();
      await PlayerShaderPipeline.instance.setAnime(player, paths);
    } catch (e) {
      // 播放器未就绪 / 渲染器不支持时静默失败，不打断播放
      debugPrint('SuperResolutionService: failed to apply shaders: $e');
    }
  }

  /// 等待播放器上报**原始**画面分辨率（`videoParams` 的 w/h，未经 aspect
  /// 与旋转修正），最多 [timeout]；超时返回 `(0, 0)`。
  ///
  /// 只在需要判定 4K/8K 时调用（超分已开启），默认关闭的路径不会有这次等待。
  Future<(int, int)> _waitVideoSize(
    Player player, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final params = player.state.videoParams;
    final w0 = params.w ?? 0;
    final h0 = params.h ?? 0;
    if (w0 > 0 && h0 > 0) return (w0, h0);
    final completer = Completer<(int, int)>();
    final sub = player.stream.videoParams.listen((p) {
      final w = p.w ?? 0;
      final h = p.h ?? 0;
      if (w > 0 && h > 0 && !completer.isCompleted) {
        completer.complete((w, h));
      }
    });
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete((0, 0));
    });
    try {
      return await completer.future;
    } finally {
      timer.cancel();
      await sub.cancel();
    }
  }

  /// 测试用：恢复默认值（单例在测试间共享，避免状态泄漏）
  @visibleForTesting
  void reset() {
    _mode = SuperResolutionMode.off;
    _quality = SuperResolutionQuality.balanced;
    _lastMode = SuperResolutionMode.off;
    _lastQuality = SuperResolutionQuality.balanced;
    _remember = false;
    _darken = false;
    _thin = false;
    _deblur = false;
    _loadFuture = null; // 让下一个用例重新走一次 load
    notifyListeners();
  }

  /// 确保 assets/shaders 下的 .glsl 已**优化后**拷贝到应用支持目录。
  ///
  /// 安装期一次性改写（§4.25）：注入 mediump/highp 精度限定符 + 合并
  /// C.R.E.L.U. 重复采样，运行期零成本。用 `.patch_version` 记录已写入的
  /// 补丁版本——算法升级（[kAnime4kPatchVersion] 变化）后旧着色器会被重新
  /// 拷贝并重写，用户无需清数据。
  Future<Directory> _ensureShadersCopied() async {
    final dir = _shadersDirectory ?? await _createShadersDirectory();
    _shadersDirectory = dir;

    // 枚举全部 mode × quality 组合 + 可选线条滤镜用到的着色器文件
    final needed = <String>{
      ...kAnime4kFilterShaderNames,
      for (final m in SuperResolutionMode.values)
        for (final q in SuperResolutionQuality.values)
          ...buildAnime4KChain(m, q),
    };
    final versionFile = File(p.join(dir.path, _patchVersionFile));
    final needsRepatch = await _readPatchVersion(versionFile) !=
        kAnime4kPatchVersion;
    for (final name in needed) {
      final target = File(p.join(dir.path, name));
      if (!needsRepatch && await target.exists()) continue;
      try {
        final data = await rootBundle.load('assets/shaders/$name');
        final bytes =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        final String? source;
        try {
          source = utf8.decode(bytes);
        } catch (_) {
          // 非 UTF-8 文本：原样落盘，不冒险改写
          await target.writeAsBytes(bytes, flush: true);
          continue;
        }
        await target.writeAsString(
          optimizeAnime4kShader(name, source),
          flush: true,
        );
      } catch (e) {
        debugPrint('SuperResolutionService: copy shader $name failed: $e');
      }
    }
    if (needsRepatch) {
      try {
        await versionFile.writeAsString('$kAnime4kPatchVersion', flush: true);
      } catch (e) {
        debugPrint('SuperResolutionService: write patch version failed: $e');
      }
    }
    return dir;
  }

  static const _patchVersionFile = '.patch_version';

  /// 读取已写入的补丁版本（缺失/损坏按 0 处理 → 触发重写）
  Future<int> _readPatchVersion(File file) async {
    try {
      if (!await file.exists()) return 0;
      return int.tryParse((await file.readAsString()).trim()) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<Directory> _createShadersDirectory() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory(p.join(support.path, 'anime_shaders'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}

/// 超分是否应当加载（纯函数，[SuperResolutionService.apply] 的三道闸门）：
///
/// - [gpuNext]：GPU-Next 渲染下超分不可用；
/// - [mode]：模式为「关闭」；
/// - [width] / [height]：4K/8K 硬性禁用。尺寸未知（≤0）时默认**不加载**——
///   视频分辨率还没上报时无法证明它不是 4K/8K，宁可不生效也不要误开；
///   [allowUnknownSize] 为真则在未知尺寸时放行，供调用方先只判前两道闸门。
bool shouldApplySuperResolution({
  required bool gpuNext,
  required SuperResolutionMode mode,
  required int width,
  required int height,
  bool allowUnknownSize = false,
}) {
  if (gpuNext) return false;
  if (mode == SuperResolutionMode.off) return false;
  if (width <= 0 || height <= 0) return allowUnknownSize;
  return !isAnime4kResolutionBlocked(width, height);
}
