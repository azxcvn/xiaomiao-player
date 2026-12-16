import 'dart:async';

import 'package:flutter/foundation.dart' show ValueChanged, ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/player_action.dart';
import 'package:moumou/models/bili_playlist.dart';
import 'package:moumou/models/bookmark_entry.dart';
import 'package:moumou/models/playlist_sort.dart';
import 'package:moumou/models/sleep_timer.dart';
import 'package:moumou/models/dandan_models.dart';
import 'package:moumou/models/video_file.dart';
import 'package:moumou/pages/player/audio_player_page.dart';
import 'package:moumou/pages/player/player_metrics.dart';
import 'package:moumou/pages/player/player_session_state.dart';
import 'package:moumou/pages/player/views/audio_panel.dart';
import 'package:moumou/pages/player/views/equalizer_panel.dart';
import 'package:moumou/pages/player/views/player_center_cluster.dart';
import 'package:moumou/pages/player/views/player_action_grid.dart';
import 'package:moumou/pages/player/views/player_ab_loop_panel.dart';
import 'package:moumou/pages/player/views/player_bookmark_panel.dart';
import 'package:moumou/pages/player/views/player_bili_playlist_panel.dart';
import 'package:moumou/pages/player/views/player_chapter_bar.dart';
import 'package:moumou/pages/player/views/player_chapter_panel.dart';
import 'package:moumou/pages/player/views/player_danmaku_layer.dart';
import 'package:moumou/pages/player/views/player_danmaku_episodes_panel.dart';
import 'package:moumou/pages/player/views/player_danmaku_network_panel.dart';
import 'package:moumou/pages/player/views/player_danmaku_panel.dart';
import 'package:moumou/pages/player/views/player_danmaku_settings_panel.dart';
import 'package:moumou/pages/player/views/player_decode_panel.dart';
import 'package:moumou/pages/player/views/player_diagnostics_panel.dart';
import 'package:moumou/pages/player/views/player_fit_panel.dart';
import 'package:moumou/pages/player/views/player_flip_panel.dart';
import 'package:moumou/pages/player/views/player_frame_gen_panel.dart';
import 'package:moumou/pages/player/views/player_gesture_indicator.dart';
import 'package:moumou/pages/player/views/player_gesture_layer.dart';
import 'package:moumou/pages/player/views/player_intro_outro_panel.dart';
import 'package:moumou/pages/player/views/player_loop_panel.dart';
import 'package:moumou/pages/player/views/player_playlist_panel.dart';
import 'package:moumou/pages/player/views/player_resume_indicator.dart';
import 'package:moumou/pages/player/views/player_speed_indicator.dart';
import 'package:moumou/pages/player/views/player_speed_panel.dart';
import 'package:moumou/pages/player/views/player_sleep_panel.dart';
import 'package:moumou/pages/player/views/player_status_bar.dart';
import 'package:moumou/pages/player/views/player_super_resolution_panel.dart';
import 'package:moumou/pages/player/views/player_post_process_panel.dart';
import 'package:moumou/pages/player/views/player_swipe_seek_overlay.dart';
import 'package:moumou/pages/player/views/player_thumbnail_preview.dart';
import 'package:moumou/pages/player/views/player_right_actions.dart';
import 'package:moumou/pages/player/views/portrait_edit_panel.dart';
import 'package:moumou/pages/player/views/portrait_player_bottom_bar.dart';
import 'package:moumou/pages/player/views/portrait_player_top_bar.dart';
import 'package:moumou/pages/player/views/subtitle_panel.dart';
import 'package:moumou/pages/player/views/player_zoom_restore_chip.dart';
import 'package:moumou/services/audio_service.dart';
import 'package:moumou/services/bookmark_service.dart';
import 'package:moumou/services/chapter_tracker.dart';
import 'package:moumou/services/danmaku_service.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/frame_gen_settings.dart';
import 'package:moumou/services/danmaku_network_service.dart';
import 'package:moumou/services/danmaku_search_store.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/display_frame_rate_service.dart';
import 'package:moumou/services/fast_thumbnails.dart';
import 'package:moumou/services/intro_outro_settings.dart';
import 'package:moumou/services/intro_outro_tracker.dart';
import 'package:moumou/services/playback_progress_service.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/services/post_process_service.dart';
import 'package:moumou/services/subtitle_service.dart';
import 'package:moumou/services/super_resolution_service.dart';
import 'package:moumou/services/view_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/cast_source.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/utils/intro_outro_skip.dart';
import 'package:moumou/utils/network_playlist.dart';
import 'package:moumou/utils/pip_aspect.dart';
import 'package:moumou/utils/playback_completion.dart';
import 'package:moumou/utils/playback_history.dart';
import 'package:moumou/utils/playback_restore.dart';
import 'package:moumou/utils/player_controls_visibility.dart';
import 'package:moumou/utils/player_diagnostics.dart';
import 'package:moumou/utils/player_gestures.dart';
import 'package:moumou/utils/player_orientation.dart';
import 'package:moumou/widgets/app_frame.dart';
import 'package:moumou/widgets/cast_device_dialog.dart';
import 'package:moumou/widgets/dolby_vision_hint.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/player_bottom_panel.dart';
import 'package:moumou/widgets/player_panel.dart';
import 'package:saver_gallery/saver_gallery.dart';

/// 竖屏播放页（工作.md 第 17 点）：独立 dart 文件，不与横屏 [PlayerPage] 共用。
///
/// v3 重构（对齐 KT 项目丝滑横竖屏切换）：**横竖屏共享同一个 [Player] /
/// [VideoController]**——本页不创建播放器、不 open、不恢复进度（同一会话），
/// 切换只是把同一路画面换成竖屏布局渲染，**音频零中断、无黑屏、无重新加载**。
/// 播放器生命周期/设备状态（音量/亮度）由横屏页（push 方）统一持有与恢复；
/// 本页退出（pop）后横屏页立即恢复横屏方向与沉浸式全屏。
///
/// 布局：
/// - 顶部：返回 + 视频标题 + 自定义槽位（最多 4 个）+ 固定「更多」按钮；
/// - 中央：快退 / 播放暂停 / 快进（复用 [PlayerCenterCluster]）；
/// - 底部：进度条（复用 [PlayerSeekBar]）+ 下一集 + 时间（点击切换
///   「已播/总时长」⇄「已播/剩余时长」）+ 右侧按钮簇
///   （从右到左：选择屏幕 → 倍速 → 列表 → 超分辨率）；
/// - 二级界面（倍速 / 超分 / 画面比例 / 更多 / 自定义 / 播放列表）
///   一律从底部弹出（[showPlayerBottomPanel]）；
/// - 全套手势（音量/亮度/水平 seek/长按倍速），与横屏同一裸识别器方案。
///
/// 由横屏页右下角「选择屏幕」push（带播放页路由标识），退出即返回横屏。
class PlayerPortraitPage extends StatefulWidget {
  /// 共享播放器（横屏页创建并持有，本页只使用、不 dispose）
  final Player player;

  /// 共享视频控制器（同一路画面）
  final VideoController controller;

  /// 进入时正在播放的视频路径
  final String initialPath;

  /// 进入时正在播放的视频标题
  final String initialTitle;

  /// 当前媒体的网络存储来源（横屏页透传；null = 本地文件）。
  /// 字幕控制器据它做远端同名字幕扫描（见 [SubtitleController.reapplyForMedia]）。
  final VideoFile? networkSource;

  /// 兄弟视频列表（「下一集」与播放列表用）。
  ///
  /// 横屏页创建并持有（入口没传 playlist 时由它从媒体库异步补全），本页只读、
  /// 不 dispose。收 [ValueListenable] 而不是 List 快照：补全完成前本页就可能
  /// 已被 push（「锁定竖屏」进入播放立即转竖屏），传快照会拿到空表 → 播放
  /// 列表面板空着、「下一集」置灰。
  final ValueListenable<List<VideoFile>> playlistListenable;

  /// B 站番剧整季剧集列表（B 站在线播放时由横屏页传入，可空）
  final BiliPlaylist? biliPlaylist;

  /// 进入时的 B 站媒体 cid（番剧 / UGC 分 P 列表定位用）
  final int? initialBiliCid;

  /// B 站切集回调（横屏页实现：重新解析 playurl + 重开双流 + 代理/弹幕重载）。
  /// 返回新媒体的 (path, title, cid)，本页据此同步自身状态；失败返回 null。
  final Future<({String path, String title, int cid})?> Function(
    BiliPlaylistItem item,
  )? onBiliEpisodeSelected;

  /// 番剧播放列表排序状态（横屏页持有：本次播放内有效）。
  /// 本页面板打开时读它决定初始选中，「下一集 / 列表循环」也按同一份顺序走。
  final ValueListenable<BiliPlaylistSort> biliSortListenable;

  /// 番剧播放列表换排序回调（横屏页据此更新实际播放顺序）
  final ValueChanged<BiliPlaylistSort>? onBiliSortChanged;

  /// 网络存储列表切集回调（横屏页实现：注册目标文件的回环流 + 开新流 + 释放
  /// 旧流——回环流的生命周期归横屏页）。返回新媒体的 (path, title)，
  /// 本页据此同步自身状态；失败返回 null。
  final Future<({String path, String title})?> Function(VideoFile video)?
      onNetworkVideoSelected;

  /// 本页切集后通知横屏页同步最新 path/title
  final void Function(String path, String title)? onVideoChanged;

  /// 播放列表排序状态（横屏页持有：null = 跟随主界面）：竖屏面板打开时读它
  /// 决定初始高亮，与横屏面板共用同一份。
  final ValueListenable<VideoSortChoice?> playlistSortListenable;

  /// 主界面（视频页）当前的排序字段/方向（「跟随主界面」时面板显示它）
  final VideoSortChoice mainSort;

  /// 「排序方式」菜单可选字段（本地 4 个；网络播放只有名称/日期）
  final List<VideoSortField> sortFields;

  /// 播放列表面板换排序回调（横屏页实现：按新顺序重排共享的播放列表，
  /// 「下一集 / 自动连播 / 列表循环」据此走；本页只回报，不自己改顺序）
  final ValueChanged<VideoSortChoice?>? onPlaylistSortChanged;

  /// 本页 EOF「自动退出」时回调（横屏页先关本页再退出播放器回到列表）
  final VoidCallback? onExitPlayer;

  /// 恢复进度指示器是否应在进入本页时显示（工作.md 第 3 点：
  /// 锁定竖屏/竖屏播放时横屏页已恢复进度，本页要接住并显示指示器）
  final bool initialResumeVisible;

  /// 本页指示器关闭时通知横屏页同步隐藏（避免返回横屏后指示器残留）
  final VoidCallback? onResumeDismissed;

  /// 章节状态跟踪器（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）
  final ChapterTracker? chapterTracker;

  /// 片头片尾状态跟踪器（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）
  final IntroOutroTracker? introOutroTracker;

  /// 字幕控制器（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）
  final SubtitleController? subtitleController;

  /// 音频控制器（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）
  final AudioController? audioController;

  /// 弹幕控制器（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）
  final DanmakuController? danmakuController;

  /// 横竖屏共享的会话状态（横屏页创建并持有，本页只使用、不 dispose；
  /// 传 null 时自建——正常流程横屏页总会传入）。
  ///
  /// B4/D2：音量（含音量增强）、亮度、倍速、水平滑动 seek、双指缩放全部
  /// 收敛在这个对象里，本页不再自建第二份实现（P1-1/P1-2/P1-4/P1-5 根因）。
  final PlayerSessionState? sessionState;

  /// 本次进入是否是「跟随手机方向」（横屏页跟随开着、窗口已是竖屏时 push）：
  /// - true：本页**不锁竖屏**（方向交还系统），窗口转回横屏时自己 pop 回横屏
  ///   播放页（脏活由横屏页继续按手机方向处理）；
  /// - false（默认，用户点「选择屏幕」进来的）：按原来的方式锁竖屏，只在
  ///   用户手动返回时 pop。
  final bool followPhoneRotation;

  /// 切入本页时横屏页的控制层显隐（重力切换时两页共用一份状态：切过去不该
  /// 自己把控制层呼出来）。
  final bool initialControlsVisible;

  /// 切入本页时横屏页的锁定状态（同理：旋转不该悄悄把锁定解掉）。
  final bool initialLocked;

  /// 离开本页前把「控制层显隐 + 锁定」交回横屏页（[followPhoneRotation] 的
  /// 重力切换来回时两页共用一份状态，否则每次切换都会呼出控制层 / 掉锁定）。
  final void Function({required bool controlsVisible, required bool locked})?
      onStateReport;

  /// 听视频页是否打开（横屏页创建并持有，本页只读写、不 dispose）。
  ///
  /// 两页的 Video 都靠它决定 `pauseUponEnteringBackgroundMode`：听视频页在
  /// 栈顶时，**下面每一层**Video 都必须是「退后台不暂停」，否则哪个页面自己
  /// 持一份 false 的 flag，退后台就会把共享 Player 暂停（从竖屏进听视频、
  /// 锁屏/回桌面即停的根因）。
  final ValueNotifier<bool> audioActive;

  const PlayerPortraitPage({
    super.key,
    required this.player,
    required this.controller,
    required this.initialPath,
    required this.initialTitle,
    this.networkSource,
    required this.playlistListenable,
    this.biliPlaylist,
    this.initialBiliCid,
    this.onBiliEpisodeSelected,
    required this.biliSortListenable,
    this.onBiliSortChanged,
    this.onNetworkVideoSelected,
    this.onVideoChanged,
    required this.playlistSortListenable,
    required this.mainSort,
    required this.sortFields,
    this.onPlaylistSortChanged,
    this.onExitPlayer,
    this.initialResumeVisible = false,
    this.onResumeDismissed,
    this.chapterTracker,
    this.introOutroTracker,
    this.subtitleController,
    this.audioController,
    this.danmakuController,
    this.sessionState,
    this.followPhoneRotation = false,
    this.initialControlsVisible = true,
    this.initialLocked = false,
    this.onStateReport,
    required this.audioActive,
  });

  @override
  State<PlayerPortraitPage> createState() => _PlayerPortraitPageState();
}

