/// 播放页「横竖屏共享」的会话状态（B4 / 决策 D2 治本方案）。
///
/// **为什么需要它**：`player_page.dart`（横屏）与 `player_portrait_page.dart`
/// （竖屏）历史上各自维护一份音量/倍速/手势实现（54 个同名私有方法），长期漂移，
/// 体检报告 P1-1/P1-2/P1-4/P1-5 都是同一根因的不同表现：
/// - P1-1 竖屏没有音量增强 → 横屏把 mpv `volume-max` 提到 100+cap、增益 150%
///   后切竖屏，竖屏的手势只调系统音量（clamp 到 100 后彻底空转），
///   指示器仍显示 100% = **UI 谎报响度**；
/// - P1-2 竖屏倍速基准取自设置（倍速记忆默认关）而非播放器真实倍速 →
///   长按倍速松手把用户的 2.0x 复位成 1.0x；
/// - P1-4 竖屏 `onSwipeCancel: () {}` → 误触 seek 不撤销；
/// - P1-5 竖屏剩余时长未钳制负值 → 显示 `-59:55`。
///
/// 本对象把这几类**必须两页一致**的状态与数学收敛到一处：音量（系统 +
/// mpv 增益 + 增强上限）、亮度、倍速、水平滑动 seek、双指缩放/平移。
/// 两页只保留各自的 UI 壳（指示器显隐、浮层渲染、setState）。
///
/// **生命周期**：由横屏页创建并持有、经构造函数注入竖屏页（与
/// `chapterTracker` / `subtitleController` 同款）；竖屏页不 dispose 共享实例。
/// **禁止做成全局单例**（§4.1：设置/播放器状态一律页面或服务持有）。
///
/// **可测性**：对播放器与系统的副作用全部经可注入回调（默认直连
/// [DeviceServices] 与 media_kit [Player]），单测可传假实现、不传 [player]
/// （media_kit `Player` 需要原生库，单测环境构造不出来）。
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:moumou/models/sleep_timer.dart';
import 'package:moumou/pages/player/views/player_gesture_indicator.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/utils/player_gestures.dart';

/// 垂直滑动的结果：调用方据此显示手势指示器（null = 本次无变化，不显示）
typedef GestureIndicatorEvent = ({
  GestureIndicatorKind kind,
  double value,
  bool boosting,
});

/// 水平滑动 seek 的浮层数据（目标位置 + 相对起点的位移）
typedef SwipeSeekData = ({Duration target, Duration delta});

class PlayerSessionState extends ChangeNotifier {
  PlayerSessionState({
    Player? player,
    PlayerControlsSettings? settings,
    Future<void> Function(double percent)? setSystemVolume,
    Future<void> Function(double? value)? setWindowBrightness,
    Future<void> Function(double volume)? setMpvVolume,
    Future<void> Function(double rate)? setPlaybackRate,
    Future<void> Function(Duration position)? seek,
    Duration Function()? readPosition,
    Duration Function()? readDuration,
    Future<void> Function(String name, String value)? setMpvProperty,
    DateTime Function()? now,
  })  : _player = player,
        _settings = settings ?? PlayerControlsSettings.instance,
        _setSystemVolume = setSystemVolume ?? DeviceServices.setSystemVolume,
        _setWindowBrightness =
            setWindowBrightness ?? DeviceServices.setWindowBrightness,
        _setMpvVolume =
            setMpvVolume ?? ((v) async => await player?.setVolume(v)),
        _setPlaybackRate =
            setPlaybackRate ?? ((v) async => await player?.setRate(v)),
        _seek = seek ?? ((p) async => await player?.seek(p)),
        _readPosition =
            readPosition ?? (() => player?.state.position ?? Duration.zero),
        _readDuration =
            readDuration ?? (() => player?.state.duration ?? Duration.zero),
        _setMpvProperty = setMpvProperty ?? _defaultSetMpvProperty(player),
        _now = now ?? DateTime.now {
    // 倍速记忆：启用时恢复上次倍速，否则本次会话从 1.0x 开始
    _rate.value = _settings.rememberSpeed ? _settings.lastSpeed : 1.0;
  }

