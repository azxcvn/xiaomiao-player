import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 帧生成（MEMC）设置：全局单例，ChangeNotifier + shared_preferences 持久化。
///
/// 对应内核里的 `motion-interpolation`（FongMi motion 补丁引入，取值 0–240：
/// `0` = 关闭，其余为目标帧率）。档位对齐参照项目（48/60/72/90/96/120/144），
/// ≥90 会在面板里给性能提示。
///
/// ## 生效条件（缺一个都静默不生效）
///
/// - 渲染器必须是 `vo=gpu-next`（见 [DecodeSettings.gpuNext]）；
/// - 后端必须是 Vulkan（见 [DecodeSettings.useVulkan]）；
/// - 内核必须编入了 `motion.c`（本项目自编内核的 memc 变体）。
///
/// ## 记忆
///
/// 默认**不记忆**：每次进入播放器都从关闭开始（[enterPlayer]），避免「开关开着
/// 却没生效」的假状态。开启 [remember] 后开关状态才跨播放保留，并由播放页在
/// `open` 之后重新写入 mpv（mpv 侧选项不跨播放实例保留，不写就等于没开）。
///
/// ## 为什么写 `options/motion-interpolation`
///
/// 它是 **vo=gpu-next 的子选项**，不是普通属性：`mpv_set_property("motion-interpolation")`
/// 会直接报「属性不存在」。mpv 提供了 `options/<name>` 这个属性命名空间，可把任意
/// option 当属性写，并触发 vo 重新读取（`update_render_options` → `update_motion_options`
/// 会重建 motion 实例），所以运行时切换也能立即生效。
class FrameGenSettings extends ChangeNotifier {
  static final FrameGenSettings instance = FrameGenSettings._();

  FrameGenSettings._();

  /// 可选目标帧率档位（顺序即展示序）
  static const List<int> targetFpsOptions = [48, 60, 72, 90, 96, 120, 144];

  /// 默认目标帧率
  static const int defaultTargetFps = 60;

  /// 高帧率告警线（≥ 该值在面板里提示发热）
  static const int highFpsWarnFrom = 90;

  Future<void>? _loadFuture;

  /// 确保已从磁盘加载完成（并发调用共享同一 Future）
  Future<void> ensureLoaded() => _loadFuture ??= load();

  static const _keyEnabled = 'frame_gen_enabled';
  static const _keyTargetFps = 'frame_gen_target_fps';
  static const _keyRemember = 'frame_gen_remember';

  bool _enabled = false;
  int _targetFps = defaultTargetFps;
  bool _remember = false;

  /// 最近一次从 Flutter 侧读到的屏幕刷新率（供 open 前写 `display-fps` 用）。
  /// mpv 在 Android 上不一定能自己测出刷新率，测不出时 display-sync 起不来，
  /// 补帧就永远不合成（内核要求 `frame->display_synced`）。
  double _displayFps = 0;

  /// 屏幕刷新率（0 = 未知）
  double get displayFps => _displayFps;

  /// 记录屏幕刷新率（0 或非法值忽略）
  void setDisplayFps(double v) {
    if (!v.isFinite || v <= 0) return;
    if ((_displayFps - v).abs() < 0.01) return;
    _displayFps = v;
    notifyListeners();
  }

  /// 是否开启帧生成
  bool get enabled => _enabled;

  /// 目标帧率
  int get targetFps => _targetFps;

  /// 是否记忆帧生成开关（默认关闭：每次进播放器都从关闭开始）
  bool get remember => _remember;

  /// 写进 mpv `options/motion-interpolation` 的值（关闭时是 `'0'`）
  String get mpvValue => _enabled ? '$_targetFps' : '0';

  /// 从磁盘加载
  ///
  /// 未开启「记忆帧生成」时忽略磁盘上的开关值：补帧开关本身也会被持久化
  /// （记忆开启时要靠它恢复），但不记忆时必须让每次进入播放器都是关闭的
  /// ——否则会出现「开关开着却什么都没发生」的假状态。
  Future<void> load() async {    final prefs = await SharedPreferences.getInstance();
    _remember = prefs.getBool(_keyRemember) ?? false;
    _enabled = _remember && (prefs.getBool(_keyEnabled) ?? false);
    final fps = prefs.getInt(_keyTargetFps);
    if (fps != null && targetFpsOptions.contains(fps)) {
      _targetFps = fps;
    }
    notifyListeners();
  }

  /// 进入播放器时调用（播放页 initState）：未开启记忆则本次会话从关闭开始。
  ///
  /// 「开关开着但不生效」比「开关关着」更让人困惑，所以不记忆时一律关掉；
  /// 记忆开启时保留（并交给播放页在 open 后重新写入 mpv，见
  /// `_applyFrameGenValue`——mpv 侧选项不会自己跨播放实例保留）。
  void enterPlayer() {
    if (!_remember && _enabled) {
      _enabled = false;
      notifyListeners();
    }
  }

  /// 测试用：清掉「已加载」标记与内存值（不改磁盘）
  @visibleForTesting
  void resetForTest() {
    _loadFuture = null;
    _enabled = false;
    _targetFps = defaultTargetFps;
    _remember = false;
  }

  /// 开关帧生成并持久化
  Future<void> setEnabled(bool v) async {
    await ensureLoaded();
    if (_enabled == v) return;
    _enabled = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, v);
  }

  /// 切换目标帧率并持久化（非法档位忽略）
  Future<void> setTargetFps(int v) async {
    await ensureLoaded();
    if (!targetFpsOptions.contains(v) || _targetFps == v) return;
    _targetFps = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTargetFps, v);
  }

  /// 切换「记忆帧生成」并持久化（默认关闭）
  ///
  /// 只改「下次进入是否恢复」，不影响本次正在生效的开关；关掉记忆后本次
  /// 仍在补帧，退出再进来才回到关闭。
  Future<void> setRemember(bool v) async {
    await ensureLoaded();
    if (_remember == v) return;
    _remember = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemember, v);
  }
}