class _PlayerPortraitPageState extends State<PlayerPortraitPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final Player _player;
  late final VideoController _controller;
  final PlayerControlsSettings _settings = PlayerControlsSettings.instance;

  late String _path;
  late String _title;

  /// 当前媒体的网络存储来源（null = 本地文件；由横屏页透传，网络播放时非空）。
  VideoFile? _networkSource;

  /// 当前 B 站剧集 epId（B 站番剧播放时非空；切集后更新）
  int? _biliCid;
  bool _playing = false;
  /// 播放状态通知器（书签面板底部的播放/暂停按钮及暂停拖动预览用）
  final ValueNotifier<bool> _playingNotifier = ValueNotifier(false);
  bool _buffering = false;

  /// 已发起退出本页（防重复 pop）：系统返回 / 「选择屏幕」/ 跟随手机方向
  /// 三条路径可能同时到（例如点返回的瞬间手机转了方向），多 pop 一次会把
  /// 下面的横屏播放页也关掉
  bool _popping = false;

  // ── 播放位置/时长（risk_audit #1）────────────────────────
  // 与横屏页同款：位置流高频更新只走 ValueNotifier，底栏（进度条/时间文本）
  // 用 [_progressListenable] 局部订阅只重建自身，页面级 setState 只留给
  // 低频状态（播放/暂停、控制层显隐、锁定、切集等）。
  final ValueNotifier<Duration> _positionNotifier = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> _durationNotifier = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration?> _dragPositionNotifier = ValueNotifier(null);

  // ── 进度条缩略图预览（与横屏页同款）─────────────────────

  /// 当前预览（frame 为 null 表示帧仍在加载，先显示占位 + 时间）
  ({FastThumbFrame? frame, Duration time})? _thumbPreview;
  double _thumbFraction = 0;

  /// 气泡可见性（拖动中 true；松手淡出后 false 再卸载）
  bool _thumbVisible = false;
  Timer? _thumbHideTimer;
  int _lastThumbBucketMs = -1;

  /// 章节监听合并：底栏（进度条标记/章节名称）+ 胶囊浮层订阅用
  late final Listenable _chapterListenable =
      Listenable.merge([_progressListenable, _chapterTracker]);

  /// 底栏监听合并：章节 + 弹幕开关状态（弹幕开关图标随 danmakuOn 刷新）+
  /// 兄弟视频列表（横屏页媒体库补全完成后「下一集」按钮自动刷新）+
  /// 番剧排序（换排序后「下一集」是否有下一集要立刻刷新）
  late final Listenable _bottomBarListenable = Listenable.merge([
    _chapterListenable,
    _danmakuController,
    widget.playlistListenable,
    widget.biliSortListenable,
    BookmarkService.instance,
    _settings,
  ]);

  /// 中央控制簇监听：中央按钮用途（设置）+ 上一集/下一集可用态
  late final Listenable _centerClusterListenable = Listenable.merge([
    _settings,
    widget.playlistListenable,
    widget.biliSortListenable,
  ]);

  /// 章节状态跟踪器（工作.md 章节功能）：优先共享横屏页实例
  /// （切集/位置流统一驱动），未传入时自建并绑定共享播放器
  late final ChapterTracker _chapterTracker;

  /// 片头片尾状态跟踪器（工作.md 片头片尾功能）：优先共享横屏页实例
  /// （切集/位置流统一驱动），未传入时自建
  late final IntroOutroTracker _introOutroTracker;

  /// 字幕控制器（工作.md 阶段1 第 3 点）：优先共享横屏页实例
  /// （同一 Player，切集后统一重新应用），未传入时自建并绑定共享播放器
  late final SubtitleController _subtitleController;

  /// 音频控制器（工作.md 音频功能）：优先共享横屏页实例
  /// （同一 Player，切集后统一重新应用），未传入时自建并绑定共享播放器
  late final AudioController _audioController;

  /// 弹幕控制器（弹幕移植方案阶段1）：优先共享横屏页实例
  /// （同一 Player，秒桶调度与渲染层驱动统一），未传入时自建
  late final DanmakuController _danmakuController;

  /// 横竖屏共享会话状态（B4/D2）：优先共享横屏页实例（音量/增强/亮度/
  /// 倍速/滑动 seek/缩放唯一真值），未传入时自建（正常流程总会传入）
  late final PlayerSessionState _session;

  Duration get _position => _positionNotifier.value;
  Duration get _duration => _durationNotifier.value;
  Duration? get _dragPosition => _dragPositionNotifier.value;

  /// 进度条/时间文本当前该显示的进度：手动拖进度条 > 左右滑动 seek 的目标
  /// 预览 > 真实播放位置（与横屏页同一口径，滑动时进度条跟手不跳格）。
  Duration get _shownPosition =>
      _dragPosition ?? _session.swipeSeekPreview.value ?? _position;

  /// 进度相关监听合并：底栏（进度条/时间文本）局部订阅用
  /// （含滑动 seek 目标预览，见 [_shownPosition]）
  late final Listenable _progressListenable = Listenable.merge([
    _positionNotifier,
    _durationNotifier,
    _dragPositionNotifier,
    _session.swipeSeekPreview,
  ]);

  /// 控制层显隐（单击切换，播放中 3 秒自动隐藏）
  bool _controlsVisible = true;
  /// 书签面板打开期间：控制层保持隐藏（透明面板下不叠控制条）
  bool _bookmarkPanelOpen = false;
  Timer? _hideTimer;

  /// 下一次「暂停」事件不呼出控制层（双击暂停专用，一次性）：
  /// 用户双击只是想暂停，控制条不该跟着弹出来（用户反馈）。
  /// 由 [_togglePlay] 置位、`playing` 流消费，任何一次状态变化后都清掉。
  bool _suppressControlsOnNextPause = false;

  /// 手势指示器（音量/亮度共用，2 秒无操作自动隐藏）。
  /// 数值/boosting 来自共享会话状态（[_session]），本页只负责显示与自动隐藏。
  ({GestureIndicatorKind kind, double value, bool boosting})? _indicator;
  GestureIndicatorKind? _indicatorKind;
  Timer? _indicatorHideTimer;

  /// 长按倍速
  bool _longPressing = false;
  double _longPressSpeed = 2.0;
  Offset? _longPressStartPos;
  int _dynamicStartIndex = 0;
  bool _dynamicSpeedActive = false;
  bool _speedBarVisible = false;
  Timer? _speedBarTimer;

  /// 双击 seek 反馈
  String? _seekFeedback;
  Timer? _seekFeedbackTimer;

  /// 时间文本显示剩余时长（点击切换，工作.md 第 20 点）
  bool _showRemaining = false;

  /// 控制层是否锁定（锁定后隐藏全部控制；左右两侧出现解锁按钮，
  /// 单击屏幕可呼出/隐藏解锁按钮——与横屏一致）
  bool _locked = false;

  /// 恢复进度指示器是否可见（工作.md 第 3 点）：
  /// - 进入本页时继承横屏页已完成的恢复结果（[widget.initialResumeVisible]）；
  /// - 本页内切集恢复成功后也显示（切集流程内联，v5 重写）。
  bool _resumeVisible = false;

  /// 正在恢复进度（v5 重写：切集恢复时用不透明封层盖住视频，暂停加载 +
  /// seek 都在封层下进行，用户看不到 0 时刻第一帧海报；到位后揭开 + 播放）。
  bool _restoring = false;

  /// 听视频页打开期间为 true：本页 EOF 让位给听视频页。
  /// 用 ValueNotifier 供 Video 的 pauseUponEnteringBackgroundMode 局部订阅：
  /// 听视频页打开时退后台不暂停（后台播放），否则保持默认退后台暂停。
  ///
  /// ⚠️ 必须是横屏页传进来的**同一份**通知器（[PlayerPortraitPage.audioActive]）：
  /// 竖屏页打开着听视频时，下层横屏页的 Video 仍在监听应用生命周期，各自持
  /// 一份 flag 的话它读到的永远是 false → 退后台把共享 Player 暂停。
  ValueNotifier<bool> get _audioActive => widget.audioActive;

  /// 解锁按钮显隐动画（工作.md 第 8 点：与横屏一致——锁定后从左右两侧
  /// 滑入，单击屏幕切换呼出/隐藏，解锁时滑出）
  late final AnimationController _unlockController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  late final Animation<Offset> _leftUnlockSlide = Tween<Offset>(
    begin: const Offset(-1, 0),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _unlockController, curve: Curves.easeInOut));
  late final Animation<Offset> _rightUnlockSlide = Tween<Offset>(
    begin: const Offset(1, 0),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _unlockController, curve: Curves.easeInOut));

  /// 解锁按钮自动收回计时（与横屏同款：呼出后过了 [kPlayerAutoHideDelay]
  /// 自己收回去，以免锁定后两个按钮一直挂在屏幕上挡画面）
  Timer? _unlockHideTimer;

  /// 当前视口尺寸（手势计算用，build 时更新）
  double _viewportWidth = 0;
  double _viewportHeight = 0;

  /// 防重入标志（与横屏一致；共享播放器下 EOF 由本页处理）
  bool _isSwitchingVideo = false;
  bool _isHandlingEndOfFile = false;

  final List<StreamSubscription<dynamic>> _subs = [];

  /// 是否存在「下一集」：
  /// - B 站番剧（[widget.biliPlaylist] 非空）→ 按（排序后的）剧集列表当前集定位；
  /// - 本地/网络文件 → 按 [_playlist] 当前项定位（网络项按远端路径，
  ///   媒体路径是每次注册都换 token 的回环 URL，不能当身份）。
  bool get _hasNext {
    if (widget.biliPlaylist != null) {
      final items = _biliItems;
      final idx = _biliIndex;
      return idx >= 0 && idx < items.length - 1;
    }
    final list = _playlist;
    if (list.isEmpty) return false;
    final idx = list.indexWhere((v) => v.path == _playlistKey);
    return idx >= 0 && idx < list.length - 1;
  }

  /// 是否存在「上一集」（规则与 [_hasNext] 对称）
  bool get _hasPrevious {
    if (widget.biliPlaylist != null) {
      return _biliIndex > 0;
    }
    final list = _playlist;
    if (list.isEmpty) return false;
    final idx = list.indexWhere((v) => v.path == _playlistKey);
    return idx > 0;
  }

  /// 当前排序下的剧集顺序（横屏页持有排序状态，本页读同一份）。
  ///
  /// 结果缓存：位置流每次刷新都会问 [_hasNext]，整季（上千集）不能每次重排；
  /// 只有排序模式变化才重建。
  List<BiliPlaylistItem>? _biliItemsCache;
  BiliPlaylistSort? _biliItemsCacheSort;

  List<BiliPlaylistItem> get _biliItems {
    final bili = widget.biliPlaylist;
    if (bili == null) return const <BiliPlaylistItem>[];
    final sort = widget.biliSortListenable.value;
    if (_biliItemsCache != null && _biliItemsCacheSort == sort) {
      return _biliItemsCache!;
    }
    final items = sortBiliPlaylistItems(bili.items, sort);
    _biliItemsCache = items;
    _biliItemsCacheSort = sort;
    return items;
  }

  /// 当前 B 站剧集在 [_biliItems] 中的下标（-1 = 未定位）
  int get _biliIndex {
    final cid = _biliCid;
    if (cid == null || cid <= 0) return -1;
    final items = _biliItems;
    for (var i = 0; i < items.length; i++) {
      if (items[i].cid == cid) return i;
    }
    return -1;
  }

  /// 是否有可循环的播放列表（EOF「列表循环」判定用，两种来源合并）
  bool get _hasAnyPlaylist =>
      _playlist.isNotEmpty || (widget.biliPlaylist?.isNotEmpty ?? false);

  /// 兄弟视频列表（横屏页持有的共享实例，可能仍在异步补全中）
  List<VideoFile> get _playlist => widget.playlistListenable.value;

  /// 当前媒体在 [_playlist] 里的身份（与横屏页同规则，见 [playlistKeyOf]）
  String get _playlistKey => playlistKeyOf(_path, _networkSource);

  /// 书签存储键：本地用路径、网络用远端路径、B 站用 cid（与横屏页一致）
  String get _bookmarkMediaKey {
    final cid = _biliCid;
    if (cid != null && cid > 0) return 'bili:$cid';
    return _playlistKey;
  }

  @override
  void initState() {
    super.initState();
    // 生命周期观察者（B4/P1-6）：退后台时隐藏控制层、回前台恢复
    // ——与横屏页对齐，只关乎控制层显隐，不涉及任何「自动进小窗」
    //（见 didChangeAppLifecycleState 的说明）
    WidgetsBinding.instance.addObserver(this);
    _player = widget.player;
    _controller = widget.controller;
    // 章节跟踪器：共享横屏页实例（同一 Player，状态一致）；未传入时自建
    _chapterTracker = widget.chapterTracker ??
        ChapterTracker(MpvChapterSource(_player));
    // 自建兑底：正常流程横屏页总会传入已加载的共享实例；仅在直接
    // 构造本页（无传入）时自行加载一次
    if (widget.chapterTracker == null) {
      unawaited(_chapterTracker.load());
    }
    // 片头片尾跟踪器：共享横屏页实例（同一 Player，状态一致）；
    // 未传入时自建并按共享播放器当前状态初始化（正常流程不会走此分支）
    _introOutroTracker = widget.introOutroTracker ??
        IntroOutroTracker(IntroOutroSettings.instance);
    if (widget.introOutroTracker == null) {
      final pos = _player.state.position;
      if (pos > Duration.zero) {
        _introOutroTracker.markResumedPosition(pos, _player.state.duration);
      }
      _introOutroTracker.markReady();
    }
    // 字幕控制器：共享横屏页实例；未传入时自建并绑定共享播放器
    _subtitleController = widget.subtitleController ?? SubtitleController(_player);
    // 音频控制器：共享横屏页实例；未传入时自建并绑定共享播放器
    _audioController = widget.audioController ?? AudioController(_player);
    // 弹幕控制器：共享横屏页实例；未传入时自建并绑定共享播放器
    _danmakuController =
        widget.danmakuController ?? DanmakuController(_player);
    // 自建控制器时才注入提示回调（共享时沿用横屏页注入的回调）
    if (widget.danmakuController == null) {
      _danmakuController.onAutoLoadedDanmaku = (fileName) {
        if (mounted) {
          _toast(AppLocalizations.of(context).playerAutoLoadedDanmaku(fileName));
        }
      };
      _danmakuController.onNetworkDanmakuLoaded =
          (anime, episode, serverName, autoMatch) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        final server = serverName ?? l10n.danmakuServerDefaultName;
        _toast(
          autoMatch
              ? l10n.playerNetworkDanmakuLoadedAuto(anime, episode, server)
              : l10n.playerNetworkDanmakuLoadedManual(anime, episode, server),
        );
      };
    }
    // 横竖屏共享会话状态（B4/D2）：共享横屏页实例（倍速唯一真值、音量/
    // 音量增强、亮度、滑动 seek、缩放都读这一份）；未传入时自建并初始化
    // 设备状态（正常流程横屏页总会传入，此分支仅兜底）
    _session = widget.sessionState ?? PlayerSessionState(player: _player);
    _session.addListener(_onSessionChanged);
    if (widget.sessionState == null) {
      unawaited(_session.initFromDevice());
    }
    _path = widget.initialPath;
    _networkSource = widget.networkSource;
    _title = widget.initialTitle;
    _biliCid = widget.initialBiliCid;

    // 工作.md 第 7 点：关闭「启用播放界面动画」后，控制层/解锁按钮
    // 的进出场动画时长归零（直接出现/消失）
    if (!_settings.playerAnimations) {
      _unlockController.duration = Duration.zero;
    }

    // 从共享播放器**当前状态**初始化（media_kit 流是广播流，迟订阅不会重放
    // 当前值；暂停/静置时无新事件——必须读 state，否则位置/时长/播放态
    // 显示为 0/错误，进度条呈"已播完"样式）
    _positionNotifier.value = _player.state.position;
    _durationNotifier.value = _player.state.duration;
    _playing = _player.state.playing;
    _playingNotifier.value = _playing;
    unawaited(BookmarkService.instance.ensureLoaded());

    // 工作.md 第 3 点：横屏页已完成恢复时，本页接住并显示恢复指示器
    _resumeVisible = widget.initialResumeVisible;

    // 控制层显隐 / 锁定：沿用切入前的状态——重力把界面切过来时用户没做任何
    // 操作，不该自己把控制层呼出来（用户反馈：横→竖切一次就呼出控制层、
    // 切回横屏又消失），锁定也不该在旋转时被悄悄解掉
    _controlsVisible = widget.initialControlsVisible;
    _locked = widget.initialLocked;
    if (_locked) _controlsVisible = false;

    // 倍速/音量/亮度基准：**不再本页自建**——全在共享会话状态里
    //（B4/P1-2：原先本页从「倍速记忆设置」取基准，长按结束会把横屏设的
    // 2.0x 复位成 1.0x；P1-1：原先本页完全不知道 mpv 增益，指示器谎报响度）。

    // 杜比视界偏色检测（B4/P1-6）：本页成为栈顶播放页时由本页负责，
    // 覆盖「锁定竖屏 → 直接点进杜比视界视频」这条原先完全没有引导的路径
    //（横屏页那时被本页盖住，检测已让位给本页）
    unawaited(_checkDolbyVision());

    // 解码：链在 open **前**已由 `applyPlaybackTuning` → `preferredDecodeChain`
    // 定好，这里不做任何事后判定（原先的 `_checkDecodeFallback` 已删除，理由见
    // utils/decode_policy.dart：把 mpv 本次兜底当设备结论会永久改写用户档位）。

    // 竖屏 + 沉浸式全屏（状态栏/导航栏隐藏）。
    // 跟随手机方向进来的：**不锁竖屏**，方向仍交还系统——窗口转回横屏时本页
    // 自己 pop（见 didChangeMetrics），锁住就再也回不去横屏了
    SystemChrome.setPreferredOrientations(
      widget.followPhoneRotation
          ? PlayerOrientation.appDefault
          : PlayerOrientation.portrait,
    );
    _enterFullscreen();
    WidgetsBinding.instance.addPostFrameCallback((_) => _enterFullscreen());
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _enterFullscreen();
    });

    _subs.add(
      _player.stream.playing.listen((p) {
        if (!mounted) return;
        _playingNotifier.value = p;
        setState(() {
          _playing = p;
          // 双击暂停：这次不呼出控制层（见 [_suppressControlsOnNextPause]，
          // 与横屏页同款）；一次性标志，任何一次状态变化后立即清掉
          final suppress = !p && _suppressControlsOnNextPause;
          _suppressControlsOnNextPause = false;
          // 暂停时呼出控制层（含中央播放键），但播完引起的暂停除外
          // （mpv 播完先置 pause、后置 eof-reached，与横屏页同款判定）
          if (!p &&
              !_locked &&
              !_bookmarkPanelOpen &&
              shouldRevealControlsOnPause(
                completed: _player.state.completed,
                atEnd: isNearPlaybackEnd(_position, _duration),
                suppressed: suppress,
              )) {
            _controlsVisible = true;
          }
        });
        // 恢复播放：控制层若还开着，重新开始自动隐藏（与横屏页同款）
        if (p && _controlsVisible) _resetHideTimer();
      }),
    );
    // 缓冲状态：联网加载/seek 缓冲时驱动中央转圈动画
    _subs.add(
      _player.stream.buffering.listen((b) {
        if (!mounted) return;
        if (b != _buffering) setState(() => _buffering = b);
      }),
    );
    // 位置/时长：只更新 ValueNotifier，不再整页 setState（risk_audit #1）
    _subs.add(
      _player.stream.position.listen((p) {
        if (mounted) _positionNotifier.value = p;
        // 章节跟踪：当前章节/跳过片段/胶囊自动弹出窗口随位置推进
        _chapterTracker.onPositionChanged(p);
        // 片头片尾：听视频页打开期间让位（共享同一 Player，
        // 避免重复 seek / 切集）
        if (_audioActive.value) return;
        _handleIntroOutroPosition(p);
      }),
    );
    _subs.add(
      _player.stream.duration.listen((d) {
        if (mounted) _durationNotifier.value = d;
      }),
    );
    // 播放完成（EOF）：共享播放器，本页在栈顶期间负责处理
    // （横屏页已通过 _portraitActive 让位）
    _subs.add(
      _player.stream.completed.listen((completed) {
        if (completed) _onPlaybackCompleted();
      }),
    );

    _resetHideTimer();
  }

  /// 共享会话状态变化（音量/亮度/倍速/滑动浮层/缩放）：只重建本页 UI 壳。
  /// 数值语义全部由会话状态决定，本页不再分叉（B4/D2）。
  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  /// 进入沉浸式全屏：隐藏状态栏/导航栏，并把系统栏设为透明
  void _enterFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  // ── 控制层显隐 ──────────────────────────────────────────

  void _resetHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(kPlayerAutoHideDelay, () {
      if (mounted && _playing && !_locked) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  /// 解锁按钮呼出后启动自动收回计时（[kPlayerAutoHideDelay] 后滑出）
  void _resetUnlockHideTimer() {
    _unlockHideTimer?.cancel();
    _unlockHideTimer = Timer(kPlayerAutoHideDelay, () {
      // 期间已解锁（或页面已销毁）就不再动它
      if (mounted && _locked) _unlockController.reverse();
    });
  }

  /// 显式呼出控制层（「自动暂停停在结尾」用，与横屏页同款）
  void _revealControls() {
    if (!mounted || _locked || _bookmarkPanelOpen) return;
    setState(() => _controlsVisible = true);
  }

  void _toggleControls() {
    // 锁定时单击：呼出/隐藏左右解锁按钮（与横屏一致，带滑入滑出动画）
    if (_locked) {
      if (_unlockController.status == AnimationStatus.forward ||
          _unlockController.status == AnimationStatus.completed) {
        _unlockHideTimer?.cancel(); // 手动收起：撤销待执行的自动收回
        _unlockController.reverse();
      } else {
        _unlockController.forward();
        _resetUnlockHideTimer();
      }
      return;
    }
    final visible = !_controlsVisible;
    setState(() => _controlsVisible = visible);
    if (visible) {
      _resetHideTimer();
    } else {
      _hideTimer?.cancel();
    }
  }

  // ── 锁定 / 解锁 ─────────────────────────────────────────

  void _toggleLock() {
    setState(() => _locked = !_locked);
    if (_locked) {
      // 锁定：隐藏全部控制，左右滑入解锁按钮（与横屏一致，随后自动收回）
      _hideTimer?.cancel();
      _controlsVisible = false;
      _unlockController.forward();
      _resetUnlockHideTimer();
    } else {
      // 解锁：解锁按钮滑出，恢复控制层（与横屏一致）
      _unlockHideTimer?.cancel();
      _unlockController.reverse();
      _controlsVisible = true;
      _resetHideTimer();
    }
  }

  void _unlock() => _toggleLock();

  // ── 截图 ────────────────────────────────────────────────

  Future<void> _takeScreenshot() async {
    final l10n = AppLocalizations.of(context);
    Uint8List? bytes;
    try {
      bytes = await _player.screenshot(format: 'image/png');
    } catch (e) {
      _toast(l10n.playerScreenshotFailed('$e'));
      return;
    }
    if (bytes == null || bytes.isEmpty) {
      _toast(l10n.playerScreenshotNoImage);
      return;
    }
    try {
      final name = formatScreenshotName(DateTime.now());
      final result = await SaverGallery.saveImage(
        bytes,
        fileName: name,
        albumPath: '小喵Player',
        skipIfExists: false,
      );
      _toast(result.isSuccess
          ? l10n.playerSavedToGallery
          : l10n.playerScreenshotSaveFailed('${result.errorMessage}'));
    } catch (e) {
      _toast(l10n.playerScreenshotSaveFailed('$e'));
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ── 播放控制 ────────────────────────────────────────────

  /// 播放 / 暂停（中央按钮与双击手势共用）。
  ///
  /// [fromDoubleTap]：双击**暂停**时不呼出控制层（见
  /// [_suppressControlsOnNextPause]）；双击恢复播放不受影响。
  Future<void> _togglePlay({bool fromDoubleTap = false}) async {
    if (fromDoubleTap && _playing) _suppressControlsOnNextPause = true;
    await _player.playOrPause();
    _resetHideTimer();
  }

  Future<void> _seekBy(int seconds) async {
    final total = _duration.inMilliseconds;
    final target = (_position + Duration(seconds: seconds))
        .inMilliseconds
        .clamp(0, total);
    await _player.seek(Duration(milliseconds: target));
    _showSeekFeedback(seconds >= 0 ? '+$seconds' : '$seconds');
    _resetHideTimer();
  }

  /// 双击手势（暂停 / 左退右进 / 混合，跟随设置）。
  ///
  /// 锁定态由 [resolveDoubleTap] 统一裁决（与横屏同款）：默认拦截，开启
  /// 「锁定状态豁免双击」后只放行播放/暂停，快进快退依旧拦截。
  void _handleDoubleTap(double dx, double width) {
    final gesture = resolveDoubleTap(
      locked: _locked,
      lockExempt: _settings.lockGestureExempt,
      dx: dx,
      width: width,
      mode: _settings.doubleTapMode,
    );
    switch (gesture) {
      case null:
        return;
      case DoubleTapGesture.pauseToggle:
        _togglePlay(fromDoubleTap: true);
      case DoubleTapGesture.seekBackward:
        _seekBy(-_settings.seekSeconds);
      case DoubleTapGesture.seekForward:
        _seekBy(_settings.seekSeconds);
    }
  }

  // ── 手势（与横屏 PlayerPage 同一套）───────────────────
  // 竖屏方向：亮度在左半屏、音量在右半屏、水平滑动 seek
  // （右侧 8% 死区由 PlayerGestureLayer 处理）；无锁定、无双指缩放。

  void _showSeekFeedback(String text) {
    _seekFeedbackTimer?.cancel();
    if (mounted) setState(() => _seekFeedback = text);
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _seekFeedback = null);
    });
  }

  void _showIndicator(
    GestureIndicatorKind kind,
    double value, {
    bool boosting = false,
  }) {
    _indicatorHideTimer?.cancel();
    if (mounted) {
      setState(() {
        _indicatorKind = kind;
        _indicator = (kind: kind, value: value, boosting: boosting);
      });
    }
    _indicatorHideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _indicator = null);
    });
  }

  /// 垂直滑动（左半屏亮度 / 右半屏音量）：
  /// B4/D2 —— 手势数学与状态全部在共享会话状态里（与横屏同一实现），
  /// 本页只负责把返回的指示器状态显示出来。音量增强段（110%~200%）、
  /// 「增强触底回退系统音量」等行为与横屏完全一致（P1-1）。
  void _onVerticalSwipe(double dyDelta, bool isLeftHalf) {
    if (_locked) return; // 锁定时拦截手势（工作.md 第 8 点 bug 修复）
    final event = _session.verticalSwipe(dyDelta, isLeftHalf, _viewportHeight);
    if (event == null) return;
    _showIndicator(event.kind, event.value, boosting: event.boosting);
  }

  void _onSwipeStart() {
    if (_locked) return; // 锁定时拦截手势（工作.md 第 8 点 bug 修复）
    _session.beginSwipe();
    _hideTimer?.cancel();
  }

  void _onHorizontalSwipe(double totalDx) {
    if (_locked) return;
    _session.updateSwipe(totalDx, _viewportWidth);
  }

  void _onSwipeEnd() {
    _session.endSwipe();
    _resetHideTimer();
  }

  /// 滑动被双指手势打断：撤销已发生的 seek（B4/P1-4，原先是空实现
  /// `onSwipeCancel: () {}`，误触 seek 不撤销、落点停在误触位置）
  void _onSwipeCancel() {
    if (_locked) return;
    _session.cancelSwipe();
  }

  // ── 双指缩放 / 平移（B4/D6：与横屏同口径）────────────────

  void _onZoomStart() {
    if (_locked) return;
    _session.zoomStart();
    _hideTimer?.cancel();
  }

  void _onZoomUpdate(ScaleUpdateDetails d) {
    if (_locked) return;
    _session.zoomUpdate(
      d,
      viewportWidth: _viewportWidth,
      viewportHeight: _viewportHeight,
    );
  }

  void _onZoomEnd() {
    _session.zoomEnd();
    _resetHideTimer();
  }

  // ── 长按倍速 ───────────────────────────────────────────

  void _onLongPressStart(Offset pos) {
    if (_locked) return; // 锁定时拦截长按倍速（工作.md 第 8 点 bug 修复）
    _longPressStartPos = pos;
    _longPressSpeed = _settings.longPressSpeed;
    _dynamicStartIndex = nearestSpeedPresetIndex(
      _settings.longPressSpeed,
      dynamicSpeedPresets(),
    );
    _dynamicSpeedActive = false;
    _speedBarVisible = false;
    _longPressing = true;
    // 临时倍速只改播放器；用户选定倍速（唯一真值）在共享会话状态里
    _session.applyTemporaryRate(_longPressSpeed);
    _hideTimer?.cancel();
    if (mounted) setState(() {});
  }

  void _onLongPressUpdate(Offset pos) {
    final start = _longPressStartPos;
    if (start == null || !_longPressing || _locked) return;
    if (_viewportWidth <= 0) return;
    final presets = dynamicSpeedPresets();
    final dx = pos.dx - start.dx;
    final newIndex = dynamicSpeedIndex(
      dx,
      _viewportWidth,
      _dynamicStartIndex,
      presets.length,
    );
    final newSpeed = presets[newIndex];
    if ((newSpeed - _longPressSpeed).abs() < 0.01) return;
    _longPressSpeed = newSpeed;
    _session.applyTemporaryRate(newSpeed);
    _dynamicSpeedActive = true;
    _speedBarVisible = true;
    _settings.markSpeedHintShown();
    _speedBarTimer?.cancel();
    _speedBarTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _speedBarVisible = false);
    });
    if (mounted) setState(() {});
  }

  void _onLongPressEnd() {
    if (!_longPressing) return;
    _longPressing = false;
    _speedBarTimer?.cancel();
    _speedBarVisible = false;
    _dynamicSpeedActive = false;
    _longPressStartPos = null;
    // 恢复用户选定倍速（共享会话状态里的真值；不再是本页缓存的 1.0x，
    // B4/P1-2：横屏设的 2.0x 不再被长按松手复位）
    _session.restoreRateAfterTemporary();
    if (mounted) setState(() {});
    _resetHideTimer();
  }

  // ── 下一集 / 播放列表切集 ───────────────────────────────

  Future<void> _playNext() async {
    if (widget.biliPlaylist != null) {
      final items = _biliItems;
      final idx = _biliIndex;
      if (idx < 0 || idx >= items.length - 1) return;
      await _switchToBiliEpisode(items[idx + 1]);
      return;
    }
    final list = _playlist;
    if (list.isEmpty) return;
    final key = _playlistKey;
    final idx = list.indexWhere((v) => v.path == key);
    if (idx < 0 || idx >= list.length - 1) return;
    final next = list[idx + 1];
    await _switchToVideo(next);
  }

  /// 「上一集」：与 [_playNext] 对称；网络与 B 站切集仍交给横屏页执行。
  Future<void> _playPrevious() async {
    if (widget.biliPlaylist != null) {
      final items = _biliItems;
      final idx = _biliIndex;
      if (idx <= 0) return;
      await _switchToBiliEpisode(items[idx - 1]);
      return;
    }
    final list = _playlist;
    if (list.isEmpty) return;
    final key = _playlistKey;
    final idx = list.indexWhere((v) => v.path == key);
    if (idx <= 0) return;
    final previous = list[idx - 1];
    await _switchToVideo(previous);
  }

  /// 列表切集统一入口（面板点击 / 下一集 / 列表循环共用）：
  ///
  /// - 本地文件：本页直接切（[_switchTo]，共享播放器上原地打开）；
  /// - 网络视频：交给横屏页执行（回环流的注册/释放归它持有），本页只把
  ///   返回的新媒体状态同步到自身 UI——与 B 站切集同一手法。
  Future<void> _switchToVideo(VideoFile video) async {
    if (video.source != VideoSource.network) {
      await _switchTo(video.path, video.name);
      return;
    }
    final select = widget.onNetworkVideoSelected;
    if (select == null) return;
    // 并发互斥：与 [_switchTo] 同一守卫（连点两次列表项挡住第二次）
    if (_isSwitchingVideo) return;
    _isSwitchingVideo = true;
    try {
      final result = await select(video);
      if (!mounted || result == null) return;
      setState(() {
        _path = result.path;
        _title = result.title;
        // 网络来源随新媒体更新（字幕远端同名扫描 / 列表定位都按它工作）
        _networkSource = video;
        _positionNotifier.value = _player.state.position;
        _durationNotifier.value = _player.state.duration;
        _dragPositionNotifier.value = null;
        _clearThumbnail();
        _indicator = null;
        _resumeVisible = false;
        _restoring = false;
      });
      // 新集丢弃旧集滑动浮层 + 还原缩放（共享会话状态）
      _session.discardSwipe();
      _session.resetZoom();
    } finally {
      _isSwitchingVideo = false;
    }
    _resetHideTimer();
  }

  /// B 站切集：实际切换由横屏页执行（它持有 BiliMedia/流代理/弹幕控制器），
  /// 本页只负责置防重入标志并把返回的新集状态同步到自身 UI。
  Future<void> _switchToBiliEpisode(BiliPlaylistItem item) async {
    final select = widget.onBiliEpisodeSelected;
    if (select == null || item.cid == _biliCid) return;
    // 并发互斥（B3/P2-2）：与 [_switchTo] 同一守卫（连点两次剧集时挡住第二次）
    if (_isSwitchingVideo) return;
    _isSwitchingVideo = true;
    try {
      final result = await select(item);
      if (!mounted || result == null) return;
      setState(() {
        _path = result.path;
        _title = result.title;
        _biliCid = result.cid;
        _positionNotifier.value = _player.state.position;
        _durationNotifier.value = _player.state.duration;
        _dragPositionNotifier.value = null;
        _clearThumbnail();
        _indicator = null;
        _resumeVisible = false;
        _restoring = false;
      });
      // 新集丢弃旧集滑动浮层 + 还原缩放（共享会话状态）
      _session.discardSwipe();
      _session.resetZoom();
    } finally {
      _isSwitchingVideo = false;
    }
    _resetHideTimer();
  }

  /// 切集统一入口（「下一集」/「列表循环回第一集」/播放列表面板点击共用，
  /// 工作.md 第 8 点）：共享播放器上直接切集（音频连续），
  /// 保存当前进度 → open（恢复时暂停加载 + 封层 + seek，见 [openAndRestore]）
  /// → 倍速/超分 → 确认新集恢复（v5 确定性恢复，无跳转）。
  Future<void> _switchTo(String path, String name) async {
    // 并发互斥（B3/P2-2）：[_isSwitchingVideo] 此前只抑制 EOF，不拦第二次切集；
    // 连点两次「下一集」会让两个 `openAndRestore` 并发操作同一 Player。
    if (_isSwitchingVideo) return;
    _isSwitchingVideo = true;
    try {
      // 章节功能：先清空旧媒体的章节标记（防 open 期间旧数据闪现）
      _chapterTracker.clear();
      // AB 循环：上一集的 A/B 两点作废（mpv 的 ab-loop 属性会跨文件保留）
      await _session.resetAbLoopForNewMedia();
      // 字幕功能：清空旧媒体轨道（切集后重新加载）
      _subtitleController.clear();
      // 本地列表切集：来源必为本地文件，网络来源标记一起清掉（防串到本地视频）
      _networkSource = null;
      // 音频功能：清空旧媒体音轨（切集后重新加载；外部音轨临时不跨集保留）
      _audioController.clear();
      // 片头片尾：重置跟踪状态（open 期间位置事件不评估）
      _introOutroTracker.reset();
      await _saveProgress(forcePersist: true);
      // 新集保存进度：open 时恢复（阈值过滤见 [_resumeStartFor]，
      // 防「已看完」定位到结尾触发 EOF 连播）
      final savedForNew = _resumeStartFor(path);
      // 新集从头播 = 用户重新看它：解除「已看完」粘性（B3，与横屏页同款）
      if (savedForNew == null) {
        PlaybackProgressService.instance.releaseCompleted(path);
      }
      // 恢复时先盖住视频（暂停加载 + seek 都在封层下）
      if (savedForNew != null && mounted) setState(() => _restoring = true);
      final restored = await openAndRestore(
        _player,
        path,
        saved: savedForNew,
        // 倍速 + 超分在播放/seek 前完成（避免 shader 变化重置位置）
        prepare: () async {
          await _player.setRate(_session.rate);
          try {
            await SuperResolutionService.instance.apply(_player);
          } catch (_) {
            // 忽略：超分失败不影响播放
          }
          try {
            await PostProcessService.instance.apply(_player);
          } catch (_) {
            // 忽略：后处理失败不影响播放
          }
          try {
            final frameGen = FrameGenSettings.instance;
            await frameGen.ensureLoaded();
            if (frameGen.enabled) {
              await _applyFrameGenValue(frameGen.mpvValue);
            }
          } catch (_) {
            // 忽略：帧生成失败不影响播放
          }
        },
      );
      if (!mounted) return;
      if (mounted) {
        setState(() {
          _path = path;
          _title = name;
          // 同步播放器真实状态（此时文件已加载，时长/位置已就绪）
          _positionNotifier.value = _player.state.position;
          _durationNotifier.value = _player.state.duration;
          _dragPositionNotifier.value = null;
          _clearThumbnail();
          _indicator = null;
          _resumeVisible = false;
          _restoring = false;
        });
      }
      // 新集还原缩放 + 丢弃旧集滑动浮层（共享会话状态：两页同一份画面状态）
      _session.resetZoom();
      _session.discardSwipe();
      // 播放历史：竖屏切集同样记录新的一集（B4/P1-3：原先竖屏切集
      // 完全不写历史，竖屏连看多集时只有进入播放器那一集进历史）
      recordPlaybackHistory(path, name, durationMs: _listDurationMsFor(path));
      // 通知横屏页同步最新 path/title（共享播放器，横屏侧状态必须跟随）
      widget.onVideoChanged?.call(path, name);
      if (!mounted) return;
      if (restored && savedForNew != null) {
        _positionNotifier.value = savedForNew;
        _showResumeIndicator();
      }
      // 片头片尾：恢复点感知后标记就绪（新集从头播则直接评估）
      if (restored && savedForNew != null) {
        _introOutroTracker.markResumedPosition(
          savedForNew,
          _player.state.duration,
        );
      }
      _introOutroTracker.markReady();
      // 章节功能：切集后重新读取新媒体的章节
      unawaited(_chapterTracker.load());
      // 字幕功能：切集后重新添加外挂字幕 + 刷新轨道 + 应用设置
      unawaited(
        _subtitleController.reapplyForMedia(path, networkSource: _networkSource),
      );
      // 音频功能：切集后刷新音轨 + 同步当前音轨 + 应用声道与音频处理
      unawaited(_audioController.reapplyForMedia(path));
      // 弹幕功能：切集后重新加载新集的同名弹幕（共享控制器，与横屏
      // 切集同一条路径；在途旧集弹幕按加载会话号判废）
      unawaited(_danmakuController.loadForVideo(path));
      // 解码功能：切集时链已在 open 前重写（不做事后回退判定）
      // 杜比视界偏色检测 + 引导（B4/P1-6：竖屏切集原先不检测，
      // 竖屏连看剧集遇到杜比视界视频时画面偏色却无任何提示）
      unawaited(_checkDolbyVision());
    } on AssertionError {
      // 共享播放器已被销毁（横屏页已退出）：静默返回，不写假崩溃日志
      return;
    } finally {
      // 切集中途放弃时同样要揭掉恢复封层（B3/P1-12），否则黑屏盖层卡住
      if (mounted && _restoring) setState(() => _restoring = false);
      _isSwitchingVideo = false;
    }
    _resetHideTimer();
  }

  /// 读取保存进度并做阈值过滤（与横屏页 [_resumeStartFor] 同逻辑，
  /// Kazumi `resumedNearEnd` 思路）：无进度/≤0/已看完（≥阈值）/进度过少
  /// （<5%）→ null 从头播；时长优先用播放列表 MediaStore 的 durationMs。
  Duration? _resumeStartFor(String path) {
    Duration? listDuration;
    for (final v in _playlist) {
      if (v.path == path && v.durationMs > 0) {
        listDuration = Duration(milliseconds: v.durationMs);
        break;
      }
    }
    final saved = PlaybackProgressService.instance.getProgress(path);
    if (saved == null || saved <= Duration.zero) return null;
    if (listDuration != null &&
        !shouldRestorePosition(
          listDuration,
          saved,
          maxRestoreRatio: _settings.watchThreshold,
        )) {
      return null;
    }
    return saved;
  }

  /// 恢复到位后显示「已恢复上次播放进度」指示器（与横屏页同款）。
  ///
  /// 同步显示（无需延迟）：[PlayerResumeIndicator] 自带进场动画形成错峰；
  /// v5 恢复改由 [openAndRestore] 确定性完成，不再需要「进入视频 2s」延迟。
  void _showResumeIndicator() {
    if (!mounted) return;
    setState(() => _resumeVisible = true);
  }

  /// 列表循环：回到播放列表第一集（B 站番剧回到第一集）。
  Future<void> _playFirst() async {
    if (widget.biliPlaylist != null) {
      final items = _biliItems;
      if (items.isEmpty) return;
      await _switchToBiliEpisode(items.first);
      return;
    }
    final list = _playlist;
    if (list.isEmpty) return;
    final first = list.first;
    // 同一路径不重播（B3/P1-8 根因，与横屏页同款）：重新 open 会让 mpv 丢弃
    // 全部 `sub-add` 的外挂轨道 → 单视频列表循环播到片尾即「外挂字幕消失」。
    if (first.path == _playlistKey) {
      _player.seek(Duration.zero);
      _player.play();
      return;
    }
    await _switchToVideo(first);
  }

  /// 底栏「列表」按钮：底部弹出播放列表面板（工作.md 第 7 点）。
  /// B 站番剧展示整季剧集列表（切换由横屏页执行）。
  Future<void> _openPlaylistPanel() async {
    final l10n = AppLocalizations.of(context);
    _hideTimer?.cancel();
    final bili = widget.biliPlaylist;
    if (bili != null && bili.isNotEmpty) {
      await showPlayerBottomPanel(
        context,
        pages: [
          PlayerPanelPage(
            title: l10n.playerPlaylist,
            body: PlayerBiliPlaylistPanel(
              playlist: bili,
              currentCid: _biliCid,
              sort: widget.biliSortListenable.value,
              // 排序由横屏页持有（下一集/自动连播按同一份顺序走）
              onSortChanged: (sort) => widget.onBiliSortChanged?.call(sort),
              onSelect: (item) {
                if (item.cid == _biliCid) return; // 选当前项：不动作
                _switchToBiliEpisode(item);
              },
            ),
          ),
        ],
      );
      _resetHideTimer();
      return;
    }
    final folder = folderOfPath(_playlistKey);
    await showPlayerBottomPanel(
      context,
      pages: [
        PlayerPanelPage(
          title: l10n.playerPlaylist,
          body: PlayerPlaylistPanel(
            playlistListenable: widget.playlistListenable,
            folder: folder,
            currentPath: _playlistKey,
            mainSort: widget.mainSort,
            sortFields: widget.sortFields,
            initialChoice: widget.playlistSortListenable.value,
            // 排序由横屏页统一重排共享播放列表（本页只回报）
            onChoiceChanged: (choice) =>
                widget.onPlaylistSortChanged?.call(choice),
            onSelect: (video) {
              if (video.path == _playlistKey) return; // 选当前项：不动作
              _switchToVideo(video);
            },
          ),
        ),
      ],
    );
    _resetHideTimer();
  }

  // ── 播放完成（EOF）──────────────────────────────────────

  /// 播放完成处理：与横屏 [PlayerPage] 同一逻辑（参考 kt `handleEndOfFile()`
  /// 优先级链：单集循环 → 自动连播 → 列表循环 → 自动退出 → 自动暂停）。
  /// 共享播放器下，竖屏页在栈顶期间负责处理 completed（横屏已让位）。
  void _onPlaybackCompleted() {
    if (_isSwitchingVideo || _isHandlingEndOfFile) return;
    // 听视频页打开期间：completed 由听视频页处理（共享播放器）
    if (_audioActive.value) return;
    if (!mounted) return;
    if (_duration <= Duration.zero) return;
    if (_position < _duration - const Duration(seconds: 1)) return;
    _isHandlingEndOfFile = true;
    try {
      if (_session.sleepTrackEndPending) {
        // 定时关闭「播完当前」：记已看完、清掉定时并停在结尾，不自动连播/退出
        _markCompleted();
        _session.setSleepPreset(SleepTimerPreset.off);
        _player.seek(_duration);
        _player.pause();
        _revealControls();
        return;
      }
      final action = resolveEndOfFileAction(
        loopMode: _settings.loopMode,
        autoNext: _settings.autoNext,
        autoExit: _settings.autoExit,
        hasPlaylist: _hasAnyPlaylist,
        hasNext: _hasNext,
      );
      switch (action) {
        case EndOfFileAction.replayCurrent:
          _player.seek(Duration.zero);
          _player.play();
        case EndOfFileAction.playNext:
          _markCompleted();
          _playNext();
        case EndOfFileAction.playFirst:
          _markCompleted();
          _playFirst();
        case EndOfFileAction.exitPlayer:
          // 自动退出：先记已看完，再让横屏页关掉本页并退出播放器（回到列表）
          _markCompleted();
          widget.onExitPlayer?.call();
        case EndOfFileAction.pauseAtEnd:
          _markCompleted();
          _player.seek(_duration);
          _player.pause();
          // 播完引起的暂停不自动呼出，这里显式补上（与横屏页同款）
          _revealControls();
      }
    } finally {
      _isHandlingEndOfFile = false;
    }
  }

  /// 播放到结尾：把进度记为「已看完」（= 时长），视频列表据此显示已看完。
  ///
  /// 写入值取「mpv 时长」与「列表登记时长」的较大者（B3：卡片按
  /// `VideoFile.durationMs` 判定，二者差毫秒级时会判不出「已看完」）。
  void _markCompleted() {
    final mark = completedMarkDuration(
      _duration,
      listDurationMs: _listDurationMsFor(_path),
    );
    if (mark <= Duration.zero) return;
    PlaybackProgressService.instance.markCompleted(_path, mark);
  }

  /// 播放列表里该视频登记的时长（毫秒；0 = 未知/不在列表内）
  int _listDurationMsFor(String path) {
    for (final v in _playlist) {
      if (v.path == path) return v.durationMs;
    }
    return 0;
  }

  // ── 倍速 ────────────────────────────────────────────────

  /// 应用倍速（B4/P1-2：唯一真值在共享会话状态里，横竖屏读同一份；
  /// 本页原先从「倍速记忆设置」取基准，横屏设的 2.0x 切到竖屏后
  /// 长按倍速松手会被复位成 1.0x）。
  void _setSpeed(double v, {bool remember = true}) {
    _session.setRate(v, remember: remember);
  }

  // ── 杜比视界（B4/P1-6）──────────────────────────────────

  /// 杜比视界偏色检测与引导：本页在栈顶时由本页负责（横屏页让位），
  /// 实现与横屏页共用 [showDolbyVisionHintIfNeeded]；去重按**媒体路径**
  /// 记在共享会话状态里——横屏 open 与竖屏 push/切集两条路径不会重复弹窗。
  ///
  /// 覆盖三种进入方式：①直接进竖屏页（initState 调用）；②竖屏内切集
  /// （[_switchTo] 调用）；③横屏先进普通视频、再下一集/列表切到杜比
  /// （同上）。原先只有横屏检测，①（锁定竖屏直接进杜比视频）没有引导。
  Future<void> _checkDolbyVision() async {
    if (!_session.claimDolbyCheck(_path)) return;
    await showDolbyVisionHintIfNeeded(context, _path);
  }

  // 解码：原先这里有一个 `_checkDecodeFallback`（读 `hwdec-current` 后回退档位
  // 并 toast），已删除——它会把 mpv 本次的兜底结果当成设备级结论，永久改写
  // 用户选的档位。现在链在 open 前按「档位 + 渲染后端」一次定好，见
  // `utils/decode_policy.dart`（对齐参照项目 MPVRX）。

  // ── 底部面板（倍速 / 超分 / 画面比例 / 更多 / 自定义）────

  PlayerPanelPage _speedPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerPlaybackSpeed,
        body: PlayerSpeedPanel(
          speedListenable: _session.rateListenable,
          onSpeedChanged: _setSpeed,
          onTemporaryApply: (v) => _setSpeed(v, remember: false),
          onReset: () => _setSpeed(1.0),
        ),
      );

  PlayerPanelPage _superResolutionPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerSuperResolution,
        body: PlayerSuperResolutionPanel(player: _player),
      );

  /// 后处理面板页（「更多 → 后处理」进入）：基础调节 + 风格化效果。
  PlayerPanelPage _postProcessPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerPostProcess,
        body: const PlayerPostProcessPanel(),
      );

  PlayerPanelPage _fitPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerAspectRatio,
        body: const PlayerFitPanel(),
      );

  /// 定时关闭面板页（横竖屏与听视频共用同一份 [PlayerSessionState] 状态）
  PlayerPanelPage _sleepPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionSleep,
        body: PlayerSleepPanel(session: _session),
      );

  PlayerPanelPage _loopPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionLoop,
        body: const PlayerLoopPanel(),
      );

  /// AB 段循环面板页（顶栏/更多「AB 循环」动作弹出）
  PlayerPanelPage _abLoopPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionAbLoop,
        body: PlayerAbLoopPanel(
          session: _session,
          positionListenable: _positionNotifier,
        ),
      );

  /// 画面翻转面板页（顶栏/更多「画面翻转」动作弹出）
  PlayerPanelPage _flipPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionFlip,
        body: PlayerFlipPanel(session: _session),
      );

  /// 帧生成面板页（顶栏槽位 / 「更多」动作共用）
  PlayerPanelPage _frameGenPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionFrameGen,
        body: PlayerFrameGenPanel(onApply: _applyFrameGenValue),
      );

  /// 把帧生成的目标帧率写进 mpv（走 `options/` 命名空间，同横屏页）
  Future<void> _applyFrameGenValue(String value) async {
    // 刷新率必须在任何 await 之前取（避免 BuildContext 跨异步使用）
    final refresh = View.of(context).display.refreshRate;
    try {
      final native = _player.platform as NativePlayer;
      final decode = DecodeSettings.instance;
      await decode.ensureLoaded();
      debugPrint(
        '[帧生成] 设置: gpuNext=${decode.gpuNext} useVulkan=${decode.useVulkan} 刷新率=$refresh 写入=$value',
      );
      await native.setProperty('options/motion-interpolation', value);
      // 帧生成必须 display-sync（同横屏页）
      await native.setProperty(
        'options/video-sync',
        value == '0' ? 'audio' : 'display-resample',
      );
      if (value != '0') {
        FrameGenSettings.instance.setDisplayFps(refresh);
        if (refresh > 0) {
          // 选项名是 display-fps-override（同横屏页）
          await native.setProperty(
            'options/display-fps-override',
            refresh.toStringAsFixed(3),
          );
        }
      }
      // 帧率联动：把目标帧率告诉系统（同横屏页）
      await DisplayFrameRateService.apply(
        value == '0' ? null : int.tryParse(value),
      );
      await _logFrameGenDiag(native, '写入后');
      for (final sec in [1, 3, 6]) {
        Future<void>.delayed(Duration(seconds: sec), () async {
          await _logFrameGenDiag(native, '+${sec}s');
        });
      }
    } catch (e) {
      debugPrint('[帧生成] 写入 motion-interpolation 失败: $e');
    }
  }

  /// 打印帧生成诊断（同横屏页）
  Future<void> _logFrameGenDiag(NativePlayer native, String tag) async {
    Future<String> read(String name) async {
      try {
        return (await native.getProperty(name)).trim();
      } catch (e) {
        return '<读取失败>';
      }
    }

    final buf = StringBuffer('[帧生成][$tag]')
      ..write(' vo=${await read('current-vo')}')
      ..write(' ctx=${await read('current-gpu-context')}')
      ..write(' motion=${await read('options/motion-interpolation')}')
      ..write(' display-fps=${await read('display-fps')}')
      ..write(' override=${await read('options/display-fps-override')}')
      ..write(' vsync-ratio=${await read('vsync-ratio')}')
      ..write(' container-fps=${await read('container-fps')}')
      ..write(' video-sync=${await read('video-sync')}')
      ..write(' dropped=${await read('frame-drop-count')}')
      ..write(' dec-dropped=${await read('decoder-frame-drop-count')}')
      ..write(' vf-fps=${await read('estimated-vf-fps')}')
      ..write(' info=${await read('motion-interpolation-info')}');
    debugPrint(buf.toString());
  }

  PlayerPanelPage _decodePanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionDecode,
        body: const PlayerDecodePanel(),
      );

  /// 播放诊断面板页（顶栏/更多「播放诊断」动作弹出，§4.27）
  PlayerPanelPage _diagnosticsPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionDiagnostics,
        body: PlayerDiagnosticsPanel(readProperties: _readDiagnosticsProperties),
      );

  /// 读取一组 mpv 运行时属性（诊断面板每秒采样一次；与横屏同款实现）。
  ///
  /// ⚠️ **不可读一律返回 null，不要落成空串**（同横屏实现）：mpv 对不可用
  /// 属性返回空串，原样带出会覆盖掉面板上一次的好值。
  ///
  /// ⚠️ `waitForInitialization: false` 是**必须的**：默认会等视频控制器就绪，
  /// 视频输出异常时该 completer 永不完成 → 面板整块空（同横屏，见其注释）。
  ///
  /// 读取按 [expandDiagnosticPropertyNames] 展开（含字段别名回退），再经
  /// [pickDiagnosticValue] 归一到主键名。
  Future<Map<String, String?>> _readDiagnosticsProperties() async {
    final platform = _player.platform;
    if (platform is! NativePlayer) return const {};
    final raw = <String, String?>{};
    for (final key in expandDiagnosticPropertyNames()) {
      try {
        final value =
            await platform.getProperty(key, waitForInitialization: false);
        // 不可读落哨兵值：日志里能区分"读不到"与"读到了但是空串"
        raw[key] = isDiagnosticValueAvailable(value)
            ? value
            : kDiagnosticUnreadable;
      } catch (_) {
        raw[key] = kDiagnosticUnreadable;
      }
    }
    final out = <String, String?>{};
    for (final key in kPlayerDiagnosticsProperties) {
      out.addAll(pickDiagnosticValue(raw, key));
    }
    return out;
  }

  /// 均衡器面板页（底部弹出 [showPlayerBottomPanel]，工作.md 均衡器功能）
  PlayerPanelPage _equalizerPanelPage() => PlayerPanelPage(
        title: AppLocalizations.of(context).playerActionEqualizer,
        body: const PlayerEqualizerPanel(),
      );

  /// 投屏（顶栏槽位/「更多」面板共用的 PlayerTopAction.cast）：
  /// 与横屏一致，P0 仅本地文件可投、其余来源 toast 提示；LAN 服务器
  /// 生命周期由横屏页统一管理（退出播放时释放）。
  Future<void> _openCast() async {
    final l10n = AppLocalizations.of(context);
    if (classifyCastSource(_path) != CastSource.localFile) {
      _toast(l10n.playerCastUnsupportedSource);
      return;
    }
    await showCastDeviceDialog(context, path: _path);
  }

  /// 「更多」面板主页：未放入槽位的动作网格（图标上 / 名称下，3 列）+ 末尾
  /// 「自定义」入口（与横屏一致）。点击未放置动作的行为不变（直接执行）。
  ///
  /// 竖屏不提供「按钮大小」动作：竖屏顶栏/底栏按钮参数固定不缩放
  /// （工作.md v3 溢出修复），调大只会把底栏那一行挤爆。
  Widget _buildMorePanel() {
    return Builder(
      builder: (panelContext) => ListenableBuilder(
        listenable: _settings,
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          final notPlaced = _settings.moreActions
              .where((a) => !a.landscapeOnly)
              .toList();
          // 整页一个滚动视图（标题 + 网格一起滚）：网格自身不再限高，
          // 避免出现「只有网格那一小块能滑」的局促滚动区
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notPlaced.isNotEmpty)
                  PlayerPanelSectionLabel(l10n.playerFeatureNotPlaced),
                PlayerActionGrid(
                  tiles: (tileWidth, tileHeight) => [
                    for (final a in notPlaced)
                      PlayerActionGridTile(
                        icon: a.icon,
                        label: playerTopActionLabel(l10n, a),
                        tooltip: !a.implemented
                            ? l10n.playerFeatureComingSoon
                            : null,
                        width: tileWidth,
                        height: tileHeight,
                        onTap: () => _handlePanelAction(panelContext, a),
                      ),
                    // 自定义控制栏：排在网格最后一格
                    PlayerActionGridTile(
                      icon: MaterialSymbol.tune,
                      label: l10n.playerCustomizeControlBar,
                      width: tileWidth,
                      height: tileHeight,
                      onTap: () =>
                          PlayerBottomPanelNavigator.of(panelContext).push(
                        PlayerPanelPage(
                          title: l10n.playerCustomizeControlBar,
                          body: const PortraitEditControlPanel(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  PlayerPanelPage? _panelPageFor(PlayerTopAction action) {
    switch (action) {
      case PlayerTopAction.aspect:
        return _fitPanelPage();
      case PlayerTopAction.subtitle:
        return _subtitlePanelPage();
      case PlayerTopAction.audio:
        return _audioPanelPage();
      case PlayerTopAction.danmaku:
        // 弹幕阶段1：顶栏槽位/更多均进入弹幕二级界面
        //（本地弹幕/网络弹幕/自动匹配/弹幕设置）
        return _danmakuPanelPage();
      case PlayerTopAction.loop:
        return _loopPanelPage();
      case PlayerTopAction.chapter:
        return _chapterPanelPage();
      case PlayerTopAction.introOutro:
        return _introOutroPanelPage();
      case PlayerTopAction.decode:
        return _decodePanelPage();
      case PlayerTopAction.equalizer:
        return _equalizerPanelPage();
      case PlayerTopAction.diagnostics:
        return _diagnosticsPanelPage();
      case PlayerTopAction.buttonSize:
        // 竖屏不支持按钮大小（按钮尺寸固定），列表已过滤，进不来
        return null;
      case PlayerTopAction.postProcess:
        return _postProcessPanelPage();
      case PlayerTopAction.abLoop:
        return _abLoopPanelPage();
      case PlayerTopAction.flip:
        return _flipPanelPage();
      case PlayerTopAction.frameGen:
        return _frameGenPanelPage();
      case PlayerTopAction.sleep:
        return _sleepPanelPage();
      default:
        return null;
    }
  }

  /// 章节列表面板（底部弹出 [showPlayerBottomPanel]，无章节时空状态提示）
  PlayerPanelPage _chapterPanelPage() {
    final l10n = AppLocalizations.of(context);
    return PlayerPanelPage(
      title: l10n.playerActionChapter,
      body: Builder(
        builder: (panelContext) {
          final navigator = PlayerBottomPanelNavigator.of(panelContext);
          return PlayerChapterPanel(
            tracker: _chapterTracker,
            onSelect: (chapter) => _chapterTracker.seekToChapter(chapter),
            onPushSubPage: (title, body) =>
                navigator.push(PlayerPanelPage(title: title, body: body)),
          );
        },
      ),
    );
  }

  /// 书签面板页（透明底部面板，点击书签只跳转不关闭）
  PlayerPanelPage _bookmarkPanelPage() {
    final l10n = AppLocalizations.of(context);
    return PlayerPanelPage(
      title: l10n.playerActionBookmark,
      body: PlayerBookmarkPanel(
        mediaKey: _bookmarkMediaKey,
        positionListenable: _positionNotifier,
        durationListenable: _durationNotifier,
        playingListenable: _playingNotifier,
        chapterTracker: _chapterTracker,
        onSeekPreview: (target) => _player.seek(target),
        onSeekEnd: (target) => _player.seek(target),
        onTogglePlay: () => unawaited(_togglePlay()),
      ),
    );
  }

  /// 打开书签面板（透明皮肤，不遮挡画面）
  Future<void> _openBookmarkPanel() async {
    _hideTimer?.cancel();
    _bookmarkPanelOpen = true;
    if (_controlsVisible) {
      setState(() => _controlsVisible = false);
    }
    try {
      await BookmarkService.instance.ensureLoaded();
      if (!mounted) return;
      await showPlayerBottomPanel(
        context,
        pages: [_bookmarkPanelPage()],
        transparent: true,
      );
    } finally {
      _bookmarkPanelOpen = false;
      if (mounted) {
        if (!_locked) {
          setState(() => _controlsVisible = true);
        }
        _resetHideTimer();
      }
    }
  }

  /// 点击主进度条上的书签旗标：跳到书签位置（不改变播放/暂停状态）
  void _seekToBookmark(BookmarkEntry bookmark) {
    unawaited(_player.seek(Duration(milliseconds: bookmark.timeMs)));
    _resetHideTimer();
  }

  /// 字幕面板（底部弹出 [showPlayerBottomPanel]，工作.md 阶段1 第 3 点）
  PlayerPanelPage _subtitlePanelPage() {
    final l10n = AppLocalizations.of(context);
    return PlayerPanelPage(
      title: l10n.playerActionSubtitle,
      body: Builder(
        builder: (panelContext) {
          final navigator = PlayerBottomPanelNavigator.of(panelContext);
          return PlayerSubtitlePanel(
            controller: _subtitleController,
            onPushSubPage: (title, body) => navigator.push(
              PlayerPanelPage(title: title, body: body),
            ),
            onPopSubPage: () => navigator.pop(),
          );
        },
      ),
    );
  }

  /// 音频面板（底部弹出 [showPlayerBottomPanel]，工作.md 音频功能）
  PlayerPanelPage _audioPanelPage() {
    final l10n = AppLocalizations.of(context);
    return PlayerPanelPage(
      title: l10n.playerActionAudio,
      body: Builder(
        builder: (panelContext) {
          final navigator = PlayerBottomPanelNavigator.of(panelContext);
          return PlayerAudioPanel(
            controller: _audioController,
            onPushSubPage: (title, body) => navigator.push(
              PlayerPanelPage(title: title, body: body),
            ),
            onPopSubPage: () => navigator.pop(),
          );
        },
      ),
    );
  }

  /// 弹幕面板（底部弹出 [showPlayerBottomPanel]，阶段2+3）：
  /// 二级入口列表——本地弹幕（文件选择器导入）/ 网络弹幕（弹弹Play 搜索）/
  /// 自动匹配（弹弹Play 文件匹配）/ 弹幕设置（面板内就地切换到设置页，
  /// 不叠加第二个面板，§4.5）。
  PlayerPanelPage _danmakuPanelPage() {
    // 新一次弹幕面板会话开始：上一次若是**用户主动关面板**，此刻等价于
    // "关掉搜索结果" → 清空；若是"选完一集自动关闭" → 保留（省一次搜索请求）
    DanmakuSearchStore.instance.beginPanelSession();
    return PlayerPanelPage(
      title: AppLocalizations.of(context).commonDanmaku,
      body: Builder(
        builder: (panelContext) {
          final navigator = PlayerBottomPanelNavigator.of(panelContext);
          return PlayerDanmakuPanel(
            controller: _danmakuController,
            onSettingsTap: () => navigator.push(
              PlayerPanelPage(
                title: AppLocalizations.of(context).playerDanmakuSettings,
                body: const PlayerDanmakuSettingsPanel(),
              ),
            ),
            onPushSubPage: (title, body) => navigator.push(
              PlayerPanelPage(title: title, body: body),
            ),
            onPopSubPage: () => navigator.pop(),
            onNetworkTap: () => navigator.push(
              PlayerPanelPage(
                title: AppLocalizations.of(context).playerDanmakuNetwork,
                // 与一级/二级页面保持同一固定高度（外壳统一高度，
                // 搜索结果区在面板内滚动），不再单独抬高
                body: PlayerDanmakuNetworkPanel(
                  // 点结果 → 集数二级界面（面板内就地切换，不叠第二个弹窗）
                  onResultTap: (item) => navigator.push(
                    PlayerPanelPage(
                      title: item.anime.animeTitle,
                      // 标题就是番剧名本身，长了要能看全（跑马灯）
                      marqueeTitle: true,
                      body: PlayerDanmakuEpisodesPanel(
                        item: item,
                        // 当前视频文件名：进页自动定位到对应集
                        currentFileName: _path,
                        onEpisodeSelected: _onNetworkEpisodeSelected,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            onAutoMatchTap: _autoMatchDanmaku,
          );
        },
      ),
    );
  }

  /// 片头片尾设置面板（底部弹出，顶栏槽位/「更多」共用）
  PlayerPanelPage _introOutroPanelPage() {
    return PlayerPanelPage(
      title: AppLocalizations.of(context).playerActionIntroOutro,
      body: PlayerIntroOutroPanel(
        positionListenable: _positionNotifier,
        durationListenable: _durationNotifier,
      ),
    );
  }

  /// 片头片尾自动跳过：位置流每次更新调用（听视频页打开期间让位，
  /// 见位置流订阅处的门控）。与横屏页 [_handleIntroOutroPosition] 同款。
  void _handleIntroOutroPosition(Duration p) {
    final action = _introOutroTracker.onPositionChanged(
      p,
      _durationNotifier.value,
      hasNext: _hasNext,
    );
    switch (action) {
      case IntroOutroAction.none:
        break;
      case IntroOutroAction.skipIntro:
        final s = IntroOutroSettings.instance;
        _player.seek(Duration(seconds: s.introSeconds));
        _toast(AppLocalizations.of(context).playerSkippedIntro);
      case IntroOutroAction.nextEpisode:
        _toast(AppLocalizations.of(context).playerSkippedOutro);
        _playNext();
    }
  }

  void _handleSlotAction(PlayerTopAction action) {
    final page = _panelPageFor(action);
    if (page != null) {
      _openBottomPanel(page);
      return;
    }
    switch (action) {
      case PlayerTopAction.aspect:
      case PlayerTopAction.loop:
      case PlayerTopAction.chapter:
      case PlayerTopAction.introOutro:
      case PlayerTopAction.subtitle:
      case PlayerTopAction.audio:
      case PlayerTopAction.decode:
      case PlayerTopAction.danmaku:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.equalizer:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.listen:
        _openAudioPlayer();
      case PlayerTopAction.bookmark:
        _openBookmarkPanel();
      case PlayerTopAction.pip:
        _enterPip();
      case PlayerTopAction.cast:
        _openCast();
      case PlayerTopAction.diagnostics:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.buttonSize:
      case PlayerTopAction.postProcess:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.abLoop:
      case PlayerTopAction.flip:
      case PlayerTopAction.frameGen:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.sleep:
        break; // 已在上方 _panelPageFor 分支处理
    }
  }

  void _handlePanelAction(BuildContext panelContext, PlayerTopAction action) {
    final page = _panelPageFor(action);
    if (page != null) {
      PlayerBottomPanelNavigator.of(panelContext).push(page);
      return;
    }
    switch (action) {
      case PlayerTopAction.aspect:
      case PlayerTopAction.loop:
      case PlayerTopAction.chapter:
      case PlayerTopAction.introOutro:
      case PlayerTopAction.subtitle:
      case PlayerTopAction.audio:
      case PlayerTopAction.decode:
      case PlayerTopAction.danmaku:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.equalizer:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.listen:
        // 先关闭「更多」面板再进入听视频（§4.5：不叠加第二个面板/弹窗）
        Navigator.of(panelContext).pop();
        _openAudioPlayer();
      case PlayerTopAction.bookmark:
        // 书签页需要透明皮肤看画面：先关「更多」面板，再单独打开透明面板
        Navigator.of(panelContext).pop();
        unawaited(_openBookmarkPanel());
      case PlayerTopAction.pip:
        // 先关闭「更多」面板再进入画中画（与横屏一致，§4.5）
        Navigator.of(panelContext).pop();
        _enterPip();
      case PlayerTopAction.cast:
        // 先关闭「更多」面板再弹投屏设备选择（与横屏一致，§4.5）
        Navigator.of(panelContext).pop();
        _openCast();
      case PlayerTopAction.diagnostics:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.buttonSize:
      case PlayerTopAction.postProcess:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.abLoop:
      case PlayerTopAction.flip:
      case PlayerTopAction.frameGen:
        break; // 已在上方 _panelPageFor 分支处理
      case PlayerTopAction.sleep:
        break; // 已在上方 _panelPageFor 分支处理
    }
  }

  /// 进入画中画小窗（与横屏 [PlayerPage._enterPip] 同款）：
  /// 先查设备支持（API 26+ 且系统具备 PiP 特性），再隐藏控制层，
  /// 以当前视频宽高比进入小窗；media_kit 在 PiP 期间保持播放。
  Future<void> _enterPip() async {
    final l10n = AppLocalizations.of(context);
    final supported = await DeviceServices.isPipSupported();
    if (!supported) {
      _toast(l10n.playerPipUnsupported);
      return;
    }
    _hideTimer?.cancel();
    if (mounted && _controlsVisible) {
      setState(() => _controlsVisible = false);
    }
    final ratio = pipAspectRatio(
      _player.state.width ?? 0,
      _player.state.height ?? 0,
    );
    final ok = await DeviceServices.enterPip(
      aspectWidth: ratio.width,
      aspectHeight: ratio.height,
    );
    if (!ok && mounted) {
      _toast(l10n.playerPipFailed);
      _resetHideTimer();
    }
  }

  Future<void> _openBottomPanel(PlayerPanelPage page) async {
    _hideTimer?.cancel();
    await showPlayerBottomPanel(context, pages: [page]);
    _resetHideTimer();
  }

  Future<void> _openMorePanel() async {
    _hideTimer?.cancel();
    await showPlayerBottomPanel(
      context,
      pages: [
        PlayerPanelPage(
          title: AppLocalizations.of(context).commonMore,
          body: _buildMorePanel(),
        ),
      ],
    );
    _resetHideTimer();
  }

  // ── 弹幕（阶段2：显示/隐藏 + 本地加载 + 设置面板）──────────────

  /// 弹幕开关（底栏按钮 / 顶栏「弹幕」槽位共用）：关闭时清屏并作废在途
  /// 发射，开启后从当前位置继续
  void _toggleDanmaku() {
    _danmakuController.toggle();
    _resetHideTimer();
  }

  /// 弹幕设置：打开弹幕设置面板（底部弹出，[showPlayerBottomPanel]）。
  /// 竖屏右下角进度条上方的弹幕设置按钮 / 更多→弹幕→弹幕设置进入同一面板
  /// （与横屏共用 [PlayerDanmakuSettingsPanel] 内容，只换外壳）。
  Future<void> _openDanmakuSettingsPanel() async {
    await _openBottomPanel(
      PlayerPanelPage(
        title: AppLocalizations.of(context).playerDanmakuSettings,
        body: const PlayerDanmakuSettingsPanel(),
      ),
    );
  }

  // ── 网络弹幕 / 自动匹配（阶段3：弹弹Play 开放弹幕网络，与横屏同款）──

  void _onNetworkEpisodeSelected(
    DandanAnime anime,
    DandanEpisode episode,
    String? serverUrl,
  ) {
    unawaited(_loadSelectedNetworkDanmaku(anime, episode, serverUrl));
  }

  Future<void> _loadSelectedNetworkDanmaku(
    DandanAnime anime,
    DandanEpisode episode,
    String? serverUrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    await _danmakuController.saveAutoMatchCache(
      animeId: anime.animeId,
      animeTitle: anime.animeTitle,
      serverUrl: serverUrl,
      episodes: anime.episodes,
    );
    final ok = await _danmakuController.loadNetworkDanmaku(
      episodeId: episode.episodeId,
      animeTitle: anime.animeTitle,
      episodeTitle: episode.episodeTitle,
      serverUrl: serverUrl,
    );
    if (!mounted) return;
    if (!ok) _toast(l10n.playerDanmakuLoadFailed);
  }

  Future<void> _autoMatchDanmaku() async {
    final l10n = AppLocalizations.of(context);
    _toast(l10n.playerDanmakuMatching);
    final results = await _danmakuController.matchCurrentVideo();
    if (!mounted) return;
    if (results.isEmpty) {
      _toast(l10n.playerDanmakuNoMatch);
      return;
    }
    if (results.length == 1) {
      await _loadMatchedDanmaku(results.first);
      return;
    }
    await _showMatchSelectionDialog(results);
  }

  Future<void> _loadMatchedDanmaku(DanmakuMatchItem item) async {
    final match = item.match;
    final ok = await _danmakuController.loadNetworkDanmaku(
      episodeId: match.episodeId,
      animeTitle: match.animeTitle,
      episodeTitle: match.episodeTitle,
      serverUrl: item.serverUrl,
    );
    if (!mounted) return;
    if (!ok) {
      _toast(AppLocalizations.of(context).playerDanmakuLoadFailed);
      return;
    }
    unawaited(_cacheMatchedAnime(item));
  }

  Future<void> _cacheMatchedAnime(DanmakuMatchItem item) async {
    final match = item.match;
    final episodes = await _danmakuController.fetchAnimeEpisodes(
      animeId: match.animeId,
      animeTitle: match.animeTitle,
      serverUrl: item.serverUrl,
    );
    if (episodes == null || episodes.isEmpty) return;
    await _danmakuController.saveAutoMatchCache(
      animeId: match.animeId,
      animeTitle: match.animeTitle,
      serverUrl: item.serverUrl,
      episodes: episodes,
    );
  }

  Future<void> _showMatchSelectionDialog(List<DanmakuMatchItem> results) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showAppDialog<DanmakuMatchItem>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.playerDanmakuPickMatch),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final item in results)
                ListTile(
                  title: Text(
                    '[${item.serverName}] ${item.match.animeTitle} - '
                    '${item.match.episodeTitle}',
                  ),
                  onTap: () => Navigator.of(context).pop(item),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
    if (selected != null) await _loadMatchedDanmaku(selected);
  }

  // ── 退出与进度 ──────────────────────────────────────────

  /// 引擎上报的当前窗口是否竖屏（不读 MediaQuery：[didChangeMetrics] 触发时
  /// 它还是上一帧的旧尺寸，会漏掉「就是这次旋转」的判断）。
  bool get _windowIsPortrait {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    if (size == null || size.isEmpty) {
      final media = MediaQuery.maybeOf(context);
      return media != null && media.size.height > media.size.width;
    }
    return size.height > size.width;
  }

  /// 窗口方向变化（跟随手机方向时）：窗口转回横屏就退出本页，回到横屏播放页
  /// （脏活由横屏页继续按手机方向处理）。
  ///
  /// 只在 App 处于前台时响应：画中画小窗是 16:9 横屏窗口，这时按窗口尺寸判断
  /// 会把它当成「手机转横屏」而 pop 本页（关掉小窗回到全屏后发现布局被换了）。
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!widget.followPhoneRotation || !mounted) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    if (_windowIsPortrait) return;
    _exitForPhoneOrientation();
  }

  /// 跟随手机方向触发的退出：**先 pop 再后台保存进度**。
  ///
  /// 与 [_exitPlayer] 的区别是不能 await 落盘——等 IO 完成期间竖屏布局会一直
  /// 停在已经转成横屏的窗口里（多停几帧）。保存进度失败与否都不影响返回，
  /// 横屏页退出时还会再强制落盘一次。
  void _exitForPhoneOrientation() {
    if (!mounted || _popping) return;
    // 有面板（倍速/弹幕设置等）压在本页上时不抢 pop：不然 pop 掉的是面板，
    // 页面与窗口方向就对不上了（用户关掉面板后不会再收到方向变化事件）
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _popping = true;
    _reportStateToLandscape();
    unawaited(_saveProgress(forcePersist: true));
    Navigator.of(context).pop();
  }

  /// 把「控制层显隐 + 锁定」交回横屏页（本页即将 pop，由横屏页接住继续用
  /// 同一份状态，重力切换来回时控制层不会忽隐忽现、锁定不会丢）
  void _reportStateToLandscape() {
    widget.onStateReport?.call(
      controlsVisible: _controlsVisible,
      locked: _locked,
    );
  }

  /// 退出竖屏页（返回横屏播放页，工作.md 第 17 点「选择屏幕」）：
  /// 只保存进度并 pop——播放器/设备状态/方向/系统 UI 由横屏页统一持有与恢复，
  /// **音频零中断**（共享播放器从未停止）。
  Future<void> _exitPlayer() async {
    if (_popping) return;
    _popping = true;
    _reportStateToLandscape();
    await _saveProgress(forcePersist: true);
    if (mounted) Navigator.of(context).pop();
  }

  /// 顶栏返回 / 系统返回（工作.md 第 4 点 bug 修复）：
  /// 竖屏模式下返回应**直接退出播放**（先关本页，再退出横屏播放页回到列表），
  /// 而不是回到横屏再退一次。走横屏页的 [_exitWithPortrait]（onExitPlayer）。
  Future<void> _backExit() async {
    if (_popping) return;
    _popping = true;
    // 保存不阻塞退出：由横屏页 _finishExitWithPortrait 统一负责落盘，
    // 去掉点击返回后的第一段阻塞（工作调研：出场淡化感根因之一）
    unawaited(_saveProgress(forcePersist: true));
    final exit = widget.onExitPlayer;
    if (exit != null) {
      exit();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  /// 关闭本页恢复指示器，并通知横屏页同步隐藏（返回横屏后不残留）
  void _dismissResume() {
    if (!mounted) return;
    setState(() => _resumeVisible = false);
    widget.onResumeDismissed?.call();
  }

  // ── 进度条缩略图预览（与横屏页同款实现）────────────────

  /// 拖动进度条时请求对应时刻的画面。
  ///
  /// 两级策略（快速拖动也能即时出图）：
  /// 1. 先查内存缓存中的「最近已解码帧」——命中即秒显（时间胶囊仍显示
  ///    拖动位置，画面是最近帧，精确帧到了再替换）；
  /// 2. 无覆盖时显示加载占位，再走精确解码（FFmpeg 快速引擎 ~85ms）。
  void _requestThumbnail(int ms) {
    if (!_settings.showThumbnailPreview) return;
    if (_duration <= Duration.zero || _path.isEmpty) return;
    // 新拖动开始：终止空闲预取（预取与新请求共享单飞队列，无需其他处理）
    _cancelThumbPrefetch();
    final clamped = ms.clamp(0, _duration.inMilliseconds);
    final bucket = DeviceServices.thumbnailBucketMs(clamped);
    if (bucket == _lastThumbBucketMs) return;
    _lastThumbBucketMs = bucket;
    _thumbFraction = _duration.inMilliseconds > 0
        ? clamped / _duration.inMilliseconds
        : 0;

    // 1) 最近已解码帧即时显示（同一区域来回拖动零解码）
    final nearest = DeviceServices.peekNearestFrame(
      _path,
      bucket,
      maxGapMs: 3000,
    );
    if (nearest != null) {
      setState(() {
        _thumbPreview =
            (frame: nearest.frame, time: Duration(milliseconds: bucket));
        _thumbVisible = true;
      });
      // 精确桶已缓存或已跳过，则无需再取
      if (DeviceServices.peekFrame(_path, bucket) != null) return;
      _fetchThumbnail(bucket);
      return;
    }

    // 2) 无覆盖：占位 + 精确解码
    setState(() {
      _thumbPreview = (frame: null, time: Duration(milliseconds: bucket));
      _thumbVisible = true;
    });
    _fetchThumbnail(bucket);
  }

  /// 精确桶异步取帧（失败/过期自动丢弃）
  void _fetchThumbnail(int bucket) {
    DeviceServices.getVideoFrameAt(_path, bucket).then((frame) {
      if (!mounted || frame == null) return;
      // 已拖到别的秒：丢弃过期帧（_lastThumbBucketMs 只记录最新请求）
      if (_lastThumbBucketMs != bucket) return;
      setState(() {
        _thumbPreview = (frame: frame, time: Duration(milliseconds: bucket));
      });
    });
  }

  /// 松手：气泡淡出（150ms 动画）后再卸载，避免硬切闪烁
  void _hideThumbPreview() {
    _thumbHideTimer?.cancel();
    if (_thumbPreview == null) return;
    setState(() => _thumbVisible = false);
    _thumbHideTimer = Timer(const Duration(milliseconds: 150), () {
      // 期间又开始了新一轮拖动（_thumbVisible 被置回 true）则不清
      if (!mounted || _thumbVisible) return;
      setState(() {
        _thumbPreview = null;
        _lastThumbBucketMs = -1;
      });
    });
  }

  /// 立即清空缩略图预览（切集/退出时调用，需处于 setState 内或随后触发重建）
  void _clearThumbnail() {
    _thumbHideTimer?.cancel();
    _cancelThumbPrefetch();
    _thumbPreview = null;
    _thumbVisible = false;
    _lastThumbBucketMs = -1;
  }

  // ── 空闲预取邻近秒桶（对齐 mpvRx：松手停住后后台补附近帧）──

  Timer? _thumbPrefetchTimer;
  int _thumbPrefetchGen = 0;

  void _cancelThumbPrefetch() {
    _thumbPrefetchTimer?.cancel();
    _thumbPrefetchTimer = null;
    _thumbPrefetchGen++;
  }

  /// 松手停住 350ms 后，把 [bucketMs] 附近 ±1/±2/±3 秒的秒桶串行补进
  /// 内存缓存（每帧 ~85ms，共 6 帧）——再次拖到附近秒显。
  /// 用户重新拖动（onChanged 会取消）/ 切集 / 退出立即终止；
  /// 与实时抓帧共享单飞队列与缓存去重，不重复解码、不抢优先级
  /// （新拖动请求会顶掉排队中的预取）。
  void _scheduleThumbPrefetch(int bucketMs) {
    _cancelThumbPrefetch();
    final gen = _thumbPrefetchGen;
    _thumbPrefetchTimer = Timer(const Duration(milliseconds: 350), () async {
      for (final delta in const [1000, -1000, 2000, -2000, 3000, -3000]) {
        if (!mounted || gen != _thumbPrefetchGen) return;
        // 用户又开始拖动 → 立即终止
        if (_dragPosition != null) return;
        if (!_settings.showThumbnailPreview) return;
        final b = bucketMs + delta;
        if (b < 0) continue;
        if (DeviceServices.peekFrame(_path, b) != null) continue;
        await DeviceServices.getVideoFrameAt(_path, b);
      }
    });
  }

  /// 听视频（工作.md 第 10 点）：竖屏页「更多 → 听视频」进入。
  /// 共享同一 Player（音频零中断），听视频页是竖屏界面；返回后本页继续。
  Future<void> _openAudioPlayer() async {
    // 重入守卫（B3/P2-1）：连点「听视频」会 push 两个听视频页，共享同一 Player
    if (_audioActive.value) return;
    _hideTimer?.cancel();
    _audioActive.value = true;
    if (mounted) setState(() {});
    await Navigator.of(context).push(
      PageRouteBuilder(
        settings: const RouteSettings(name: playerRouteName),
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => AudioPlayerPage(
          player: _player,
          initialPath: _path,
          initialTitle: _title,
          session: _session,
          playlist: _playlist,
          onVideoChanged: (path, title) {
            if (!mounted) return;
            setState(() {
              _path = path;
              _title = title;
              _positionNotifier.value = _player.state.position;
              _durationNotifier.value = _player.state.duration;
              _dragPositionNotifier.value = null;
            });
            widget.onVideoChanged?.call(path, title);
          },
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    // 整个播放器退出中（如定时关闭到点）：返回收尾不再恢复沉浸式
    if (!mounted || _session.exiting) return;
    _audioActive.value = false;
    setState(() {});
    // 听视频页可能已切集：按当前媒体状态重新初始化片头片尾跟踪
    // （位置 > 0 按恢复点处理不跳片头；新集从头播则正常评估）
    final audioPos = _player.state.position;
    if (audioPos > Duration.zero) {
      _introOutroTracker.reset();
      _introOutroTracker.markResumedPosition(
        audioPos,
        _player.state.duration,
      );
      _introOutroTracker.markReady();
    }
    // 听视频页竖屏，返回后本页保持竖屏 + 沉浸式
    _enterFullscreen();
    _resetHideTimer();
  }

  /// 记录播放进度（播了一部分才记，避免污染"没看过的视频"）。
  /// [forcePersist] = true 时强制落盘（退出/切集调用，保证重启后可恢复）。
  Future<void> _saveProgress({bool forcePersist = false}) async {
    // 播放历史：时长回填（B4/P1-3：竖屏切集原先既不写历史也不回填时长）
    backfillPlaybackHistoryDuration(_path, _duration);
    if (_position.inMilliseconds > 0 &&
        _duration.inMilliseconds > 0 &&
        _position < _duration) {
      // 「已看完」保护由 [PlaybackProgressService.save] 内部一次性完成
      //（与横屏页同款，B3）
      await PlaybackProgressService.instance.save(
        _path,
        _position,
        forcePersist: forcePersist,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _unlockHideTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    _indicatorHideTimer?.cancel();
    _speedBarTimer?.cancel();
    _thumbHideTimer?.cancel();
    _cancelThumbPrefetch();
    for (final s in _subs) {
      s.cancel();
    }
    _unlockController.dispose();
    _positionNotifier.dispose();
    _durationNotifier.dispose();
    _playingNotifier.dispose();
    _dragPositionNotifier.dispose();
    // 听视频状态通知器由横屏页持有与销毁（本页只读写）
    // 仅自建时销毁（共享实例由横屏页持有与销毁）
    if (widget.chapterTracker == null) _chapterTracker.dispose();
    if (widget.danmakuController == null) _danmakuController.dispose();
    // B4：自建的字幕/音频控制器同样只在自建时销毁（原先漏了，
    // 共享实例由横屏页销毁；见修复计划 §7「分支不可达的潜在问题」）
    if (widget.subtitleController == null) _subtitleController.dispose();
    if (widget.audioController == null) _audioController.dispose();
    _session.removeListener(_onSessionChanged);
    if (widget.sessionState == null) _session.dispose();
    _saveProgress();
    // 注意：不 dispose 播放器、不恢复设备状态——横屏页持有
    super.dispose();
  }

  /// 应用生命周期（B4/P1-6：与横屏页对齐，**只关乎控制层显隐**）。
  ///
  /// ⚠️ 与「自动进小窗」无关：本项目设计上**不**做「按 Home 自动进画中画」
  /// （`DeviceServices.setAutoPipEnabled` 全仓零调用，按 Home 一律退后台并
  /// 暂停）；画家画只有一个入口——顶栏槽位／「更多」里的显式「画中画」按钮，
  /// 那条路径由 [_enterPip] 自己先隐藏控制层。
  ///
  /// 所以这里做的仅仅是：退后台（含从显式按钮进小窗、被系统小窗切走）时
  /// 隐藏控制层，回前台恢复并重置隐藏计时——与横屏页同一行为，
  /// 避免"回到前台时控制层状态与横屏不一致"。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _hideTimer?.cancel();
        if (mounted && _controlsVisible && !_locked) {
          setState(() => _controlsVisible = false);
          _unlockController.reverse();
        }
      case AppLifecycleState.resumed:
        if (mounted && !_locked && !_controlsVisible && !_bookmarkPanelOpen) {
          setState(() => _controlsVisible = true);
        }
        _resetHideTimer();
      default:
        break;
    }
  }

  /// 直连播放（打开链接/外部直链）的网速兜底来源：读 mpv `cache-speed`
  /// （demuxer 缓存网络吞吐估计）。与横屏页同一实现（共享同一 Player），
  /// 详见 [PlayerStatusBar.directNetSpeedReader]。
  Future<double?> _readDirectNetSpeed() async {
    final native = _player.platform;
    if (native is! NativePlayer) return null;
    try {
      final v = await native.getProperty('cache-speed');
      return double.tryParse(v);
    } catch (_) {
      return null;
    }
  }

  /// 控制层滑入动画时长（工作.md 第 7 点：关闭「启用播放界面动画」后归零）
  Duration get _controlsAnimDuration =>
      _settings.playerAnimations ? const Duration(milliseconds: 250) : Duration.zero;

  /// 控制层淡入动画时长（同上）
  Duration get _controlsFadeDuration =>
      _settings.playerAnimations ? const Duration(milliseconds: 200) : Duration.zero;

  /// 时间文本：「已播放/总时长」⇄「已播放/剩余时长」（点击切换）。
  /// B4/P1-5：格式化抽到 [formatPlaybackTimeText]（剩余为负清零），
  /// 横竖屏共用同一实现——原先竖屏拖动越过结尾会显示 `-59:55`。
  String get _timeText => formatPlaybackTimeText(
        position: _shownPosition,
        duration: _duration,
        showRemaining: _showRemaining,
      );

  /// 缩略图预览里的章节胶囊文案：章节有标题用标题，无标题回退「第 N 章」。
  ///
  /// 文案在 UI 层取：`utils/chapter_utils` 按分层只回标题或章节序号。
  String? _chapterChipLabel(Duration position) {
    final heading = _chapterTracker.chapterHeadingAt(position);
    if (heading == null) return null;
    return chapterHeadingLabel(AppLocalizations.of(context), heading);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // 工作.md 第 4 点：竖屏模式下返回直接退出播放
        _backExit();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            _viewportWidth = constraints.maxWidth;
            _viewportHeight = constraints.maxHeight;
            return Stack(
              children: [
                // 视频画面（与横屏同一 VideoController，同一路画面；
                // Android 支持多 Video 挂同一 controller）。
                // 用 ListenableBuilder 监听设置：画面比例实时生效
                //（工作.md 第 8 点 bug 修复）。
                // 外层 Transform 承载双指缩放/平移（B4/D6：缩放状态在共享
                // 会话状态里，与横屏同一份、同一套边界钳制）
                Positioned.fill(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_settings, _audioActive]),
                    builder: (context, _) => Transform(
                      transform: _session.zoomMatrix(_viewportWidth, _viewportHeight),
                      // 画面翻转：与横屏同一份开关，镜像套在缩放外层
                      child: Transform.flip(
                        flipX: _session.flipHorizontal,
                        flipY: _session.flipVertical,
                        child: Video(
                          // ⚠️ key 随 fit 变化：4:3 → 自动时强制重建，
                          // 否则 Video 内部渲染纹理尺寸缓存不刷新（工作.md 第 3 点）
                          key: ValueKey('fit-${_settings.videoFit.index}'),
                          controller: _controller,
                          controls: NoVideoControls,
                          fit: _settings.videoFit.boxFit,
                          aspectRatio: _settings.videoFit.aspectRatio,
                          // 听视频页打开期间退后台不暂停（后台播放）；否则保持
                          // 默认「退后台暂停」。
                          pauseUponEnteringBackgroundMode: !_audioActive.value,
                        ),
                      ),
                    ),
                  ),
                ),
                // 弹幕层（弹幕移植方案阶段1）：视频层与手势层之间，
                // 与横屏页共享同一业务控制器（渲染层 rebind，切换屏幕
                // 时两侧同步驱动、返回无缝）；DanmakuScreen 内部自带
                // IgnorePointer 不拦截手势。
                // B4/P2-7：听视频页在栈顶时本层不可见 → 只向可见层投弹幕
                Positioned.fill(
                  child: PlayerDanmakuLayer(
                    controller: _danmakuController,
                    visible: !_audioActive.value,
                  ),
                ),
                // 手势层：单击显隐控制层 / 双击按设置 / 长按倍速 /
                // 单指滑动（音量·亮度·水平 seek）/ 双指缩放平移。
                // 与横屏同一裸识别器方案（PlayerGestureLayer）；锁定时仅
                // 放行单击（呼出/隐藏解锁按钮），其余手势全部拦截。
                // B4：四个原先的空实现回调（onSwipeCancel / onZoom*）现已
                // 接上共享会话状态——误触 seek 会被撤销、双指可缩放（D6）。
                Positioned.fill(
                  child: PlayerGestureLayer(
                    locked: _locked,
                    onTap: _toggleControls,
                    onDoubleTap: (pos) => _handleDoubleTap(pos.dx, width),
                    onLongPressStart: _onLongPressStart,
                    onLongPressUpdate: _onLongPressUpdate,
                    onLongPressEnd: _onLongPressEnd,
                    onSwipeStart: _onSwipeStart,
                    onVerticalSwipe: _onVerticalSwipe,
                    onHorizontalSwipe: _onHorizontalSwipe,
                    onSwipeEnd: _onSwipeEnd,
                    onSwipeCancel: _onSwipeCancel,
                    onZoomStart: _onZoomStart,
                    onZoomUpdate: _onZoomUpdate,
                    onZoomEnd: _onZoomEnd,
                    child: const SizedBox.expand(),
                  ),
                ),
                // 顶栏：时间/电量信息行（工作.md 第 12 点）+ 返回 + 标题 +
                // 槽位 + 更多（顶部下滑隐藏）
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    ignoring: !_controlsVisible,
                    child: AnimatedSlide(
                      offset: _controlsVisible
                          ? Offset.zero
                          : const Offset(0, -1),
                      duration: _controlsAnimDuration,
                      curve: Curves.easeInOut,
                      child: AnimatedOpacity(
                        opacity: _controlsVisible ? 1 : 0,
                        duration: _controlsFadeDuration,
                        // 顶部渐变压暗统一放这里（信息行 + 顶栏整体一个连续
                        // 渐变，顶部最暗 → 向下淡出）；组件不再各自画渐变，
                        // 避免两段渐变拼接的暗色断层（用户反馈 v2）
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.72),
                                Colors.black.withValues(alpha: 0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PlayerStatusBar(
                                portrait: true,
                                isOnlinePlayback: isOnlineMedia(_path),
                                streamUrl: isOnlineMedia(_path) ? _path : null,
                                directNetSpeedReader: _readDirectNetSpeed,
                                // B4/P2-6：听视频页在栈顶时本页被遮住 → 停表
                                active: !_audioActive.value,
                              ),
                              PortraitPlayerTopBar(
                                title: _title,
                                onBack: _backExit,
                                onMore: _openMorePanel,
                                onActionTap: _handleSlotAction,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // 中央控制簇：快退 / 播放暂停 / 快进（淡入淡出）
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: !_controlsVisible,
                    child: AnimatedOpacity(
                      opacity: _controlsVisible ? 1 : 0,
                      duration: _controlsFadeDuration,
                      child: ListenableBuilder(
                        listenable: _centerClusterListenable,
                        builder: (context, _) => Center(
                          child: PlayerCenterCluster(
                            seekSeconds: _settings.seekSeconds,
                            playing: _playing,
                            leftAction: _settings.centerLeftAction,
                            rightAction: _settings.centerRightAction,
                            hasPrevious: _hasPrevious,
                            hasNext: _hasNext,
                            onSeekBackward: () =>
                                _seekBy(-_settings.seekSeconds),
                            onSeekForward: () =>
                                _seekBy(_settings.seekSeconds),
                            onPreviousEpisode: _playPrevious,
                            onNextEpisode: _playNext,
                            onTogglePlay: _togglePlay,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // 底栏：进度条 + 下一集 + 时间 + 倍速 + 超分（底部下滑隐藏）。
                // 胶囊浮层贴底栏顶部，独立于底栏滑出动画（自动弹出期间
                // 控制层隐藏也可见）
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 跳过胶囊（工作.md 第 4 点）：进入 OP/ED 等片段自动
                      // 弹出（5 秒倒计时自动消失）；控制层可见且仍在片段内
                      // 时常驻；回拖进片段可重复触发
                      ListenableBuilder(
                        listenable: _chapterTracker,
                        builder: (context, _) {
                          final seg = _chapterTracker.activeSegment;
                          final visible = seg != null &&
                              !_locked &&
                              (_chapterTracker.autoChipVisible ||
                                  _controlsVisible);
                          return AnimatedOpacity(
                            opacity: visible ? 1 : 0,
                            duration: _controlsFadeDuration,
                            child: IgnorePointer(
                              ignoring: !visible,
                              child: seg == null
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(
                                        left: kPlayerTrackLeftInset,
                                        bottom: 8,
                                      ),
                                      child: ChapterSkipChip(
                                        type: seg.type,
                                        onTap: () =>
                                            _chapterTracker.skipActiveSegment(),
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                      IgnorePointer(
                        ignoring: !_controlsVisible,
                        child: AnimatedSlide(
                          offset: _controlsVisible
                              ? Offset.zero
                              : const Offset(0, 1),
                          duration: _controlsAnimDuration,
                          curve: Curves.easeInOut,
                          child: AnimatedOpacity(
                            opacity: _controlsVisible ? 1 : 0,
                            duration: _controlsFadeDuration,
                            // 局部订阅进度 + 章节 + 弹幕开关：位置/时长/章节
                            // 变化只重建底栏（进度条 + 时间文本 + 章节标记 +
                            // 弹幕图标），不重建整页（risk_audit #1）
                            child: ListenableBuilder(
                              listenable: _bottomBarListenable,
                              builder: (context, _) => PortraitPlayerBottomBar(
                                valueMs: _shownPosition.inMilliseconds
                                    .toDouble(),
                                maxMs: _duration.inMilliseconds > 0
                                    ? _duration.inMilliseconds.toDouble()
                                    : 1.0,
                                onSeekChanged: (v) {
                                  _dragPositionNotifier.value =
                                      Duration(milliseconds: v.round());
                                  _requestThumbnail(v.round());
                                  _resetHideTimer();
                                },
                                onSeekEnd: (v) {
                                  // 与横屏页同款：落在缩略图那一帧的精确时刻
                                  // （同一个秒桶 + hr-seek=absolute 帧级精确），
                                  // 并钳到时长内（桶可能比末尾多出最多 0.5s）
                                  final bucket = DeviceServices.thumbnailBucketMs(
                                          v.round())
                                      .clamp(0, _duration.inMilliseconds);
                                  _player.seek(Duration(milliseconds: bucket));
                                  _dragPositionNotifier.value = null;
                                  _hideThumbPreview();
                                  // 空闲后预取邻近秒桶，下次拖到附近秒显
                                  _scheduleThumbPrefetch(bucket);
                                  _resetHideTimer();
                                },
                                hasNext: _hasNext,
                                onNext: _playNext,
                                timeText: _timeText,
                                onTimeTap: () => setState(
                                    () => _showRemaining = !_showRemaining),
                                onSpeedTap: () =>
                                    _openBottomPanel(_speedPanelPage()),
                                showSpeedButtonBackground:
                                    _settings.showButtonBackground,
                                superResolutionLabel:
                                    AppLocalizations.of(context)
                                        .playerSuperResolution,
                                onSuperResolutionTap: () => _openBottomPanel(
                                    _superResolutionPanelPage()),
                                // 「选择屏幕」：退出本页返回横屏播放页
                                // （横屏侧 await push 返回后自动恢复横屏方向并续播）
                                onScreenSwitchTap: _exitPlayer,
                                showScreenSwitchBackground:
                                    _settings.showButtonBackground,
                                // 工作.md 第 4 点：列表按钮背景与倍速按钮同开关
                                showListButtonBackground:
                                    _settings.showButtonBackground,
                                onPlaylistTap: _openPlaylistPanel,
                                // 章节功能（工作.md）：「显示章节进度条」开关
                                // 只控制进度条上的圆点与章节名称行；
                                // 跳过色段与胶囊属于动漫跳过，强制开启不受开关影响
                                chapters: _settings.showChapterProgress
                                    ? _chapterTracker.chapters
                                    : const [],
                                skipSegments: _chapterTracker.skipSegments,
                                bookmarks: _settings.showBookmarkMarkers
                                    ? BookmarkService.instance
                                        .bookmarksFor(_bookmarkMediaKey)
                                    : const [],
                                onBookmarkTap: _seekToBookmark,
                                currentChapterName:
                                    _settings.showChapterProgress
                                        ? _chapterTracker.currentChapterTitle
                                        : null,
                                onChapterTap: () =>
                                    _openBottomPanel(_chapterPanelPage()),
                                // 弹幕功能（阶段1）：开关 + 设置按钮，
                                // 右下角、进度条上方（工作.md 弹幕第 5 点）
                                danmakuOn: _danmakuController.danmakuOn,
                                onDanmakuToggle: _toggleDanmaku,
                                onDanmakuSettingsTap:
                                    _openDanmakuSettingsPanel,
                                bottomLeftAction: _settings.bottomLeftAction,
                                playing: _playing,
                                onTogglePlay: () => unawaited(_togglePlay()),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 进度条拖动缩略图预览（进度条上方跟随拖动位置；松手淡出后再卸载）。
                // bottom = 进度条 40 + 操作行 50 + 6px 余量 + 底部安全区（手势条），
                // 气泡底缘刚好贴进度条上方（有章节名称行时会叠入名称行，
                // 与横屏页同款行为）。
                if (_thumbPreview != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 96 + MediaQuery.of(context).padding.bottom,
                    child: PlayerThumbnailPreview(
                      frame: _thumbPreview!.frame,
                      time: _thumbPreview!.time,
                      fraction: _thumbFraction,
                      visible: _thumbVisible,
                      // 拖动位置所属章节（按预览时刻查，不按当前播放位置）
                      chapterTitle: _chapterChipLabel(_thumbPreview!.time),
                    ),
                  ),
                // 右侧操作（截图 / 锁定，从右侧滑入；与横屏同款灰黑圆角按钮）
                Positioned(
                  right: kPlayerTrackRightInset,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    ignoring: !_controlsVisible || _locked,
                    child: AnimatedOpacity(
                      opacity: _controlsVisible ? 1 : 0,
                      duration: _controlsFadeDuration,
                      child: Center(
                        child: PlayerRightActions(
                          locked: _locked,
                          onScreenshot: _takeScreenshot,
                          onToggleLock: _toggleLock,
                        ),
                      ),
                    ),
                  ),
                ),
                // 锁定状态：左右两侧滑入解锁按钮（工作.md 第 8 点：
                // 进出场动画与横屏一致——滑入滑出，单击屏幕可呼出/隐藏）
                if (_locked)
                  SlideTransition(
                    position: _leftUnlockSlide,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: kPlayerTrackLeftInset,
                        ),
                        child: _PortraitUnlockButton(onTap: _unlock),
                      ),
                    ),
                  ),
                if (_locked)
                  SlideTransition(
                    position: _rightUnlockSlide,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: kPlayerTrackRightInset,
                        ),
                        child: _PortraitUnlockButton(onTap: _unlock),
                      ),
                    ),
                  ),
                // 音量/亮度手势指示器：音量在左侧、亮度在右侧（对称），
                // kazumi 风格：从屏幕边缘滑入 + 淡入 + 缩放。
                Positioned.fill(
                  child: IgnorePointer(
                    child: Align(
                      alignment:
                          (_indicatorKind ?? GestureIndicatorKind.volume) ==
                              GestureIndicatorKind.volume
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: (_indicatorKind ??
                                      GestureIndicatorKind.volume) ==
                                  GestureIndicatorKind.volume
                              ? 32
                              : 0,
                          right: (_indicatorKind ??
                                      GestureIndicatorKind.volume) ==
                                  GestureIndicatorKind.brightness
                              ? 32
                              : 0,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            final kind = child is PlayerGestureIndicator
                                ? child.kind
                                : GestureIndicatorKind.volume;
                            final fromLeft =
                                kind == GestureIndicatorKind.volume;
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: Offset(fromLeft ? -0.35 : 0.35, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.92,
                                    end: 1.0,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: _indicator == null
                              ? const SizedBox.shrink(key: ValueKey('none'))
                              : PlayerGestureIndicator(
                                  key: ValueKey(_indicator!.kind),
                                  kind: _indicator!.kind,
                                  value: _indicator!.value,
                                  // B4/P1-1：音量增强段红色样式 + 「音量增强」
                                  // 标签（原先竖屏连这个形参都没有）
                                  boosting: _indicator!.boosting,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                // 水平滑动 seek 预览浮层（居中）
                if (_session.swipeSeekData != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: PlayerSwipeSeekOverlay(
                          target: _session.swipeSeekData!.target,
                          delta: _session.swipeSeekData!.delta,
                          visible: _session.swipeSeekVisible,
                        ),
                      ),
                    ),
                  ),
                // 双指缩放后显示「还原画面」入口（B4/D6：竖屏与横屏同款、
                // 同一位置；缩放状态在共享会话状态里）。
                // **跟随控制层**淡入淡出（和其他控制组件同一套显隐），不再常驻。
                if (_session.zoomed)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !_controlsVisible,
                      child: AnimatedOpacity(
                        opacity: _controlsVisible ? 1 : 0,
                        duration: _controlsFadeDuration,
                        child: Align(
                          alignment: const Alignment(
                            0,
                            kZoomRestoreChipAlignmentY,
                          ),
                          child: PlayerZoomRestoreChip(
                            onTap: () => _session.resetZoom(),
                          ),
                        ),
                      ),
                    ),
                  ),
                // 长按倍速指示器（顶部居中；含倍速条与首次使用提示）
                Positioned(
                  left: 0,
                  right: 0,
                  top: 15,
                  child: IgnorePointer(
                    child: Center(
                      child: PlayerSpeedIndicator(
                        speed: _longPressSpeed,
                        visible: _longPressing && _settings.showSpeedIndicator,
                        dynamicActive: _dynamicSpeedActive,
                        showBar: _speedBarVisible,
                        showHint: !_settings.speedHintShown,
                        presets: dynamicSpeedPresets(),
                      ),
                    ),
                  ),
                ),
                // 恢复进度指示器（工作.md 第 3 点：竖屏/锁定竖屏也要显示；
                // 竖屏顶栏（信息行 + 返回/标题/槽位）较高，指示器放其下方）
                if (_resumeVisible)
                  Positioned(
                    // 稳定 key：拖动进度条时缩略图气泡（前一个条件 Positioned）
                    // 会插入/移出 Stack children，无 key 兄弟项按索引错位匹配
                    // 会重建 State → 指示器进场动画重播（与横屏同款修复）
                    key: const ValueKey('resumeIndicator'),
                    left: 0,
                    right: 0,
                    top: 100,
                    child: Center(
                      child: PlayerResumeIndicator(
                        onRestart: () {
                          _player.seek(Duration.zero);
                          _player.play();
                          _dismissResume();
                        },
                        onClose: _dismissResume,
                      ),
                    ),
                  ),
                // 网络加载/缓冲转圈：mpv 上报 buffering=true 时居中显示。
                // 恢复进度封层已自带黑底转圈，二者不同时出现。
                if (_buffering && !_restoring)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                // 恢复进度封层（z 序最顶）：切集恢复时盖住视频，暂停加载 +
                // seek 期间用户看不到 0 时刻第一帧海报；到位后揭开 + 播放。
                if (_restoring)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: Colors.black,
                        alignment: Alignment.center,
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white24),
                          ),
                        ),
                      ),
                    ),
                  ),
                // 双击快进/快退反馈徽章（顶部居中，控制层隐藏时也显示）
                if (_seekFeedback != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 20,
                    child: IgnorePointer(
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: Container(
                            key: ValueKey(_seekFeedback),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _seekFeedback!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 锁定状态下的解锁按钮（屏幕左右两侧各一个，与横屏同款）。
class _PortraitUnlockButton extends StatelessWidget {
  final VoidCallback onTap;

  const _PortraitUnlockButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        padding: EdgeInsets.zero,
        icon: const MaterialSymbolIcon(
          MaterialSymbol.lockOpen,
          color: Colors.white,
          size: 22,
        ),
        tooltip: l10n.playerUnlock,
        onPressed: onTap,
      ),
    );
  }
}