  /// 写 mpv 属性（AB 循环点）
  static Future<void> Function(String, String) _defaultSetMpvProperty(
    Player? player,
  ) {
    return (name, value) async {
      final platform = player?.platform;
      if (platform is! NativePlayer) return;
      await platform.setProperty(name, value);
    };
  }

  final Player? _player;
  final PlayerControlsSettings _settings;

  final Future<void> Function(double percent) _setSystemVolume;
  final Future<void> Function(double? value) _setWindowBrightness;
  final Future<void> Function(double volume) _setMpvVolume;
  final Future<void> Function(double rate) _setPlaybackRate;
  final Future<void> Function(Duration position) _seek;
  final Duration Function() _readPosition;
  final Duration Function() _readDuration;
  final Future<void> Function(String name, String value) _setMpvProperty;
  final DateTime Function() _now;

  bool _disposed = false;

  // ── 倍速（唯一真值，P1-2）─────────────────────────────────

  final ValueNotifier<double> _rate = ValueNotifier(1.0);

  /// 用户选定的播放倍速（横竖屏读同一份；倍速面板 `speedListenable` 用它）
  ValueListenable<double> get rateListenable => _rate;

  /// 用户选定的播放倍速值
  double get rate => _rate.value;

  /// 应用用户选定的倍速（[remember] 时写入「倍速记忆」设置）
  void setRate(double v, {bool remember = true}) {
    _rate.value = v;
    unawaited(_setPlaybackRate(v));
    if (remember) unawaited(_settings.setSpeed(v));
    _notify();
  }

  /// 长按期间的**临时**倍速：只改播放器，不改用户选定倍速
  /// （倍速面板/长按结束的恢复基准仍是用户选定值）
  void applyTemporaryRate(double v) => unawaited(_setPlaybackRate(v));

  /// 长按结束：恢复用户选定倍速（不再依赖各页自己缓存的「长按前倍速」）
  void restoreRateAfterTemporary() => unawaited(_setPlaybackRate(_rate.value));

  // ── 杜比视界引导去重（B4/P1-6）─────────────────────────────

  /// 已认领过杜比检测的媒体路径（横竖屏两条触发路径共用同一标记）。
  ///
  /// 为什么要跨页去重：同一个媒体既可能在横屏页 open 时被检测，也可能在
  /// 竖屏页被 push / 切集时被检测——两页各自记 bool 就会「先横后竖」重复弹窗，
  /// 而按**路径**记还顺带解决「切回旧媒体不再重复弹」。
  String? _dolbyCheckedPath;

  /// 已认领检测的媒体路径（测试/诊断用）
  String? get dolbyCheckedPath => _dolbyCheckedPath;

  /// 认领一次杜比检测：返回 true = 由调用方执行检测并（必要时）弹引导；
  /// 返回 false = 该路径已被另一页认领（或路径为空），本次跳过。
  bool claimDolbyCheck(String path) {
    if (path.isEmpty || _dolbyCheckedPath == path) return false;
    _dolbyCheckedPath = path;
    return true;
  }

  // ── 音量 / 亮度（P1-1 / P1-5）──────────────────────────────

  /// 当前系统媒体音量（0 – 100）：手势直控系统音量 = 真实响度
  double _systemVolume = 50;

  /// 当前 mpv 增益音量（100 = 无增益；100 ~ 100+cap 为音量增强段）
  double _mpvVolume = 100;

  /// 音量增强上限（百分比；增强开关关闭时为 0）
  int _boostCap = 0;

  /// 进入播放前的系统音量（退出时按设置写回或恢复）
  double? _initialSystemVolume;

  /// 当前亮度（0 – 1，窗口亮度）
  double _brightness = 1.0;

  /// 音量/亮度浮点累加器（小步长滑动不丢失，参考 kt 项目）
  double _volumeAccum = 0;
  double _brightnessAccum = 0;

