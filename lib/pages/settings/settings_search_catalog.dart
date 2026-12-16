/// 设置搜索索引：把「我的」页和各设置子页里的可搜索项收在一处。
///
/// 页面层只关心「去哪一页 / 滚到哪个锚点」；匹配算法在
/// `models/settings_search.dart` 里（纯函数，可单测）。
library;

import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/settings_search.dart';

/// 搜索结果的目标页面。
enum SettingsSearchDestination {
  account,
  appearance,
  playerSettings,
  playbackHistory,
  mediaScan,
  vault,
  danmakuServer,
  danmakuMerge,
  language,
  biliDanmakuDownload,
  biliVideoDownload,
  subtitleDownload,
  subtitleSettings,
  downloadManager,
  deviceInfo,
  about,
  fontSettings,
}

/// 目录条目：搜索数据 + 目标页面 + 页面内锚点。
class SettingsSearchItem {
  final SettingsSearchEntry entry;
  final SettingsSearchDestination destination;
  final String? anchorId;
  final bool requiresBiliLogin;

  const SettingsSearchItem({
    required this.entry,
    required this.destination,
    this.anchorId,
    this.requiresBiliLogin = false,
  });
}

/// 全部可搜索设置项（文案随当前语言生成）。
List<SettingsSearchItem> buildSettingsSearchItems(AppLocalizations l10n) {
  final items = <SettingsSearchItem>[];
  final appearanceCategory = l10n.settingsGroupAppearance;
  final playbackCategory = l10n.settingsGroupPlayback;
  final mediaCategory = l10n.settingsGroupMediaLibrary;
  final danmakuCategory = l10n.commonDanmaku;
  final languageCategory = l10n.commonLanguage;
  final downloadCategory = l10n.commonDownload;
  final otherCategory = l10n.settingsGroupOther;

  void add({
    required String id,
    required String title,
    String subtitle = '',
    String keywords = '',
    required String category,
    required SettingsSearchDestination destination,
    String? anchorId,
    bool requiresBiliLogin = false,
  }) {
    items.add(
      SettingsSearchItem(
        entry: SettingsSearchEntry(
          id: id,
          title: title,
          subtitle: subtitle,
          keywords: keywords,
          category: category,
        ),
        destination: destination,
        anchorId: anchorId,
        requiresBiliLogin: requiresBiliLogin,
      ),
    );
  }

  // ── 「我的」页入口 ───────────────────────────────────────
  add(
    id: 'page.account',
    title: l10n.biliAccount,
    subtitle: l10n.commonLogin,
    keywords: '登录 账号 头像 昵称 会员 等级 bilibili account login',
    category: l10n.biliAccount,
    destination: SettingsSearchDestination.account,
  );
  add(
    id: 'page.appearance',
    title: l10n.settingsAppearanceAndFont,
    subtitle: l10n.settingsAppearanceAndFontDesc,
    keywords:
        '外观 主题 颜色 字体 壁纸 深色 浅色 amoled material you theme color font wallpaper',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
  );
  add(
    id: 'page.player_settings',
    title: l10n.settingsPlayerSettings,
    subtitle: l10n.settingsPlayerSettingsDesc,
    keywords:
        '播放 播放器 手势 视频方向 顶部信息 播放行为 解码 gpu vulkan player settings',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
  );
  add(
    id: 'page.playback_history',
    title: l10n.settingsPlaybackHistory,
    subtitle: l10n.settingsPlaybackHistoryDesc,
    keywords: '历史记录 最近播放 播放进度 history recent progress',
    category: playbackCategory,
    destination: SettingsSearchDestination.playbackHistory,
  );
  add(
    id: 'page.media_scan',
    title: l10n.settingsMediaScan,
    subtitle: l10n.settingsMediaScanDesc,
    keywords: '媒体扫描 过滤 文件夹 黑名单 白名单 nomedia media scan folder',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
  );
  add(
    id: 'page.vault',
    title: l10n.settingsVault,
    subtitle: l10n.settingsVaultDesc,
    keywords: '安全文件夹 私密 密码 锁定 vault private folder password',
    category: mediaCategory,
    destination: SettingsSearchDestination.vault,
  );
  add(
    id: 'page.danmaku_server',
    title: l10n.settingsDanmakuServer,
    subtitle: l10n.settingsDanmakuServerDesc,
    keywords: '弹幕 服务器 弹弹play danmaku server',
    category: danmakuCategory,
    destination: SettingsSearchDestination.danmakuServer,
  );
  add(
    id: 'page.language',
    title: l10n.settingsLanguage,
    keywords: '语言 简体 繁体 中文 英文 language locale',
    category: languageCategory,
    destination: SettingsSearchDestination.language,
  );
  add(
    id: 'page.bili_danmaku_download',
    title: l10n.biliDanmakuDownloadTitle,
    subtitle: l10n.settingsDanmakuDownloadDesc,
    keywords: 'b站 哔哩 弹幕 下载 download',
    category: downloadCategory,
    destination: SettingsSearchDestination.biliDanmakuDownload,
    requiresBiliLogin: true,
  );
  add(
    id: 'page.bili_video_download',
    title: l10n.biliVideoDownloadTitle,
    subtitle: l10n.settingsVideoDownloadDesc,
    keywords: 'b站 哔哩 视频 下载 download',
    category: downloadCategory,
    destination: SettingsSearchDestination.biliVideoDownload,
    requiresBiliLogin: true,
  );
  add(
    id: 'page.subtitle_download',
    title: l10n.biliSubtitleDownloadTitle,
    subtitle: l10n.settingsSubtitleDownloadDesc,
    keywords: '字幕 下载 影视 字幕源 subtitle download',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleDownload,
  );
  add(
    id: 'page.download_manager',
    title: l10n.downloadManagerTitle,
    subtitle: l10n.settingsDownloadManagerDesc,
    keywords: '下载 管理 任务 队列 download manager',
    category: downloadCategory,
    destination: SettingsSearchDestination.downloadManager,
  );
  add(
    id: 'page.device_info',
    title: l10n.settingsDeviceInfo,
    subtitle: l10n.settingsDeviceInfoDesc,
    keywords: '设备 信息 系统 规格 版本 mpv ffmpeg libplacebo vulkan 内存 cpu 解码器 能力 device info system specs codec',
    category: otherCategory,
    destination: SettingsSearchDestination.deviceInfo,
  );
  add(
    id: 'page.about',
    title: l10n.settingsAbout,
    subtitle: l10n.settingsAboutDesc,
    keywords: '关于 版本 更新 许可 开源 about version update',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
  );

  // ── 外观 ─────────────────────────────────────────────────
  add(
    id: 'appearance.mode',
    title: l10n.settingsAppearanceMode,
    subtitle:
        '${l10n.settingsThemeModeSystem} / ${l10n.settingsThemeModeLight} / ${l10n.settingsThemeModeDark} / ${l10n.settingsThemeModeAmoled}',
    keywords: '深色 暗色 夜间 浅色 跟随系统 amoled material you 主题模式 dark light theme',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.mode',
  );
  add(
    id: 'appearance.theme_color',
    title: l10n.settingsAppearanceThemeColor,
    subtitle: l10n.settingsAppearanceDynamicColor,
    keywords: '颜色 配色 主题色 动态色 自定义颜色 material you color theme',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.theme_color',
  );
  add(
    id: 'appearance.dynamic_color',
    title: l10n.settingsAppearanceDynamicColor,
    keywords: '动态取色 壁纸主色 material you color',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.theme_color',
  );
  add(
    id: 'appearance.custom_color',
    title: l10n.commonCustom,
    keywords: '自定义颜色 主题色 hex 选色',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.theme_color',
  );
  add(
    id: 'appearance.palette',
    title: l10n.settingsAppearancePaletteVariant,
    keywords: '调色板 风格 palette variant 配色方案',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.palette',
  );
  add(
    id: 'appearance.font',
    title: l10n.settingsFontTitle,
    subtitle: l10n.settingsAppearanceCustomFontDesc,
    keywords: '字体 全局字体 字型 font typeface',
    category: appearanceCategory,
    destination: SettingsSearchDestination.fontSettings,
  );
  add(
    id: 'appearance.wallpaper',
    title: l10n.settingsAppearanceWallpaperTitle,
    subtitle: l10n.settingsAppearanceWallpaperPickDesc,
    keywords: '壁纸 背景图片 自定义壁纸 wallpaper',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.wallpaper',
  );
  add(
    id: 'appearance.card_opacity',
    title: l10n.settingsAppearanceCardOpacity,
    keywords: '卡片透明度 背景 透明度 opacity',
    category: appearanceCategory,
    destination: SettingsSearchDestination.appearance,
    anchorId: 'appearance.wallpaper',
  );

  // ── 播放设置 ─────────────────────────────────────────────
  add(
    id: 'player.double_tap',
    title: l10n.settingsPlayerGroupGesture,
    subtitle:
        '${l10n.playerDoubleTapPause} / ${l10n.playerDoubleTapSeek} / ${l10n.playerDoubleTapMixed}',
    keywords: '双击 手势 暂停 播放 快进 快退 混合 double tap gesture',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.double_tap',
  );
  add(
    id: 'player.seek_seconds',
    title: l10n.settingsPlayerSeekSeconds,
    subtitle: l10n.settingsPlayerTapValueHint,
    keywords: '快进 快退 时长 秒 双击 seek duration',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.seek_seconds',
  );
  add(
    id: 'player.volume_sensitivity',
    title: l10n.settingsPlayerVolumeSensitivity,
    keywords: '音量 手势 灵敏度 滑动 volume sensitivity',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.volume_sensitivity',
  );
  add(
    id: 'player.brightness_sensitivity',
    title: l10n.settingsPlayerBrightnessSensitivity,
    keywords: '亮度 手势 灵敏度 滑动 brightness sensitivity',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.brightness_sensitivity',
  );
  add(
    id: 'player.long_press_speed',
    title: l10n.settingsPlayerLongPressSpeed,
    subtitle: l10n.settingsPlayerLongPressSpeedDesc,
    keywords: '长按 倍速 加速 speed long press',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.long_press_speed',
  );
  add(
    id: 'player.orientation',
    title: l10n.settingsPlayerGroupOrientation,
    subtitle:
        '${l10n.commonAuto} / ${l10n.playerOrientationPortrait} / ${l10n.playerOrientationLandscape}',
    keywords: '视频方向 横屏 竖屏 自动 锁定 重力 旋转 orientation',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.orientation',
  );
  add(
    id: 'player.follow_gravity',
    title: l10n.settingsPlayerUiFollowGravity,
    keywords: '界面 重力 旋转 跟随手机方向 自动旋转 gravity rotate',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.follow_gravity',
  );
  add(
    id: 'player.top_time',
    title: l10n.commonTime,
    subtitle: l10n.settingsPlayerShowTimeDesc,
    keywords: '顶部信息 时间 时钟 time clock',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.top_time',
  );
  add(
    id: 'player.top_battery',
    title: l10n.settingsPlayerBattery,
    subtitle: l10n.settingsPlayerShowBatteryDesc,
    keywords: '顶部信息 电量 电池 battery',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.top_battery',
  );
  add(
    id: 'player.top_net_speed',
    title: l10n.settingsPlayerNetSpeed,
    subtitle: l10n.settingsPlayerShowNetSpeedDesc,
    keywords: '顶部信息 网速 网络 network speed',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.top_net_speed',
  );
  add(
    id: 'player.top_net_type',
    title: l10n.settingsPlayerDataType,
    subtitle: l10n.settingsPlayerShowDataTypeDesc,
    keywords: '顶部信息 数据类型 wifi 移动数据 network type',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.top_net_type',
  );
  add(
    id: 'player.persistent_progress',
    title: l10n.settingsPlayerPersistentProgressBar,
    subtitle: l10n.settingsPlayerPersistentProgressBarDesc,
    keywords: '播放行为 常驻进度线 控制层 进度条 progress line',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.persistent_progress',
  );
  add(
    id: 'player.chapter_progress',
    title: l10n.settingsPlayerChapterProgressBar,
    subtitle: l10n.settingsPlayerChapterProgressBarDesc,
    keywords: '播放行为 章节 进度条 chapter progress',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.chapter_progress',
  );
  add(
    id: 'player.bookmark_markers',
    title: l10n.settingsPlayerBookmarkMarkers,
    subtitle: l10n.settingsPlayerBookmarkMarkersDesc,
    keywords: '播放行为 书签 进度条 标记 bookmark progress',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.bookmark_markers',
  );
  add(
    id: 'player.thumbnail_preview',
    title: l10n.settingsPlayerThumbnailPreview,
    subtitle: l10n.settingsPlayerThumbnailPreviewDesc,
    keywords: '播放行为 进度条 缩略图 预览 thumbnail preview',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.thumbnail_preview',
  );
  add(
    id: 'player.remember_speed',
    title: l10n.settingsPlayerRememberSpeed,
    subtitle: l10n.settingsPlayerRememberSpeedDesc,
    keywords: '播放行为 记住 倍速 speed',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.remember_speed',
  );
  add(
    id: 'player.save_volume',
    title: l10n.settingsPlayerSaveVolumeToSystem,
    subtitle: l10n.settingsPlayerSaveVolumeToSystemDesc,
    keywords: '播放行为 保存 音量 系统 volume',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.save_volume',
  );
  add(
    id: 'player.pinch_zoom',
    title: l10n.settingsPlayerPinchToZoom,
    subtitle: l10n.settingsPlayerPinchToZoomDesc,
    keywords: '播放行为 双指 缩小 画面 pinch zoom',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.pinch_zoom',
  );
  add(
    id: 'player.button_background',
    title: l10n.settingsPlayerButtonBackground,
    subtitle: l10n.settingsPlayerButtonBackgroundDesc,
    keywords: '播放行为 按钮 背景 button background',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.button_background',
  );
  add(
    id: 'player.auto_next',
    title: l10n.settingsPlayerAutoNext,
    subtitle: l10n.settingsPlayerAutoNextDesc,
    keywords: '播放行为 自动连播 下一集 autoplay next',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.auto_next',
  );
  add(
    id: 'player.auto_exit',
    title: l10n.settingsPlayerAutoExit,
    subtitle: l10n.settingsPlayerAutoExitDesc,
    keywords: '播放行为 播完 自动退出 exit',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.auto_exit',
  );
  add(
    id: 'player.speed_indicator',
    title: l10n.settingsPlayerSpeedIndicator,
    subtitle: l10n.settingsPlayerSpeedIndicatorDesc,
    keywords: '播放行为 倍速 指示器 speed indicator',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.speed_indicator',
  );
  add(
    id: 'player.ui_animations',
    title: l10n.settingsPlayerUiAnimations,
    subtitle: l10n.settingsPlayerUiAnimationsDesc,
    keywords: '播放行为 界面 动画 animation',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.ui_animations',
  );
  add(
    id: 'player.lock_exempt_double_tap',
    title: l10n.settingsPlayerLockExemptDoubleTap,
    subtitle: l10n.settingsPlayerLockExemptDoubleTapDesc,
    keywords: '播放行为 锁定 双击 豁免 lock double tap',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.lock_exempt_double_tap',
  );
  add(
    id: 'player.volume_boost',
    title: l10n.settingsPlayerVolumeBoost,
    subtitle: l10n.settingsPlayerVolumeBoostDesc,
    keywords: '播放行为 音量 增强 上限 boost volume',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.volume_boost',
  );
  add(
    id: 'player.chapter_style',
    title: l10n.settingsPlayerGroupChapterBar,
    subtitle:
        '${l10n.settingsPlayerSeekBarStyleClassic} / ${l10n.settingsPlayerSeekBarStyleSegmented} / ${l10n.settingsPlayerSeekBarStyleCapsule}',
    keywords: '章节进度条 进度条样式 经典 分段块 胶囊 seekbar style',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.chapter_style',
  );
  add(
    id: 'player.watch_threshold',
    title: l10n.settingsPlayerWatchThreshold,
    keywords: '已观看 进度 阈值 完成 百分比 watched threshold',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.watch_threshold',
  );
  add(
    id: 'player.gpu_next',
    title: l10n.settingsPlayerEnableGpuNext,
    subtitle: l10n.settingsPlayerGpuNextDesc,
    keywords: '解码 渲染 gpu-next libplacebo vulkan 硬解 decode render',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.gpu_next',
  );
  add(
    id: 'player.vulkan',
    title: l10n.settingsPlayerEnableVulkan,
    subtitle: l10n.settingsPlayerVulkanDesc,
    keywords: '解码 渲染 vulkan gpu 硬解 decode render',
    category: playbackCategory,
    destination: SettingsSearchDestination.playerSettings,
    anchorId: 'player.vulkan',
  );

  // ── 媒体扫描与过滤 ───────────────────────────────────────
  add(
    id: 'mediascan.nomedia',
    title: l10n.mediaScanNoMedia,
    subtitle: l10n.mediaScanNoMediaDesc,
    keywords: '扫描 过滤 nomedia 文件夹 media scan',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
    anchorId: 'mediascan.nomedia',
  );
  add(
    id: 'mediascan.hidden_folders',
    title: l10n.mediaScanHiddenFolders,
    subtitle: l10n.mediaScanHiddenFoldersDesc,
    keywords: '扫描 隐藏文件夹 hidden folder media scan',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
    anchorId: 'mediascan.hidden_folders',
  );
  add(
    id: 'mediascan.min_duration',
    title: l10n.mediaScanMinDuration,
    subtitle: l10n.mediaScanMinDurationDesc,
    keywords: '短视频 时长 过滤 short video duration filter',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
    anchorId: 'mediascan.min_duration',
  );
  add(
    id: 'mediascan.min_file_size',
    title: l10n.mediaScanMinFileSize,
    subtitle: l10n.mediaScanMinFileSizeDesc,
    keywords: '小文件 大小 过滤 small file size filter',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
    anchorId: 'mediascan.min_file_size',
  );
  add(
    id: 'mediascan.filter_mode',
    title: l10n.mediaScanGroupFilterMode,
    subtitle:
        '${l10n.mediaScanAll} / ${l10n.mediaScanBlacklist} / ${l10n.mediaScanWhitelist}',
    keywords: '文件夹 过滤模式 黑名单 白名单 扫描 folder filter blacklist whitelist',
    category: mediaCategory,
    destination: SettingsSearchDestination.mediaScan,
    anchorId: 'mediascan.filter_mode',
  );

  // ── 弹幕服务器 ───────────────────────────────────────────
  add(
    id: 'danmaku.dedupe',
    title: l10n.danmakuServerDedupe,
    subtitle: l10n.danmakuServerDedupeOnDesc,
    keywords: '弹幕 搜索 结果 去重 合并 dedupe',
    category: danmakuCategory,
    destination: SettingsSearchDestination.danmakuServer,
    anchorId: 'danmaku.dedupe',
  );
  add(
    id: 'danmaku.auto_match',
    title: l10n.danmakuServerAutoMatch,
    subtitle: l10n.danmakuServerAutoMatchDesc,
    keywords: '弹幕 切集 自动匹配 auto match',
    category: danmakuCategory,
    destination: SettingsSearchDestination.danmakuServer,
    anchorId: 'danmaku.auto_match',
  );
  add(
    id: 'danmaku.merge_files',
    title: l10n.settingsDanmakuMerge,
    subtitle: l10n.settingsDanmakuMergeDesc,
    keywords: '弹幕 合并 文件 本地 缓存 xml merge',
    category: danmakuCategory,
    destination: SettingsSearchDestination.danmakuMerge,
  );

  // ── 字幕设置 ─────────────────────────────────────────────
  add(
    id: 'subtitle.source',
    title: l10n.subtitleSourceSection,
    subtitle: '${l10n.subtitleSourceWyzie} / ${l10n.subtitleSourceCustom}',
    keywords: '字幕 来源 wyzie 自定义 subtitle source',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.source',
  );
  add(
    id: 'subtitle.wyzie_api_key',
    title: l10n.subtitleWyzieApiKey,
    keywords: 'wyzie api 密钥 key subtitle',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.wyzie_api_key',
  );
  add(
    id: 'subtitle.wyzie_sources',
    title: l10n.subtitleWyzieSources,
    keywords: 'wyzie 来源 字幕源 sources subtitle',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.wyzie_sources',
  );
  add(
    id: 'subtitle.language',
    title: l10n.subtitleLanguage,
    keywords: '字幕 语言 中文 英文 繁体 subtitle language',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.language',
  );
  add(
    id: 'subtitle.format',
    title: l10n.subtitlePreferredFormat,
    keywords: '字幕 格式 首选 ass srt subtitle format',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.format',
  );
  add(
    id: 'subtitle.encoding',
    title: l10n.subtitlePreferredEncoding,
    keywords: '字幕 编码 utf-8 首选 subtitle encoding',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.encoding',
  );
  add(
    id: 'subtitle.custom_endpoint',
    title: l10n.subtitleApiEndpoint,
    keywords: '自定义 字幕 接口 地址 api endpoint subtitle',
    category: downloadCategory,
    destination: SettingsSearchDestination.subtitleSettings,
    anchorId: 'subtitle.custom_endpoint',
  );

  // ── 关于 ─────────────────────────────────────────────────
  add(
    id: 'about.licenses',
    title: l10n.settingsAboutLicenses,
    subtitle: l10n.settingsAboutLicensesDesc,
    keywords: '开源 许可 证书 license',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.licenses',
  );
  add(
    id: 'about.user_agreement',
    title: l10n.settingsAboutUserAgreement,
    subtitle: l10n.settingsAboutUserAgreementDesc,
    keywords: '用户协议 隐私政策 privacy policy agreement',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.user_agreement',
  );
  add(
    id: 'about.cache_management',
    title: l10n.settingsAboutCacheManagement,
    subtitle: l10n.settingsAboutCacheManagementDesc,
    keywords: '清理 缓存 cache',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.cache_management',
  );
  add(
    id: 'about.error_log',
    title: l10n.settingsErrorLogTitle,
    subtitle: l10n.settingsAboutErrorLogDesc,
    keywords: '错误 日志 崩溃 导出 error log crash',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.error_log',
  );
  add(
    id: 'about.check_update',
    title: l10n.settingsAboutCheckUpdate,
    subtitle: l10n.settingsAboutCheckUpdateDesc,
    keywords: '检查 更新 版本 update version',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.check_update',
  );
  add(
    id: 'about.auto_check_update',
    title: l10n.settingsAboutAutoCheckUpdate,
    subtitle: l10n.settingsAboutAutoCheckUpdateDesc,
    keywords: '自动 检查 更新 版本 update version',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.auto_check_update',
  );
  add(
    id: 'about.support',
    title: l10n.settingsSupportCoffee,
    subtitle: l10n.settingsSupportCoffeeDesc,
    keywords: '支持 捐赠 打赏 赞助 请我喝咖啡 收款码 donate sponsor coffee',
    category: otherCategory,
    destination: SettingsSearchDestination.about,
    anchorId: 'about.support',
  );

  return items;
}