  double get systemVolume => _systemVolume;
  double get mpvVolume => _mpvVolume;
  int get boostCap => _boostCap;
  double? get initialSystemVolume => _initialSystemVolume;
  double get brightness => _brightness;

  /// 音量增强当前是否生效（开关开启且上限 > 0）
  bool get boostEnabled => _settings.volumeBoostEnabled && _boostCap > 0;

  /// 当前应展示的音量百分比（增强段可 > 100%；P1-1 指示器不再谎报）
  double get displayVolume =>
      displayVolumePercent(_systemVolume, _mpvVolume, boostEnabled: boostEnabled);

  /// 是否正处于「音量增强」段（指示器红色样式）
  bool get boosting =>
      isVolumeBoosting(_systemVolume, _mpvVolume, boostEnabled: boostEnabled);

  /// 进入播放：读系统音量/亮度作为本次会话起点，并把 mpv `volume-max`
  /// 扩展到 `100 + cap`（增强段上限），mpv 音量固定 100（0dB 增益）。
  Future<void> initFromDevice() async {
    final vol = await DeviceServices.getSystemVolume();
    _initialSystemVolume = vol;
    _systemVolume = vol ?? 50;
    _boostCap =
        _settings.volumeBoostEnabled ? _settings.volumeBoostCap : 0;
    _mpvVolume = 100;
    final player = _player;
    if (player != null) {
      try {
        final native = player.platform as NativePlayer;
        await native.waitForPlayerInitialization;
        await native.setProperty(
          'volume-max',
          '${mpvVolumeMaxForBoost(_boostCap)}',
        );
        await player.setVolume(100);
      } on AssertionError {
        // 播放器已被销毁（快速退出）：后续操作放弃
        return;
      } catch (_) {
        // waitForPlayerInitialization / setProperty 失败不影响音量基准
        try {
          await player.setVolume(100);
        } on AssertionError {
          return;
        }
      }
      if (_disposed) return;
    }
    final brightness = await DeviceServices.getBrightness();
    if (brightness != null) {
      _brightness = brightness;
      // 锁到窗口，使屏幕显示与指示器一致（播放期间亮度不随自动亮度漂移）
      await _setWindowBrightness(brightness);
    }
    _notify();
  }

  /// 退出播放：亮度交还系统（-1）、mpv 增益复位 100、系统音量按设置
  /// 写回（保存到系统）或恢复进入前的值。
  Future<void> restoreToDevice() async {
    await _setWindowBrightness(null);
    if (_mpvVolume > 100) {
      // 播放器销毁前尽力复位，防增益泄漏到下一次播放
      try {
        await _setMpvVolume(100);
      } catch (_) {}
      _mpvVolume = 100;
    }
    if (!_settings.saveVolumeToSystem) {
      await _setSystemVolume(_initialSystemVolume ?? _systemVolume);
    }
  }

  /// 垂直滑动（左半屏亮度 / 右半屏音量）。返回需要显示的指示器状态；
  /// null = 本次位移未积累出整数档或数值未变（无需刷新指示器）。
  ///
  /// 音量语义（v3 用户反馈 + 音量增强，§4.8/§4.23）：
  /// 1. 系统音量段：直控系统媒体音量 0 – 100；
  /// 2. 增强段（增强开启 + 系统音量满 100% + mpv 已有增益）：超额位移接管
  ///    mpv 增益 100 ~ 100+cap，指示器红色显示 110%~200%；
  /// 3. 增强段下滑：先回退 mpv 增益，触底 100 后转回系统音量段；
  /// 4. 系统音量段上滑跨过 100% 的那一帧：溢出位移转入 mpv 增益。
  GestureIndicatorEvent? verticalSwipe(
    double dyDelta,
    bool isLeftHalf,
    double viewportHeight,
  ) {
    if (viewportHeight <= 0) return null;
    if (isLeftHalf) return _brightnessSwipe(dyDelta, viewportHeight);
    return _volumeSwipe(dyDelta, viewportHeight);
  }

  GestureIndicatorEvent? _brightnessSwipe(double dyDelta, double viewportHeight) {
    _brightnessAccum +=
        brightnessDeltaForSwipe(
          dyDelta,
          viewportHeight,
          _settings.brightnessSensitivity,
        ) *
        100;
    final intDelta = _brightnessAccum.truncate();
    if (intDelta == 0) return null;
    _brightnessAccum -= intDelta;
    final newB = (_brightness * 100 + intDelta).clamp(0.0, 100.0) / 100;
    if ((newB - _brightness).abs() <= 0.0001) return null;
    _brightness = newB;
    unawaited(_setWindowBrightness(newB));
    _notify();
    return (
      kind: GestureIndicatorKind.brightness,
      value: newB,
      boosting: false,
    );
  }

  GestureIndicatorEvent? _volumeSwipe(double dyDelta, double viewportHeight) {
    final boostOn = boostEnabled;
    _volumeAccum +=
        volumeDeltaForSwipe(
          dyDelta,
          viewportHeight,
          _settings.volumeSensitivity,
        );
    final intDelta = _volumeAccum.truncate();
    if (intDelta == 0) return null;
    _volumeAccum -= intDelta;

    // 增强段：系统音量满 100% 且 mpv 已有增益（上滑续增、下滑回减，触底降系统）
    if (boostOn && _systemVolume >= 100.0 && _mpvVolume > 100.0) {
      final newMpv = (_mpvVolume + intDelta)
          .clamp(100.0, mpvVolumeMaxForBoost(_boostCap).toDouble());
      if ((newMpv - _mpvVolume).abs() > 0.001) {
        _mpvVolume = newMpv;
        unawaited(_setMpvVolume(newMpv));
        _notify();
      }
      if (_mpvVolume > 100.0) {
        return (
          kind: GestureIndicatorKind.volume,
          value: displayVolumePercent(100, _mpvVolume, boostEnabled: true),
          boosting: true,
        );
      }
      if (intDelta < 0) {
        // mpv 增益触底 100，继续下滑 → 转回系统音量段
        final newV = (_systemVolume + intDelta).clamp(0.0, 100.0);
        if ((newV - _systemVolume).abs() <= 0.001) return null;
        _systemVolume = newV;
        unawaited(_setSystemVolume(newV));
        _notify();
        return (
          kind: GestureIndicatorKind.volume,
          value: newV,
          boosting: false,
        );
      }
      return null;
    }

    // 系统音量段：先调系统音量（0-100）
    final prevVolume = _systemVolume;
    final newV = (_systemVolume + intDelta).clamp(0.0, 100.0);
    if ((newV - _systemVolume).abs() > 0.001) {
      _systemVolume = newV;
      unawaited(_setSystemVolume(newV));
      _notify();
    }
    // 本帧上滑跨过 100%（从 <100 冲到 100 且仍有溢出）：溢出部分转入 mpv 增益
    if (boostOn && intDelta > 0 && _systemVolume >= 100.0) {
      final overflow = prevVolume + intDelta - 100.0;
      if (overflow > 0) {
        final newMpv = (_mpvVolume + overflow)
            .clamp(100.0, mpvVolumeMaxForBoost(_boostCap).toDouble());
        _mpvVolume = newMpv;
        unawaited(_setMpvVolume(newMpv));
        _notify();
        return (
          kind: GestureIndicatorKind.volume,
          value: displayVolumePercent(100, _mpvVolume, boostEnabled: true),
          boosting: true,
        );
      }
    }
    return (
      kind: GestureIndicatorKind.volume,
      value: newV,
      boosting: false,
    );
  }

  /// 清空手势累加器（每次方向滑动开始时调用，避免跨手势残留）
  void resetGestureAccumulators() {
    _volumeAccum = 0;
    _brightnessAccum = 0;
  }

  // ── 水平滑动 seek（P1-4：撤销逻辑只此一份）──────────────────

  Duration _swipeSeekStart = Duration.zero;
  SwipeSeekData? _swipeSeekData;
  bool _swipeSeekVisible = false;
  Timer? _swipeSeekClearTimer;

  /// 滑动 seek 的**目标位置预览**：手势期间每帧更新，进度条与时间文本据此
  /// 跟手显示。
  ///
  /// 为什么不能直接看 mpv 上报的位置：`time-pos` 要等每次 seek 在 mpv 里
  /// 真正落地才跳一次，拖动时就是「0 → 1 → 2 秒」一格一格地挪，手感很卡。
  /// 目标位置是纯数学换算，天然跟手、与 seek 快慢无关。
  ///
  /// 手势结束后**保留**到最终 seek 落地（[_releasePreviewIfIdle]），否则进度条
  /// 会先退回旧位置、等 seek 落地再跳过去（来回闪一下）。
  final ValueNotifier<Duration?> swipeSeekPreview = ValueNotifier(null);

  /// 排队中的 seek 目标（只保留最新一个）。
  ///
  /// 拖动时按帧发 seek 会让 mpv 的串行 seek 队列越排越长（每次 seek 都要等
  /// 解码器重新定位）：手指已经到 10 秒，画面还在 3 秒处一个个追。这里改成
  /// 「同一时刻只发一个，落地后若目标又变了再发最新的」——队列永远不超过
  /// 一个，画面/声音跟得最近，也不会堆积。
  Duration? _pendingSwipeSeek;

  /// 是否有 seek 正在落地
  bool _swipeSeekInFlight = false;

  /// 预览交还给真实位置的延迟（seek 落地后 mpv 的 `time-pos` 还要过一拍才上报）
  Timer? _previewClearTimer;

  SwipeSeekData? get swipeSeekData => _swipeSeekData;
  bool get swipeSeekVisible => _swipeSeekVisible;

  /// 单指方向滑动开始：记录 seek 起点 + 清空累加器
  void beginSwipe() {
    _swipeSeekStart = _readPosition();
    resetGestureAccumulators();
    _previewClearTimer?.cancel();
  }

  /// 水平滑动：每帧更新目标位置（跟手），seek 排队合并后下发。
  void updateSwipe(double totalDx, double viewportWidth) {
    final duration = _readDuration();
    if (duration <= Duration.zero || viewportWidth <= 0) return;
    final target = swipeSeekTarget(
      _swipeSeekStart,
      totalDx,
      viewportWidth,
      duration,
    );
    _swipeSeekClearTimer?.cancel();
    _previewClearTimer?.cancel();
    _swipeSeekData = (target: target, delta: target - _swipeSeekStart);
    _swipeSeekVisible = true;
    swipeSeekPreview.value = target;
    _notify();
    _queueSwipeSeek(target);
  }

  /// 单指滑动结束：浮层淡出（数据保留 250ms 让浮层播完淡出动画），
  /// 并补一次最终落点的 seek（拖动中最后一次可能还没轮到）。
  void endSwipe() {
    _swipeSeekVisible = false;
    _swipeSeekClearTimer?.cancel();
    _swipeSeekClearTimer = Timer(const Duration(milliseconds: 250), () {
      _swipeSeekData = null;
      _notify();
    });
    _notify();
    final target = _swipeSeekData?.target;
    if (target != null) _queueSwipeSeek(target);
  }

  /// 单指滑动被双指手势打断（意图改为缩放）：**撤销已发生的 seek**
  /// （P1-4：竖屏原先传空实现，误触 seek 不撤销、落点停在误触位置）
  void cancelSwipe() {
    final duration = _readDuration();
    if (_swipeSeekData != null && duration > Duration.zero) {
      unawaited(_seek(_swipeSeekStart));
    }
    discardSwipe();
  }

  /// 丢弃滑动 seek 浮层状态（不撤销 seek）：切集/重置时用，
  /// 避免上一集的浮层在新集上闪现
  void discardSwipe() {
    _swipeSeekVisible = false;
    _swipeSeekClearTimer?.cancel();
    _previewClearTimer?.cancel();
    _pendingSwipeSeek = null;
    _swipeSeekData = null;
    swipeSeekPreview.value = null;
    _notify();
  }

  /// 排队一次 seek：只保留最新目标，且同一时刻只发一个（见 [_pendingSwipeSeek]）
  void _queueSwipeSeek(Duration target) {
    _pendingSwipeSeek = target;
    if (_swipeSeekInFlight) return;
    unawaited(_drainSwipeSeek());
  }

  /// 依次把排队的目标写进 mpv（新的目标会覆盖旧的，不会累积）
  Future<void> _drainSwipeSeek() async {
    _swipeSeekInFlight = true;
    try {
      while (_pendingSwipeSeek != null) {
        final target = _pendingSwipeSeek!;
        _pendingSwipeSeek = null;
        await _seek(target);
      }
    } finally {
      _swipeSeekInFlight = false;
      _releasePreviewIfIdle();
    }
  }

  /// 手势已结束、seek 队列也空了 → 过一小拍把进度条交还给 mpv 真实位置
  void _releasePreviewIfIdle() {
    if (_disposed || _swipeSeekVisible) return;
    _previewClearTimer?.cancel();
    _previewClearTimer = Timer(const Duration(milliseconds: 120), () {
      if (_disposed || _swipeSeekVisible) return;
      swipeSeekPreview.value = null;
    });
  }

  // ── 双指缩放 / 平移（D6：竖屏与横屏同口径）──────────────────

  double _zoomScale = 1.0;
  Offset _zoomOffset = Offset.zero;
  double? _zoomStartScale;

  double get zoomScale => _zoomScale;
  Offset get zoomOffset => _zoomOffset;

  /// 是否已缩放/平移（「还原画面」胶囊的显示条件）
  bool get zoomed => _zoomScale != 1.0 || _zoomOffset != Offset.zero;

  void zoomStart() => _zoomStartScale = _zoomScale;

  /// [viewportWidth]/[viewportHeight] 由**调用页**传入，不缓存在共享状态里：
  /// 横竖屏视口尺寸不同，被遮住的那一页仍可能因 setState 重建并写缓存，
  /// 会把当前可见页的尺寸覆盖掉（缩放边界随之算错）。
  void zoomUpdate(
    ScaleUpdateDetails d, {
    required double viewportWidth,
    required double viewportHeight,
  }) {
    final start = _zoomStartScale;
    if (start == null) return;
    final minScale = _settings.enableShrinkVideo ? 0.75 : 1.0;
    // 双指最大放大倍率：4.0（最小受「允许缩小画面」设置控制）
    final newScale = (start * d.scale).clamp(minScale, 4.0);
    final ratio = newScale / _zoomScale;
    final focal = d.localFocalPoint;
    // 以双指焦点为中心缩放，再跟随焦点移动平移（PiliPlus 同款）
    _zoomOffset = focal - (focal - _zoomOffset) * ratio;
    _zoomScale = newScale;
    _zoomOffset += d.focalPointDelta;
    _zoomOffset = _clampZoomOffset(
      _zoomOffset,
      viewportWidth: viewportWidth,
      viewportHeight: viewportHeight,
    );
    _notify();
  }

  void zoomEnd() {
    _zoomStartScale = null;
    if (_zoomScale == 1.0) _zoomOffset = Offset.zero;
    _notify();
  }

  void resetZoom() {
    _zoomScale = 1.0;
    _zoomOffset = Offset.zero;
    _notify();
  }

  /// 缩放平移边界：画面不能露出黑边（缩放 1 倍时归中）
  Offset _clampZoomOffset(
    Offset offset, {
    required double viewportWidth,
    required double viewportHeight,
  }) {
    if (viewportWidth <= 0 || viewportHeight <= 0) return offset;
    final maxDx = ((_zoomScale - 1).abs() * viewportWidth) / 2;
    final maxDy = ((_zoomScale - 1).abs() * viewportHeight) / 2;
    return Offset(
      offset.dx.clamp(-maxDx, maxDx),
      offset.dy.clamp(-maxDy, maxDy),
    );
  }

  /// 画面缩放矩阵：以视口中心为缩放原点，再按 [_zoomOffset] 平移。
  /// 显示时再钳制一次（横竖屏切换后视口尺寸变化，旧的偏移量可能越界）。
  Matrix4 zoomMatrix(double viewportWidth, double viewportHeight) {
    final w = viewportWidth / 2;
    final h = viewportHeight / 2;
    final offset = _clampZoomOffset(
      _zoomOffset,
      viewportWidth: viewportWidth,
      viewportHeight: viewportHeight,
    );
    return Matrix4.identity()
      ..translateByDouble(offset.dx + w, offset.dy + h, 0, 1)
      ..scaleByDouble(_zoomScale, _zoomScale, _zoomScale, 1)
      ..translateByDouble(-w, -h, 0, 1);
  }

  // ── AB 段循环（mpv ab-loop-a / ab-loop-b）──────────────────
  //
  // 循环由 mpv 自己执行（播到 B 点自动回 A 点），本类只记两点并写属性；
  // 横竖屏两页共用同一份，转屏不会丢。

  Duration? _abLoopA;
  Duration? _abLoopB;

  /// A 点（null = 未设置）
  Duration? get abLoopA => _abLoopA;

  /// B 点（null = 未设置）
  Duration? get abLoopB => _abLoopB;

  /// 是否已设置任一端点（面板据此启用「清除」）
  bool get hasAbLoop => _abLoopA != null || _abLoopB != null;

  /// 把当前播放位置设为 A 点
  Future<void> setAbLoopA(Duration position) async {
    _abLoopA = position;
    _notify();
    await _writeMpvProperty('ab-loop-a', _mpvSeconds(position));
  }

  /// 把当前播放位置设为 B 点
  Future<void> setAbLoopB(Duration position) async {
    _abLoopB = position;
    _notify();
    await _writeMpvProperty('ab-loop-b', _mpvSeconds(position));
  }

  /// 只清掉 A 点（B 点保留）
  Future<void> clearAbLoopA() async {
    _abLoopA = null;
    _notify();
    await _writeMpvProperty('ab-loop-a', 'no');
  }

  /// 只清掉 B 点（A 点保留）
  Future<void> clearAbLoopB() async {
    _abLoopB = null;
    _notify();
    await _writeMpvProperty('ab-loop-b', 'no');
  }

  /// 清掉两端点，结束 AB 循环
  Future<void> clearAbLoop() async {
    _abLoopA = null;
    _abLoopB = null;
    _notify();
    await _writeMpvProperty('ab-loop-a', 'no');
    await _writeMpvProperty('ab-loop-b', 'no');
  }

  /// 切集时调用：mpv 的 ab-loop 属性会**跨文件保留**，不清的话上一集的
  /// 时间点会套到新视频上（新视频更短时还会直接失效/落在片尾）。
  /// 没设过端点时直接返回，不碰 mpv（切集路径不白等属性写入）。
  Future<void> resetAbLoopForNewMedia() async {
    if (!hasAbLoop) return;
    await clearAbLoop();
  }

  // ── 画面翻转（由播放页把 Video 包一层 Transform.flip）──────
  //
  // 不走 mpv 的 vf 滤镜：本项目的 libmpv 是精简构建，FFmpeg 只编了
  // 少量滤镜（没有 hflip / vflip），`vf add vflip` 会直接报不支持并中断播放。
  // 这里只存两个开关，真正的翻转由两页的 Transform 完成（见播放页 build）。

  bool _flipHorizontal = false;
  bool _flipVertical = false;

  bool get flipHorizontal => _flipHorizontal;
  bool get flipVertical => _flipVertical;

  void setFlipHorizontal(bool value) {
    if (_flipHorizontal == value) return;
    _flipHorizontal = value;
    _notify();
  }

  void setFlipVertical(bool value) {
    if (_flipVertical == value) return;
    _flipVertical = value;
    _notify();
  }

  // ── 定时关闭（横屏 / 竖屏 / 听视频共用）────────────────────
  //
  // 状态挂在共享会话上（由横屏页创建持有、注入竖屏页与听视频页），
  // 转屏 / 进听视频 / 回播放页都不丢，退出播放器随会话一起销毁。
  // 倒计时按「截止时间」算而不是每秒减一：后台被挂起后回来也能立刻校准。

  /// 定时关闭预设（默认关闭）
  SleepTimerPreset _sleepPreset = SleepTimerPreset.off;

  /// 倒计时剩余时长（null = 未启动倒计时）；面板订阅它每秒刷新
  final ValueNotifier<Duration?> _sleepRemaining = ValueNotifier(null);

  /// 倒计时截止时间（挂钟时间）
  DateTime? _sleepDeadline;

  Timer? _sleepTimer;

  /// 定时关闭到点（倒计时归零）回调：由横屏页注册，负责退出整个播放器
  VoidCallback? onSleepTimerExpired;

  SleepTimerPreset get sleepPreset => _sleepPreset;

  /// 倒计时剩余时长（面板实时显示用）
  ValueListenable<Duration?> get sleepRemaining => _sleepRemaining;

  /// 「播完当前」是否待触发：各页在 EOF 处理前检查，命中后暂停并清除预设
  bool get sleepTrackEndPending => _sleepPreset == SleepTimerPreset.trackEnd;

  /// 应用定时关闭预设（[custom] 为自定义时长；关闭 / 播完当前不需要它）。
  ///
  /// 倒计时到点只回调 [onSleepTimerExpired]，是否退出播放器由页面决定；
  /// 「播完当前」由各页的 EOF 处理读取 [sleepTrackEndPending] 后自行清除。
  void setSleepPreset(SleepTimerPreset preset, {Duration? custom}) {
    if (_disposed) return;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepDeadline = null;
    _sleepRemaining.value = null;
    _sleepPreset = preset;
    final duration = switch (preset) {
      SleepTimerPreset.custom => custom ?? const Duration(minutes: 15),
      _ => preset.duration,
    };
    if (preset != SleepTimerPreset.off &&
        preset != SleepTimerPreset.trackEnd) {
      final d =
          duration > Duration.zero ? duration : const Duration(minutes: 15);
      _sleepDeadline = _now().add(d);
      _sleepRemaining.value = d;
      _sleepTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _tickSleepTimer(),
      );
    }
    _notify();
  }

  /// 每秒按截止时间校准剩余时长，到点触发回调
  void _tickSleepTimer() {
    if (_disposed) return;
    final deadline = _sleepDeadline;
    if (deadline == null) return;
    final remaining = deadline.difference(_now());
    if (remaining <= Duration.zero) {
      _fireSleepTimer();
      return;
    }
    _sleepRemaining.value = remaining;
  }

  void _fireSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepDeadline = null;
    _sleepRemaining.value = null;
    _sleepPreset = SleepTimerPreset.off;
    _notify();
    onSleepTimerExpired?.call();
  }

  // ── 整个播放器退出标记 ───────────────────────────────────

  bool _exiting = false;

  /// 整个播放器正在退出（横屏页发起，连竖屏页/听视频页一起关）：
  /// 听视频/竖屏页返回后的异步收尾据此放弃恢复方向与沉浸式。
  bool get exiting => _exiting;

  void markExiting() => _exiting = true;

  /// 秒数文本（mpv 的 time 属性按秒解析，毫秒精度够用）
  String _mpvSeconds(Duration d) =>
      (d.inMilliseconds / 1000).toStringAsFixed(3);

  Future<void> _writeMpvProperty(String name, String value) async {
    try {
      await _setMpvProperty(name, value);
    } catch (e) {
      // 播放器未就绪/已销毁：状态照记，不打断播放
      debugPrint('PlayerSessionState: 写 mpv 属性 $name 失败: $e');
    }
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    onSleepTimerExpired = null;
    _sleepRemaining.dispose();
    _swipeSeekClearTimer?.cancel();
    _previewClearTimer?.cancel();
    swipeSeekPreview.dispose();
    _rate.dispose();
    super.dispose();
  }
}
