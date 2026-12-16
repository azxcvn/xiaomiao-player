// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '小喵Player';

  @override
  String get commonCancel => '取消';

  @override
  String get settingsThemeModeSystem => '跟随系统';

  @override
  String get settingsThemeModeLight => '浅色';

  @override
  String get settingsThemeModeDark => '深色';

  @override
  String get settingsThemeModeAmoled => 'AMOLED 纯黑';

  @override
  String get settingsThemeColorSkyBlue => '天蓝色';

  @override
  String get settingsThemeColorBlue => '蓝色';

  @override
  String get settingsThemeColorLightBlue => '浅蓝色';

  @override
  String get settingsThemeColorIndigo => '靛蓝色';

  @override
  String get settingsThemeColorTeal => '蓝绿色';

  @override
  String get settingsThemeColorMint => '薄荷绿';

  @override
  String get settingsThemeColorLightGreen => '浅绿色';

  @override
  String get settingsThemeColorLime => '酸橙色';

  @override
  String get settingsThemeColorAmber => '琥珀色';

  @override
  String get settingsThemeColorOrange => '橙色';

  @override
  String get settingsThemeColorDeepOrange => '橙红色';

  @override
  String get settingsThemeColorRed => '红色';

  @override
  String get settingsThemeColorPink => '粉红色';

  @override
  String get settingsThemeColorHotPink => '亮粉色';

  @override
  String get settingsThemeColorViolet => '紫罗兰';

  @override
  String get settingsThemeColorPurple => '紫色';

  @override
  String get settingsThemeColorDeepPurple => '深紫色';

  @override
  String get settingsThemeColorBlueGrey => '蓝灰色';

  @override
  String get settingsThemeColorBrown => '棕色';

  @override
  String get settingsThemeColorGrey => '灰色';

  @override
  String get settingsPaletteTonalSpot => '标准型';

  @override
  String get settingsPaletteFidelity => '保真型';

  @override
  String get settingsPaletteMonochrome => '单色型';

  @override
  String get settingsPaletteNeutral => '中性型';

  @override
  String get settingsPaletteVibrant => '鲜艳型';

  @override
  String get settingsPaletteExpressive => '鲜明型';

  @override
  String get settingsPaletteContent => '柔和型';

  @override
  String get settingsPaletteRainbow => '彩虹型';

  @override
  String get settingsPaletteFruitSalad => '果味型';

  @override
  String get settingsPaletteCandyPop => '糖果型';

  @override
  String get settingsPaletteChroma => '饱和型';

  @override
  String get settingsPaletteHighContrast => '对比型';

  @override
  String get settingsPaletteJolly => '欢快型';

  @override
  String get settingsPaletteMaterial => '经典型';

  @override
  String get settingsPaletteMaterial3Legacy => '旧版型';

  @override
  String get settingsPaletteOneHue => '单色相';

  @override
  String get settingsPaletteSoft => '淡雅型';

  @override
  String get settingsPaletteUltraContrast => '超对比';

  @override
  String get settingsPaletteVivid => '生动型';

  @override
  String get settingsPaletteVividBackground => '亮背景';

  @override
  String get settingsPaletteVividSurfaces => '亮表面';

  @override
  String get playerDoubleTapPause => '双击暂停/播放';

  @override
  String get playerDoubleTapSeek => '双击左退右进';

  @override
  String get playerDoubleTapMixed => '混合模式';

  @override
  String get playerOrientationPortrait => '锁定竖屏';

  @override
  String get playerOrientationLandscape => '锁定横屏';

  @override
  String get playerVideoFitFill => '拉伸';

  @override
  String get playerVideoFitCover => '裁剪';

  @override
  String get playerVideoFitFitWidth => '等宽';

  @override
  String get playerVideoFitFitHeight => '等高';

  @override
  String get playerVideoFitNone => '原始';

  @override
  String get playerVideoFitScaleDown => '限制';

  @override
  String get playerActionSubtitle => '字幕';

  @override
  String get playerActionAudio => '音频';

  @override
  String get playerActionAspect => '比例';

  @override
  String get playerActionDecode => '解码';

  @override
  String get playerActionChapter => '章节';

  @override
  String get playerActionBookmark => '书签';

  @override
  String get playerActionCast => '投屏';

  @override
  String get playerActionPip => '画中画';

  @override
  String get playerActionListen => '听视频';

  @override
  String get playerActionLoop => '循环播放';

  @override
  String get playerActionIntroOutro => '片头片尾';

  @override
  String get playerActionDiagnostics => '播放诊断';

  @override
  String get playerActionEqualizer => '音频均衡器';

  @override
  String get playerActionAbLoop => 'AB 循环';

  @override
  String get playerActionFlip => '画面翻转';

  @override
  String get playerActionFrameGen => '帧生成';

  @override
  String get playerFrameGenEnable => '开启帧生成';

  @override
  String get playerFrameGenTargetFps => '目标帧率';

  @override
  String get playerFrameGenUnsupported =>
      '当前未开启 GPU-next + Vulkan，帧生成不会生效。请先到「播放设置 → 解码」打开这两项。';

  @override
  String get playerFrameGenApplyHint => '改动立即写入 mpv；若画面异常，重开视频或关掉帧生成即可恢复。';

  @override
  String get playerRememberFrameGen => '记忆帧生成';

  @override
  String get playerRememberFrameGenDesc => '开启后重新进入播放仍保留帧生成开关';

  @override
  String get playerFrameGenHighFpsWarn => '90 及以上的目标帧率对性能要求较高';

  @override
  String get playerFrameGenExperimentalTitle => '开启帧生成';

  @override
  String get playerFrameGenExperimentalBody =>
      '帧生成是极度实验性的功能，在真机上效果并不完美：\n\n• 视频要经 Flutter 纹理再合成一层，合成出来的帧不保证每次都在下一个刷新周期上屏，你会看到轻微顿挫，达不到原生直通渲染那种均匀；\n• 运动分析分辨率有限，快速运动、复杂纹理与字幕边缘可能出现拖影或伪影；\n• 高目标帧率会显著增加 GPU 负载，导致设备发热、耗电加快，长时间播放可能降频。\n\n开启即表示你接受以上限制。';

  @override
  String get playerFrameGenExperimentalConfirm => '仍要开启';

  @override
  String get playerFrameGenAutoDisabled => '已为您关闭 GPU-Next 和 Vulkan，需重新进入播放才生效';

  @override
  String get commonName => '名称';

  @override
  String get commonDate => '日期';

  @override
  String get commonSize => '大小';

  @override
  String get commonCount => '数量';

  @override
  String get commonDuration => '时长';

  @override
  String get commonAscending => '升序';

  @override
  String get commonDescending => '降序';

  @override
  String get commonPath => '路径';

  @override
  String get commonResolution => '分辨率';

  @override
  String get commonProgress => '进度';

  @override
  String get commonSubtitleIndicator => '字幕指示器';

  @override
  String get commonFrameRate => '帧率';

  @override
  String get commonResolutionFrameRate => '分辨率/帧率';

  @override
  String get commonFullName => '完整名称';

  @override
  String get viewModeTree => '树状模式';

  @override
  String get viewModeList => '列表模式';

  @override
  String get superResolutionQualityFast => '流畅';

  @override
  String get superResolutionQualityFastDesc => '低 GPU 占用，速度优先';

  @override
  String get superResolutionQualityBalanced => '均衡';

  @override
  String get superResolutionQualityBalancedDesc => '速度与画质平衡，推荐';

  @override
  String get superResolutionQualityHigh => '高清';

  @override
  String get superResolutionQualityHighDesc => '高 GPU 占用，画质最佳';

  @override
  String get superResolutionModeOffDesc => '不启用超分辨率，输出原始画面';

  @override
  String get superResolutionModeA => '模式A';

  @override
  String get superResolutionModeADesc => '优化 1080p 动画\n高模糊度、重采样伪影';

  @override
  String get superResolutionModeB => '模式B';

  @override
  String get superResolutionModeBDesc => '优化 720p 动画\n低模糊度、下采样振铃';

  @override
  String get superResolutionModeC => '模式C';

  @override
  String get superResolutionModeCDesc => '优化 480p 动画\n最高 PSNR、低感知质量';

  @override
  String get superResolutionModeAPlus => '模式A+';

  @override
  String get superResolutionModeAPlusDesc => 'A+A 双段放大\n最高感知质量，更强的线条重建（较慢）';

  @override
  String get superResolutionModeBPlus => '模式B+';

  @override
  String get superResolutionModeBPlusDesc => 'B+B 双段放大\n高感知质量，更好的 720p 效果（较慢）';

  @override
  String get superResolutionModeCPlus => '模式C+';

  @override
  String get superResolutionModeCPlusDesc => 'C+A 双段放大\n略高感知质量，改进的 480p 效果（较慢）';

  @override
  String get decodeModeAutoSafeDesc => '自动选择安全硬解';

  @override
  String get decodeModeHwCopy => '硬解';

  @override
  String get decodeModeHwCopyDesc => '强制硬解，兼容字幕与超分';

  @override
  String get decodeModeHwPlus => '硬解+';

  @override
  String get decodeModeHwPlusDesc => '直通优先，失败自动回退';

  @override
  String get decodeModeSw => '软解';

  @override
  String get decodeModeSwDesc => '纯 CPU 解码';

  @override
  String get decodePresetFast => '快速';

  @override
  String get decodePresetFastDesc => '性能优先';

  @override
  String get decodePresetStandardDesc => '标准配置';

  @override
  String get decodePresetHighQuality => '高质量';

  @override
  String get decodePresetHighQualityDesc => '画质优先';

  @override
  String get decodePresetGpuHq => 'GPU 高质量';

  @override
  String get decodePresetGpuHqDesc => '高画质渲染';

  @override
  String get decodePresetLowLatency => '低延迟';

  @override
  String get decodePresetLowLatencyDesc => '减少缓冲';

  @override
  String get decodePresetSwFast => '软解快速';

  @override
  String get decodePresetSwFastDesc => '软解加速';

  @override
  String get chapterSkipIntro => '跳过片头';

  @override
  String get chapterSkipRecap => '跳过前情提要';

  @override
  String get chapterSkipOutro => '跳过片尾';

  @override
  String get chapterSkipCredits => '跳过制作人员';

  @override
  String get chapterSkipColdOpen => '跳过正片前段';

  @override
  String get chapterSkipPreview => '跳过下集预告';

  @override
  String get playlistSortNameAsc => '名称升序';

  @override
  String get playlistSortNameDesc => '名称降序';

  @override
  String get playlistSortDateAsc => '日期升序';

  @override
  String get playlistSortDateDesc => '日期降序';

  @override
  String get subtitleAlignLeft => '左对齐';

  @override
  String get subtitleAlignRight => '右对齐';

  @override
  String get subtitleBorderOutline => '描边';

  @override
  String get subtitleBorderBox => '背景框';

  @override
  String get subtitlePresetWhite => '白色';

  @override
  String get subtitlePresetBlack => '黑色';

  @override
  String get subtitlePresetTranslucentBlack => '半透明黑';

  @override
  String get subtitlePresetOpaqueBlack => '纯黑';

  @override
  String get subtitlePresetTranslucentWhite => '半透明白';

  @override
  String get subtitlePresetTranslucentBlue => '半透明蓝';

  @override
  String get commonExternalTag => '外挂';

  @override
  String get commonAuto => '自动';

  @override
  String get audioChannelAutoSafe => '安全自动';

  @override
  String get audioChannelMono => '单声道';

  @override
  String get audioChannelStereo => '立体声';

  @override
  String get audioChannelReverseStereo => '反向立体声';

  @override
  String audioTrackFallbackName(String id) {
    return '音轨 $id';
  }

  @override
  String subtitleTrackFallbackName(String id) {
    return '轨道 $id';
  }

  @override
  String get networkTierApi => '常规 API';

  @override
  String get networkTierText => '文本响应';

  @override
  String get networkTierDownload => '文件下载';

  @override
  String get networkTierStream => '媒体流';

  @override
  String get commonOff => '关闭';

  @override
  String get danmakuColorModeSource => '跟随弹幕颜色';

  @override
  String get danmakuColorModeRandom => '随机渐变色';

  @override
  String get danmakuColorModeFixed => '指定颜色';

  @override
  String get danmakuFontModeFollowSystem => '跟随系统字体';

  @override
  String get danmakuFontModeFollowApp => '跟随App字体';

  @override
  String get danmakuFontModeCustom => '自定义字体';

  @override
  String get loopModeLoopAll => '列表循环';

  @override
  String get loopModeRepeatOne => '单集循环';

  @override
  String get wallpaperScaleFit => '适应';

  @override
  String get wallpaperScaleFill => '填充';

  @override
  String get subtitleSourceWyzie => 'Wyzie 字幕服务';

  @override
  String get subtitleSourceCustom => '自定义字幕地址';

  @override
  String get navHome => '首页';

  @override
  String get navMine => '我的';

  @override
  String get commonLogin => '登录';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonDanmaku => '弹幕';

  @override
  String get commonDownload => '下载';

  @override
  String get biliAccount => '哔哩哔哩账号';

  @override
  String get settingsGroupAppearance => '外观';

  @override
  String get settingsAppearanceAndFont => '外观与字体';

  @override
  String get settingsAppearanceAndFontDesc => '调整应用外观与字体';

  @override
  String get settingsGroupPlayback => '播放';

  @override
  String get settingsPlayerSettings => '播放设置';

  @override
  String get settingsPlayerSettingsDesc => '调整播放相关设置';

  @override
  String get settingsPlaybackHistory => '历史记录';

  @override
  String get settingsPlaybackHistoryDesc => '查看与管理播放历史';

  @override
  String get settingsGroupMediaLibrary => '媒体库';

  @override
  String get settingsMediaScan => '媒体扫描与过滤';

  @override
  String get settingsMediaScanDesc => '扫描规则与文件夹过滤';

  @override
  String get settingsDanmakuServer => '弹幕服务器';

  @override
  String get settingsDanmakuServerDesc => '网络弹幕服务器与切集自动匹配';

  @override
  String get settingsDanmakuMerge => '弹幕文件合并';

  @override
  String get settingsDanmakuMergeDesc => '合并多个 XML 弹幕文件';

  @override
  String get settingsDanmakuDownloadDesc => 'B 站弹幕下载';

  @override
  String get settingsVideoDownloadDesc => 'B 站视频下载';

  @override
  String get settingsSubtitleDownloadDesc => '影视字幕下载';

  @override
  String get settingsDownloadManagerDesc => '查看下载任务进度';

  @override
  String get settingsGroupOther => '其他';

  @override
  String get settingsDeviceInfo => '设备信息';

  @override
  String get settingsDeviceInfoDesc => '硬件与编解码能力检测';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAboutDesc => '版本信息与工具';

  @override
  String get settingsLoginRequired => '需要登录哔哩哔哩账号';

  @override
  String get settingsLanguage => '语言设置';

  @override
  String get languageNameZh => '简体中文';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get languagePickerTitle => '选择语言';

  @override
  String get mainVideoOpenFailed => '无法打开该视频';

  @override
  String get commonTime => '时间';

  @override
  String get settingsPlayerGroupGesture => '手势';

  @override
  String get settingsPlayerVolumeSensitivity => '音量灵敏度';

  @override
  String get settingsPlayerBrightnessSensitivity => '亮度灵敏度';

  @override
  String get settingsPlayerGroupOrientation => '视频方向';

  @override
  String get settingsPlayerOrientationFollowVideo => '跟随视频方向';

  @override
  String get settingsPlayerOrientationAlwaysPortrait => '始终竖屏';

  @override
  String get settingsPlayerOrientationAlwaysLandscape => '始终横屏';

  @override
  String get settingsPlayerUiFollowGravity => '界面跟随重力旋转';

  @override
  String get settingsPlayerGroupTopInfo => '顶部信息';

  @override
  String get settingsPlayerShowTimeDesc => '显示当前时间';

  @override
  String get settingsPlayerBattery => '电量';

  @override
  String get settingsPlayerShowBatteryDesc => '显示当前电量';

  @override
  String get settingsPlayerNetSpeed => '网速';

  @override
  String get settingsPlayerShowNetSpeedDesc => '显示实时网速';

  @override
  String get settingsPlayerDataType => '数据类型';

  @override
  String get settingsPlayerShowDataTypeDesc => '显示 WiFi / 移动数据';

  @override
  String get settingsPlayerGroupBehavior => '播放行为';

  @override
  String get settingsPlayerPersistentProgressBar => '常驻进度线';

  @override
  String get settingsPlayerPersistentProgressBarDesc => '隐藏控制层后底部显示细线';

  @override
  String get settingsPlayerChapterProgressBar => '显示章节进度条';

  @override
  String get settingsPlayerChapterProgressBarDesc => '进度条标记章节并显示章节名';

  @override
  String get settingsPlayerBookmarkMarkers => '显示书签标记';

  @override
  String get settingsPlayerBookmarkMarkersDesc => '在主进度条上书签位置显示旗标';

  @override
  String get settingsPlayerGroupChapterBar => '章节进度条';

  @override
  String get settingsPlayerSeekBarStyleClassic => '经典';

  @override
  String get settingsPlayerSeekBarStyleClassicDesc => '一道细线，静静向前';

  @override
  String get settingsPlayerSeekBarStyleSegmented => '分段块';

  @override
  String get settingsPlayerSeekBarStyleSegmentedDesc => '一章一格，彼此分明';

  @override
  String get settingsPlayerSeekBarStyleCapsule => '胶囊';

  @override
  String get settingsPlayerSeekBarStyleCapsuleDesc => '光随时间，缓缓盈满';

  @override
  String get settingsPlayerThumbnailPreview => '进度条缩略图';

  @override
  String get settingsPlayerThumbnailPreviewDesc => '拖动进度条时预览画面';

  @override
  String get settingsPlayerRememberSpeed => '记住上次倍速';

  @override
  String get settingsPlayerRememberSpeedDesc => '自动恢复上次倍速';

  @override
  String get settingsPlayerSaveVolumeToSystem => '保存音量到系统';

  @override
  String get settingsPlayerSaveVolumeToSystemDesc => '退出时把音量写回系统';

  @override
  String get settingsPlayerPinchToZoom => '双指缩小视频';

  @override
  String get settingsPlayerPinchToZoomDesc => '允许双指去缩小画面';

  @override
  String get settingsPlayerButtonBackground => '按钮背景';

  @override
  String get settingsPlayerButtonBackgroundDesc => '为控制按钮加半透明背景';

  @override
  String get settingsPlayerAutoNext => '自动连播';

  @override
  String get settingsPlayerAutoNextDesc => '播完自动放下一集';

  @override
  String get settingsPlayerAutoExit => '播放完毕自动退出';

  @override
  String get settingsPlayerAutoExitDesc => '最后一个播完自动退出';

  @override
  String get settingsPlayerSpeedIndicator => '倍速播放指示器';

  @override
  String get settingsPlayerSpeedIndicatorDesc => '长按时顶部显示倍速提示';

  @override
  String get settingsPlayerUiAnimations => '启用播放界面动画';

  @override
  String get settingsPlayerUiAnimationsDesc => '控制层与面板的进出场动画';

  @override
  String get settingsPlayerLockExemptDoubleTap => '锁定状态豁免双击';

  @override
  String get settingsPlayerLockExemptDoubleTapDesc => '启用锁定状态下双击屏幕播放/暂停的功能';

  @override
  String get settingsPlayerVolumeBoost => '音量增强';

  @override
  String get settingsPlayerVolumeBoostDesc => '系统音量满后继续放大';

  @override
  String get settingsPlayerWatchThreshold => '已观看进度阈值';

  @override
  String get settingsPlayerEnableGpuNext => '启用 GPU-next';

  @override
  String get settingsPlayerGpuNextDesc => '使用 libplacebo 新渲染器';

  @override
  String get settingsPlayerEnableVulkan => '启用 Vulkan';

  @override
  String get settingsPlayerVulkanDesc => '优先使用 Vulkan 渲染';

  @override
  String get settingsPlayerVulkanNeedsGpuNext =>
      '需先启用上方的「GPU-next」：Vulkan 只对 GPU-next 渲染器生效';

  @override
  String get settingsPlayerRestartHint => '切换后需重启播放器（重开视频）生效；';

  @override
  String get settingsPlayerNoBlackScreenHint => '设备或驱动不支持时会自动回落 OpenGL，不会黑屏';

  @override
  String get commonEnable => '确定启用';

  @override
  String get commonTurnOn => '确定开启';

  @override
  String get settingsPlayerLockExemptDialogTitle => '启用锁定状态豁免双击';

  @override
  String get settingsPlayerLockExemptDialogBody =>
      '开启后，控制层锁定期间双击屏幕即可暂停/播放。\n\n只豁免这一个手势：左右滑动快进快退、上下滑动音量与亮度、长按倍速在锁定状态下依然不会生效；单击呼出解锁按钮也不受影响。\n\n锁定本是防误触用的，若视频会在口袋/包里误暂停，请保持关闭。';

  @override
  String get settingsPlayerGravityDialogTitle => '开启界面跟随重力旋转';

  @override
  String get settingsPlayerGravityDialogBody =>
      '生效前提（两个都要满足）：\n① 手机系统设置里已开启「自动旋转」；\n② 本页「视频方向」设为「自动」。\n\n两个前提满足后，再开启本开关，播放界面的横竖屏才会跟随手机方向（竖起来进竖屏播放页，横过来回横屏播放页）。前提不满足时仍按「视频方向」的设置播放，本开关不生效。\n\n「锁定竖屏 / 锁定横屏」是明确指定的方向，不受本开关影响。';

  @override
  String get settingsPlayerGpuNextWarning =>
      '启用后超分辨率功能将无法使用；\n可尝试配合软解播放杜比视界视频。\n\n是否继续？';

  @override
  String get settingsPlayerVulkanWarning =>
      '视频输出优先使用 Vulkan 渲染；设备或驱动不支持时自动回落 OpenGL，不会黑屏。\n\n开启后「硬解+」会走硬解拷贝（不再尝试直通）；重开视频后生效。';

  @override
  String get commonSeconds => '秒';

  @override
  String commonSecondsValue(int value) {
    return '$value 秒';
  }

  @override
  String get settingsPlayerLongPressSpeed => '长按倍速';

  @override
  String get settingsPlayerLongPressSpeedDesc => '长按临时倍速，可左右滑动调速';

  @override
  String settingsPlayerSeekRange(int max) {
    return '1 – $max 秒';
  }

  @override
  String get settingsPlayerSeekSeconds => '快进/快退时长';

  @override
  String get settingsPlayerTapValueHint => '点击数值可自定义秒数';

  @override
  String get settingsPlayerWatchThresholdTitle => '「已观看」进度阈值';

  @override
  String get settingsPlayerWatchThresholdDesc => '进度达到该比例即视为已看完';

  @override
  String get settingsPlayerBoostCap => '增强上限';

  @override
  String settingsPlayerBoostCapDesc(int percent) {
    return '最高增强至 $percent%音量';
  }

  @override
  String get commonDelete => '删除';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonAdd => '添加';

  @override
  String get commonSave => '保存';

  @override
  String get commonMoreActions => '更多操作';

  @override
  String get commonDontAskAgain => '不再提示';

  @override
  String get commonDontRemindAgain => '不再提醒';

  @override
  String get commonTurnOnShort => '开启';

  @override
  String get danmakuServerAdd => '添加服务器';

  @override
  String get danmakuServerIntro => '启用的服务器将同时用于弹幕搜索与自动匹配，搜索结果按各服务器返回顺序实时呈现';

  @override
  String get danmakuServerGroupServers => '服务器';

  @override
  String get danmakuServerDelete => '删除服务器';

  @override
  String get danmakuServerDedupe => '搜索结果自动去重';

  @override
  String get danmakuServerDedupeOnDesc => '重复番剧合并为一条，保留集数最全的';

  @override
  String get danmakuServerDedupeOffDesc => '每台服务器的结果各自展示，可自行挑选来源';

  @override
  String get danmakuServerDedupeDialogTitle => '开启搜索结果自动去重？';

  @override
  String get danmakuServerDedupeDialogBody =>
      '各服务器返回的结果仍然立刻显示，不会等全部返回。\n同一部番剧只保留一条；如果后续服务器返回的集数更全，会自动替换成更全的那条。\n因此某台服务器的结果可能不单独出现——那不代表它没搜到，而是被去重合并了。';

  @override
  String get danmakuServerAutoMatch => '切集自动匹配弹幕';

  @override
  String get danmakuServerAutoMatchDesc => '切集时自动匹配并加载对应集弹幕';

  @override
  String get danmakuServerBuiltIn => '内置服务器，不可编辑、删除';

  @override
  String get danmakuServerEdit => '编辑服务器';

  @override
  String get danmakuServerNameLabel => '服务器名称';

  @override
  String get danmakuServerNameHint => '例：我的服务器';

  @override
  String get danmakuServerUrlLabel => '服务器地址';

  @override
  String get danmakuServerNoBrowser => '未找到可用的浏览器';

  @override
  String get danmakuServerHelpLink => '如何获取服务器地址';

  @override
  String get mediaScanGroupRules => '扫描规则';

  @override
  String get mediaScanNoMedia => '扫描包含 .nomedia 的文件夹';

  @override
  String get mediaScanNoMediaDesc => '扫描系统忽略的目录';

  @override
  String get mediaScanHiddenFolders => '扫描以 . 开头的隐藏文件夹';

  @override
  String get mediaScanHiddenFoldersDesc => '扫描隐藏文件';

  @override
  String get mediaScanMinDuration => '过滤短视频';

  @override
  String get mediaScanMinDurationDesc => '扫描时忽略短于所选时长的视频';

  @override
  String get mediaScanMinFileSize => '过滤小文件';

  @override
  String get mediaScanMinFileSizeDesc => '扫描时忽略小于所选大小的文件';

  @override
  String get mediaScanNoLimit => '不限';

  @override
  String get mediaScanGroupFilterMode => '文件夹过滤模式';

  @override
  String get mediaScanAll => '全部扫描';

  @override
  String get mediaScanAllDesc => '扫描所有未跳过的文件夹';

  @override
  String get mediaScanBlacklist => '黑名单模式';

  @override
  String get mediaScanBlacklistDesc => '排除指定文件夹';

  @override
  String get mediaScanWhitelist => '白名单模式';

  @override
  String get mediaScanWhitelistDesc => '仅扫描指定文件夹';

  @override
  String get mediaScanBlacklistList => '黑名单文件夹列表';

  @override
  String get mediaScanWhitelistList => '白名单文件夹列表';

  @override
  String get mediaScanAddFolder => '添加文件夹';

  @override
  String get mediaScanBlacklistEmpty => '暂无黑名单文件夹（未排除任何目录）';

  @override
  String get mediaScanWhitelistEmpty => '暂无白名单文件夹（未添加时默认显示全部）';

  @override
  String get mediaScanNoMediaDialogTitle => '开启提示';

  @override
  String get mediaScanNoMediaDialogBody =>
      '此功能将扫描系统默认忽略的 .nomedia 文件夹。\n\n开启后，某些应用程序的缓存视频、临时文件或表情包也可能被展示在媒体列表中。是否继续？';

  @override
  String get mediaScanAddBlacklistFolder => '添加黑名单文件夹';

  @override
  String get mediaScanAddWhitelistFolder => '添加白名单文件夹';

  @override
  String get mediaScanPickBlacklistHint => '选择要排除的媒体文件夹（点击直接添加）：';

  @override
  String get mediaScanPickWhitelistHint => '选择要仅保留扫描的媒体文件夹（点击直接添加）：';

  @override
  String get mediaScanNoMoreFolders => '未发现更多媒体文件夹';

  @override
  String mediaScanFolderItemSubtitle(String path, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个视频',
    );
    return '$path\n$_temp0';
  }

  @override
  String get mediaScanBrowseOther => '浏览设备其他目录...';

  @override
  String get mediaScanPickFolder => '选择文件夹';

  @override
  String get mediaScanGoUp => '上一级';

  @override
  String get mediaScanNoSubfolders => '当前目录下无子文件夹';

  @override
  String mediaScanPickCurrentFolder(String name) {
    return '选择当前文件夹 ($name)';
  }

  @override
  String get settingsErrorLogTitle => '错误日志';

  @override
  String get settingsErrorLogRefreshRealtime => '刷新（实时查看）';

  @override
  String settingsErrorLogSavePath(String path) {
    return '日志保存路径：\n$path';
  }

  @override
  String settingsErrorLogGroupCount(int count) {
    return '崩溃日志（$count）';
  }

  @override
  String get settingsErrorLogEmpty => '暂无错误日志';

  @override
  String get settingsErrorLogEmptyDesc => '应用崩溃时日志会自动记录到这里';

  @override
  String get settingsErrorLogCopy => '一键复制';

  @override
  String get settingsErrorLogExport => '导出';

  @override
  String get settingsErrorLogCopied => '日志内容已复制到剪贴板';

  @override
  String get settingsErrorLogExportFailed => '导出失败';

  @override
  String settingsErrorLogExportedTo(String path) {
    return '已导出到\n$path';
  }

  @override
  String get settingsErrorLogDeleteTitle => '删除日志';

  @override
  String get settingsErrorLogDeleted => '已删除';

  @override
  String get settingsErrorLogDeleteFailed => '删除失败';

  @override
  String get settingsErrorLogClearAll => '清空全部日志';

  @override
  String settingsErrorLogClearAllConfirm(int count) {
    return '将删除全部 $count 个日志文件，此操作不可恢复。';
  }

  @override
  String get settingsErrorLogClearedAll => '已清空全部日志';

  @override
  String get settingsErrorLogClearFailed => '清空失败';

  @override
  String get settingsFontTitle => 'App字体设置';

  @override
  String get settingsFontEnable => '启用自定义字体';

  @override
  String get settingsFontEnabledDesc => '已开启：使用下方导入的字体';

  @override
  String get settingsFontDisabledDesc => '已关闭：跟随系统字体';

  @override
  String get settingsFontPreviewText =>
      '生如夏花之绚烂，死如秋叶之静美。\n我把你的名字写在树叶上，风把它吹走了；\n我把你的名字写在沙滩上，浪把它冲走了；';

  @override
  String get settingsFontPreviewHint => '部分字体可能不生效';

  @override
  String get settingsFontGroupFont => '字体';

  @override
  String get settingsFontSizeLabel => '字体字号';

  @override
  String get settingsFontWeightLabel => '字体字重';

  @override
  String get settingsFontWeightThin => '极细';

  @override
  String get settingsFontWeightExtraLight => '很细';

  @override
  String get settingsFontWeightLight => '细';

  @override
  String get settingsFontWeightRegular => '常规';

  @override
  String get settingsFontWeightMedium => '中等';

  @override
  String get settingsFontWeightSemiBold => '较粗';

  @override
  String get settingsFontWeightBold => '粗';

  @override
  String get settingsFontWeightExtraBold => '很粗';

  @override
  String get settingsFontWeightBlack => '极粗';

  @override
  String get settingsFontImport => '导入字体';

  @override
  String get settingsFontImporting => '正在导入...';

  @override
  String settingsFontCurrent(String name) {
    return '当前字体：$name';
  }

  @override
  String get settingsFontPickHint => '点击选择 .ttf/.otf 字体文件';

  @override
  String get settingsFontReselect => '重新选择';

  @override
  String get settingsFontReset => '重置字号与字重';

  @override
  String get settingsFontParseFailed => '字体解析失败，请更换字体文件';

  @override
  String settingsFontApplied(String name) {
    return '已应用字体：$name';
  }

  @override
  String get settingsAboutGroupInfo => '信息';

  @override
  String get settingsAboutGroupTools => '工具';

  @override
  String get settingsAboutGroupUpdate => '更新';

  @override
  String get settingsAboutLicenses => '许可证书';

  @override
  String get settingsAboutLicensesDesc => '查看本应用使用的全部开源许可';

  @override
  String get settingsAboutUserAgreement => '用户协议';

  @override
  String get settingsAboutUserAgreementDesc => '预览用户服务协议与隐私政策';

  @override
  String get settingsAboutCacheManagement => '缓存管理';

  @override
  String get settingsAboutCacheManagementDesc => '查看与清除各类缓存';

  @override
  String get settingsAboutErrorLogDesc => '查看 / 导出 / 复制崩溃日志';

  @override
  String get settingsAboutCheckUpdate => '手动检查更新';

  @override
  String get settingsAboutCheckUpdateDesc => '检查是否有新版本';

  @override
  String get settingsAboutAutoCheckUpdate => '自动检查更新';

  @override
  String get settingsAboutAutoCheckUpdateDesc => '启动后自动检查新版本';

  @override
  String get settingsSupportGroup => '支持';

  @override
  String get settingsSupportCoffee => '请我喝咖啡';

  @override
  String get settingsSupportCoffeeDesc => '如果您喜欢本应用，可以考虑支持其开发。';

  @override
  String get settingsSupportDialogNote =>
      '捐赠完全自愿，是否捐赠都不影响功能开发与 Bug 修复，捐赠者和普通用户一视同仁。';

  @override
  String get settingsSupportAntiCounterfeitTitle => '防伪提示';

  @override
  String get settingsSupportAntiCounterfeitDesc =>
      '支付时请核对头像与二维码中心一致、收款人姓名末位为「黔」；若不符，可能下载到了被二改的版本，请勿付款。';

  @override
  String get settingsSupportWechat => '微信';

  @override
  String get settingsSupportAlipay => '支付宝';

  @override
  String get settingsSupportSave => '保存';

  @override
  String get settingsSupportSaved => '收款码已保存到相册';

  @override
  String get settingsSupportClose => '关闭';

  @override
  String get settingsAboutFeedbackSubject => '播放器使用反馈';

  @override
  String get settingsAboutNoEmailApp => '未找到可用的邮件应用';

  @override
  String get settingsAboutGithubPending => 'GitHub 主页地址待接入';

  @override
  String get settingsAboutCannotOpenLink => '无法打开链接';

  @override
  String get settingsAboutUpToDate => '已是最新版本';

  @override
  String get settingsAboutCheckUpdateFailed => '检查更新失败，请稍后重试';

  @override
  String get settingsAboutSendFeedback => '发送使用反馈';

  @override
  String get settingsAboutAppNameLoading => '读取中';

  @override
  String get settingsLicenseOpenSource => '开源许可';

  @override
  String get settingsLicenseEmpty => '暂无许可信息';

  @override
  String get settingsLicenseVersionLoading => '版本读取中';

  @override
  String settingsLicenseCount(int count) {
    return '$count 项许可';
  }

  @override
  String settingsLicenseParagraphCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个许可段落',
      one: '1 个许可段落',
    );
    return '$_temp0';
  }

  @override
  String get settingsLicenseCopy => '复制许可文本';

  @override
  String get settingsLicenseCopied => '许可文本已复制';

  @override
  String get settingsLicenseLoadFailed => '许可信息加载失败';

  @override
  String get settingsAppearanceMode => '外观模式';

  @override
  String get settingsAppearanceThemeColor => '主题色';

  @override
  String get settingsAppearancePaletteVariant => '调色板风格';

  @override
  String get settingsAppearanceCustomFontDesc => '自定义全局字体';

  @override
  String get settingsAppearanceGroupWallpaper => '壁纸';

  @override
  String get settingsAppearanceDynamicColor => '动态色';

  @override
  String get settingsAppearanceSdkTooLow => '安卓版本过低，不支持该功能';

  @override
  String get settingsAppearanceReadWallpaperFailed => '无法读取壁纸颜色';

  @override
  String get settingsAppearanceCustomColorTitle => '自定义主题色';

  @override
  String get settingsAppearanceNoImagePicker => '这台设备没有可用的系统图片选择器';

  @override
  String get settingsAppearanceWallpaperTitle => '自定义壁纸';

  @override
  String get settingsAppearanceWallpaperActiveDesc => '壁纸显示在页面内容与顶部栏之后';

  @override
  String get settingsAppearanceWallpaperPickDesc => '选一张图片，铺在页面内容与顶部栏之后';

  @override
  String get settingsAppearanceReplaceWallpaper => '替换壁纸';

  @override
  String get settingsAppearanceChooseWallpaper => '选择壁纸';

  @override
  String get settingsAppearanceAdjustWallpaper => '调整';

  @override
  String get settingsAppearanceCardOpacity => '卡片背景透明度';

  @override
  String settingsAppearanceCardOpacityDesc(int percent) {
    return '调节分组卡片背景的不透明度（$percent%）';
  }

  @override
  String get settingsAppearanceCardOpacityInactive => '选择自定义壁纸后生效';

  @override
  String get settingsDecoderBasicInfo => '基本信息';

  @override
  String get settingsDecoderMimeType => 'MIME 类型';

  @override
  String get settingsDecoderCanonicalName => '规范名';

  @override
  String get settingsDecoderType => '类型';

  @override
  String get settingsDecoderVideoCodec => '视频解码器';

  @override
  String get settingsDecoderAudioCodec => '音频解码器';

  @override
  String get settingsDecoderAcceleration => '加速方式';

  @override
  String get settingsDecoderHardwareAcceleration => '硬件加速';

  @override
  String get settingsDecoderSoftware => '软件';

  @override
  String get settingsDecoderAlias => '别名';

  @override
  String get settingsDecoderYes => '是';

  @override
  String get settingsDecoderBitrateRange => '码率范围';

  @override
  String get settingsDecoderResolutionCapability => '分辨率与能力';

  @override
  String get settingsDecoderMaxResolution => '最大分辨率';

  @override
  String get settingsDecoderMinResolution => '最小分辨率';

  @override
  String get settingsDecoderAlignment => '对齐';

  @override
  String get settingsDecoderMaxInstances => '最大实例数';

  @override
  String get settingsDecoderAudioCapability => '音频能力';

  @override
  String get settingsDecoderMaxChannels => '最大声道数';

  @override
  String get settingsDecoderHardwareFeatures => '硬件特性';

  @override
  String get settingsDecoderColorFormats => '色彩格式';

  @override
  String get settingsDecoderProfiles => '支持的 Profile / Level';

  @override
  String get settingsCacheGroupTitle => '缓存';

  @override
  String get settingsCacheReading => '读取中…';

  @override
  String settingsCacheClearCategoryTitle(String label) {
    return '清除$label';
  }

  @override
  String settingsCacheClearCategoryBody(String label, String size) {
    return '将删除「$label」缓存（$size），确定？';
  }

  @override
  String settingsCacheCategoryCleared(String label) {
    return '已清除$label';
  }

  @override
  String get settingsCacheClearFailed => '清除失败';

  @override
  String get settingsCacheClearAllTitle => '清除所有缓存';

  @override
  String settingsCacheClearAllBody(String size, String items) {
    return '将删除全部缓存（当前共 $size）：\n$items\n\n此操作不可恢复。';
  }

  @override
  String get settingsCacheConfirmAgainTitle => '再次确认';

  @override
  String get settingsCacheConfirmAgainBody => '确定要清除所有缓存吗？';

  @override
  String get settingsCacheAllCleared => '已清除全部缓存';

  @override
  String settingsCacheClearAllButton(String size) {
    return '一键清除所有缓存（$size）';
  }

  @override
  String get settingsCacheFooterNote =>
      '列表封面缩略图会在下次扫描时重新生成；进度条缩略图为纯内存缓存，随播放页退出自动清空，不占用存储。';

  @override
  String get commonRetry => '重试';

  @override
  String get commonVideo => '视频';

  @override
  String get commonAll => '全部';

  @override
  String get settingsDeviceUnsupported => '不支持';

  @override
  String get settingsDeviceUnknown => '未知设备';

  @override
  String get settingsDeviceHdrCapability => '屏幕 HDR 能力';

  @override
  String get settingsDeviceHdrUnsupported => '当前屏幕不支持 HDR（或系统未报告 HDR 能力）';

  @override
  String get settingsDeviceKeyVideoEncoders => '关键视频编码器';

  @override
  String get settingsDeviceDecoderList => '解码器清单';

  @override
  String settingsDeviceDecoderSummary(int hw, int sw, int video, int audio) {
    return '硬解 $hw · 软解 $sw · 视频 $video · 音频 $audio';
  }

  @override
  String get settingsDeviceSearchHint => '搜索解码器（名称 / MIME / 格式 / Profile）';

  @override
  String get settingsDeviceNoMatchingDecoder => '无匹配的解码器';

  @override
  String settingsDeviceChannels(int count) {
    return '$count 声道';
  }

  @override
  String get settingsDeviceCapabilityError => '无法读取设备能力（可能为不支持的原生通道）';

  @override
  String get settingsDeviceGroupSoftware => '软件版本';

  @override
  String get settingsDeviceGroupSystem => '系统规格';

  @override
  String get settingsDeviceAppVersion => '应用版本';

  @override
  String get settingsDeviceBrand => '品牌';

  @override
  String get settingsDeviceCodename => '设备代号';

  @override
  String get settingsDeviceCpuAbi => 'CPU ABI';

  @override
  String get settingsDeviceCpuCores => 'CPU 核心数';

  @override
  String get settingsDeviceRam => '内存';

  @override
  String get settingsDeviceOpenGlEs => 'OpenGL ES';

  @override
  String get settingsDeviceMpvRendererBuild => 'mpv 渲染后端';

  @override
  String get settingsDeviceVulkan => 'Vulkan';

  @override
  String get settingsDeviceGpuRenderer => 'GPU 渲染器';

  @override
  String get settingsDeviceBoard => '主板';

  @override
  String get settingsDeviceKernel => '内核';

  @override
  String get settingsDeviceMpvVersion => 'MPV 版本';

  @override
  String get settingsDeviceFfmpegVersion => 'FFmpeg 版本';

  @override
  String get settingsDeviceLibplaceboVersion => 'libplacebo 版本';

  @override
  String get commonClear => '清除';

  @override
  String get commonReset => '重置';

  @override
  String get commonCenter => '居中';

  @override
  String get settingsHistoryClearAllTitle => '清除历史记录';

  @override
  String get settingsHistoryClearAllBodyWithProgress =>
      '确定要清除全部播放历史吗？\n\n同时会清除全部播放进度（含「已看完」标记），此操作不可恢复。';

  @override
  String get settingsHistoryClearAllBody => '确定要清除全部播放历史吗？此操作不可恢复。';

  @override
  String get settingsHistoryClearAllTooltip => '清除全部历史';

  @override
  String get settingsHistoryEnabled => '播放历史记录';

  @override
  String get settingsHistoryEnabledDesc => '关闭后不再记录新的播放';

  @override
  String get settingsHistoryClearProgressOnDelete => '删除历史时清除进度';

  @override
  String get settingsHistoryClearProgressOnDeleteDesc => '关闭时两套数据互相独立';

  @override
  String get settingsHistoryClearProgressOnDesc => '开启后，删除历史记录会同时清除该视频的播放进度';

  @override
  String get settingsHistoryClearProgressBlocked =>
      '需先开启上方的「播放历史记录」；关闭时不记录历史，但播放进度会一直保留';

  @override
  String get settingsHistoryEmpty => '暂无播放历史';

  @override
  String get settingsHistoryEmptyDisabled => '暂无播放历史（记录已关闭）';

  @override
  String get settingsHistoryDeleteEntryWithProgress => '删除该条记录（同时清除播放进度）';

  @override
  String get settingsHistoryDeleteEntry => '删除该条记录';

  @override
  String get settingsWallpaperSaveFailed => '无法保存壁纸，请重新选择图片';

  @override
  String get settingsWallpaperAdjustTitle => '调整壁纸';

  @override
  String get settingsWallpaperSave => '保存壁纸';

  @override
  String get settingsWallpaperDragHint => '拖动以调整位置，双指捏合以缩放。';

  @override
  String get settingsWallpaperScale => '缩放';

  @override
  String get settingsWallpaperOffsetX => '水平位置';

  @override
  String get settingsWallpaperOpacity => '透明度';

  @override
  String get settingsWallpaperImageUnavailable => '图片已不可用，请重新选择';

  @override
  String get commonBack => '返回';

  @override
  String get commonMore => '更多';

  @override
  String get commonPlay => '播放';

  @override
  String get commonPause => '暂停';

  @override
  String get commonPlaying => '播放中';

  @override
  String get commonSearch => '搜索';

  @override
  String get settingsSearchTitle => '搜索设置';

  @override
  String get settingsSearchHint => '搜索设置…';

  @override
  String get settingsSearchNoResult => '没有找到相关设置';

  @override
  String get settingsSearchHistory => '最近搜索';

  @override
  String get commonClearAll => '清空';

  @override
  String get commonNone => '无';

  @override
  String get commonNotSet => '未设置';

  @override
  String get commonCustom => '自定义';

  @override
  String get commonJump => '跳转';

  @override
  String get commonSortBy => '排序方式';

  @override
  String get commonGoUp => '上级';

  @override
  String get commonRefresh => '刷新';

  @override
  String get commonOneKeyReset => '一键重置';

  @override
  String get commonRestoreDefaults => '恢复默认设置';

  @override
  String get commonLoadingDots => '正在加载...';

  @override
  String get commonTitle => '标题';

  @override
  String get commonBlur => '模糊';

  @override
  String get commonEpisodeUnit => '集';

  @override
  String playerAutoLoadedSubtitle(String fileName) {
    return '已自动加载字幕：$fileName';
  }

  @override
  String playerAutoLoadedDanmaku(String fileName) {
    return '已自动加载弹幕：$fileName';
  }

  @override
  String playerDanmakuLoaded(String message) {
    return '已加载弹幕：$message';
  }

  @override
  String playerQualityUnavailableSwitched(String name) {
    return '该清晰度不可用，已切换到 $name';
  }

  @override
  String playerQualitySwitchFailed(String error) {
    return '切换画质失败：$error';
  }

  @override
  String playerScreenshotFailed(String error) {
    return '截图失败：$error';
  }

  @override
  String get playerScreenshotNoImage => '截图失败：未获取到图像';

  @override
  String get playerSavedToGallery => '已保存到相册';

  @override
  String playerScreenshotSaveFailed(String error) {
    return '截图保存失败：$error';
  }

  @override
  String get playerDanmakuSettings => '弹幕设置';

  @override
  String get playerSkippedIntro => '已跳过片头';

  @override
  String get playerSkippedOutro => '已跳过片尾';

  @override
  String get playerNoNetworkCannotSwitch => '网络连接不存在，无法切换';

  @override
  String playerSwitchFailed(String error) {
    return '切换失败：$error';
  }

  @override
  String get playerResolveUrlFailed => '解析播放地址失败';

  @override
  String playerSwitchEpisodeFailed(String error) {
    return '切集失败：$error';
  }

  @override
  String get playerPlaybackSpeed => '播放倍速';

  @override
  String get playerSuperResolution => '超分辨率';

  @override
  String get playerPostProcess => '画质增强';

  @override
  String get playerPostProcessEnable => '启用后处理';

  @override
  String get playerPostProcessBasic => '基础调节';

  @override
  String get playerPostProcessEffects => '画面效果';

  @override
  String get playerPostProcessResetAll => '全部重置';

  @override
  String get playerPostProcessBrightness => '亮度';

  @override
  String get playerPostProcessContrast => '对比度';

  @override
  String get playerPostProcessGamma => '伽马';

  @override
  String get playerPostProcessSaturation => '饱和度';

  @override
  String get playerPostProcessHue => '色相';

  @override
  String get playerPostProcessSharpen => '锐化';

  @override
  String get playerPostProcessDenoise => '降噪';

  @override
  String get playerPostProcessDeband => '去色带';

  @override
  String get playerPostProcessVignette => '暗角';

  @override
  String get playerPostProcessScanlines => '扫描线';

  @override
  String get playerPostProcessNatural => '自然色彩';

  @override
  String get playerPostProcessAmount => '强度';

  @override
  String get playerPostProcessThreshold => '阈值';

  @override
  String get playerPostProcessRange => '半径';

  @override
  String get playerPostProcessGrain => '颗粒';

  @override
  String get playerPostProcessAspect => '宽高比';

  @override
  String get playerPostProcessDensity => '密度';

  @override
  String get playerPostProcessLuma => '亮度曲线';

  @override
  String get playerPostProcessChroma => '色度';

  @override
  String get playerPostProcessBloom => '泛光';

  @override
  String get playerPostProcessCartoon => '卡通';

  @override
  String get playerPostProcessWhiteBalance => '白平衡';

  @override
  String get playerPostProcessTemperature => '色温';

  @override
  String get playerPostProcessTint => '色调';

  @override
  String get playerPostProcessLevels => '色阶';

  @override
  String get playerPostProcessInBlack => '黑位';

  @override
  String get playerPostProcessInWhite => '白位';

  @override
  String get playerPostProcessFilmic => '胶片曲线';

  @override
  String get playerPostProcessExposure => '曝光';

  @override
  String get playerPostProcessToe => '暗部';

  @override
  String get playerPostProcessShoulder => '高光';

  @override
  String get playerPostProcessFilmGrain => '胶片颗粒';

  @override
  String get playerPostProcessSize => '尺寸';

  @override
  String get playerPostProcessSpread => '扩散';

  @override
  String get playerPostProcessSoftness => '柔和度';

  @override
  String get playerPostProcessIterations => '迭代次数';

  @override
  String get playerPostProcessGpuNextHint => 'GPU-next 渲染下内置锐化不生效，切回默认渲染器即可';

  @override
  String get playerPresetEffects => '预设效果';

  @override
  String get playerPresetCustom => '自定义';

  @override
  String get playerPresetModified => '已微调';

  @override
  String get playerPresetGroupClean => '净化';

  @override
  String get playerPresetGroupFilm => '胶片电影';

  @override
  String get playerPresetGroupTv => '老电视';

  @override
  String get playerPresetGroupLowBitrate => '低码率';

  @override
  String get playerPresetGroupStreaming => '流媒体';

  @override
  String get playerPresetGroupStyle => '风格化';

  @override
  String get playerPresetLight => '轻度';

  @override
  String get playerPresetStandard => '中度';

  @override
  String get playerPresetStrong => '重度';

  @override
  String get playerPresetCinematic => '电影感';

  @override
  String get playerPresetSoft => '柔和';

  @override
  String get playerPresetRetro => '复古';

  @override
  String get playerAspectRatio => '画面比例';

  @override
  String get playerCastUnsupportedSource => '暂不支持投屏该来源';

  @override
  String get playerFeatureNotPlaced => '未放置的功能';

  @override
  String get playerFeatureComingSoon => '功能即将上线';

  @override
  String get playerCustomizeControlBar => '自定义';

  @override
  String get playerButtonSize => '按钮大小';

  @override
  String get playerButtonSpacing => '按钮间距';

  @override
  String get playerButtonSizeHint => '只影响横屏控制栏（顶栏 / 底栏）按钮的尺寸与间距';

  @override
  String get playerAddableHint => '下面区域的图标可长按拖拽排序，直接影响更多面板内按钮的先后顺序';

  @override
  String get playerActionsEnabledHint => '已启用（长按拖拽排序）';

  @override
  String get playerNoEnabledActions => '暂无已启用动作，从下方添加';

  @override
  String get playerAddable => '可添加';

  @override
  String playerMaxActions(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '最多允许放 $max 个',
    );
    return '$_temp0';
  }

  @override
  String get playerResetControlBar => '重置';

  @override
  String get playerDanmakuNetwork => '网络弹幕';

  @override
  String get playerDanmakuLoadFailed => '弹幕加载失败';

  @override
  String get playerDanmakuMatching => '正在匹配弹幕，请稍候…';

  @override
  String get playerDanmakuNoMatch => '未找到匹配的弹幕';

  @override
  String get playerDanmakuPickMatch => '选择匹配结果';

  @override
  String get playerPipUnsupported => '当前设备不支持画中画';

  @override
  String get playerPipFailed => '进入画中画失败';

  @override
  String get playerPlaylist => '播放列表';

  @override
  String get playerPlaylistFollowMain => '跟随主界面';

  @override
  String get playerLock => '锁定';

  @override
  String get playerUnlock => '解锁';

  @override
  String get playerScreenshot => '截图';

  @override
  String get playerRestoreView => '还原画面';

  @override
  String get playerAudioTrack => '音轨';

  @override
  String get playerNoAudioTrackHint => '当前视频没有音轨，可在下方导入外部音轨';

  @override
  String get playerExternalAudioTrack => '外部音轨';

  @override
  String get playerImportExternalAudioTrack => '导入外部音轨';

  @override
  String get playerTempEffectHint => '临时生效，退出播放后不保留';

  @override
  String get playerAudioChannel => '音频声道';

  @override
  String get playerAudioProcessing => '音频处理';

  @override
  String get playerVolumeNormalize => '音量标准化';

  @override
  String get playerDynamicRangeCompress => '动态范围压缩';

  @override
  String get playerAudioDelay => '音频延迟';

  @override
  String get playerAudioDelayHint => '正数声音延后，负数声音提前';

  @override
  String get playerAudioDelaySetDefault => '设为默认';

  @override
  String get playerAudioDelayDefaultSaved => '已设为默认音频延迟';

  @override
  String get playerPickAudioFile => '选择音频文件';

  @override
  String get playerExternalAudioImported => '已导入外部音轨';

  @override
  String get playerImportFailedCheckFormat => '导入失败，请检查文件格式';

  @override
  String get playerRemoveAudioTrack => '移除已导入的音轨';

  @override
  String get audioPlaybackSpeed => '播放速度';

  @override
  String get audioRepeatOff => '循环关闭';

  @override
  String get audioRepeatSingle => '单曲循环';

  @override
  String get audioSleepTimer => '定时关闭';

  @override
  String get audioSleepEndOfTrack => '播完当前';

  @override
  String get audioSleepEndOfTrackHint => '将在当前曲目播放结束后停止';

  @override
  String audioSleepRemaining(String time) {
    return '剩余 $time';
  }

  @override
  String get audioSleepCustomTitle => '自定义定时关闭';

  @override
  String audioSleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分钟',
    );
    return '$_temp0';
  }

  @override
  String get playerActionSleep => '定时关闭';

  @override
  String get playerSleepEndOfTrackHint => '将在当前视频播放结束后停止';

  @override
  String get audioShuffle => '随机播放';

  @override
  String playerPlaylistWithCount(int count) {
    return '播放列表（$count）';
  }

  @override
  String get playerEqualizerEnable => '启用均衡器';

  @override
  String get playerEqualizerDesc => '调节频段增益、低音增强和虚拟环绕';

  @override
  String get playerPreset => '预设';

  @override
  String get playerEqualizerBands => '频段调节';

  @override
  String get playerEqualizerBass => '低音增强';

  @override
  String get playerEqualizerSurround => '虚拟环绕';

  @override
  String get playerBiliNoEpisodes => '没有获取到剧集列表';

  @override
  String playerBiliTotalEpisodes(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 集',
    );
    return '$_temp0';
  }

  @override
  String playerBiliCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 集',
    );
    return '第 $current 集 / 共 $_temp0';
  }

  @override
  String get playerBiliFreeLimited => '限免';

  @override
  String get playerBiliPreview => '预告';

  @override
  String get playerBiliSeasonOrder => '番剧顺序';

  @override
  String get playerNextEpisode => '下一集';

  @override
  String get playerPreviousEpisode => '上一集';

  @override
  String get playerCenterButtons => '中央按钮';

  @override
  String get playerCenterLeft => '左键';

  @override
  String get playerCenterRight => '右键';

  @override
  String get playerCenterHidden => '隐藏';

  @override
  String get playerCenterFixedHint => '中间播放/暂停按钮固定，不可隐藏或替换';

  @override
  String get playerBottomLeftButton => '左下角按钮';

  @override
  String get playerBottomLeftPlayPause => '播放/暂停';

  @override
  String get playerCastSelectScreen => '选择屏幕';

  @override
  String get playerSeekBackward => '快退';

  @override
  String get playerSeekForward => '快进';

  @override
  String playerSeekBackSeconds(int seconds) {
    return '快退 $seconds 秒';
  }

  @override
  String playerSeekForwardSeconds(int seconds) {
    return '快进 $seconds 秒';
  }

  @override
  String get playerChapterPanelTitle => '章节跳段';

  @override
  String get playerNoChapters => '当前视频无章节信息';

  @override
  String playerBookmarkAtTime(String time) {
    return '书签位于 $time';
  }

  @override
  String get playerBookmarkAdd => '添加';

  @override
  String get playerBookmarkEmpty => '还没有书签';

  @override
  String get playerBookmarkEmptyHint => '拖动进度条选好画面，再点「添加」';

  @override
  String get playerBookmarkNameLabel => '书签名称';

  @override
  String get playerBookmarkNameHint => '留空则使用默认名称';

  @override
  String playerBookmarkStepSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get playerBookmarkStepSetting => '设置快进快退秒数';

  @override
  String playerChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 章',
    );
    return '$_temp0';
  }

  @override
  String playerChapterNumber(int number) {
    return '第 $number 章';
  }

  @override
  String get playerChapterSkipAuto => '自动跳过';

  @override
  String get playerChapterSkipAutoDesc => '进入对应片段时自动跳到片段结束；关闭则仅弹出跳过胶囊';

  @override
  String get playerChapterSkipCustomKeywords => '自定义关键词';

  @override
  String get playerChapterSkipKeywordsHint => '按章节标题匹配，支持逗号 / 分号 / 换行分隔';

  @override
  String get playerIntroKeywords => '片头关键词';

  @override
  String get playerIntroKeywordsHint => '如 ap、op、开场';

  @override
  String get playerOutroKeywords => '片尾关键词';

  @override
  String get playerOutroKeywordsHint => '如 ed、ending、结尾';

  @override
  String get playerChapterSkipKeywordOwnerHint =>
      '关键词归属由你填入的位置决定：填进「片头关键词」即判为片头、填进「片尾关键词」即判为片尾；同一标题命中多类时按固定优先级（前情提要 > 正片前段 > 制作人员 > 下集预告 > 片尾 > 片头）取一类。';

  @override
  String get playerDanmakuClose => '关闭弹幕';

  @override
  String get playerDanmakuOpen => '打开弹幕';

  @override
  String get playerEpisodeInvalidInput => '请输入集数（数字）';

  @override
  String playerEpisodeNotFound(int number) {
    return '没有第 $number 集';
  }

  @override
  String playerEpisodeTotalFromServer(int total, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 集 · 来自 $server',
    );
    return '$_temp0';
  }

  @override
  String get playerJumpToEpisode => '跳至第';

  @override
  String get playerEpisodeNumber => '集数';

  @override
  String playerEpisodeBadge(String number) {
    return '第$number集';
  }

  @override
  String get playerDanmakuNetworkSearchHint => '输入番剧名称';

  @override
  String get playerDanmakuStopSearch => '停止搜索';

  @override
  String playerDanmakuResultCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '$_temp0';
  }

  @override
  String playerDanmakuSearchingWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '正在搜索 · 已获得 $_temp0';
  }

  @override
  String playerDanmakuSearchStoppedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '已停止搜索 · 共 $_temp0';
  }

  @override
  String playerDanmakuPartialServerFailed(String errors) {
    return '部分服务器搜索失败：$errors';
  }

  @override
  String get playerDanmakuSearching => '搜索中…';

  @override
  String get playerDanmakuNetworkInputHint => '输入关键词搜索网络弹幕';

  @override
  String playerEpisodeCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 集',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuLocal => '本地弹幕';

  @override
  String get playerDanmakuNetworkComingSoon => '「网络弹幕」功能即将上线';

  @override
  String get playerDanmakuAutoMatch => '自动匹配';

  @override
  String get playerDanmakuAutoMatchComingSoon => '「自动匹配」功能即将上线';

  @override
  String get playerPickDanmakuFile => '选择弹幕文件';

  @override
  String playerLocalDanmakuLoaded(String name) {
    return '已加载本地弹幕：$name';
  }

  @override
  String get playerDanmakuLoadFailedCheckFormat => '弹幕加载失败，请检查文件格式';

  @override
  String get playerDanmakuStyle => '弹幕样式';

  @override
  String get playerDanmakuFontSize => '弹幕字号';

  @override
  String get playerDanmakuSpeed => '弹幕速度';

  @override
  String get playerDanmakuSpeedDesc => '数值越小弹幕越快';

  @override
  String get playerStrokeWidth => '描边粗细';

  @override
  String get playerOpacity => '不透明度';

  @override
  String get playerDanmakuConfig => '弹幕配置';

  @override
  String get playerDanmakuDisplayArea => '显示区域';

  @override
  String get playerDanmakuLineHeight => '弹幕行高';

  @override
  String get playerDanmakuTop => '顶部弹幕';

  @override
  String get playerDanmakuBottom => '底部弹幕';

  @override
  String get playerDanmakuScroll => '滚动弹幕';

  @override
  String get playerDanmakuMassive => '海量弹幕';

  @override
  String get playerDanmakuMassiveDesc => '轨道占满时叠加绘制，弹幕过多不再丢弃';

  @override
  String get playerDanmakuDedupe => '弹幕去重';

  @override
  String get playerDanmakuDedupeDesc => '相同时间下相同弹幕合并为一条';

  @override
  String get playerDanmakuMerge => '弹幕合并';

  @override
  String get playerDanmakuMergeDesc => '不同时间内相同弹幕合并且计数';

  @override
  String get playerDanmakuOffset => '弹幕偏移';

  @override
  String get playerDanmakuTimelineOffset => '时间轴偏移';

  @override
  String get playerDanmakuAdvanceOneSecond => '提前 1 秒';

  @override
  String get playerDanmakuDelayOneSecond => '延后 1 秒';

  @override
  String get playerDanmakuResetOffset => '重置偏移';

  @override
  String get playerDanmakuFont => '弹幕字体';

  @override
  String get danmakuColorModeSourceDesc => '保留弹幕自带颜色（含会员渐变彩色）';

  @override
  String get danmakuColorModeRandomDesc => '忽略文件颜色，按色轮逐条随机着色';

  @override
  String get danmakuColorModeFixedDesc => '弹幕从下面已选颜色里随机取色';

  @override
  String playerDanmakuPaletteMaxHint(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '最多选 $max 种颜色',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuPaletteTitle => '弹幕颜色（可多选，随机使用）';

  @override
  String get playerDanmakuColorExists => '该颜色已在调色板中';

  @override
  String playerDanmakuPaletteFull(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '已选满 $max 种',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuAddToPalette => '添加到调色板';

  @override
  String playerDanmakuPaletteSelected(int selected, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max 种',
    );
    return '已选 $selected/$_temp0';
  }

  @override
  String get playerDanmakuBlockWords => '屏蔽词';

  @override
  String get playerDanmakuBlockWordsHint => '输入要屏蔽的关键词';

  @override
  String playerFontsImported(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 种字体',
    );
    return '已导入 $count 个字体文件，共 $_temp0';
  }

  @override
  String get playerPickFontDir => '选择字体目录';

  @override
  String get playerFontDirImportHint => '点击导入包含 .ttf/.otf 字体的目录';

  @override
  String playerFontsLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 种字体',
    );
    return '已加载 $_temp0';
  }

  @override
  String get playerPickFont => '选择字体';

  @override
  String get playerRestartRequired => '需重启应用';

  @override
  String get playerDecodeRestartBody => '解码配置已修改，重启应用后生效。\n\n是否立即重启？';

  @override
  String get playerRestartLater => '稍后重启';

  @override
  String get playerRestartNow => '立即重启';

  @override
  String get playerDecodePreset => '解码预设';

  @override
  String get playerDecodePresetDesc => '切换后需重启应用生效，可选立即重启';

  @override
  String get playerDecodeHwPlusDesc => '「硬解+」直通不可用时由内核依次回退硬解 / 软解';

  @override
  String get playerDiagnosticsContainer => '容器';

  @override
  String get playerDiagnosticsAudioCodec => '音频编码';

  @override
  String get playerDiagnosticsVideoOutput => '视频输出';

  @override
  String get playerDiagnosticsSyncMode => '同步方式';

  @override
  String get playerDiagnosticsPixelFormat => '像素格式';

  @override
  String get playerDiagnosticsContainerFps => '容器帧率';

  @override
  String get playerDiagnosticsActualFps => '实际帧率';

  @override
  String get playerDiagnosticsVideoBitrate => '视频码率';

  @override
  String get playerDiagnosticsAudioParams => '音频参数';

  @override
  String get playerDiagnosticsAudioBitrate => '音频码率';

  @override
  String get playerDiagnosticsAvSync => '音画同步';

  @override
  String get playerDiagnosticsCacheGroup => '缓存与丢帧';

  @override
  String get playerDiagnosticsBufferDuration => '缓冲时长';

  @override
  String get playerDiagnosticsPlayableDuration => '可播时长';

  @override
  String get playerDiagnosticsCacheUsage => '缓存占用';

  @override
  String get playerDiagnosticsDownlinkRate => '下行速率';

  @override
  String get playerDiagnosticsDroppedFrames => '丢帧';

  @override
  String get playerDiagnosticsDecodeDropped => '解码丢帧';

  @override
  String get playerDiagnosticsDelayedFrames => '延迟帧';

  @override
  String get playerDiagnosticsAutoRefreshHint => '每秒自动刷新 · 数据来自 mpv 运行时属性';

  @override
  String get playerDiagnosticsReadFailed => '无法读取播放器属性（播放器可能未就绪或已卡住）';

  @override
  String playerDiagnosticsFailedValue(String keys) {
    return '读取失败：$keys（显示的是上一次成功值）';
  }

  @override
  String playerDiagnosticsFailedValueMore(String keys, int count) {
    return '读取失败：$keys 等 $count 项（显示的是上一次成功值）';
  }

  @override
  String get playerIntroRange => '片头范围';

  @override
  String get playerOutroRange => '片尾范围';

  @override
  String get playerRangeHint => '拖动或输入设置时间，可按需调整上方范围';

  @override
  String get playerSetToCurrentTime => '设为当前时间';

  @override
  String get playerSetToRemainingTime => '设为当前剩余时间';

  @override
  String get playerEnableIntroOutroSkip => '启用跳过片头片尾';

  @override
  String get playerIntroOutroSkipDesc => '通过手动设置秒数来跳过片头片尾';

  @override
  String get playerAbLoopDesc => '在 A、B 两点之间反复播放';

  @override
  String get playerAbLoopPointA => 'A 点';

  @override
  String get playerAbLoopPointB => 'B 点';

  @override
  String get playerAbLoopSetA => '设为 A';

  @override
  String get playerAbLoopSetB => '设为 B';

  @override
  String get playerAbLoopUnset => '未设置';

  @override
  String playerAbLoopCurrent(String time) {
    return '当前位置 $time';
  }

  @override
  String get playerAbLoopClear => '清除 AB 循环';

  @override
  String get playerFlipHorizontal => '水平翻转';

  @override
  String get playerFlipVertical => '垂直翻转';

  @override
  String get playerFlipDesc => '画面与字幕一起镜像，弹幕保持正向';

  @override
  String get playerNoOtherVideos => '当前文件夹没有其他视频';

  @override
  String get playerNoQuality => '暂无可用画质';

  @override
  String get playerQualitySwitchHint => '切换画质会重开播放并保持进度';

  @override
  String get playerResumeIndicator => '已恢复上次播放进度';

  @override
  String get playerRestartFromBeginning => '重头开始';

  @override
  String playerSpeedPlaying(String speed) {
    return '正在 $speed 倍速播放';
  }

  @override
  String get playerSpeedSwipeHint => '左右滑动可临时调节长按倍数';

  @override
  String get playerSpeedAlreadyInPresets => '该倍速已在预设中';

  @override
  String playerSpeedPresetLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '自定义预设已达上限（$max 个）',
    );
    return '$_temp0';
  }

  @override
  String get playerMyPresets => '我的预设';

  @override
  String get playerPreciseSpeed => '精确调速';

  @override
  String get playerApplyTemporarily => '临时应用';

  @override
  String get playerAddToPresets => '添加到预设';

  @override
  String get playerSpeedReset => '归位';

  @override
  String get playerResetPresets => '重置预设';

  @override
  String get playerMode => '模式';

  @override
  String get playerSuperResolutionQuality => '超分质量';

  @override
  String get playerAnime4kLineFilters => '线条处理';

  @override
  String get playerAnime4kLineDarken => '线条加深';

  @override
  String get playerAnime4kLineDarkenDesc => '让线条更黑、更明显';

  @override
  String get playerAnime4kLineThin => '线条细化';

  @override
  String get playerAnime4kLineThinDesc => '让线条更细';

  @override
  String get playerAnime4kDeblur => '去模糊';

  @override
  String get playerAnime4kDeblurDesc => '让模糊画面更清晰';

  @override
  String get playerAnime4kDisabledAt4k => '当前为 4K/8K 视频，已禁用超分辨率';

  @override
  String get playerAnime4kDisabledAtGpuNext => '当前已开启 GPU-Next 渲染，超分辨率不可用';

  @override
  String get playerRememberSuperResolution => '记忆超分模式';

  @override
  String get playerRememberSuperResolutionDesc => '开启后自动应用上次的超分模式与质量';

  @override
  String get playerSubtitleTracks => '字幕轨道';

  @override
  String get playerNoSubtitleHint => '当前视频没有字幕，可在下方导入外挂字幕';

  @override
  String get playerSubtitleOff => '关闭字幕';

  @override
  String get playerExternalSubtitle => '外挂字幕';

  @override
  String get playerImportExternalSubtitle => '导入外部字幕';

  @override
  String get playerSubtitleSettings => '字幕设置';

  @override
  String get playerSubtitleDelay => '字幕延迟';

  @override
  String get playerSubtitleStyle => '字幕样式';

  @override
  String get playerSubtitleMisc => '字幕杂项';

  @override
  String get playerSubtitleFont => '字幕字体';

  @override
  String get playerPickSubtitleFile => '选择字幕文件';

  @override
  String get playerExternalSubtitleImported => '已导入外挂字幕';

  @override
  String get playerRemoveSubtitle => '移除已导入的字幕';

  @override
  String get playerQuickAdjust => '快捷调整';

  @override
  String get playerResetToZeroSeconds => '重置为 0 秒';

  @override
  String get playerTextColor => '文字颜色';

  @override
  String get playerStrokeColor => '描边颜色';

  @override
  String get playerBackgroundColor => '背景颜色';

  @override
  String get playerBackgroundBoxSize => '背景框大小';

  @override
  String get playerTextEffects => '文字效果';

  @override
  String get playerBold => '粗体';

  @override
  String get playerItalic => '斜体';

  @override
  String get playerLetterSpacing => '字间距';

  @override
  String get playerPreferChineseSubtitle => '优先选中文字幕轨';

  @override
  String get playerPreferChineseSubtitleDesc => '默认启用中文轨（含「特效/双语」优先）；手动选过的不改';

  @override
  String get playerSubtitleTrackAutoDesc => '交给内核默认挑选（通常是文件里的第一条）';

  @override
  String get playerForceOverrideStyle => '强制覆盖内嵌样式';

  @override
  String get playerForceOverrideStyleDesc => '使用上方设置渲染字幕样式';

  @override
  String get playerStyleFromSubtitleDesc => '字幕使用自带的样式与字体';

  @override
  String get playerResetAllStyles => '重置所有样式';

  @override
  String get playerAssLimitTitle => 'ASS 内嵌字幕的限制';

  @override
  String get playerAssLimitBoldItalicBlur => '粗体 / 斜体 / 模糊';

  @override
  String get playerAssLimitNoEffect => '开启覆盖也不生效（mpv 渲染限制）';

  @override
  String get playerAssLimitStyleItems => '颜色 / 描边 / 背景 / 大小 / 位置 / 字间距';

  @override
  String get playerAssLimitTakesEffect => '开启覆盖后生效';

  @override
  String get playerAssLimitTextFormats => 'SRT / VTT 等文本字幕';

  @override
  String get playerAssLimitAllEffective => '所有样式都直接生效';

  @override
  String get playerSubtitleScalePosition => '字幕缩放与位置';

  @override
  String get playerScaleRatio => '缩放比例';

  @override
  String get playerVerticalPosition => '垂直位置';

  @override
  String playerVerticalPositionValue(int value) {
    return '$value（100=窗口底部）';
  }

  @override
  String get playerResetScalePosition => '重置缩放与位置';

  @override
  String playerFontsRefreshed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 种字体',
    );
    return '已刷新，共 $_temp0';
  }

  @override
  String get playerFontDirCleared => '已清除字体目录';

  @override
  String get playerFontChangeHint => '字体更改需退出播放器并重新进入后生效';

  @override
  String get playerFontDir => '字体目录';

  @override
  String get playerFontDirPickHint => '点击选择包含 .ttf/.otf 字体的目录';

  @override
  String get playerFontDirClear => '清除目录';

  @override
  String get playerCurrentFont => '当前字体';

  @override
  String get playerDefaultFont => '默认字体';

  @override
  String get playerPickFontDirFirst => '请先选择字体目录';

  @override
  String get playerFollowSystemFonts => '跟随系统字库';

  @override
  String get playerFontChangeHintFull =>
      '字体更改需退出播放器并重新进入后生效；内嵌 ASS 字幕需开启「强制覆盖内嵌样式」后字体设置才会生效。';

  @override
  String get commonCopy => '复制';

  @override
  String get commonPaste => '粘贴';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonSaved => '已保存';

  @override
  String get commonExpand => '展开';

  @override
  String get commonCollapse => '收起';

  @override
  String get commonSelectAll => '全选';

  @override
  String get commonDeselectAll => '取消全选';

  @override
  String get commonTest => '测试';

  @override
  String get commonTestConnection => '测试连接';

  @override
  String get commonTesting => '测试中…';

  @override
  String get commonSaving => '保存中…';

  @override
  String get commonMove => '移动';

  @override
  String get commonRename => '重命名';

  @override
  String get commonResume => '继续';

  @override
  String get commonOrderAsc => '正序';

  @override
  String get commonOrderDesc => '倒序';

  @override
  String get commonSaveFailed => '保存失败';

  @override
  String commonSaveFailedWith(String error) {
    return '保存失败：$error';
  }

  @override
  String get commonConnectOk => '连接成功';

  @override
  String commonConnectFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get commonCancelSearch => '取消搜索';

  @override
  String get commonClearSearch => '清除搜索';

  @override
  String get biliIndexTitle => '索引';

  @override
  String get biliRecommend => '推荐';

  @override
  String get biliBangumi => '哔哩番剧';

  @override
  String get biliParseLink => '解析链接';

  @override
  String get biliParse => '解析';

  @override
  String get biliNothingHere => '暂无内容';

  @override
  String get biliTimeline => '追番时间表';

  @override
  String get biliToday => '今天';

  @override
  String get biliWeekdayMon => '周一';

  @override
  String get biliWeekdayTue => '周二';

  @override
  String get biliWeekdayWed => '周三';

  @override
  String get biliWeekdayThu => '周四';

  @override
  String get biliWeekdayFri => '周五';

  @override
  String get biliWeekdaySat => '周六';

  @override
  String get biliWeekdaySun => '周日';

  @override
  String get biliFollowed => '已追番';

  @override
  String get biliLinkUnrecognized => '无法识别该链接（支持 ss/ep/BV/av 号与 b23.tv 短链）';

  @override
  String get biliParseBangumiLink => '解析番剧链接';

  @override
  String get biliPasteAnimeLinkHint => '粘贴番剧/视频链接或 b23.tv 短链';

  @override
  String get biliSearchAnime => '搜索番剧';

  @override
  String get biliSearchAnimeHint => '输入关键词搜索番剧';

  @override
  String get biliNoAnimeFound => '没有找到相关番剧';

  @override
  String get biliSeasonDetail => '番剧详情';

  @override
  String get biliNoEpisodeSelection => '暂无选集';

  @override
  String get biliViewAll => '查看全部';

  @override
  String get biliSelectEpisode => '选集';

  @override
  String biliRating(String score) {
    return '评分 $score';
  }

  @override
  String biliCountHundredMillion(String value) {
    return '$value亿';
  }

  @override
  String biliCountTenThousand(String value) {
    return '$value万';
  }

  @override
  String get biliIntro => '简介';

  @override
  String get biliMultiSeason => '多季';

  @override
  String biliEpisodeNo(int number) {
    return '第 $number 话';
  }

  @override
  String get biliVideoFallbackTitle => 'B 站视频';

  @override
  String biliPlayFailed(String error) {
    return '播放失败：$error';
  }

  @override
  String get biliLevel => '等级';

  @override
  String get biliAssets => '资产';

  @override
  String get biliCoins => '硬币';

  @override
  String get biliCoinsDesc => '用于投币等操作';

  @override
  String get biliSignOut => '退出登录';

  @override
  String get biliMaxLevel => '已满级';

  @override
  String biliExpValue(int current, int next) {
    return '经验值 $current / $next';
  }

  @override
  String get biliSignOutConfirm => '确定退出哔哩哔哩账号吗？';

  @override
  String get biliSignOutAction => '退出';

  @override
  String get biliLoginQrLoading => '正在获取二维码...';

  @override
  String get biliLoginScanHint => '请使用哔哩哔哩客户端扫码';

  @override
  String get biliLoginQrFailed => '获取二维码失败，请重试';

  @override
  String get biliLoginQrRefreshing => '二维码已失效，正在刷新...';

  @override
  String get biliLoginScannedConfirm => '已扫码，请在手机上确认';

  @override
  String get biliLoginCredentialFailed => '登录凭证获取失败，请重试';

  @override
  String biliLoginSuccess(String nickname) {
    return '登录成功：$nickname';
  }

  @override
  String get biliLoginFailedRetry => '登录失败，请重试';

  @override
  String get biliQrSavedToGallery => '二维码已保存到相册';

  @override
  String get biliClientNotFound => '未检测到哔哩哔哩客户端';

  @override
  String get biliPasteCookieFirst => '请先粘贴 Cookie';

  @override
  String get biliCookieInvalid => '登录失败：Cookie 无效或已过期';

  @override
  String get biliCookieMissingSessdata => 'Cookie 缺少 SESSDATA，无法登录';

  @override
  String get biliLoginCredentialParseFailed => '登录凭证解析失败（缺少 SESSDATA）';

  @override
  String get biliLoginTitle => '哔哩哔哩登录';

  @override
  String get biliLoginQrTab => '扫码登录';

  @override
  String get biliLoginCookieTab => 'Cookie 登录';

  @override
  String biliLoginRemaining(int seconds) {
    return '剩余有效时间：$seconds 秒';
  }

  @override
  String get biliQrRefresh => '刷新二维码';

  @override
  String get biliSaveToGallery => '保存到相册';

  @override
  String get biliOpenApp => '打开哔哩哔哩';

  @override
  String get biliOpenAppDesc => '「打开哔哩哔哩」会在已安装的哔哩哔哩客户端中自动唤起扫码确认。';

  @override
  String get biliCookieLoginDesc => '从浏览器复制 Cookie 粘贴登录（扫码异常时的备用方式）';

  @override
  String get biliLoggingIn => '登录中...';

  @override
  String get biliCookiePrivacy => 'Cookie 仅本地加密保存，不会上传或记录日志。';

  @override
  String get downloadSetDirFirst => '请先设置下载目录';

  @override
  String get downloadDirGone => '下载目录不存在，请重新选择';

  @override
  String biliDanmakuTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个弹幕下载任务',
    );
    return '$_temp0';
  }

  @override
  String biliVideoTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个视频下载任务',
    );
    return '$_temp0';
  }

  @override
  String get biliPasteVideoLinkHint =>
      '粘贴 B 站视频/番剧链接（BV / av / ss / ep / b23.tv）';

  @override
  String get biliPasteThenParse => '粘贴链接后点「解析」';

  @override
  String get downloadNoDir => '未设置下载目录';

  @override
  String get downloadSetDir => '设置目录';

  @override
  String biliEpisodesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 集',
    );
    return '$_temp0';
  }

  @override
  String biliEpisodesSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 集',
    );
    return '已选 $selected / 共 $_temp0';
  }

  @override
  String biliDownloadDanmaku(int count) {
    return '下载弹幕（$count）';
  }

  @override
  String biliDownloadVideo(int count) {
    return '下载视频（$count）';
  }

  @override
  String get biliSyncDanmaku => '同步下载弹幕';

  @override
  String get subtitleSourceSection => '字幕来源';

  @override
  String get subtitleWyzieDesc => '经 sub.wyzie.io 搜索，需要 API 密钥';

  @override
  String get subtitleCustomDesc => '可添加多个接口，片名会发送到当前启用的接口';

  @override
  String get subtitleCustomEndpointSection => '已添加接口';

  @override
  String get subtitleCustomEndpointAdd => '添加接口';

  @override
  String get subtitleCustomEndpointEdit => '编辑接口';

  @override
  String get subtitleCustomEndpointDelete => '删除接口';

  @override
  String get subtitleCustomEndpointNameLabel => '接口名称';

  @override
  String get subtitleCustomEndpointNameHint => '例：我的接口';

  @override
  String get subtitleCustomEndpointDefaultName => '自定义接口';

  @override
  String get subtitleCustomEndpointEmpty => '还没有自定义接口';

  @override
  String get subtitleCustomEndpointEmptyHint => '点击右下角加号添加接口';

  @override
  String get subtitleWyzieParams => 'Wyzie 参数';

  @override
  String get subtitleWyzieApiKey => 'WYZIE API 密钥';

  @override
  String get subtitleWyzieSources => 'Wyzie 来源';

  @override
  String get subtitleLanguage => '字幕语言';

  @override
  String get subtitlePreferredFormat => '首选格式';

  @override
  String get subtitlePreferredEncoding => '首选编码';

  @override
  String get subtitleApiEndpoint => '接口地址';

  @override
  String get subtitleTesting => '正在测试…';

  @override
  String get subtitleTestNoResult => '连接成功，但没解析出字幕';

  @override
  String subtitleTestOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连接成功，解析出 $count 条字幕',
    );
    return '$_temp0';
  }

  @override
  String subtitleTestFailed(String error) {
    return '测试失败：$error';
  }

  @override
  String get subtitleAllSources => '全部来源';

  @override
  String get subtitleAllLanguages => '全部语言';

  @override
  String get subtitleAllFormats => '全部格式';

  @override
  String get subtitleAllEncodings => '全部编码';

  @override
  String get subtitlePasteKeyHint => '粘贴密钥（wyzie-…）';

  @override
  String get subtitleHowToGetKey => '如何获取密钥';

  @override
  String subtitleKeyType(String type) {
    return '密钥类型：$type';
  }

  @override
  String get subtitleKeyInvalid => '密钥无效';

  @override
  String get subtitleFreeSource => '免费来源';

  @override
  String get subtitlePaidSource => '付费来源';

  @override
  String subtitlePlaceholderHelp(String placeholder) {
    return '用 $placeholder 占位片名；没有占位符时片名会拼到末尾。';
  }

  @override
  String get subtitleHowToCustomEndpoint => '如何自定义接口地址';

  @override
  String get subtitleTestNameHint => '填一个片名（如 你的名字）';

  @override
  String get subtitleTestNameDesc => '用这个片名请求一次，看能否解析出字幕。';

  @override
  String subtitleTestActiveEndpoint(String name) {
    return '当前启用的接口：$name';
  }

  @override
  String get subtitleSetWyzieKeyFirst => '请先设置 WYZIE API 密钥';

  @override
  String get subtitleSetCustomUrlFirst => '请先启用一个自定义字幕接口';

  @override
  String subtitleDownloadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已下载 $count 个字幕',
    );
    return '$_temp0';
  }

  @override
  String subtitleDownloadResult(int ok, int fail) {
    return '下载完成：成功 $ok，失败 $fail';
  }

  @override
  String get subtitleSearchHint => '输入影视名称或 IMDB / TMDB ID';

  @override
  String get subtitleBackToSettings => '返回设置';

  @override
  String get subtitleNoResultHint => '未找到字幕，请换个关键词或调整字幕设置';

  @override
  String get subtitleDownloadSettings => '字幕下载设置';

  @override
  String get subtitleCurrentSource => '当前来源';

  @override
  String get subtitleSearchHintShort => '输入关键词后点「确定」搜索字幕';

  @override
  String subtitleResultHeader(String query, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条',
    );
    return '$query · $_temp0';
  }

  @override
  String get subtitleSearchAgain => '重新搜索';

  @override
  String subtitleSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 条',
    );
    return '已选 $selected / $_temp0';
  }

  @override
  String get subtitleUnknownSource => '未知来源';

  @override
  String get subtitleDownloadingNow => '下载中…';

  @override
  String subtitleDownloadButton(int count) {
    return '下载字幕（$count）';
  }

  @override
  String get mediaInfoItem => '媒体信息';

  @override
  String get mediaInfoCopied => '媒体信息已复制';

  @override
  String mediaInfoTitleWithName(String title) {
    return '媒体信息 - $title';
  }

  @override
  String get mediaInfoGeneralHeader => '【通用信息】';

  @override
  String get mediaInfoVideoStreams => '视频流';

  @override
  String get mediaInfoAudioStreams => '音频流';

  @override
  String get mediaInfoSubtitleStreams => '字幕流';

  @override
  String get mediaInfoFetchFailed => '媒体信息获取失败';

  @override
  String get mediaInfoGeneral => '通用信息';

  @override
  String get mediaInfoFormat => '格式';

  @override
  String get mediaInfoFormatVersion => '格式版本';

  @override
  String get mediaInfoFileSize => '文件大小';

  @override
  String get mediaInfoOverallBitrate => '总比特率';

  @override
  String get mediaInfoEncodedDate => '编码日期';

  @override
  String get mediaInfoWritingApp => '编码应用';

  @override
  String get mediaInfoWritingLibrary => '编码库';

  @override
  String mediaInfoVideoStreamNo(int index) {
    return '视频流 #$index';
  }

  @override
  String mediaInfoAudioStreamNo(int index) {
    return '音频流 #$index';
  }

  @override
  String mediaInfoSubtitleStreamNo(int index) {
    return '字幕流 #$index';
  }

  @override
  String get mediaInfoNoInfo => '未获取到媒体信息';

  @override
  String get mediaInfoCodec => '编码';

  @override
  String get mediaInfoProfile => '配置';

  @override
  String get mediaInfoCodecId => '编码ID';

  @override
  String get mediaInfoWidth => '宽';

  @override
  String get mediaInfoHeight => '高';

  @override
  String get mediaInfoAspectRatio => '宽高比';

  @override
  String get mediaInfoFrameRateMode => '帧率模式';

  @override
  String get mediaInfoBitrate => '比特率';

  @override
  String get mediaInfoBitDepth => '位深度';

  @override
  String get mediaInfoColorSpace => '色彩空间';

  @override
  String get mediaInfoChromaSubsampling => '色度子采样';

  @override
  String get mediaInfoHdrFormat => 'HDR格式';

  @override
  String get mediaInfoChannels => '声道';

  @override
  String get mediaInfoStreamSize => '流大小';

  @override
  String get mediaInfoStream => '流';

  @override
  String get networkStorageTitle => '网络存储';

  @override
  String get networkHostInputRequired => '请先填写主机地址';

  @override
  String get networkPortInvalid => '端口需为 1-65535';

  @override
  String networkDefaultPortWithSynology(String port) {
    return '默认 $port（群晖 5005/5006）';
  }

  @override
  String networkDefaultPort(String port) {
    return '默认 $port';
  }

  @override
  String get networkEditAccount => '编辑账户';

  @override
  String get networkAddAccount => '添加账户';

  @override
  String get networkDisplayName => '显示名称';

  @override
  String get networkDisplayNameHint => '例如：家庭 NAS';

  @override
  String get networkNameRequired => '请输入名称';

  @override
  String get networkProtocolLabel => '协议';

  @override
  String get networkHostLabel => '主机地址';

  @override
  String get networkHostHint => 'IP 或域名';

  @override
  String get networkHostRequiredInput => '请输入主机地址';

  @override
  String get networkPortLabel => '端口';

  @override
  String get networkPathDefaultHint => '默认为 /';

  @override
  String get networkAnonymous => '匿名登录';

  @override
  String get networkAnonymousDesc => 'FTP / SMB 匿名访问时开启';

  @override
  String get networkUseHttps => '使用 HTTPS';

  @override
  String get networkUseHttpsDesc => '启用后使用加密连接（默认端口 443）';

  @override
  String get networkUsername => '账号';

  @override
  String get networkPassword => '密码';

  @override
  String get networkHidePassword => '隐藏密码';

  @override
  String get networkShowPassword => '显示密码';

  @override
  String networkSortByBoth(String field, String order) {
    return '按$field$order';
  }

  @override
  String get networkSearchCurrentDir => '搜索本目录';

  @override
  String get networkRefreshCurrentDir => '刷新本目录';

  @override
  String get networkBackToRoot => '回到共享根目录';

  @override
  String get networkShowHiddenFiles => '显示隐藏文件';

  @override
  String get networkNoMatchingFiles => '没有匹配的文件';

  @override
  String get networkDirEmpty => '该目录为空';

  @override
  String get networkOnlyHiddenFiles => '本目录只有隐藏文件';

  @override
  String get networkBackUp => '返回上一级';

  @override
  String get networkModifiedTime => '修改时间';

  @override
  String get networkServerNotProvided => '服务器未提供';

  @override
  String get networkLocation => '位置';

  @override
  String get networkConnectionLabel => '连接';

  @override
  String get networkDeleteAccount => '删除账户';

  @override
  String get networkNoAccounts => '还没有网络存储账户';

  @override
  String get networkNoAccountsHint => '点击右下角 + 添加 WebDAV / SMB / FTP 账户';

  @override
  String get homeSearchVideos => '搜索视频';

  @override
  String get homeSearchFoldersAndVideos => '搜索文件夹与视频';

  @override
  String get homeSortAndFields => '排序与字段';

  @override
  String get homeSortAndView => '排序与视图';

  @override
  String get homeNoVideosInFolder => '该文件夹没有视频';

  @override
  String get homeNoMatchingVideos => '没有匹配的视频';

  @override
  String get homeNoMatchingContent => '没有匹配的内容';

  @override
  String get homeNoMatchingFolders => '没有匹配的文件夹';

  @override
  String get homeRecentPlayed => '最近播放';

  @override
  String get homeOpenLink => '打开链接';

  @override
  String homeFileGone(String title) {
    return '文件不存在或已被移动：$title';
  }

  @override
  String get homePermissionHintInSettings => '请在系统设置中手动开启存储权限';

  @override
  String get homePermissionDeniedDetail => '存储权限已被拒绝，需要到系统设置里手动开启';

  @override
  String get homePermissionNeeded => '需要授予存储权限才能扫描视频';

  @override
  String get homeOpenSettings => '去系统设置开启';

  @override
  String get homeGrantPermission => '授予权限';

  @override
  String get homeNoVideosFound => '没有找到视频';

  @override
  String get homeRescan => '重新扫描';

  @override
  String get homeRecheckPermission => '我已开启，重新检查';

  @override
  String get openLinkClipboardEmpty => '剪贴板为空';

  @override
  String get openLinkInvalid => '链接无效，支持 http/https/rtmp/rtsp 等流媒体协议';

  @override
  String get openLinkHint => '输入视频直链，将在线播放';

  @override
  String get downloadClearFinished => '清除已完成';

  @override
  String get downloadClearFinishedDesc => '只清除已完成和失败的下载记录，不会删除已下载的文件。';

  @override
  String get downloadNoTasks => '暂无下载任务';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get downloadStatusCompleted => '完成';

  @override
  String get downloadStatusFailed => '失败';

  @override
  String get downloadStatusMerging => '合并';

  @override
  String get downloadStatusDownloading => '下载中';

  @override
  String get downloadStatusPending => '等待';

  @override
  String get downloadMergingCannotPause => '合并中，无法暂停';

  @override
  String castSearchStartFailed(String error) {
    return '投屏搜索启动失败：$error';
  }

  @override
  String castConnected(String device) {
    return '已投屏到 $device';
  }

  @override
  String castFailed(String error) {
    return '投屏失败：$error';
  }

  @override
  String get castSearching => '正在搜索投屏设备…';

  @override
  String get castNoDevicesFound => '未发现可投屏设备，请确认手机与电视连接同一 WiFi 后重试。';

  @override
  String get colorEditorCustom => '自定义调色';

  @override
  String get colorEditorCollapseCustom => '收起自定义调色';

  @override
  String get directoryPickerUnreadable => '目录不可读或不存在';

  @override
  String get directoryPickerTitle => '选择下载目录';

  @override
  String get directoryPickerUp => '上级目录';

  @override
  String get directoryPickerSelectThis => '选择此目录';

  @override
  String get directoryPickerEmpty => '该目录下没有子目录';

  @override
  String get fileOpPin => '固定';

  @override
  String get fileOpUnpin => '取消固定';

  @override
  String get fileOpMultiSelect => '多选';

  @override
  String get fileOpNewName => '新名称';

  @override
  String get fileOpNameHint => '扩展名之前的名称';

  @override
  String fileOpLockedExt(String ext) {
    return '扩展名固定为 $ext，不可修改';
  }

  @override
  String get fileOpDeleteFolderVideosOnly => '仅删除该文件夹内的视频文件，其它文件不会被删除。';

  @override
  String fileOpDeleteSelectedVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '确定删除选中的 $count 个视频吗？',
    );
    return '$_temp0';
  }

  @override
  String fileOpDeleteSelectedMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将删除选中的 $count 项：文件夹只删除里面的视频文件，其它文件不会被删除。',
    );
    return '$_temp0';
  }

  @override
  String get fileOpDeleteAllFiles => '删除所有文件';

  @override
  String get fileOpPreparing => '准备中…';

  @override
  String fileOpProgressItem(int current, int total) {
    return '第 $current/$total 项';
  }

  @override
  String fileOpProgressItems(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '$done / $_temp0';
  }

  @override
  String get fileOpProcessing => '处理中…';

  @override
  String fileOpBytesProgress(String done, String total, String percent) {
    return '$done / $total（$percent%）';
  }

  @override
  String get fileSelectionExit => '退出多选';

  @override
  String fileSelectionSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get fileSelectionOps => '文件操作';

  @override
  String get fileSelectionInvert => '反选';

  @override
  String get folderTransferMoving => '正在移动…';

  @override
  String get folderTransferCopying => '正在复制…';

  @override
  String get folderActionCancelled => '已取消';

  @override
  String folderMovedTo(String title, String dest) {
    return '已移动「$title」到 $dest';
  }

  @override
  String folderCopiedTo(String title, String dest) {
    return '已复制「$title」到 $dest';
  }

  @override
  String folderActionMovedProgressFailed(int done, int total, String failures) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已移动 $done/$_temp0，失败：$failures';
  }

  @override
  String folderActionCopiedProgressFailed(
    int done,
    int total,
    String failures,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已复制 $done/$_temp0，失败：$failures';
  }

  @override
  String folderActionDeletedProgressFailed(
    int done,
    int total,
    String failures,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已删除 $done/$_temp0，失败：$failures';
  }

  @override
  String folderActionMovedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已移动 $done/$_temp0，失败：$failures 等 $count 项';
  }

  @override
  String folderActionCopiedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已复制 $done/$_temp0，失败：$failures 等 $count 项';
  }

  @override
  String folderActionDeletedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 项',
    );
    return '已删除 $done/$_temp0，失败：$failures 等 $count 项';
  }

  @override
  String folderActionCancelledThenMoved(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 项',
    );
    return '已取消（已移动 $_temp0）';
  }

  @override
  String folderActionCancelledThenCopied(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 项',
    );
    return '已取消（已复制 $_temp0）';
  }

  @override
  String folderActionMovedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 项',
    );
    return '已移动 $_temp0到 $dest';
  }

  @override
  String folderActionCopiedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 项',
    );
    return '已复制 $_temp0到 $dest';
  }

  @override
  String get folderNameUnchanged => '名称没有变化';

  @override
  String folderRenamedTo(String newName) {
    return '已重命名为 $newName';
  }

  @override
  String folderDeletedOne(String title) {
    return '已删除「$title」';
  }

  @override
  String folderDeletedCount(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 项',
    );
    return '已删除 $_temp0';
  }

  @override
  String folderVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个视频',
    );
    return '$_temp0';
  }

  @override
  String get optionsSheetFolderSort => '文件夹排序方式';

  @override
  String get optionsSheetFolderSortDir => '文件夹排序方向';

  @override
  String get optionsSheetFolderFields => '文件夹显示字段';

  @override
  String get optionsSheetVideoSort => '视频排序方式';

  @override
  String get optionsSheetVideoSortDir => '视频排序方向';

  @override
  String get optionsSheetVideoFields => '视频显示字段';

  @override
  String get optionsSheetViewMode => '显示模式';

  @override
  String get updatePrimarySource => '主下载站';

  @override
  String get updateBackupSource => '备用下载站';

  @override
  String updateLinkPending(String label) {
    return '$label链接待接入';
  }

  @override
  String updateOpenLinkFailed(String label) {
    return '无法打开$label链接';
  }

  @override
  String updateNewVersion(String version) {
    return '发现新版本 $version';
  }

  @override
  String get updateIgnore => '忽略';

  @override
  String get updateLater => '稍后提醒';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateChooseMethod => '选择下载方式';

  @override
  String get updatePending => '待接入';

  @override
  String get updateChooseAsset => '选择安装包';

  @override
  String get updateAssetArm64 => '64 位';

  @override
  String get updateAssetArm64Hint => 'arm64-v8a · 绝大多数手机';

  @override
  String get updateAssetArmv7 => '32 位';

  @override
  String get updateAssetArmv7Hint => 'armeabi-v7a · 老手机 / 电视盒子';

  @override
  String get updateAssetX86 => '模拟器';

  @override
  String get updateAssetX86Hint => 'x86_64 · 模拟器 / Windows 子系统';

  @override
  String get updateAssetRecommended => '推荐';

  @override
  String get updateAssetUnavailable => '本版本未提供';

  @override
  String get updateOtherWays => '其他下载方式';

  @override
  String get updateChannelTitle => '选择下载方式';

  @override
  String get updateChannelMirror => '镜像加速下载';

  @override
  String get updateChannelMirrorHint => '经加速站下载，国内可直接打开';

  @override
  String get updateChannelDirect => '直连 GitHub';

  @override
  String get updateChannelDirectHint => '需自备网络环境，国内可能打不开';

  @override
  String get updateChannelCustom => '自定义加速网址';

  @override
  String get updateChannelCustomHint => '填加速站地址，或含 url 占位符时按模板替换';

  @override
  String get updateChannelInvalid => '请输入以 http:// 或 https:// 开头的地址';

  @override
  String get updateChannelRemember => '记住我的选择';

  @override
  String get updateChannelConfirm => '下载';

  @override
  String get updateChannelSettings => '下载方式设置';

  @override
  String get updateBrowserTip => '将用浏览器下载，部分浏览器可能拦截安装包';

  @override
  String get updateInstallPackage => '安装包';

  @override
  String get settingsVault => '安全文件夹';

  @override
  String get settingsVaultDesc => '用密码锁住不想被看到的视频';

  @override
  String get vaultTitle => '安全文件夹';

  @override
  String get vaultUnlockTitle => '输入密码';

  @override
  String get vaultUnlockDesc => '输入 4 位密码进入安全文件夹。';

  @override
  String get vaultSetupTitle => '设置密码';

  @override
  String get vaultSetupDesc => '设置 4 位数字密码，之后每次进入都要输入它。';

  @override
  String get vaultNewPinTitle => '设置新密码';

  @override
  String get vaultNewPinDesc => '重新设置一个 4 位数字密码。';

  @override
  String get vaultConfirmTitle => '再输一次';

  @override
  String get vaultConfirmDesc => '确认刚才输入的密码。';

  @override
  String get vaultQuestionTitle => '设置安全问题';

  @override
  String get vaultQuestionDesc => '忘记密码时用它找回，答案不区分大小写。';

  @override
  String get vaultAnswerTitle => '回答问题';

  @override
  String get vaultAnswerDesc => '答对即可重设密码，答案不区分大小写。';

  @override
  String get vaultPinWrong => '密码错误';

  @override
  String get vaultPinMismatch => '两次输入的密码不一致';

  @override
  String get vaultPinChanged => '密码已修改，请用新密码进入';

  @override
  String vaultLocked(int seconds) {
    return '错误次数过多，请 $seconds 秒后再试';
  }

  @override
  String get vaultForgot => '忘记密码';

  @override
  String get vaultQuestionField => '安全问题';

  @override
  String get vaultQuestionHint => '例如：我的第一辆自行车是什么颜色';

  @override
  String get vaultAnswerField => '答案';

  @override
  String get vaultSetupWarning => '注意：这些文件在 App 私有目录里，卸载 App 会一并删除，也不参与系统备份。';

  @override
  String get vaultSave => '保存并进入';

  @override
  String get vaultFillAll => '请把问题和答案都填上';

  @override
  String get vaultAnswerWrong => '答案不对';

  @override
  String vaultYourQuestion(String question) {
    return '问题：$question';
  }

  @override
  String get vaultNoQuestion => '这个保险箱没有设置安全问题，只能清空 App 数据重来（文件会一起删除）。';

  @override
  String get vaultConfirmAction => '确定';

  @override
  String get vaultMore => '更多';

  @override
  String get vaultChangePin => '修改密码';

  @override
  String get vaultChangeQuestion => '修改安全问题';

  @override
  String get vaultNewPinLabel => '新密码';

  @override
  String get vaultConfirmPinLabel => '确认新密码';

  @override
  String get vaultPinLengthError => '密码必须是 4 位数字';

  @override
  String get vaultQuestionChanged => '安全问题和答案已更新';

  @override
  String get vaultReset => '重置安全文件夹';

  @override
  String get vaultResetConfirmTitle => '重置安全文件夹？';

  @override
  String get vaultResetConfirmBody =>
      '此操作会清除安全文件夹的密码，并销毁其中的所有文件（包括视频和文件夹），且无法恢复。';

  @override
  String get vaultResetDone => '安全文件夹已重置';

  @override
  String get vaultResetFailed => '重置失败，还有文件没删掉';

  @override
  String get vaultPinHint => '4 位数字密码';

  @override
  String get vaultFolderEmpty => '这个文件夹里没有视频';

  @override
  String get vaultFolder => '文件夹';

  @override
  String get vaultFileMissing => '文件不见了，可能已被还原或删除';

  @override
  String get vaultEmpty => '保险箱还是空的';

  @override
  String get vaultEmptyHint => '在首页或文件夹页长按视频/文件夹，选「移入安全文件夹」。';

  @override
  String get vaultSelectAll => '全选';

  @override
  String vaultSelectionCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get vaultRestore => '还原';

  @override
  String get vaultRestoring => '正在还原…';

  @override
  String get vaultRestoreConfirmTitle => '还原到原位置？';

  @override
  String get vaultRestoreConfirmBody => '文件会搬回原来的文件夹；原文件夹不在了就放到「下载」目录。';

  @override
  String vaultRestored(int count) {
    return '已还原 $count 项';
  }

  @override
  String vaultRestoredPartial(int done, int failed) {
    return '已还原 $done 项，$failed 项失败';
  }

  @override
  String get vaultDeleteForever => '永久删除';

  @override
  String get vaultDeleteConfirmTitle => '永久删除？';

  @override
  String get vaultDeleteConfirmBody => '这些文件会被彻底删除，无法恢复。';

  @override
  String vaultDeleted(int count) {
    return '已删除 $count 项';
  }

  @override
  String vaultDeleteFailed(String reason) {
    return '删除失败：$reason';
  }

  @override
  String get fileOpMoveToVault => '移入安全文件夹';

  @override
  String get vaultMoving => '正在移入安全文件夹…';

  @override
  String vaultMoved(int count) {
    return '已移入 $count 项';
  }

  @override
  String vaultMovedPartial(int done, int total, String reason) {
    return '已移入 $done/$total 项；失败：$reason';
  }

  @override
  String get vaultNeedPinTitle => '先设置密码';

  @override
  String get vaultNeedPinBody => '移入安全文件夹前需要先设置一个 4 位密码。';

  @override
  String get vaultGoSetup => '去设置';

  @override
  String get vaultMoveIn => '移入';

  @override
  String get vaultMoveInConfirmTitle => '移入安全文件夹？';

  @override
  String get vaultMoveInConfirmBody =>
      '文件会从原位置搬进 App 私有目录，只有输密码才能看到。卸载 App 会一起删除这些文件。';

  @override
  String get videoCardWatched => '已看完';

  @override
  String get videoCardUnwatched => '未观看';

  @override
  String get biliCoverUnavailable => '哔哩封面不可用（缓存未命中且下载失败）';

  @override
  String errorNetworkRequestFailed(String error) {
    return '网络请求失败: $error';
  }

  @override
  String errorHttpRequestFailed(String status) {
    return '请求失败（HTTP $status）';
  }

  @override
  String errorHttpSearchFailed(String status) {
    return '搜索失败（HTTP $status）';
  }

  @override
  String errorHttpDownloadFailed(String status) {
    return '下载失败（HTTP $status）';
  }

  @override
  String get errorResponseNotJson => '响应不是 JSON 对象';

  @override
  String errorResponseParseFailed(String error) {
    return '响应解析失败：$error';
  }

  @override
  String errorResponseDecodeFailed(String error) {
    return '响应解码失败：$error';
  }

  @override
  String errorDownloadFailed(String error) {
    return '下载失败: $error';
  }

  @override
  String errorDownloadTooLarge(String received) {
    return '下载失败：文件过大（$received 字节）';
  }

  @override
  String errorResponseTooLarge(String received, String max) {
    return '响应异常（已读 $received 字节，超过 $max 上限）';
  }

  @override
  String errorResponseTooLargeAborted(String received) {
    return '响应过大（$received 字节），已放弃解析';
  }

  @override
  String get errorServerReturned => '服务器返回错误';

  @override
  String errorServerReturnedCode(String code) {
    return '服务器返回错误（code=$code）';
  }

  @override
  String get errorUnknown => '未知错误';

  @override
  String get errorNetworkConnectionMissing => '网络连接不存在';

  @override
  String get biliWbiKeyMissingPlay => '未获取到 WBI 密钥，无法解析播放地址';

  @override
  String get biliWbiKeyMissingSearch => '未获取到 WBI 密钥，无法搜索';

  @override
  String get biliRiskControlTriggered => '触发风控验证（v_voucher），请稍后重试或切换网络';

  @override
  String get biliVideoNotFound => '视频不存在或无权访问';

  @override
  String get biliVideoNoAccess => '无权访问，可能需要登录或大会员';

  @override
  String get biliVideoVipRequired => '需要大会员权限';

  @override
  String get biliVideoRiskControlFailed => '风控验证失败，请稍后重试';

  @override
  String get biliVideoExclusive => '专属视频，需开通相应权限';

  @override
  String get biliDownloadLinkUnrecognized =>
      '无法识别 B 站链接（支持 BV / av / ss / ep / 合集链接 / b23.tv 短链）';

  @override
  String get biliDownloadNoVideoParts => '未解析到视频分 P';

  @override
  String get biliDownloadBangumiNoEpisodes => '该番剧没有可下载的集数';

  @override
  String get biliDownloadCollectionNoVideos => '该合集没有可下载的视频';

  @override
  String get biliDownloadCollectionEmpty => '该合集暂无内容';

  @override
  String get biliDownloadNoDanmaku => '该集没有弹幕';

  @override
  String get biliDownloadNoVideoStream => '未获取到视频流';

  @override
  String get biliDownloadMergeFailed => '音视频合并失败';

  @override
  String get biliDownloadNetworkFailed => '网络请求失败';

  @override
  String get biliDownloadWriteFailed => '写入文件失败（磁盘空间或权限）';

  @override
  String biliDownloadWriteFailedDetail(String error) {
    return '写入文件失败（磁盘空间或权限）：$error';
  }

  @override
  String get wyzieSearchNoSubtitles => '搜索失败（HTTP 400）';

  @override
  String get wyzieNoMatch => '未找到匹配的影视，请换个关键词';

  @override
  String get customSubtitleUrlInvalid => '自定义字幕地址无效（需要 http/https 地址）';

  @override
  String customSubtitleResponseUnparsable(String message) {
    return '无法解析该地址的响应：$message';
  }

  @override
  String get customSubtitleResponseNotJson => '响应不是合法 JSON';

  @override
  String get customSubtitleResponseNoList => '响应里找不到字幕列表';

  @override
  String dandanServerUrlInvalid(String url) {
    return '服务器地址无效（需以 http/https 开头）: $url';
  }

  @override
  String get networkConnectTimeout => '连接超时：服务器无响应，请检查地址与端口';

  @override
  String ftpRefusedConnection(String code) {
    return 'FTP 服务器拒绝连接（代码 $code）';
  }

  @override
  String get ftpResumeUnsupported => 'FTP 服务器不支持断点续传（REST）';

  @override
  String ftpTransferRejected(String code) {
    return 'FTP 服务器拒绝文件传输（代码 $code）';
  }

  @override
  String ftpRootUnavailable(String code) {
    return 'FTP 根目录不可用（代码 $code）';
  }

  @override
  String get ftpLoginFailed => 'FTP 登录失败，请检查账号密码';

  @override
  String get ftpBinaryModeRejected => 'FTP 服务器拒绝二进制模式';

  @override
  String ftpListFailed(String code) {
    return 'FTP 目录列表失败（代码 $code）';
  }

  @override
  String get ftpConnectionClosed => 'FTP 连接被服务器关闭';

  @override
  String get ftpUnexpectedResponse => 'FTP 服务器返回异常响应';

  @override
  String get ftpConnectionInterrupted => 'FTP 连接中断';

  @override
  String get ftpPassiveUnsupported => 'FTP 服务器不支持被动模式';

  @override
  String get ftpPassiveParseFailed => 'FTP 被动模式响应无法解析';

  @override
  String get webdavNotAFile => '文件不存在或不是文件';

  @override
  String get webdavTargetIsDirectory => '目标是一个目录';

  @override
  String get webdavRangeIgnored => '服务器忽略了分段请求，无法精确跳转';

  @override
  String webdavRangeFailed(String status) {
    return '分段请求失败（HTTP $status）';
  }

  @override
  String get webdavRangeStartMismatch => '服务器返回的分段起点与请求不一致';

  @override
  String webdavDownloadFailedAuth(String status) {
    return '下载失败（HTTP $status，认证失败）';
  }

  @override
  String webdavDirectoryTooLarge(String mb) {
    return '目录过大：响应超过 ${mb}MB';
  }

  @override
  String webdavRequestFailed(String status) {
    return 'WebDAV 请求失败（HTTP $status）';
  }

  @override
  String webdavRequestFailedAuth(String status) {
    return 'WebDAV 请求失败（HTTP $status，认证失败）';
  }

  @override
  String get smbNotConnected => 'SMB 尚未连接';

  @override
  String get smbAuthFailed => '用户名或密码错误';

  @override
  String get smbAccessDenied => '拒绝访问（权限不足）';

  @override
  String get smbPathNotFound => '路径不存在';

  @override
  String get smbRequestFailed => 'SMB 请求失败';

  @override
  String get netPathScheme => '网络路径不能包含 URI scheme';

  @override
  String get netPathTooLong => '网络路径过长';

  @override
  String get netPathTooManySegments => '网络路径段数过多';

  @override
  String get netPathSegmentEmpty => '路径段不能为空';

  @override
  String get netPathSegmentTooLong => '路径段过长';

  @override
  String get netPathDotSegment => '网络路径不能包含 . 或 ..';

  @override
  String get netPathSegmentSeparator => '路径段不能包含分隔符';

  @override
  String get netPathSegmentControlChar => '路径段不能包含控制字符';

  @override
  String get fileOpSourceMissing => '源文件不存在或已被移动';

  @override
  String fileOpWriteFailed(String name, String error) {
    return '写入失败：$name（$error）';
  }

  @override
  String get fileOpCopiedButDeleteFailed => '已复制到目标位置，但删除原文件失败，请手动清理';

  @override
  String fileOpRenameTempFailed(String error) {
    return '重命名临时文件失败：$error';
  }

  @override
  String get fileOpTargetExists => '同目录下已存在同名文件或文件夹';

  @override
  String fileOpRenameFailed(String error) {
    return '重命名失败：$error';
  }

  @override
  String get fileOpFileMissing => '文件不存在或已被删除';

  @override
  String fileOpDeleteFailed(String error) {
    return '删除失败：$error';
  }

  @override
  String get fileOpFolderMissing => '文件夹不存在或已被删除';

  @override
  String get fileOpNoVideosInFolder => '该文件夹内没有可删除的视频文件';

  @override
  String get fileOpSelectTargetFolder => '请选择目标文件夹';

  @override
  String get fileOpTargetUnreadable => '目标文件夹不存在或不可读';

  @override
  String get fileOpAlreadyInFolder => '该文件夹已经在这个目录里了';

  @override
  String get fileOpAlreadyInFolderVideo => '该视频已经在这个目录里了';

  @override
  String get fileOpIntoItself => '不能把文件夹复制或移动到它自己的子目录里';

  @override
  String get fileOpNameEmpty => '名称不能为空';

  @override
  String get fileOpNameInvalid => '名称不合法';

  @override
  String get fileOpNameHasSeparator => '名称不能包含路径分隔符';

  @override
  String get fileOpNameIllegalChars => '名称不能包含 \\ / : * ? \" < > | 等字符';

  @override
  String get fileOpNameEmptyBeforeExt => '请输入扩展名之前的名称';

  @override
  String get commonGotIt => '知道了';

  @override
  String get commonErrorsSeparator => '；';

  @override
  String get playerEqualizerPresetFlat => '平直';

  @override
  String get playerEqualizerPresetDialogue => '对白增强';

  @override
  String get playerEqualizerPresetCinema => '电影';

  @override
  String get playerEqualizerPresetBass => '低音震撼';

  @override
  String get playerEqualizerPresetTreble => '高音清晰';

  @override
  String get playerEqualizerPresetNight => '柔和夜间';

  @override
  String get biliVipNormal => '普通会员';

  @override
  String get biliVipAnnual => '年度大会员';

  @override
  String get biliVipMember => '大会员';

  @override
  String biliPlaylistEpisode(String index) {
    return '第 $index 集';
  }

  @override
  String get subtitleUnknownName => '未知字幕';

  @override
  String get subtitleUnknownLanguage => '未知语言';

  @override
  String get danmakuServerDefaultName => '弹弹Play（默认）';

  @override
  String get danmakuServerAutoMatchBlocked => '请先停用弹弹Play 服务器';

  @override
  String danmakuServerAutoMatchBlockedDetail(String name) {
    return '已启用「$name」服务器时不可开启「切集自动匹配弹幕」，如需使用请先停用该服务器';
  }

  @override
  String get danmakuMergePickLocal => '本地选取';

  @override
  String get danmakuMergePickCache => '缓存选取';

  @override
  String get danmakuMergeOutputDir => '输出目录';

  @override
  String danmakuMergeSelectedTitle(int count) {
    return '待合并文件（$count）';
  }

  @override
  String get danmakuMergeClear => '清空';

  @override
  String get danmakuMergeFileStatsLoading => '读取中…';

  @override
  String get danmakuMergeFileUnreadable => '无法读取';

  @override
  String danmakuMergeFileCount(int count) {
    return '$count 条';
  }

  @override
  String danmakuMergeFileLast(String last) {
    return '最晚弹幕 $last';
  }

  @override
  String get danmakuMergePreviewTitle => '弹幕预览';

  @override
  String get danmakuMergePreviewLoading => '正在读取弹幕…';

  @override
  String get danmakuMergePreviewEmpty => '没有可预览的弹幕';

  @override
  String get danmakuMergePreviewStatCount => '总条数';

  @override
  String get danmakuMergePreviewStatFirst => '最早';

  @override
  String get danmakuMergePreviewStatLast => '最晚';

  @override
  String get danmakuMergePreviewSearchHint => '搜索弹幕内容';

  @override
  String get danmakuMergePreviewNoMatch => '没有匹配的弹幕';

  @override
  String get danmakuMergePreviewSortAsc => '时间升序';

  @override
  String get danmakuMergePreviewSortDesc => '时间降序';

  @override
  String get danmakuMergePreviewJumpTime => '时间跳转';

  @override
  String danmakuMergePreviewFromTime(String time) {
    return '从 $time 开始';
  }

  @override
  String get danmakuMergePreviewClearTime => '清除时间过滤';

  @override
  String get danmakuMergePreviewBackTop => '返回顶部';

  @override
  String get danmakuMergeJumpTimeTitle => '按时间跳转';

  @override
  String get danmakuMergeJumpTimeHour => '时';

  @override
  String get danmakuMergeJumpTimeMinute => '分';

  @override
  String get danmakuMergeJumpTimeSecond => '秒';

  @override
  String get danmakuMergeJumpTimeInvalid => '请输入有效的时、分、秒';

  @override
  String get danmakuMergeJumpTimeNone => '该时间之后没有弹幕';

  @override
  String get danmakuMergeEmpty => '还没有添加弹幕文件';

  @override
  String get danmakuMergeNeedTwo => '至少选择两个 XML 弹幕文件';

  @override
  String get danmakuMergeAction => '合并并输出';

  @override
  String get danmakuMergeGuide => '查看使用教程';

  @override
  String get danmakuMergeGuidePending => '使用教程地址待接入';

  @override
  String get danmakuMergeNameTitle => '输出文件名';

  @override
  String get danmakuMergeNameLabel => '文件名';

  @override
  String get danmakuMergeNameInvalid => '文件名不能为空，也不能包含路径分隔符';

  @override
  String get danmakuMergeMerging => '正在合并...';

  @override
  String get danmakuMergeRemove => '移除';

  @override
  String get danmakuMergeSourceLocal => '本地文件';

  @override
  String get danmakuMergeSourceNetwork => '网络缓存';

  @override
  String get danmakuMergeSourceBilibili => 'B 站缓存';

  @override
  String get danmakuMergeDoneTitle => '合并完成';

  @override
  String danmakuMergeDoneCount(int count) {
    return '共合并 $count 条弹幕';
  }

  @override
  String danmakuMergeFailedWith(String error) {
    return '合并失败：$error';
  }

  @override
  String danmakuMergeInvalidFile(String name) {
    return '弹幕文件「$name」无法读取或没有可用的弹幕';
  }

  @override
  String get danmakuMergeLocalTitle => '选择本地弹幕';

  @override
  String get danmakuMergeLocalEmpty => '当前目录没有 XML 弹幕文件';

  @override
  String danmakuMergeAddSelected(int count) {
    return '添加（$count）';
  }

  @override
  String get danmakuMergeCacheTitle => '选择已缓存弹幕';

  @override
  String get danmakuMergeCacheLoading => '正在查找已缓存的弹幕…';

  @override
  String get danmakuMergeCacheEmpty => '还没有已缓存的弹幕';

  @override
  String get danmakuMergeCacheEmptyHint => '使用自动匹配或网络弹幕搜索后，弹幕会缓存到这里';

  @override
  String get danmakuSearchNoResult => '未找到相关番剧，请尝试其他关键词';

  @override
  String danmakuSearchFailed(String errors) {
    return '搜索失败：$errors';
  }

  @override
  String get danmakuOffsetNone => '无偏移';

  @override
  String danmakuOffsetDelay(String time) {
    return '延后 $time';
  }

  @override
  String danmakuOffsetAdvance(String time) {
    return '提前 $time';
  }

  @override
  String get playerAudioFallbackNoTrack => '当前音轨无法播放，且没有其它可切换的音轨';

  @override
  String playerAudioFallbackSwitched(String name) {
    return '当前音轨无法播放，已自动切换到「$name」';
  }

  @override
  String playerPlaybackFailed(String error) {
    return '播放失败：$error';
  }

  @override
  String get playerAudioEffectsUnsupported => '当前播放内核不支持所选音效，已自动跳过';

  @override
  String playerDiagnosticsDuration(String minutes, String seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String playerDiagnosticsAvsyncAudioAhead(String value) {
    return '$value 音频超前';
  }

  @override
  String playerDiagnosticsAvsyncVideoAhead(String value) {
    return '$value 视频超前';
  }

  @override
  String playerDiagnosticsWarnDroppedFrames(int dropped) {
    return '已丢帧 $dropped 帧：渲染跟不上，可尝试降超分档位或改硬解';
  }

  @override
  String get playerDiagnosticsWarnSoftwareDecode =>
      '当前为软解（CPU 解码）：高码率/高分辨率可能掉帧发热';

  @override
  String playerDiagnosticsWarnAvsync(String value) {
    return '音画不同步：$value';
  }

  @override
  String get cacheCategoryListThumbs => '视频列表封面缩略图';

  @override
  String get cacheCategoryNetworkDanmaku => '网络弹幕缓存';

  @override
  String get cacheCategoryBiliCovers => '哔哩封面缓存';

  @override
  String get cacheCategoryOther => '其他缓存';

  @override
  String get updateNoNotes => '暂无更新说明';

  @override
  String get buildInfoNoRevision => '本次构建未注入提交哈希（需用 tools/ 里的构建脚本编译）';

  @override
  String buildInfoCopied(String revision) {
    return '已复制 $revision';
  }

  @override
  String buildInfoCopiedDirty(String revision) {
    return '已复制 $revision（工作区有未提交改动）';
  }

  @override
  String get castDeviceOffline => '设备已离线';

  @override
  String get castNoLanIpv4 => '未找到局域网 IPv4 地址';

  @override
  String get castFileMissing => '文件不存在';

  @override
  String get dolbyVisionHintTitle => '杜比视界视频';

  @override
  String get dolbyVisionHintBody =>
      '该视频为杜比视界（Dolby Vision）编码。\n若画面发绿/发紫，请在「播放设置 → 解码」启用 GPU-next 渲染并切换软解；\n若仍无法解决，则该设备可能不支持杜比视界播放。';

  @override
  String playerNetworkDanmakuLoadedManual(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime · $episode（$server）';
  }

  @override
  String playerNetworkDanmakuLoadedAuto(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime $episode（$server）';
  }

  @override
  String get playerDanmakuLocateNoEpisode => '未能从文件名识别集数，可用上方输入框直接跳转';

  @override
  String playerDanmakuLocateEpisodeMissing(String number) {
    return '未找到第 $number 集，可用上方输入框直接跳转';
  }

  @override
  String get legalAgreeCheckbox => '我已阅读并同意以上隐私政策';

  @override
  String get legalDisagreeExit => '不同意并退出';

  @override
  String legalAgreeWithCountdown(String seconds) {
    return '同意并继续 ($seconds 秒)';
  }

  @override
  String get legalAgreeContinue => '同意并继续';

  @override
  String get commonListSeparator => '、';

  @override
  String commonLabelWithColon(String label) {
    return '$label：';
  }

  @override
  String mediaInfoStreamsGroupTitle(String title) {
    return '【$title】';
  }

  @override
  String get settingsFontPreviewSample => '0123456789，。！？；：“”（）【】…·';

  @override
  String folderActionDestWithTarget(String dest, String target) {
    return '$dest：$target';
  }

  @override
  String fileOpItemIssue(String name, String reason) {
    return '「$name」$reason';
  }

  @override
  String fileOpItemFailed(String name, String reason) {
    return '$name：$reason';
  }

  @override
  String get commonColorCyan => '青色';

  @override
  String get commonColorGreen => '绿色';

  @override
  String get commonColorYellow => '黄色';

  @override
  String get commonDefault => '默认';

  @override
  String commonDeleteConfirm(String name) {
    return '确定删除「$name」吗？';
  }

  @override
  String commonDeleteConfirmIrreversible(String name) {
    return '确定删除「$name」吗？此操作不可撤销。';
  }

  @override
  String get mediaInfoSampleRates => '采样率';

  @override
  String get commonLanguage => '语言';

  @override
  String get downloadManagerTitle => '下载管理';

  @override
  String get biliVideoDownloadTitle => '视频下载';

  @override
  String get biliDanmakuDownloadTitle => '弹幕下载';

  @override
  String get biliSubtitleDownloadTitle => '字幕下载';

  @override
  String get commonQuality => '清晰度';

  @override
  String playerDelaySeconds(String value) {
    return '$value 秒';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => '小喵Player';

  @override
  String get commonCancel => '取消';

  @override
  String get settingsThemeModeSystem => '跟隨系統';

  @override
  String get settingsThemeModeLight => '淺色';

  @override
  String get settingsThemeModeDark => '深色';

  @override
  String get settingsThemeModeAmoled => 'AMOLED 純黑';

  @override
  String get settingsThemeColorSkyBlue => '天藍色';

  @override
  String get settingsThemeColorBlue => '藍色';

  @override
  String get settingsThemeColorLightBlue => '淺藍色';

  @override
  String get settingsThemeColorIndigo => '靛藍色';

  @override
  String get settingsThemeColorTeal => '藍綠色';

  @override
  String get settingsThemeColorMint => '薄荷綠';

  @override
  String get settingsThemeColorLightGreen => '淺綠色';

  @override
  String get settingsThemeColorLime => '萊姆綠';

  @override
  String get settingsThemeColorAmber => '琥珀色';

  @override
  String get settingsThemeColorOrange => '橙色';

  @override
  String get settingsThemeColorDeepOrange => '橙紅色';

  @override
  String get settingsThemeColorRed => '紅色';

  @override
  String get settingsThemeColorPink => '粉紅色';

  @override
  String get settingsThemeColorHotPink => '亮粉色';

  @override
  String get settingsThemeColorViolet => '紫羅蘭';

  @override
  String get settingsThemeColorPurple => '紫色';

  @override
  String get settingsThemeColorDeepPurple => '深紫色';

  @override
  String get settingsThemeColorBlueGrey => '藍灰色';

  @override
  String get settingsThemeColorBrown => '棕色';

  @override
  String get settingsThemeColorGrey => '灰色';

  @override
  String get settingsPaletteTonalSpot => '標準型';

  @override
  String get settingsPaletteFidelity => '保真型';

  @override
  String get settingsPaletteMonochrome => '單色型';

  @override
  String get settingsPaletteNeutral => '中性型';

  @override
  String get settingsPaletteVibrant => '鮮豔型';

  @override
  String get settingsPaletteExpressive => '鮮明型';

  @override
  String get settingsPaletteContent => '柔和型';

  @override
  String get settingsPaletteRainbow => '彩虹型';

  @override
  String get settingsPaletteFruitSalad => '果味型';

  @override
  String get settingsPaletteCandyPop => '糖果型';

  @override
  String get settingsPaletteChroma => '飽和型';

  @override
  String get settingsPaletteHighContrast => '對比型';

  @override
  String get settingsPaletteJolly => '歡快型';

  @override
  String get settingsPaletteMaterial => '經典型';

  @override
  String get settingsPaletteMaterial3Legacy => '舊版型';

  @override
  String get settingsPaletteOneHue => '單色相';

  @override
  String get settingsPaletteSoft => '淡雅型';

  @override
  String get settingsPaletteUltraContrast => '超對比';

  @override
  String get settingsPaletteVivid => '生動型';

  @override
  String get settingsPaletteVividBackground => '亮背景';

  @override
  String get settingsPaletteVividSurfaces => '亮表面';

  @override
  String get playerDoubleTapPause => '雙擊暫停/播放';

  @override
  String get playerDoubleTapSeek => '雙擊左退右進';

  @override
  String get playerDoubleTapMixed => '混合模式';

  @override
  String get playerOrientationPortrait => '鎖定直向';

  @override
  String get playerOrientationLandscape => '鎖定橫向';

  @override
  String get playerVideoFitFill => '拉伸';

  @override
  String get playerVideoFitCover => '裁切';

  @override
  String get playerVideoFitFitWidth => '等寬';

  @override
  String get playerVideoFitFitHeight => '等高';

  @override
  String get playerVideoFitNone => '原始';

  @override
  String get playerVideoFitScaleDown => '限制';

  @override
  String get playerActionSubtitle => '字幕';

  @override
  String get playerActionAudio => '音訊';

  @override
  String get playerActionAspect => '比例';

  @override
  String get playerActionDecode => '解碼';

  @override
  String get playerActionChapter => '章節';

  @override
  String get playerActionBookmark => '書籤';

  @override
  String get playerActionCast => '投放';

  @override
  String get playerActionPip => '子母畫面';

  @override
  String get playerActionListen => '聽影片';

  @override
  String get playerActionLoop => '循環播放';

  @override
  String get playerActionIntroOutro => '片頭片尾';

  @override
  String get playerActionDiagnostics => '播放診斷';

  @override
  String get playerActionEqualizer => '音訊等化器';

  @override
  String get playerActionAbLoop => 'AB 循環';

  @override
  String get playerActionFlip => '畫面翻轉';

  @override
  String get playerActionFrameGen => '影格生成';

  @override
  String get playerFrameGenEnable => '開啟影格生成';

  @override
  String get playerFrameGenTargetFps => '目標影格率';

  @override
  String get playerFrameGenUnsupported =>
      '目前未開啟 GPU-next + Vulkan，影格生成不會生效。請先到「播放設定 → 解碼」開啟這兩項。';

  @override
  String get playerFrameGenApplyHint => '變更立即寫入 mpv；若畫面異常，重開影片或關掉影格生成即可恢復。';

  @override
  String get playerRememberFrameGen => '記憶影格生成';

  @override
  String get playerRememberFrameGenDesc => '開啟後重新進入播放仍保留影格生成開關';

  @override
  String get playerFrameGenHighFpsWarn => '90 及以上的目標影格率對效能要求較高';

  @override
  String get playerFrameGenExperimentalTitle => '開啟影格生成';

  @override
  String get playerFrameGenExperimentalBody =>
      '影格生成是極度實驗性的功能，在真機上效果並不完美：\n\n• 影片要經 Flutter 紋理再合成一層，合成出來的影格不保證每次都在下一個更新週期上屏，你會看到輕微頓挫，達不到原生直通渲染那種均勻；\n• 運動分析解析度有限，快速運動、複雜紋理與字幕邊緣可能出現拖影或偽影；\n• 高目標影格率會顯著增加 GPU 負載，導致裝置發熱、耗電加快，長時間播放可能降頻。\n\n開啟即表示你接受以上限制。';

  @override
  String get playerFrameGenExperimentalConfirm => '仍要開啟';

  @override
  String get playerFrameGenAutoDisabled => '已為您關閉 GPU-Next 和 Vulkan，需重新進入播放才生效';

  @override
  String get commonName => '名稱';

  @override
  String get commonDate => '日期';

  @override
  String get commonSize => '大小';

  @override
  String get commonCount => '數量';

  @override
  String get commonDuration => '時長';

  @override
  String get commonAscending => '遞增';

  @override
  String get commonDescending => '遞減';

  @override
  String get commonPath => '路徑';

  @override
  String get commonResolution => '解析度';

  @override
  String get commonProgress => '進度';

  @override
  String get commonSubtitleIndicator => '字幕指示器';

  @override
  String get commonFrameRate => '影格率';

  @override
  String get commonResolutionFrameRate => '解析度/影格率';

  @override
  String get commonFullName => '完整名稱';

  @override
  String get viewModeTree => '樹狀模式';

  @override
  String get viewModeList => '清單模式';

  @override
  String get superResolutionQualityFast => '流暢';

  @override
  String get superResolutionQualityFastDesc => '低 GPU 佔用，速度優先';

  @override
  String get superResolutionQualityBalanced => '均衡';

  @override
  String get superResolutionQualityBalancedDesc => '速度與畫質平衡，推薦';

  @override
  String get superResolutionQualityHigh => '高畫質';

  @override
  String get superResolutionQualityHighDesc => '高 GPU 佔用，畫質最佳';

  @override
  String get superResolutionModeOffDesc => '不啟用超解析度，輸出原始畫面';

  @override
  String get superResolutionModeA => '模式A';

  @override
  String get superResolutionModeADesc => '最佳化 1080p 動畫\n高模糊度、重取樣偽影';

  @override
  String get superResolutionModeB => '模式B';

  @override
  String get superResolutionModeBDesc => '最佳化 720p 動畫\n低模糊度、下取樣振鈴';

  @override
  String get superResolutionModeC => '模式C';

  @override
  String get superResolutionModeCDesc => '最佳化 480p 動畫\n最高 PSNR、低感知品質';

  @override
  String get superResolutionModeAPlus => '模式A+';

  @override
  String get superResolutionModeAPlusDesc => 'A+A 雙段放大\n最高感知品質，更強的線條重建（較慢）';

  @override
  String get superResolutionModeBPlus => '模式B+';

  @override
  String get superResolutionModeBPlusDesc => 'B+B 雙段放大\n高感知品質，更好的 720p 效果（較慢）';

  @override
  String get superResolutionModeCPlus => '模式C+';

  @override
  String get superResolutionModeCPlusDesc => 'C+A 雙段放大\n略高感知品質，改進的 480p 效果（較慢）';

  @override
  String get decodeModeAutoSafeDesc => '自動選擇安全硬解';

  @override
  String get decodeModeHwCopy => '硬解';

  @override
  String get decodeModeHwCopyDesc => '強制硬解，相容字幕與超分';

  @override
  String get decodeModeHwPlus => '硬解+';

  @override
  String get decodeModeHwPlusDesc => '直通優先，失敗自動回退';

  @override
  String get decodeModeSw => '軟解';

  @override
  String get decodeModeSwDesc => '純 CPU 解碼';

  @override
  String get decodePresetFast => '快速';

  @override
  String get decodePresetFastDesc => '效能優先';

  @override
  String get decodePresetStandardDesc => '標準設定';

  @override
  String get decodePresetHighQuality => '高品質';

  @override
  String get decodePresetHighQualityDesc => '畫質優先';

  @override
  String get decodePresetGpuHq => 'GPU 高品質';

  @override
  String get decodePresetGpuHqDesc => '高畫質渲染';

  @override
  String get decodePresetLowLatency => '低延遲';

  @override
  String get decodePresetLowLatencyDesc => '減少緩衝';

  @override
  String get decodePresetSwFast => '軟解快速';

  @override
  String get decodePresetSwFastDesc => '軟解加速';

  @override
  String get chapterSkipIntro => '跳過片頭';

  @override
  String get chapterSkipRecap => '跳過前情提要';

  @override
  String get chapterSkipOutro => '跳過片尾';

  @override
  String get chapterSkipCredits => '跳過製作人員';

  @override
  String get chapterSkipColdOpen => '跳過正片前段';

  @override
  String get chapterSkipPreview => '跳過下集預告';

  @override
  String get playlistSortNameAsc => '名稱遞增';

  @override
  String get playlistSortNameDesc => '名稱遞減';

  @override
  String get playlistSortDateAsc => '日期遞增';

  @override
  String get playlistSortDateDesc => '日期遞減';

  @override
  String get subtitleAlignLeft => '靠左對齊';

  @override
  String get subtitleAlignRight => '靠右對齊';

  @override
  String get subtitleBorderOutline => '外框';

  @override
  String get subtitleBorderBox => '背景框';

  @override
  String get subtitlePresetWhite => '白色';

  @override
  String get subtitlePresetBlack => '黑色';

  @override
  String get subtitlePresetTranslucentBlack => '半透明黑';

  @override
  String get subtitlePresetOpaqueBlack => '純黑';

  @override
  String get subtitlePresetTranslucentWhite => '半透明白';

  @override
  String get subtitlePresetTranslucentBlue => '半透明藍';

  @override
  String get commonExternalTag => '外掛';

  @override
  String get commonAuto => '自動';

  @override
  String get audioChannelAutoSafe => '安全自動';

  @override
  String get audioChannelMono => '單聲道';

  @override
  String get audioChannelStereo => '立體聲';

  @override
  String get audioChannelReverseStereo => '反向立體聲';

  @override
  String audioTrackFallbackName(String id) {
    return '音軌 $id';
  }

  @override
  String subtitleTrackFallbackName(String id) {
    return '軌道 $id';
  }

  @override
  String get networkTierApi => '一般 API';

  @override
  String get networkTierText => '文字回應';

  @override
  String get networkTierDownload => '檔案下載';

  @override
  String get networkTierStream => '媒體流';

  @override
  String get commonOff => '關閉';

  @override
  String get danmakuColorModeSource => '跟隨彈幕顏色';

  @override
  String get danmakuColorModeRandom => '隨機漸變色';

  @override
  String get danmakuColorModeFixed => '指定顏色';

  @override
  String get danmakuFontModeFollowSystem => '跟隨系統字型';

  @override
  String get danmakuFontModeFollowApp => '跟隨App字型';

  @override
  String get danmakuFontModeCustom => '自訂字型';

  @override
  String get loopModeLoopAll => '清單循環';

  @override
  String get loopModeRepeatOne => '單集循環';

  @override
  String get wallpaperScaleFit => '符合';

  @override
  String get wallpaperScaleFill => '填滿';

  @override
  String get subtitleSourceWyzie => 'Wyzie 字幕服務';

  @override
  String get subtitleSourceCustom => '自訂字幕位址';

  @override
  String get navHome => '首頁';

  @override
  String get navMine => '我的';

  @override
  String get commonLogin => '登入';

  @override
  String get commonConfirm => '確定';

  @override
  String get commonDanmaku => '彈幕';

  @override
  String get commonDownload => '下載';

  @override
  String get biliAccount => '嗶哩嗶哩帳號';

  @override
  String get settingsGroupAppearance => '外觀';

  @override
  String get settingsAppearanceAndFont => '外觀與字型';

  @override
  String get settingsAppearanceAndFontDesc => '調整應用程式外觀與字型';

  @override
  String get settingsGroupPlayback => '播放';

  @override
  String get settingsPlayerSettings => '播放設定';

  @override
  String get settingsPlayerSettingsDesc => '調整播放相關設定';

  @override
  String get settingsPlaybackHistory => '歷史紀錄';

  @override
  String get settingsPlaybackHistoryDesc => '檢視與管理播放歷史';

  @override
  String get settingsGroupMediaLibrary => '媒體庫';

  @override
  String get settingsMediaScan => '媒體掃描與過濾';

  @override
  String get settingsMediaScanDesc => '掃描規則與資料夾過濾';

  @override
  String get settingsDanmakuServer => '彈幕伺服器';

  @override
  String get settingsDanmakuServerDesc => '網路彈幕伺服器與切集自動匹配';

  @override
  String get settingsDanmakuMerge => '合併彈幕檔案';

  @override
  String get settingsDanmakuMergeDesc => '將多個 XML 彈幕檔案合併成一個';

  @override
  String get settingsDanmakuDownloadDesc => 'B 站彈幕下載';

  @override
  String get settingsVideoDownloadDesc => 'B 站影片下載';

  @override
  String get settingsSubtitleDownloadDesc => '影視字幕下載';

  @override
  String get settingsDownloadManagerDesc => '檢視下載任務進度';

  @override
  String get settingsGroupOther => '其他';

  @override
  String get settingsDeviceInfo => '裝置資訊';

  @override
  String get settingsDeviceInfoDesc => '硬體與編解碼能力檢測';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsAboutDesc => '版本資訊與工具';

  @override
  String get settingsLoginRequired => '需要登入嗶哩嗶哩帳號';

  @override
  String get settingsLanguage => '語言設定';

  @override
  String get languageNameZh => '简体中文';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get languagePickerTitle => '選擇語言';

  @override
  String get mainVideoOpenFailed => '無法開啟該影片';

  @override
  String get commonTime => '時間';

  @override
  String get settingsPlayerGroupGesture => '手勢';

  @override
  String get settingsPlayerVolumeSensitivity => '音量靈敏度';

  @override
  String get settingsPlayerBrightnessSensitivity => '亮度靈敏度';

  @override
  String get settingsPlayerGroupOrientation => '影片方向';

  @override
  String get settingsPlayerOrientationFollowVideo => '跟隨影片方向';

  @override
  String get settingsPlayerOrientationAlwaysPortrait => '固定直向';

  @override
  String get settingsPlayerOrientationAlwaysLandscape => '固定橫向';

  @override
  String get settingsPlayerUiFollowGravity => '介面跟隨重力旋轉';

  @override
  String get settingsPlayerGroupTopInfo => '頂部資訊';

  @override
  String get settingsPlayerShowTimeDesc => '顯示當前時間';

  @override
  String get settingsPlayerBattery => '電量';

  @override
  String get settingsPlayerShowBatteryDesc => '顯示當前電量';

  @override
  String get settingsPlayerNetSpeed => '網速';

  @override
  String get settingsPlayerShowNetSpeedDesc => '顯示即時網速';

  @override
  String get settingsPlayerDataType => '資料類型';

  @override
  String get settingsPlayerShowDataTypeDesc => '顯示 WiFi / 行動數據';

  @override
  String get settingsPlayerGroupBehavior => '播放行為';

  @override
  String get settingsPlayerPersistentProgressBar => '常駐進度線';

  @override
  String get settingsPlayerPersistentProgressBarDesc => '隱藏控制層後底部顯示細線';

  @override
  String get settingsPlayerChapterProgressBar => '顯示章節進度條';

  @override
  String get settingsPlayerChapterProgressBarDesc => '進度條標記章節並顯示章節名';

  @override
  String get settingsPlayerBookmarkMarkers => '顯示書籤標記';

  @override
  String get settingsPlayerBookmarkMarkersDesc => '在主進度條上書籤位置顯示旗標';

  @override
  String get settingsPlayerGroupChapterBar => '章節進度條';

  @override
  String get settingsPlayerSeekBarStyleClassic => '經典';

  @override
  String get settingsPlayerSeekBarStyleClassicDesc => '一道細線，靜靜向前';

  @override
  String get settingsPlayerSeekBarStyleSegmented => '分段塊';

  @override
  String get settingsPlayerSeekBarStyleSegmentedDesc => '一章一格，彼此分明';

  @override
  String get settingsPlayerSeekBarStyleCapsule => '膠囊';

  @override
  String get settingsPlayerSeekBarStyleCapsuleDesc => '光隨時間，緩緩盈滿';

  @override
  String get settingsPlayerThumbnailPreview => '進度條縮圖';

  @override
  String get settingsPlayerThumbnailPreviewDesc => '拖曳進度條時預覽畫面';

  @override
  String get settingsPlayerRememberSpeed => '記住上次播放速度';

  @override
  String get settingsPlayerRememberSpeedDesc => '自動恢復上次播放速度';

  @override
  String get settingsPlayerSaveVolumeToSystem => '儲存音量到系統';

  @override
  String get settingsPlayerSaveVolumeToSystemDesc => '結束時將音量寫回系統';

  @override
  String get settingsPlayerPinchToZoom => '雙指縮小影片';

  @override
  String get settingsPlayerPinchToZoomDesc => '允許雙指縮小畫面';

  @override
  String get settingsPlayerButtonBackground => '按鈕背景';

  @override
  String get settingsPlayerButtonBackgroundDesc => '為控制按鈕加上半透明背景';

  @override
  String get settingsPlayerAutoNext => '自動接續播放';

  @override
  String get settingsPlayerAutoNextDesc => '播完自動播放下一集';

  @override
  String get settingsPlayerAutoExit => '播放完畢自動退出';

  @override
  String get settingsPlayerAutoExitDesc => '最後一個播完自動退出';

  @override
  String get settingsPlayerSpeedIndicator => '播放速度指示器';

  @override
  String get settingsPlayerSpeedIndicatorDesc => '長按時頂部顯示播放速度提示';

  @override
  String get settingsPlayerUiAnimations => '啟用播放介面動畫';

  @override
  String get settingsPlayerUiAnimationsDesc => '控制層與面板的進出場動畫';

  @override
  String get settingsPlayerLockExemptDoubleTap => '鎖定狀態豁免雙擊';

  @override
  String get settingsPlayerLockExemptDoubleTapDesc => '啟用鎖定狀態下雙擊螢幕播放/暫停的功能';

  @override
  String get settingsPlayerVolumeBoost => '音量增強';

  @override
  String get settingsPlayerVolumeBoostDesc => '系統音量滿後繼續放大';

  @override
  String get settingsPlayerWatchThreshold => '已觀看進度閾值';

  @override
  String get settingsPlayerEnableGpuNext => '啟用 GPU-next';

  @override
  String get settingsPlayerGpuNextDesc => '使用 libplacebo 新渲染器';

  @override
  String get settingsPlayerEnableVulkan => '啟用 Vulkan';

  @override
  String get settingsPlayerVulkanDesc => '優先使用 Vulkan 渲染';

  @override
  String get settingsPlayerVulkanNeedsGpuNext =>
      '需先啟用上方的「GPU-next」：Vulkan 只對 GPU-next 渲染器生效';

  @override
  String get settingsPlayerRestartHint => '切換後需重新啟動播放器（重開影片）生效；';

  @override
  String get settingsPlayerNoBlackScreenHint => '裝置或驅動不支援時會自動回落 OpenGL，不會黑屏';

  @override
  String get commonEnable => '確定啟用';

  @override
  String get commonTurnOn => '確定開啟';

  @override
  String get settingsPlayerLockExemptDialogTitle => '啟用鎖定狀態豁免雙擊';

  @override
  String get settingsPlayerLockExemptDialogBody =>
      '開啟後，控制層鎖定期間雙擊螢幕即可暫停/播放。\n\n只豁免這一個手勢：左右滑動快轉倒轉、上下滑動音量與亮度、長按播放速度在鎖定狀態下依然不會生效；單擊呼出解鎖按鈕也不受影響。\n\n鎖定本是防誤觸用的，若影片會在口袋/包裡誤暫停，請保持關閉。';

  @override
  String get settingsPlayerGravityDialogTitle => '開啟介面跟隨重力旋轉';

  @override
  String get settingsPlayerGravityDialogBody =>
      '生效前提（兩個都要滿足）：\n① 手機系統設定裡已開啟「自動旋轉」；\n② 本頁「影片方向」設為「自動」。\n\n兩個前提滿足後，再開啟本開關，播放介面的橫直向才會跟隨手機方向（豎起來進直向播放頁，橫過來回橫向播放頁）。前提不滿足時仍按「影片方向」的設定播放，本開關不生效。\n\n「鎖定直向 / 鎖定橫向」是明確指定的方向，不受本開關影響。';

  @override
  String get settingsPlayerGpuNextWarning =>
      '啟用後超解析度功能將無法使用；\n可嘗試配合軟解播放杜比視界影片。\n\n是否繼續？';

  @override
  String get settingsPlayerVulkanWarning =>
      '影片輸出優先使用 Vulkan 渲染；裝置或驅動不支援時會自動回落 OpenGL，不會黑屏。\n\n開啟後「硬解+」會走硬解複製（不再嘗試直通）；重開影片後生效。';

  @override
  String get commonSeconds => '秒';

  @override
  String commonSecondsValue(int value) {
    return '$value 秒';
  }

  @override
  String get settingsPlayerLongPressSpeed => '長按播放速度';

  @override
  String get settingsPlayerLongPressSpeedDesc => '長按臨時播放速度，可左右滑動調整速度';

  @override
  String settingsPlayerSeekRange(int max) {
    return '1 – $max 秒';
  }

  @override
  String get settingsPlayerSeekSeconds => '快轉/倒轉時長';

  @override
  String get settingsPlayerTapValueHint => '點選數值可自訂秒數';

  @override
  String get settingsPlayerWatchThresholdTitle => '「已觀看」進度閾值';

  @override
  String get settingsPlayerWatchThresholdDesc => '進度達到該比例即視為已看完';

  @override
  String get settingsPlayerBoostCap => '增強上限';

  @override
  String settingsPlayerBoostCapDesc(int percent) {
    return '最高增強至 $percent%音量';
  }

  @override
  String get commonDelete => '刪除';

  @override
  String get commonEdit => '編輯';

  @override
  String get commonAdd => '新增';

  @override
  String get commonSave => '儲存';

  @override
  String get commonMoreActions => '更多操作';

  @override
  String get commonDontAskAgain => '不再提示';

  @override
  String get commonDontRemindAgain => '不再提醒';

  @override
  String get commonTurnOnShort => '開啟';

  @override
  String get danmakuServerAdd => '新增伺服器';

  @override
  String get danmakuServerIntro => '啟用的伺服器將同時用於彈幕搜尋與自動匹配，搜尋結果按各伺服器回傳順序即時呈現';

  @override
  String get danmakuServerGroupServers => '伺服器';

  @override
  String get danmakuServerDelete => '刪除伺服器';

  @override
  String get danmakuServerDedupe => '搜尋結果自動去重';

  @override
  String get danmakuServerDedupeOnDesc => '重複番劇合併為一條，保留集數最全的';

  @override
  String get danmakuServerDedupeOffDesc => '每台伺服器的結果各自顯示，可自行挑選來源';

  @override
  String get danmakuServerDedupeDialogTitle => '開啟搜尋結果自動去重？';

  @override
  String get danmakuServerDedupeDialogBody =>
      '各伺服器回傳的結果仍然立刻顯示，不會等全部回傳。\n同一部番劇只保留一條；如果後續伺服器回傳的集數更全，會自動替換成更全的那條。\n因此某台伺服器的結果可能不單獨出現——那不代表它沒搜到，而是被去重合併了。';

  @override
  String get danmakuServerAutoMatch => '切集自動匹配彈幕';

  @override
  String get danmakuServerAutoMatchDesc => '切集時自動匹配並載入對應集彈幕';

  @override
  String get danmakuServerBuiltIn => '內建伺服器，不可編輯、刪除';

  @override
  String get danmakuServerEdit => '編輯伺服器';

  @override
  String get danmakuServerNameLabel => '伺服器名稱';

  @override
  String get danmakuServerNameHint => '例：我的伺服器';

  @override
  String get danmakuServerUrlLabel => '伺服器位址';

  @override
  String get danmakuServerNoBrowser => '未找到可用的瀏覽器';

  @override
  String get danmakuServerHelpLink => '如何取得伺服器位址';

  @override
  String get mediaScanGroupRules => '掃描規則';

  @override
  String get mediaScanNoMedia => '掃描包含 .nomedia 的資料夾';

  @override
  String get mediaScanNoMediaDesc => '掃描系統忽略的目錄';

  @override
  String get mediaScanHiddenFolders => '掃描以 . 開頭的隱藏資料夾';

  @override
  String get mediaScanHiddenFoldersDesc => '掃描隱藏檔案';

  @override
  String get mediaScanMinDuration => '過濾短影片';

  @override
  String get mediaScanMinDurationDesc => '掃描時忽略短於所選時長的影片';

  @override
  String get mediaScanMinFileSize => '過濾小檔案';

  @override
  String get mediaScanMinFileSizeDesc => '掃描時忽略小於所選大小的檔案';

  @override
  String get mediaScanNoLimit => '不限';

  @override
  String get mediaScanGroupFilterMode => '資料夾過濾模式';

  @override
  String get mediaScanAll => '全部掃描';

  @override
  String get mediaScanAllDesc => '掃描所有未跳過的資料夾';

  @override
  String get mediaScanBlacklist => '黑名單模式';

  @override
  String get mediaScanBlacklistDesc => '排除指定資料夾';

  @override
  String get mediaScanWhitelist => '白名單模式';

  @override
  String get mediaScanWhitelistDesc => '僅掃描指定資料夾';

  @override
  String get mediaScanBlacklistList => '黑名單資料夾清單';

  @override
  String get mediaScanWhitelistList => '白名單資料夾清單';

  @override
  String get mediaScanAddFolder => '新增資料夾';

  @override
  String get mediaScanBlacklistEmpty => '暫無黑名單資料夾（未排除任何目錄）';

  @override
  String get mediaScanWhitelistEmpty => '暫無白名單資料夾（未新增時預設顯示全部）';

  @override
  String get mediaScanNoMediaDialogTitle => '開啟提示';

  @override
  String get mediaScanNoMediaDialogBody =>
      '此功能將掃描系統預設忽略的 .nomedia 資料夾。\n\n開啟後，某些應用程式的快取影片、暫存檔案或表情包也可能被顯示在媒體清單中。是否繼續？';

  @override
  String get mediaScanAddBlacklistFolder => '新增黑名單資料夾';

  @override
  String get mediaScanAddWhitelistFolder => '新增白名單資料夾';

  @override
  String get mediaScanPickBlacklistHint => '選擇要排除的媒體資料夾（點選直接新增）：';

  @override
  String get mediaScanPickWhitelistHint => '選擇要僅保留掃描的媒體資料夾（點選直接新增）：';

  @override
  String get mediaScanNoMoreFolders => '未發現更多媒體資料夾';

  @override
  String mediaScanFolderItemSubtitle(String path, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個影片',
    );
    return '$path\n$_temp0';
  }

  @override
  String get mediaScanBrowseOther => '瀏覽裝置其他目錄...';

  @override
  String get mediaScanPickFolder => '選擇資料夾';

  @override
  String get mediaScanGoUp => '上一層';

  @override
  String get mediaScanNoSubfolders => '當前目錄下無子資料夾';

  @override
  String mediaScanPickCurrentFolder(String name) {
    return '選擇當前資料夾 ($name)';
  }

  @override
  String get settingsErrorLogTitle => '錯誤日誌';

  @override
  String get settingsErrorLogRefreshRealtime => '重新整理（即時檢視）';

  @override
  String settingsErrorLogSavePath(String path) {
    return '日誌儲存路徑：\n$path';
  }

  @override
  String settingsErrorLogGroupCount(int count) {
    return '當機日誌（$count）';
  }

  @override
  String get settingsErrorLogEmpty => '暫無錯誤日誌';

  @override
  String get settingsErrorLogEmptyDesc => '應用程式當機時日誌會自動記錄到這裡';

  @override
  String get settingsErrorLogCopy => '一鍵複製';

  @override
  String get settingsErrorLogExport => '匯出';

  @override
  String get settingsErrorLogCopied => '日誌內容已複製到剪貼簿';

  @override
  String get settingsErrorLogExportFailed => '匯出失敗';

  @override
  String settingsErrorLogExportedTo(String path) {
    return '已匯出到\n$path';
  }

  @override
  String get settingsErrorLogDeleteTitle => '刪除日誌';

  @override
  String get settingsErrorLogDeleted => '已刪除';

  @override
  String get settingsErrorLogDeleteFailed => '刪除失敗';

  @override
  String get settingsErrorLogClearAll => '清空全部日誌';

  @override
  String settingsErrorLogClearAllConfirm(int count) {
    return '將刪除全部 $count 個日誌檔案，此操作無法復原。';
  }

  @override
  String get settingsErrorLogClearedAll => '已清空全部日誌';

  @override
  String get settingsErrorLogClearFailed => '清空失敗';

  @override
  String get settingsFontTitle => 'App字型設定';

  @override
  String get settingsFontEnable => '啟用自訂字型';

  @override
  String get settingsFontEnabledDesc => '已開啟：使用下方匯入的字型';

  @override
  String get settingsFontDisabledDesc => '已關閉：跟隨系統字型';

  @override
  String get settingsFontPreviewText =>
      '生如夏花之絢爛，死如秋葉之靜美。\n我把你的名字寫在樹葉上，風把它吹走了；\n我把你的名字寫在沙灘上，浪把它沖走了；';

  @override
  String get settingsFontPreviewHint => '部分字型可能不生效';

  @override
  String get settingsFontGroupFont => '字型';

  @override
  String get settingsFontSizeLabel => '字型字級';

  @override
  String get settingsFontWeightLabel => '字型字重';

  @override
  String get settingsFontWeightThin => '極細';

  @override
  String get settingsFontWeightExtraLight => '很細';

  @override
  String get settingsFontWeightLight => '細';

  @override
  String get settingsFontWeightRegular => '標準';

  @override
  String get settingsFontWeightMedium => '中等';

  @override
  String get settingsFontWeightSemiBold => '較粗';

  @override
  String get settingsFontWeightBold => '粗';

  @override
  String get settingsFontWeightExtraBold => '很粗';

  @override
  String get settingsFontWeightBlack => '極粗';

  @override
  String get settingsFontImport => '匯入字型';

  @override
  String get settingsFontImporting => '正在匯入...';

  @override
  String settingsFontCurrent(String name) {
    return '當前字型：$name';
  }

  @override
  String get settingsFontPickHint => '點選選擇 .ttf/.otf 字型檔案';

  @override
  String get settingsFontReselect => '重新選擇';

  @override
  String get settingsFontReset => '重設字級與字重';

  @override
  String get settingsFontParseFailed => '字型解析失敗，請更換字型檔案';

  @override
  String settingsFontApplied(String name) {
    return '已套用字型：$name';
  }

  @override
  String get settingsAboutGroupInfo => '資訊';

  @override
  String get settingsAboutGroupTools => '工具';

  @override
  String get settingsAboutGroupUpdate => '更新';

  @override
  String get settingsAboutLicenses => '授權條款';

  @override
  String get settingsAboutLicensesDesc => '檢視本應用程式使用的全部開源授權';

  @override
  String get settingsAboutUserAgreement => '使用者條款';

  @override
  String get settingsAboutUserAgreementDesc => '預覽使用者服務條款與隱私權政策';

  @override
  String get settingsAboutCacheManagement => '快取管理';

  @override
  String get settingsAboutCacheManagementDesc => '檢視與清除各類快取';

  @override
  String get settingsAboutErrorLogDesc => '檢視 / 匯出 / 複製當機日誌';

  @override
  String get settingsAboutCheckUpdate => '手動檢查更新';

  @override
  String get settingsAboutCheckUpdateDesc => '檢查是否有新版本';

  @override
  String get settingsAboutAutoCheckUpdate => '自動檢查更新';

  @override
  String get settingsAboutAutoCheckUpdateDesc => '啟動後自動檢查新版本';

  @override
  String get settingsSupportGroup => '支援';

  @override
  String get settingsSupportCoffee => '請我喝咖啡';

  @override
  String get settingsSupportCoffeeDesc => '如果您喜歡本應用，可以考慮支持其開發。';

  @override
  String get settingsSupportDialogNote =>
      '捐贈完全自願，是否捐贈都不影響功能開發與 Bug 修復，捐贈者和一般使用者一視同仁。';

  @override
  String get settingsSupportAntiCounterfeitTitle => '防偽提示';

  @override
  String get settingsSupportAntiCounterfeitDesc =>
      '付款時請核對頭像與二維碼中心一致、收款人姓名末位為「黔」；若不符，可能下載到了被二改的版本，請勿付款。';

  @override
  String get settingsSupportWechat => '微信';

  @override
  String get settingsSupportAlipay => '支付寶';

  @override
  String get settingsSupportSave => '儲存';

  @override
  String get settingsSupportSaved => '收款碼已儲存到相簿';

  @override
  String get settingsSupportClose => '關閉';

  @override
  String get settingsAboutFeedbackSubject => '播放器使用回饋';

  @override
  String get settingsAboutNoEmailApp => '未找到可用的郵件應用程式';

  @override
  String get settingsAboutGithubPending => 'GitHub 首頁網址待接入';

  @override
  String get settingsAboutCannotOpenLink => '無法開啟連結';

  @override
  String get settingsAboutUpToDate => '已是最新版本';

  @override
  String get settingsAboutCheckUpdateFailed => '檢查更新失敗，請稍後重試';

  @override
  String get settingsAboutSendFeedback => '傳送使用回饋';

  @override
  String get settingsAboutAppNameLoading => '讀取中';

  @override
  String get settingsLicenseOpenSource => '開源授權';

  @override
  String get settingsLicenseEmpty => '暫無授權資訊';

  @override
  String get settingsLicenseVersionLoading => '版本讀取中';

  @override
  String settingsLicenseCount(int count) {
    return '$count 項授權';
  }

  @override
  String settingsLicenseParagraphCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個授權段落',
      one: '1 個授權段落',
    );
    return '$_temp0';
  }

  @override
  String get settingsLicenseCopy => '複製授權條款本文';

  @override
  String get settingsLicenseCopied => '授權條款本文已複製';

  @override
  String get settingsLicenseLoadFailed => '授權資訊載入失敗';

  @override
  String get settingsAppearanceMode => '外觀模式';

  @override
  String get settingsAppearanceThemeColor => '主題色';

  @override
  String get settingsAppearancePaletteVariant => '調色盤風格';

  @override
  String get settingsAppearanceCustomFontDesc => '自訂全域字型';

  @override
  String get settingsAppearanceGroupWallpaper => '桌布';

  @override
  String get settingsAppearanceDynamicColor => '動態色';

  @override
  String get settingsAppearanceSdkTooLow => 'Android 版本過低，不支援該功能';

  @override
  String get settingsAppearanceReadWallpaperFailed => '無法讀取桌布顏色';

  @override
  String get settingsAppearanceCustomColorTitle => '自訂主題色';

  @override
  String get settingsAppearanceNoImagePicker => '這台裝置沒有可用的系統圖片選擇器';

  @override
  String get settingsAppearanceWallpaperTitle => '自訂桌布';

  @override
  String get settingsAppearanceWallpaperActiveDesc => '桌布顯示在頁面內容與頂端列之後';

  @override
  String get settingsAppearanceWallpaperPickDesc => '選一張圖片，鋪在頁面內容與頂端列之後';

  @override
  String get settingsAppearanceReplaceWallpaper => '更換桌布';

  @override
  String get settingsAppearanceChooseWallpaper => '選擇桌布';

  @override
  String get settingsAppearanceAdjustWallpaper => '調整';

  @override
  String get settingsAppearanceCardOpacity => '卡片背景透明度';

  @override
  String settingsAppearanceCardOpacityDesc(int percent) {
    return '調整分組卡片背景的不透明度（$percent%）';
  }

  @override
  String get settingsAppearanceCardOpacityInactive => '選擇自訂桌布後生效';

  @override
  String get settingsDecoderBasicInfo => '基本資訊';

  @override
  String get settingsDecoderMimeType => 'MIME 類型';

  @override
  String get settingsDecoderCanonicalName => '標準名稱';

  @override
  String get settingsDecoderType => '類型';

  @override
  String get settingsDecoderVideoCodec => '影片解碼器';

  @override
  String get settingsDecoderAudioCodec => '音訊解碼器';

  @override
  String get settingsDecoderAcceleration => '加速方式';

  @override
  String get settingsDecoderHardwareAcceleration => '硬體加速';

  @override
  String get settingsDecoderSoftware => '軟體';

  @override
  String get settingsDecoderAlias => '別名';

  @override
  String get settingsDecoderYes => '是';

  @override
  String get settingsDecoderBitrateRange => '位元率範圍';

  @override
  String get settingsDecoderResolutionCapability => '解析度與能力';

  @override
  String get settingsDecoderMaxResolution => '最大解析度';

  @override
  String get settingsDecoderMinResolution => '最小解析度';

  @override
  String get settingsDecoderAlignment => '對齊';

  @override
  String get settingsDecoderMaxInstances => '最大執行個體數';

  @override
  String get settingsDecoderAudioCapability => '音訊能力';

  @override
  String get settingsDecoderMaxChannels => '最大聲道數';

  @override
  String get settingsDecoderHardwareFeatures => '硬體特性';

  @override
  String get settingsDecoderColorFormats => '色彩格式';

  @override
  String get settingsDecoderProfiles => '支援的 Profile / Level';

  @override
  String get settingsCacheGroupTitle => '快取';

  @override
  String get settingsCacheReading => '讀取中…';

  @override
  String settingsCacheClearCategoryTitle(String label) {
    return '清除$label';
  }

  @override
  String settingsCacheClearCategoryBody(String label, String size) {
    return '將刪除「$label」快取（$size），確定？';
  }

  @override
  String settingsCacheCategoryCleared(String label) {
    return '已清除$label';
  }

  @override
  String get settingsCacheClearFailed => '清除失敗';

  @override
  String get settingsCacheClearAllTitle => '清除所有快取';

  @override
  String settingsCacheClearAllBody(String size, String items) {
    return '將刪除全部快取（當前共 $size）：\n$items\n\n此操作無法復原。';
  }

  @override
  String get settingsCacheConfirmAgainTitle => '再次確認';

  @override
  String get settingsCacheConfirmAgainBody => '確定要清除所有快取嗎？';

  @override
  String get settingsCacheAllCleared => '已清除全部快取';

  @override
  String settingsCacheClearAllButton(String size) {
    return '一鍵清除所有快取（$size）';
  }

  @override
  String get settingsCacheFooterNote =>
      '清單封面縮圖會在下次掃描時重新產生；進度條縮圖為純記憶體快取，隨播放頁退出自動清空，不佔用儲存空間。';

  @override
  String get commonRetry => '重試';

  @override
  String get commonVideo => '影片';

  @override
  String get commonAll => '全部';

  @override
  String get settingsDeviceUnsupported => '不支援';

  @override
  String get settingsDeviceUnknown => '未知裝置';

  @override
  String get settingsDeviceHdrCapability => '螢幕 HDR 能力';

  @override
  String get settingsDeviceHdrUnsupported => '當前螢幕不支援 HDR（或系統未回報 HDR 能力）';

  @override
  String get settingsDeviceKeyVideoEncoders => '關鍵影片編碼器';

  @override
  String get settingsDeviceDecoderList => '解碼器清單';

  @override
  String settingsDeviceDecoderSummary(int hw, int sw, int video, int audio) {
    return '硬解 $hw · 軟解 $sw · 影片 $video · 音訊 $audio';
  }

  @override
  String get settingsDeviceSearchHint => '搜尋解碼器（名稱 / MIME / 格式 / Profile）';

  @override
  String get settingsDeviceNoMatchingDecoder => '無匹配的解碼器';

  @override
  String settingsDeviceChannels(int count) {
    return '$count 聲道';
  }

  @override
  String get settingsDeviceCapabilityError => '無法讀取裝置能力（可能為不支援的原生通道）';

  @override
  String get settingsDeviceGroupSoftware => '軟體版本';

  @override
  String get settingsDeviceGroupSystem => '系統規格';

  @override
  String get settingsDeviceAppVersion => '應用程式版本';

  @override
  String get settingsDeviceBrand => '品牌';

  @override
  String get settingsDeviceCodename => '裝置代號';

  @override
  String get settingsDeviceCpuAbi => 'CPU ABI';

  @override
  String get settingsDeviceCpuCores => 'CPU 核心數';

  @override
  String get settingsDeviceRam => '記憶體';

  @override
  String get settingsDeviceOpenGlEs => 'OpenGL ES';

  @override
  String get settingsDeviceMpvRendererBuild => 'mpv 渲染後端';

  @override
  String get settingsDeviceVulkan => 'Vulkan';

  @override
  String get settingsDeviceGpuRenderer => 'GPU 渲染器';

  @override
  String get settingsDeviceBoard => '主機板';

  @override
  String get settingsDeviceKernel => '核心';

  @override
  String get settingsDeviceMpvVersion => 'MPV 版本';

  @override
  String get settingsDeviceFfmpegVersion => 'FFmpeg 版本';

  @override
  String get settingsDeviceLibplaceboVersion => 'libplacebo 版本';

  @override
  String get commonClear => '清除';

  @override
  String get commonReset => '重設';

  @override
  String get commonCenter => '置中';

  @override
  String get settingsHistoryClearAllTitle => '清除歷史紀錄';

  @override
  String get settingsHistoryClearAllBodyWithProgress =>
      '確定要清除全部播放歷史嗎？\n\n同時會清除全部播放進度（含「已看完」標記），此操作無法復原。';

  @override
  String get settingsHistoryClearAllBody => '確定要清除全部播放歷史嗎？此操作無法復原。';

  @override
  String get settingsHistoryClearAllTooltip => '清除全部歷史';

  @override
  String get settingsHistoryEnabled => '播放歷史紀錄';

  @override
  String get settingsHistoryEnabledDesc => '關閉後不再記錄新的播放';

  @override
  String get settingsHistoryClearProgressOnDelete => '刪除歷史時清除進度';

  @override
  String get settingsHistoryClearProgressOnDeleteDesc => '關閉時兩套資料互相獨立';

  @override
  String get settingsHistoryClearProgressOnDesc => '開啟後，刪除歷史紀錄會同時清除該影片的播放進度';

  @override
  String get settingsHistoryClearProgressBlocked =>
      '需先開啟上方的「播放歷史紀錄」；關閉時不記錄歷史，但播放進度會一直保留';

  @override
  String get settingsHistoryEmpty => '暫無播放歷史';

  @override
  String get settingsHistoryEmptyDisabled => '暫無播放歷史（記錄已關閉）';

  @override
  String get settingsHistoryDeleteEntryWithProgress => '刪除該筆記錄（同時清除播放進度）';

  @override
  String get settingsHistoryDeleteEntry => '刪除該筆記錄';

  @override
  String get settingsWallpaperSaveFailed => '無法儲存桌布，請重新選擇圖片';

  @override
  String get settingsWallpaperAdjustTitle => '調整桌布';

  @override
  String get settingsWallpaperSave => '儲存桌布';

  @override
  String get settingsWallpaperDragHint => '拖曳以調整位置，雙指捏合以縮放。';

  @override
  String get settingsWallpaperScale => '縮放';

  @override
  String get settingsWallpaperOffsetX => '水平位置';

  @override
  String get settingsWallpaperOpacity => '透明度';

  @override
  String get settingsWallpaperImageUnavailable => '圖片已無法使用，請重新選擇';

  @override
  String get commonBack => '返回';

  @override
  String get commonMore => '更多';

  @override
  String get commonPlay => '播放';

  @override
  String get commonPause => '暫停';

  @override
  String get commonPlaying => '播放中';

  @override
  String get commonSearch => '搜尋';

  @override
  String get settingsSearchTitle => '搜尋設定';

  @override
  String get settingsSearchHint => '搜尋設定…';

  @override
  String get settingsSearchNoResult => '找不到相關設定';

  @override
  String get settingsSearchHistory => '最近搜尋';

  @override
  String get commonClearAll => '清空';

  @override
  String get commonNone => '無';

  @override
  String get commonNotSet => '未設定';

  @override
  String get commonCustom => '自訂';

  @override
  String get commonJump => '跳轉';

  @override
  String get commonSortBy => '排序方式';

  @override
  String get commonGoUp => '上層';

  @override
  String get commonRefresh => '重新整理';

  @override
  String get commonOneKeyReset => '一鍵重設';

  @override
  String get commonRestoreDefaults => '還原預設設定';

  @override
  String get commonLoadingDots => '正在載入...';

  @override
  String get commonTitle => '標題';

  @override
  String get commonBlur => '模糊';

  @override
  String get commonEpisodeUnit => '集';

  @override
  String playerAutoLoadedSubtitle(String fileName) {
    return '已自動載入字幕：$fileName';
  }

  @override
  String playerAutoLoadedDanmaku(String fileName) {
    return '已自動載入彈幕：$fileName';
  }

  @override
  String playerDanmakuLoaded(String message) {
    return '已載入彈幕：$message';
  }

  @override
  String playerQualityUnavailableSwitched(String name) {
    return '該畫質不可用，已切換到 $name';
  }

  @override
  String playerQualitySwitchFailed(String error) {
    return '切換畫質失敗：$error';
  }

  @override
  String playerScreenshotFailed(String error) {
    return '截圖失敗：$error';
  }

  @override
  String get playerScreenshotNoImage => '截圖失敗：未取得影像';

  @override
  String get playerSavedToGallery => '已儲存到相簿';

  @override
  String playerScreenshotSaveFailed(String error) {
    return '截圖儲存失敗：$error';
  }

  @override
  String get playerDanmakuSettings => '彈幕設定';

  @override
  String get playerSkippedIntro => '已跳過片頭';

  @override
  String get playerSkippedOutro => '已跳過片尾';

  @override
  String get playerNoNetworkCannotSwitch => '網路連線不存在，無法切換';

  @override
  String playerSwitchFailed(String error) {
    return '切換失敗：$error';
  }

  @override
  String get playerResolveUrlFailed => '解析播放位址失敗';

  @override
  String playerSwitchEpisodeFailed(String error) {
    return '切集失敗：$error';
  }

  @override
  String get playerPlaybackSpeed => '播放速度';

  @override
  String get playerSuperResolution => '超解析度';

  @override
  String get playerPostProcess => '畫質增強';

  @override
  String get playerPostProcessEnable => '啟用後處理';

  @override
  String get playerPostProcessBasic => '基礎調節';

  @override
  String get playerPostProcessEffects => '畫面效果';

  @override
  String get playerPostProcessResetAll => '全部重設';

  @override
  String get playerPostProcessBrightness => '亮度';

  @override
  String get playerPostProcessContrast => '對比度';

  @override
  String get playerPostProcessGamma => '伽瑪';

  @override
  String get playerPostProcessSaturation => '飽和度';

  @override
  String get playerPostProcessHue => '色相';

  @override
  String get playerPostProcessSharpen => '銳化';

  @override
  String get playerPostProcessDenoise => '降噪';

  @override
  String get playerPostProcessDeband => '去色帶';

  @override
  String get playerPostProcessVignette => '暗角';

  @override
  String get playerPostProcessScanlines => '掃描線';

  @override
  String get playerPostProcessNatural => '自然色彩';

  @override
  String get playerPostProcessAmount => '強度';

  @override
  String get playerPostProcessThreshold => '閾值';

  @override
  String get playerPostProcessRange => '半徑';

  @override
  String get playerPostProcessGrain => '顆粒';

  @override
  String get playerPostProcessAspect => '寬高比';

  @override
  String get playerPostProcessDensity => '密度';

  @override
  String get playerPostProcessLuma => '亮度曲線';

  @override
  String get playerPostProcessChroma => '色度';

  @override
  String get playerPostProcessBloom => '泛光';

  @override
  String get playerPostProcessCartoon => '卡通';

  @override
  String get playerPostProcessWhiteBalance => '白平衡';

  @override
  String get playerPostProcessTemperature => '色溫';

  @override
  String get playerPostProcessTint => '色調';

  @override
  String get playerPostProcessLevels => '色階';

  @override
  String get playerPostProcessInBlack => '黑位';

  @override
  String get playerPostProcessInWhite => '白位';

  @override
  String get playerPostProcessFilmic => '膠片曲線';

  @override
  String get playerPostProcessExposure => '曝光';

  @override
  String get playerPostProcessToe => '暗部';

  @override
  String get playerPostProcessShoulder => '高光';

  @override
  String get playerPostProcessFilmGrain => '膠片顆粒';

  @override
  String get playerPostProcessSize => '尺寸';

  @override
  String get playerPostProcessSpread => '擴散';

  @override
  String get playerPostProcessSoftness => '柔和度';

  @override
  String get playerPostProcessIterations => '迭代次數';

  @override
  String get playerPostProcessGpuNextHint => 'GPU-next 渲染下內建銳化不生效，切回預設渲染器即可';

  @override
  String get playerPresetEffects => '預設效果';

  @override
  String get playerPresetCustom => '自訂';

  @override
  String get playerPresetModified => '已微調';

  @override
  String get playerPresetGroupClean => '淨化';

  @override
  String get playerPresetGroupFilm => '膠片電影';

  @override
  String get playerPresetGroupTv => '老電視';

  @override
  String get playerPresetGroupLowBitrate => '低碼率';

  @override
  String get playerPresetGroupStreaming => '串流';

  @override
  String get playerPresetGroupStyle => '風格化';

  @override
  String get playerPresetLight => '輕度';

  @override
  String get playerPresetStandard => '中度';

  @override
  String get playerPresetStrong => '重度';

  @override
  String get playerPresetCinematic => '電影感';

  @override
  String get playerPresetSoft => '柔和';

  @override
  String get playerPresetRetro => '復古';

  @override
  String get playerAspectRatio => '畫面比例';

  @override
  String get playerCastUnsupportedSource => '暫不支援投放該來源';

  @override
  String get playerFeatureNotPlaced => '未放置的功能';

  @override
  String get playerFeatureComingSoon => '功能即將上線';

  @override
  String get playerCustomizeControlBar => '自訂';

  @override
  String get playerButtonSize => '按鈕大小';

  @override
  String get playerButtonSpacing => '按鈕間距';

  @override
  String get playerButtonSizeHint => '只影響橫屏控制列（頂列 / 底列）按鈕的尺寸與間距';

  @override
  String get playerAddableHint => '下面區域的圖示可長按拖曳排序，直接影響更多面板內按鈕的先後順序';

  @override
  String get playerActionsEnabledHint => '已啟用（長按拖曳排序）';

  @override
  String get playerNoEnabledActions => '暫無已啟用動作，從下方新增';

  @override
  String get playerAddable => '可新增';

  @override
  String playerMaxActions(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '最多允許放 $max 個',
    );
    return '$_temp0';
  }

  @override
  String get playerResetControlBar => '重設';

  @override
  String get playerDanmakuNetwork => '網路彈幕';

  @override
  String get playerDanmakuLoadFailed => '彈幕載入失敗';

  @override
  String get playerDanmakuMatching => '正在匹配彈幕，請稍候…';

  @override
  String get playerDanmakuNoMatch => '未找到匹配的彈幕';

  @override
  String get playerDanmakuPickMatch => '選擇匹配結果';

  @override
  String get playerPipUnsupported => '當前裝置不支援子母畫面';

  @override
  String get playerPipFailed => '進入子母畫面失敗';

  @override
  String get playerPlaylist => '播放清單';

  @override
  String get playerPlaylistFollowMain => '跟隨主介面';

  @override
  String get playerLock => '鎖定';

  @override
  String get playerUnlock => '解鎖';

  @override
  String get playerScreenshot => '截圖';

  @override
  String get playerRestoreView => '還原畫面';

  @override
  String get playerAudioTrack => '音軌';

  @override
  String get playerNoAudioTrackHint => '當前影片沒有音軌，可在下方匯入外部音軌';

  @override
  String get playerExternalAudioTrack => '外部音軌';

  @override
  String get playerImportExternalAudioTrack => '匯入外部音軌';

  @override
  String get playerTempEffectHint => '臨時生效，退出播放後不保留';

  @override
  String get playerAudioChannel => '音訊聲道';

  @override
  String get playerAudioProcessing => '音訊處理';

  @override
  String get playerVolumeNormalize => '音量標準化';

  @override
  String get playerDynamicRangeCompress => '動態範圍壓縮';

  @override
  String get playerAudioDelay => '音訊延遲';

  @override
  String get playerAudioDelayHint => '正數聲音延後，負數聲音提前';

  @override
  String get playerAudioDelaySetDefault => '設為預設';

  @override
  String get playerAudioDelayDefaultSaved => '已設為預設音訊延遲';

  @override
  String get playerPickAudioFile => '選擇音訊檔案';

  @override
  String get playerExternalAudioImported => '已匯入外部音軌';

  @override
  String get playerImportFailedCheckFormat => '匯入失敗，請檢查檔案格式';

  @override
  String get playerRemoveAudioTrack => '移除已匯入的音軌';

  @override
  String get audioPlaybackSpeed => '播放速度';

  @override
  String get audioRepeatOff => '循環關閉';

  @override
  String get audioRepeatSingle => '單曲循環';

  @override
  String get audioSleepTimer => '定時關閉';

  @override
  String get audioSleepEndOfTrack => '播完當前';

  @override
  String get audioSleepEndOfTrackHint => '將在當前曲目播放結束後停止';

  @override
  String audioSleepRemaining(String time) {
    return '剩餘 $time';
  }

  @override
  String get audioSleepCustomTitle => '自訂定時關閉';

  @override
  String audioSleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分鐘',
    );
    return '$_temp0';
  }

  @override
  String get playerActionSleep => '定時關閉';

  @override
  String get playerSleepEndOfTrackHint => '將在當前影片播放結束後停止';

  @override
  String get audioShuffle => '隨機播放';

  @override
  String playerPlaylistWithCount(int count) {
    return '播放清單（$count）';
  }

  @override
  String get playerEqualizerEnable => '啟用等化器';

  @override
  String get playerEqualizerDesc => '調節頻段增益、低音增強和虛擬環繞';

  @override
  String get playerPreset => '預設';

  @override
  String get playerEqualizerBands => '頻段調節';

  @override
  String get playerEqualizerBass => '低音增強';

  @override
  String get playerEqualizerSurround => '虛擬環繞';

  @override
  String get playerBiliNoEpisodes => '沒有取得劇集清單';

  @override
  String playerBiliTotalEpisodes(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 集',
    );
    return '$_temp0';
  }

  @override
  String playerBiliCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 集',
    );
    return '第 $current 集 / 共 $_temp0';
  }

  @override
  String get playerBiliFreeLimited => '限免';

  @override
  String get playerBiliPreview => '預告';

  @override
  String get playerBiliSeasonOrder => '番劇順序';

  @override
  String get playerNextEpisode => '下一集';

  @override
  String get playerPreviousEpisode => '上一集';

  @override
  String get playerCenterButtons => '中央按鈕';

  @override
  String get playerCenterLeft => '左鍵';

  @override
  String get playerCenterRight => '右鍵';

  @override
  String get playerCenterHidden => '隱藏';

  @override
  String get playerCenterFixedHint => '中間播放/暫停按鈕固定，不可隱藏或替換';

  @override
  String get playerBottomLeftButton => '左下角按鈕';

  @override
  String get playerBottomLeftPlayPause => '播放/暫停';

  @override
  String get playerCastSelectScreen => '選擇螢幕';

  @override
  String get playerSeekBackward => '倒轉';

  @override
  String get playerSeekForward => '快轉';

  @override
  String playerSeekBackSeconds(int seconds) {
    return '倒轉 $seconds 秒';
  }

  @override
  String playerSeekForwardSeconds(int seconds) {
    return '快轉 $seconds 秒';
  }

  @override
  String get playerChapterPanelTitle => '章節跳段';

  @override
  String get playerNoChapters => '當前影片無章節資訊';

  @override
  String playerBookmarkAtTime(String time) {
    return '書籤位於 $time';
  }

  @override
  String get playerBookmarkAdd => '新增';

  @override
  String get playerBookmarkEmpty => '還沒有書籤';

  @override
  String get playerBookmarkEmptyHint => '拖動進度條選好畫面，再點「新增」';

  @override
  String get playerBookmarkNameLabel => '書籤名稱';

  @override
  String get playerBookmarkNameHint => '留空則使用預設名稱';

  @override
  String playerBookmarkStepSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get playerBookmarkStepSetting => '設定快轉倒轉秒數';

  @override
  String playerChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '共 $count 章',
    );
    return '$_temp0';
  }

  @override
  String playerChapterNumber(int number) {
    return '第 $number 章';
  }

  @override
  String get playerChapterSkipAuto => '自動跳過';

  @override
  String get playerChapterSkipAutoDesc => '進入對應片段時自動跳到片段結束；關閉則僅彈出跳過膠囊';

  @override
  String get playerChapterSkipCustomKeywords => '自訂關鍵字';

  @override
  String get playerChapterSkipKeywordsHint => '按章節標題匹配，支援逗號 / 分號 / 換行分隔';

  @override
  String get playerIntroKeywords => '片頭關鍵字';

  @override
  String get playerIntroKeywordsHint => '如 ap、op、開場';

  @override
  String get playerOutroKeywords => '片尾關鍵字';

  @override
  String get playerOutroKeywordsHint => '如 ed、ending、結尾';

  @override
  String get playerChapterSkipKeywordOwnerHint =>
      '關鍵字歸屬由你填入的位置決定：填進「片頭關鍵字」即判為片頭、填進「片尾關鍵字」即判為片尾；同一標題命中多類時按固定優先順序（前情提要 > 正片前段 > 製作人員 > 下集預告 > 片尾 > 片頭）取一類。';

  @override
  String get playerDanmakuClose => '關閉彈幕';

  @override
  String get playerDanmakuOpen => '開啟彈幕';

  @override
  String get playerEpisodeInvalidInput => '請輸入集數（數字）';

  @override
  String playerEpisodeNotFound(int number) {
    return '沒有第 $number 集';
  }

  @override
  String playerEpisodeTotalFromServer(int total, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '共 $total 集 · 來自 $server',
    );
    return '$_temp0';
  }

  @override
  String get playerJumpToEpisode => '跳至第';

  @override
  String get playerEpisodeNumber => '集數';

  @override
  String playerEpisodeBadge(String number) {
    return '第$number集';
  }

  @override
  String get playerDanmakuNetworkSearchHint => '輸入番劇名稱';

  @override
  String get playerDanmakuStopSearch => '停止搜尋';

  @override
  String playerDanmakuResultCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '$_temp0';
  }

  @override
  String playerDanmakuSearchingWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '正在搜尋 · 已取得 $_temp0';
  }

  @override
  String playerDanmakuSearchStoppedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部',
    );
    return '已停止搜尋 · 共 $_temp0';
  }

  @override
  String playerDanmakuPartialServerFailed(String errors) {
    return '部分伺服器搜尋失敗：$errors';
  }

  @override
  String get playerDanmakuSearching => '搜尋中…';

  @override
  String get playerDanmakuNetworkInputHint => '輸入關鍵字搜尋網路彈幕';

  @override
  String playerEpisodeCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 集',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuLocal => '本機彈幕';

  @override
  String get playerDanmakuNetworkComingSoon => '「網路彈幕」功能即將上線';

  @override
  String get playerDanmakuAutoMatch => '自動匹配';

  @override
  String get playerDanmakuAutoMatchComingSoon => '「自動匹配」功能即將上線';

  @override
  String get playerPickDanmakuFile => '選擇彈幕檔案';

  @override
  String playerLocalDanmakuLoaded(String name) {
    return '已載入本機彈幕：$name';
  }

  @override
  String get playerDanmakuLoadFailedCheckFormat => '彈幕載入失敗，請檢查檔案格式';

  @override
  String get playerDanmakuStyle => '彈幕樣式';

  @override
  String get playerDanmakuFontSize => '彈幕字級';

  @override
  String get playerDanmakuSpeed => '彈幕速度';

  @override
  String get playerDanmakuSpeedDesc => '數值越小彈幕越快';

  @override
  String get playerStrokeWidth => '外框粗細';

  @override
  String get playerOpacity => '不透明度';

  @override
  String get playerDanmakuConfig => '彈幕設定';

  @override
  String get playerDanmakuDisplayArea => '顯示區域';

  @override
  String get playerDanmakuLineHeight => '彈幕行高';

  @override
  String get playerDanmakuTop => '頂部彈幕';

  @override
  String get playerDanmakuBottom => '底部彈幕';

  @override
  String get playerDanmakuScroll => '滾動彈幕';

  @override
  String get playerDanmakuMassive => '海量彈幕';

  @override
  String get playerDanmakuMassiveDesc => '軌道佔滿時疊加繪製，彈幕過多不再丟棄';

  @override
  String get playerDanmakuDedupe => '彈幕去重';

  @override
  String get playerDanmakuDedupeDesc => '相同時間下相同彈幕合併為一條';

  @override
  String get playerDanmakuMerge => '彈幕合併';

  @override
  String get playerDanmakuMergeDesc => '不同時間內相同彈幕合併且計數';

  @override
  String get playerDanmakuOffset => '彈幕偏移';

  @override
  String get playerDanmakuTimelineOffset => '時間軸偏移';

  @override
  String get playerDanmakuAdvanceOneSecond => '提前 1 秒';

  @override
  String get playerDanmakuDelayOneSecond => '延後 1 秒';

  @override
  String get playerDanmakuResetOffset => '重設偏移';

  @override
  String get playerDanmakuFont => '彈幕字型';

  @override
  String get danmakuColorModeSourceDesc => '保留彈幕自帶顏色（含會員漸變彩色）';

  @override
  String get danmakuColorModeRandomDesc => '忽略檔案顏色，按色輪逐條隨機著色';

  @override
  String get danmakuColorModeFixedDesc => '彈幕從下面已選顏色裡隨機取色';

  @override
  String playerDanmakuPaletteMaxHint(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '最多選 $max 種顏色',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuPaletteTitle => '彈幕顏色（可多選，隨機使用）';

  @override
  String get playerDanmakuColorExists => '該顏色已在調色盤中';

  @override
  String playerDanmakuPaletteFull(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '已選滿 $max 種',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuAddToPalette => '新增到調色盤';

  @override
  String playerDanmakuPaletteSelected(int selected, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max 種',
    );
    return '已選 $selected/$_temp0';
  }

  @override
  String get playerDanmakuBlockWords => '遮蔽詞';

  @override
  String get playerDanmakuBlockWordsHint => '輸入要遮蔽的關鍵字';

  @override
  String playerFontsImported(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 種字型',
    );
    return '已匯入 $count 個字型檔案，共 $_temp0';
  }

  @override
  String get playerPickFontDir => '選擇字型目錄';

  @override
  String get playerFontDirImportHint => '點選匯入包含 .ttf/.otf 字型的目錄';

  @override
  String playerFontsLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 種字型',
    );
    return '已載入 $_temp0';
  }

  @override
  String get playerPickFont => '選擇字型';

  @override
  String get playerRestartRequired => '需重新啟動應用程式';

  @override
  String get playerDecodeRestartBody => '解碼設定已修改，重新啟動應用程式後生效。\n\n是否立即重新啟動？';

  @override
  String get playerRestartLater => '稍後重新啟動';

  @override
  String get playerRestartNow => '立即重新啟動';

  @override
  String get playerDecodePreset => '解碼預設';

  @override
  String get playerDecodePresetDesc => '切換後需重新啟動應用程式生效，可選立即重新啟動';

  @override
  String get playerDecodeHwPlusDesc => '「硬解+」直通不可用時由核心依次回退硬解 / 軟解';

  @override
  String get playerDiagnosticsContainer => '容器';

  @override
  String get playerDiagnosticsAudioCodec => '音訊編碼';

  @override
  String get playerDiagnosticsVideoOutput => '影片輸出';

  @override
  String get playerDiagnosticsSyncMode => '同步方式';

  @override
  String get playerDiagnosticsPixelFormat => '像素格式';

  @override
  String get playerDiagnosticsContainerFps => '容器影格率';

  @override
  String get playerDiagnosticsActualFps => '實際影格率';

  @override
  String get playerDiagnosticsVideoBitrate => '影片位元率';

  @override
  String get playerDiagnosticsAudioParams => '音訊參數';

  @override
  String get playerDiagnosticsAudioBitrate => '音訊位元率';

  @override
  String get playerDiagnosticsAvSync => '音畫同步';

  @override
  String get playerDiagnosticsCacheGroup => '快取與丟幀';

  @override
  String get playerDiagnosticsBufferDuration => '緩衝時長';

  @override
  String get playerDiagnosticsPlayableDuration => '可播時長';

  @override
  String get playerDiagnosticsCacheUsage => '快取佔用';

  @override
  String get playerDiagnosticsDownlinkRate => '下行速率';

  @override
  String get playerDiagnosticsDroppedFrames => '丟幀';

  @override
  String get playerDiagnosticsDecodeDropped => '解碼丟幀';

  @override
  String get playerDiagnosticsDelayedFrames => '延遲幀';

  @override
  String get playerDiagnosticsAutoRefreshHint => '每秒自動重新整理 · 資料來自 mpv 執行時屬性';

  @override
  String get playerDiagnosticsReadFailed => '無法讀取播放器屬性（播放器可能未就緒或已卡住）';

  @override
  String playerDiagnosticsFailedValue(String keys) {
    return '讀取失敗：$keys（顯示的是上一次成功值）';
  }

  @override
  String playerDiagnosticsFailedValueMore(String keys, int count) {
    return '讀取失敗：$keys 等 $count 項（顯示的是上一次成功值）';
  }

  @override
  String get playerIntroRange => '片頭範圍';

  @override
  String get playerOutroRange => '片尾範圍';

  @override
  String get playerRangeHint => '拖曳或輸入設定時間，可按需調整上方範圍';

  @override
  String get playerSetToCurrentTime => '設為當前時間';

  @override
  String get playerSetToRemainingTime => '設為當前剩餘時間';

  @override
  String get playerEnableIntroOutroSkip => '啟用跳過片頭片尾';

  @override
  String get playerIntroOutroSkipDesc => '透過手動設定秒數來跳過片頭片尾';

  @override
  String get playerAbLoopDesc => '在 A、B 兩點之間反覆播放';

  @override
  String get playerAbLoopPointA => 'A 點';

  @override
  String get playerAbLoopPointB => 'B 點';

  @override
  String get playerAbLoopSetA => '設為 A';

  @override
  String get playerAbLoopSetB => '設為 B';

  @override
  String get playerAbLoopUnset => '未設定';

  @override
  String playerAbLoopCurrent(String time) {
    return '目前位置 $time';
  }

  @override
  String get playerAbLoopClear => '清除 AB 循環';

  @override
  String get playerFlipHorizontal => '水平翻轉';

  @override
  String get playerFlipVertical => '垂直翻轉';

  @override
  String get playerFlipDesc => '畫面與字幕一起鏡像，彈幕保持正向';

  @override
  String get playerNoOtherVideos => '當前資料夾沒有其他影片';

  @override
  String get playerNoQuality => '暫無可用畫質';

  @override
  String get playerQualitySwitchHint => '切換畫質會重開播放並保持進度';

  @override
  String get playerResumeIndicator => '已恢復上次播放進度';

  @override
  String get playerRestartFromBeginning => '從頭開始';

  @override
  String playerSpeedPlaying(String speed) {
    return '正在 $speed 倍速播放';
  }

  @override
  String get playerSpeedSwipeHint => '左右滑動可臨時調節長按倍數';

  @override
  String get playerSpeedAlreadyInPresets => '該播放速度已在預設中';

  @override
  String playerSpeedPresetLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '自訂預設已達上限（$max 個）',
    );
    return '$_temp0';
  }

  @override
  String get playerMyPresets => '我的預設';

  @override
  String get playerPreciseSpeed => '精確調速';

  @override
  String get playerApplyTemporarily => '臨時套用';

  @override
  String get playerAddToPresets => '新增到預設';

  @override
  String get playerSpeedReset => '歸位';

  @override
  String get playerResetPresets => '重設預設';

  @override
  String get playerMode => '模式';

  @override
  String get playerSuperResolutionQuality => '超分品質';

  @override
  String get playerAnime4kLineFilters => '線條處理';

  @override
  String get playerAnime4kLineDarken => '線條加深';

  @override
  String get playerAnime4kLineDarkenDesc => '讓線條更黑、更明顯';

  @override
  String get playerAnime4kLineThin => '線條細化';

  @override
  String get playerAnime4kLineThinDesc => '讓線條更細';

  @override
  String get playerAnime4kDeblur => '去模糊';

  @override
  String get playerAnime4kDeblurDesc => '讓模糊畫面更清晰';

  @override
  String get playerAnime4kDisabledAt4k => '目前為 4K/8K 影片，已停用超解析度';

  @override
  String get playerAnime4kDisabledAtGpuNext => '目前為 GPU-Next 渲染，超解析度無法使用';

  @override
  String get playerRememberSuperResolution => '記憶超分模式';

  @override
  String get playerRememberSuperResolutionDesc => '開啟後自動套用上次的超分模式與品質';

  @override
  String get playerSubtitleTracks => '字幕軌道';

  @override
  String get playerNoSubtitleHint => '當前影片沒有字幕，可在下方匯入外掛字幕';

  @override
  String get playerSubtitleOff => '關閉字幕';

  @override
  String get playerExternalSubtitle => '外掛字幕';

  @override
  String get playerImportExternalSubtitle => '匯入外部字幕';

  @override
  String get playerSubtitleSettings => '字幕設定';

  @override
  String get playerSubtitleDelay => '字幕延遲';

  @override
  String get playerSubtitleStyle => '字幕樣式';

  @override
  String get playerSubtitleMisc => '字幕雜項';

  @override
  String get playerSubtitleFont => '字幕字型';

  @override
  String get playerPickSubtitleFile => '選擇字幕檔案';

  @override
  String get playerExternalSubtitleImported => '已匯入外掛字幕';

  @override
  String get playerRemoveSubtitle => '移除已匯入的字幕';

  @override
  String get playerQuickAdjust => '快捷調整';

  @override
  String get playerResetToZeroSeconds => '重設為 0 秒';

  @override
  String get playerTextColor => '文字顏色';

  @override
  String get playerStrokeColor => '外框顏色';

  @override
  String get playerBackgroundColor => '背景顏色';

  @override
  String get playerBackgroundBoxSize => '背景框大小';

  @override
  String get playerTextEffects => '文字效果';

  @override
  String get playerBold => '粗體';

  @override
  String get playerItalic => '斜體';

  @override
  String get playerLetterSpacing => '字間距';

  @override
  String get playerPreferChineseSubtitle => '優先選中文字幕軌';

  @override
  String get playerPreferChineseSubtitleDesc => '預設啟用中文軌（含「特效/雙語」優先）；手動選過的不改';

  @override
  String get playerSubtitleTrackAutoDesc => '交給核心預設挑選（通常是檔案裡的第一條）';

  @override
  String get playerForceOverrideStyle => '強制覆蓋內嵌樣式';

  @override
  String get playerForceOverrideStyleDesc => '使用上方設定渲染字幕樣式';

  @override
  String get playerStyleFromSubtitleDesc => '字幕使用自帶的樣式與字型';

  @override
  String get playerResetAllStyles => '重設所有樣式';

  @override
  String get playerAssLimitTitle => 'ASS 內嵌字幕的限制';

  @override
  String get playerAssLimitBoldItalicBlur => '粗體 / 斜體 / 模糊';

  @override
  String get playerAssLimitNoEffect => '開啟覆蓋也不生效（mpv 渲染限制）';

  @override
  String get playerAssLimitStyleItems => '顏色 / 外框 / 背景 / 大小 / 位置 / 字間距';

  @override
  String get playerAssLimitTakesEffect => '開啟覆蓋後生效';

  @override
  String get playerAssLimitTextFormats => 'SRT / VTT 等文字字幕';

  @override
  String get playerAssLimitAllEffective => '所有樣式都直接生效';

  @override
  String get playerSubtitleScalePosition => '字幕縮放與位置';

  @override
  String get playerScaleRatio => '縮放比例';

  @override
  String get playerVerticalPosition => '垂直位置';

  @override
  String playerVerticalPositionValue(int value) {
    return '$value（100=視窗底部）';
  }

  @override
  String get playerResetScalePosition => '重設縮放與位置';

  @override
  String playerFontsRefreshed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 種字型',
    );
    return '已重新整理，共 $_temp0';
  }

  @override
  String get playerFontDirCleared => '已清除字型目錄';

  @override
  String get playerFontChangeHint => '字型變更需退出播放器並重新進入後生效';

  @override
  String get playerFontDir => '字型目錄';

  @override
  String get playerFontDirPickHint => '點選選擇包含 .ttf/.otf 字型的目錄';

  @override
  String get playerFontDirClear => '清除目錄';

  @override
  String get playerCurrentFont => '當前字型';

  @override
  String get playerDefaultFont => '預設字型';

  @override
  String get playerPickFontDirFirst => '請先選擇字型目錄';

  @override
  String get playerFollowSystemFonts => '跟隨系統字型';

  @override
  String get playerFontChangeHintFull =>
      '字型變更需退出播放器並重新進入後生效；內嵌 ASS 字幕需開啟「強制覆蓋內嵌樣式」後字型設定才會生效。';

  @override
  String get commonCopy => '複製';

  @override
  String get commonPaste => '貼上';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonSaved => '已儲存';

  @override
  String get commonExpand => '展開';

  @override
  String get commonCollapse => '收合';

  @override
  String get commonSelectAll => '全選';

  @override
  String get commonDeselectAll => '取消全選';

  @override
  String get commonTest => '測試';

  @override
  String get commonTestConnection => '測試連線';

  @override
  String get commonTesting => '測試中…';

  @override
  String get commonSaving => '儲存中…';

  @override
  String get commonMove => '移動';

  @override
  String get commonRename => '重新命名';

  @override
  String get commonResume => '繼續';

  @override
  String get commonOrderAsc => '正序';

  @override
  String get commonOrderDesc => '倒序';

  @override
  String get commonSaveFailed => '儲存失敗';

  @override
  String commonSaveFailedWith(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get commonConnectOk => '連線成功';

  @override
  String commonConnectFailed(String error) {
    return '連線失敗：$error';
  }

  @override
  String get commonCancelSearch => '取消搜尋';

  @override
  String get commonClearSearch => '清除搜尋';

  @override
  String get biliIndexTitle => '索引';

  @override
  String get biliRecommend => '推薦';

  @override
  String get biliBangumi => '嗶哩番劇';

  @override
  String get biliParseLink => '解析連結';

  @override
  String get biliParse => '解析';

  @override
  String get biliNothingHere => '暫無內容';

  @override
  String get biliTimeline => '追番時間表';

  @override
  String get biliToday => '今天';

  @override
  String get biliWeekdayMon => '週一';

  @override
  String get biliWeekdayTue => '週二';

  @override
  String get biliWeekdayWed => '週三';

  @override
  String get biliWeekdayThu => '週四';

  @override
  String get biliWeekdayFri => '週五';

  @override
  String get biliWeekdaySat => '週六';

  @override
  String get biliWeekdaySun => '週日';

  @override
  String get biliFollowed => '已追番';

  @override
  String get biliLinkUnrecognized => '無法識別該連結（支援 ss/ep/BV/av 號與 b23.tv 短鏈）';

  @override
  String get biliParseBangumiLink => '解析番劇連結';

  @override
  String get biliPasteAnimeLinkHint => '貼上番劇/影片連結或 b23.tv 短鏈';

  @override
  String get biliSearchAnime => '搜尋番劇';

  @override
  String get biliSearchAnimeHint => '輸入關鍵字搜尋番劇';

  @override
  String get biliNoAnimeFound => '沒有找到相關番劇';

  @override
  String get biliSeasonDetail => '番劇詳情';

  @override
  String get biliNoEpisodeSelection => '暫無選集';

  @override
  String get biliViewAll => '檢視全部';

  @override
  String get biliSelectEpisode => '選集';

  @override
  String biliRating(String score) {
    return '評分 $score';
  }

  @override
  String biliCountHundredMillion(String value) {
    return '$value億';
  }

  @override
  String biliCountTenThousand(String value) {
    return '$value萬';
  }

  @override
  String get biliIntro => '簡介';

  @override
  String get biliMultiSeason => '多季';

  @override
  String biliEpisodeNo(int number) {
    return '第 $number 話';
  }

  @override
  String get biliVideoFallbackTitle => 'B 站影片';

  @override
  String biliPlayFailed(String error) {
    return '播放失敗：$error';
  }

  @override
  String get biliLevel => '等級';

  @override
  String get biliAssets => '資產';

  @override
  String get biliCoins => '硬幣';

  @override
  String get biliCoinsDesc => '用於投幣等操作';

  @override
  String get biliSignOut => '登出';

  @override
  String get biliMaxLevel => '已滿級';

  @override
  String biliExpValue(int current, int next) {
    return '經驗值 $current / $next';
  }

  @override
  String get biliSignOutConfirm => '確定登出嗶哩嗶哩帳號嗎？';

  @override
  String get biliSignOutAction => '登出';

  @override
  String get biliLoginQrLoading => '正在取得二維碼...';

  @override
  String get biliLoginScanHint => '請使用嗶哩嗶哩用戶端掃碼';

  @override
  String get biliLoginQrFailed => '取得二維碼失敗，請重試';

  @override
  String get biliLoginQrRefreshing => '二維碼已失效，正在重新整理...';

  @override
  String get biliLoginScannedConfirm => '已掃碼，請在手機上確認';

  @override
  String get biliLoginCredentialFailed => '登入憑證取得失敗，請重試';

  @override
  String biliLoginSuccess(String nickname) {
    return '登入成功：$nickname';
  }

  @override
  String get biliLoginFailedRetry => '登入失敗，請重試';

  @override
  String get biliQrSavedToGallery => '二維碼已儲存到相簿';

  @override
  String get biliClientNotFound => '未偵測到嗶哩嗶哩用戶端';

  @override
  String get biliPasteCookieFirst => '請先貼上 Cookie';

  @override
  String get biliCookieInvalid => '登入失敗：Cookie 無效或已過期';

  @override
  String get biliCookieMissingSessdata => 'Cookie 缺少 SESSDATA，無法登入';

  @override
  String get biliLoginCredentialParseFailed => '登入憑證解析失敗（缺少 SESSDATA）';

  @override
  String get biliLoginTitle => '嗶哩嗶哩登入';

  @override
  String get biliLoginQrTab => '掃碼登入';

  @override
  String get biliLoginCookieTab => 'Cookie 登入';

  @override
  String biliLoginRemaining(int seconds) {
    return '剩餘有效時間：$seconds 秒';
  }

  @override
  String get biliQrRefresh => '重新整理二維碼';

  @override
  String get biliSaveToGallery => '儲存到相簿';

  @override
  String get biliOpenApp => '開啟嗶哩嗶哩';

  @override
  String get biliOpenAppDesc => '「開啟嗶哩嗶哩」會在已安裝的嗶哩嗶哩用戶端中自動喚起掃碼確認。';

  @override
  String get biliCookieLoginDesc => '從瀏覽器複製 Cookie 貼上登入（掃碼異常時的備用方式）';

  @override
  String get biliLoggingIn => '登入中...';

  @override
  String get biliCookiePrivacy => 'Cookie 僅在本機加密儲存，不會上傳或記錄日誌。';

  @override
  String get downloadSetDirFirst => '請先設定下載目錄';

  @override
  String get downloadDirGone => '下載目錄不存在，請重新選擇';

  @override
  String biliDanmakuTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 個彈幕下載任務',
    );
    return '$_temp0';
  }

  @override
  String biliVideoTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 個影片下載任務',
    );
    return '$_temp0';
  }

  @override
  String get biliPasteVideoLinkHint =>
      '貼上 B 站影片/番劇連結（BV / av / ss / ep / b23.tv）';

  @override
  String get biliPasteThenParse => '貼上連結後點「解析」';

  @override
  String get downloadNoDir => '未設定下載目錄';

  @override
  String get downloadSetDir => '設定目錄';

  @override
  String biliEpisodesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選 $count 集',
    );
    return '$_temp0';
  }

  @override
  String biliEpisodesSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 集',
    );
    return '已選 $selected / 共 $_temp0';
  }

  @override
  String biliDownloadDanmaku(int count) {
    return '下載彈幕（$count）';
  }

  @override
  String biliDownloadVideo(int count) {
    return '下載影片（$count）';
  }

  @override
  String get biliSyncDanmaku => '同步下載彈幕';

  @override
  String get subtitleSourceSection => '字幕來源';

  @override
  String get subtitleWyzieDesc => '經 sub.wyzie.io 搜尋，需要 API 金鑰';

  @override
  String get subtitleCustomDesc => '可新增多個介面，片名會傳送到目前啟用的介面';

  @override
  String get subtitleCustomEndpointSection => '已新增介面';

  @override
  String get subtitleCustomEndpointAdd => '新增介面';

  @override
  String get subtitleCustomEndpointEdit => '編輯介面';

  @override
  String get subtitleCustomEndpointDelete => '刪除介面';

  @override
  String get subtitleCustomEndpointNameLabel => '介面名稱';

  @override
  String get subtitleCustomEndpointNameHint => '例：我的介面';

  @override
  String get subtitleCustomEndpointDefaultName => '自訂介面';

  @override
  String get subtitleCustomEndpointEmpty => '還沒有自訂介面';

  @override
  String get subtitleCustomEndpointEmptyHint => '點擊右下角加號新增介面';

  @override
  String get subtitleWyzieParams => 'Wyzie 參數';

  @override
  String get subtitleWyzieApiKey => 'WYZIE API 金鑰';

  @override
  String get subtitleWyzieSources => 'Wyzie 來源';

  @override
  String get subtitleLanguage => '字幕語言';

  @override
  String get subtitlePreferredFormat => '偏好格式';

  @override
  String get subtitlePreferredEncoding => '偏好編碼';

  @override
  String get subtitleApiEndpoint => '介面網址';

  @override
  String get subtitleTesting => '正在測試…';

  @override
  String get subtitleTestNoResult => '連線成功，但沒解析出字幕';

  @override
  String subtitleTestOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '連線成功，解析出 $count 條字幕',
    );
    return '$_temp0';
  }

  @override
  String subtitleTestFailed(String error) {
    return '測試失敗：$error';
  }

  @override
  String get subtitleAllSources => '全部來源';

  @override
  String get subtitleAllLanguages => '全部語言';

  @override
  String get subtitleAllFormats => '全部格式';

  @override
  String get subtitleAllEncodings => '全部編碼';

  @override
  String get subtitlePasteKeyHint => '貼上金鑰（wyzie-…）';

  @override
  String get subtitleHowToGetKey => '如何取得金鑰';

  @override
  String subtitleKeyType(String type) {
    return '金鑰類型：$type';
  }

  @override
  String get subtitleKeyInvalid => '金鑰無效';

  @override
  String get subtitleFreeSource => '免費來源';

  @override
  String get subtitlePaidSource => '付費來源';

  @override
  String subtitlePlaceholderHelp(String placeholder) {
    return '用 $placeholder 佔位片名；沒有佔位符時片名會拼到末尾。';
  }

  @override
  String get subtitleHowToCustomEndpoint => '如何自訂介面網址';

  @override
  String get subtitleTestNameHint => '填一個片名（如 你的名字）';

  @override
  String get subtitleTestNameDesc => '用這個片名請求一次，看能否解析出字幕。';

  @override
  String subtitleTestActiveEndpoint(String name) {
    return '目前啟用的介面：$name';
  }

  @override
  String get subtitleSetWyzieKeyFirst => '請先設定 WYZIE API 金鑰';

  @override
  String get subtitleSetCustomUrlFirst => '請先啟用一個自訂字幕介面';

  @override
  String subtitleDownloadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已下載 $count 個字幕',
    );
    return '$_temp0';
  }

  @override
  String subtitleDownloadResult(int ok, int fail) {
    return '下載完成：成功 $ok，失敗 $fail';
  }

  @override
  String get subtitleSearchHint => '輸入影視名稱或 IMDB / TMDB ID';

  @override
  String get subtitleBackToSettings => '返回設定';

  @override
  String get subtitleNoResultHint => '未找到字幕，請換個關鍵字或調整字幕設定';

  @override
  String get subtitleDownloadSettings => '字幕下載設定';

  @override
  String get subtitleCurrentSource => '當前來源';

  @override
  String get subtitleSearchHintShort => '輸入關鍵字後點「確定」搜尋字幕';

  @override
  String subtitleResultHeader(String query, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條',
    );
    return '$query · $_temp0';
  }

  @override
  String get subtitleSearchAgain => '重新搜尋';

  @override
  String subtitleSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 條',
    );
    return '已選 $selected / $_temp0';
  }

  @override
  String get subtitleUnknownSource => '未知來源';

  @override
  String get subtitleDownloadingNow => '下載中…';

  @override
  String subtitleDownloadButton(int count) {
    return '下載字幕（$count）';
  }

  @override
  String get mediaInfoItem => '媒體資訊';

  @override
  String get mediaInfoCopied => '媒體資訊已複製';

  @override
  String mediaInfoTitleWithName(String title) {
    return '媒體資訊 - $title';
  }

  @override
  String get mediaInfoGeneralHeader => '【一般資訊】';

  @override
  String get mediaInfoVideoStreams => '影片流';

  @override
  String get mediaInfoAudioStreams => '音訊流';

  @override
  String get mediaInfoSubtitleStreams => '字幕流';

  @override
  String get mediaInfoFetchFailed => '媒體資訊取得失敗';

  @override
  String get mediaInfoGeneral => '一般資訊';

  @override
  String get mediaInfoFormat => '格式';

  @override
  String get mediaInfoFormatVersion => '格式版本';

  @override
  String get mediaInfoFileSize => '檔案大小';

  @override
  String get mediaInfoOverallBitrate => '總位元率';

  @override
  String get mediaInfoEncodedDate => '編碼日期';

  @override
  String get mediaInfoWritingApp => '編碼應用程式';

  @override
  String get mediaInfoWritingLibrary => '編碼函式庫';

  @override
  String mediaInfoVideoStreamNo(int index) {
    return '影片流 #$index';
  }

  @override
  String mediaInfoAudioStreamNo(int index) {
    return '音訊流 #$index';
  }

  @override
  String mediaInfoSubtitleStreamNo(int index) {
    return '字幕流 #$index';
  }

  @override
  String get mediaInfoNoInfo => '未取得媒體資訊';

  @override
  String get mediaInfoCodec => '編碼';

  @override
  String get mediaInfoProfile => 'Profile';

  @override
  String get mediaInfoCodecId => '編碼ID';

  @override
  String get mediaInfoWidth => '寬';

  @override
  String get mediaInfoHeight => '高';

  @override
  String get mediaInfoAspectRatio => '寬高比';

  @override
  String get mediaInfoFrameRateMode => '影格率模式';

  @override
  String get mediaInfoBitrate => '位元率';

  @override
  String get mediaInfoBitDepth => '位元深度';

  @override
  String get mediaInfoColorSpace => '色彩空間';

  @override
  String get mediaInfoChromaSubsampling => '色度子取樣';

  @override
  String get mediaInfoHdrFormat => 'HDR格式';

  @override
  String get mediaInfoChannels => '聲道';

  @override
  String get mediaInfoStreamSize => '流大小';

  @override
  String get mediaInfoStream => '流';

  @override
  String get networkStorageTitle => '網路儲存';

  @override
  String get networkHostInputRequired => '請先填寫主機位址';

  @override
  String get networkPortInvalid => '連接埠需為 1-65535';

  @override
  String networkDefaultPortWithSynology(String port) {
    return '預設 $port（群暉 5005/5006）';
  }

  @override
  String networkDefaultPort(String port) {
    return '預設 $port';
  }

  @override
  String get networkEditAccount => '編輯帳戶';

  @override
  String get networkAddAccount => '新增帳戶';

  @override
  String get networkDisplayName => '顯示名稱';

  @override
  String get networkDisplayNameHint => '例如：家庭 NAS';

  @override
  String get networkNameRequired => '請輸入名稱';

  @override
  String get networkProtocolLabel => '協定';

  @override
  String get networkHostLabel => '主機位址';

  @override
  String get networkHostHint => 'IP 或網域名稱';

  @override
  String get networkHostRequiredInput => '請輸入主機位址';

  @override
  String get networkPortLabel => '連接埠';

  @override
  String get networkPathDefaultHint => '預設為 /';

  @override
  String get networkAnonymous => '匿名登入';

  @override
  String get networkAnonymousDesc => 'FTP / SMB 匿名存取時開啟';

  @override
  String get networkUseHttps => '使用 HTTPS';

  @override
  String get networkUseHttpsDesc => '啟用後使用加密連線（預設連接埠 443）';

  @override
  String get networkUsername => '帳號';

  @override
  String get networkPassword => '密碼';

  @override
  String get networkHidePassword => '隱藏密碼';

  @override
  String get networkShowPassword => '顯示密碼';

  @override
  String networkSortByBoth(String field, String order) {
    return '按$field$order';
  }

  @override
  String get networkSearchCurrentDir => '搜尋本目錄';

  @override
  String get networkRefreshCurrentDir => '重新整理本目錄';

  @override
  String get networkBackToRoot => '回到共享根目錄';

  @override
  String get networkShowHiddenFiles => '顯示隱藏檔案';

  @override
  String get networkNoMatchingFiles => '沒有匹配的檔案';

  @override
  String get networkDirEmpty => '該目錄為空';

  @override
  String get networkOnlyHiddenFiles => '本目錄只有隱藏檔案';

  @override
  String get networkBackUp => '返回上一層';

  @override
  String get networkModifiedTime => '修改時間';

  @override
  String get networkServerNotProvided => '伺服器未提供';

  @override
  String get networkLocation => '位置';

  @override
  String get networkConnectionLabel => '連線';

  @override
  String get networkDeleteAccount => '刪除帳戶';

  @override
  String get networkNoAccounts => '還沒有網路儲存帳戶';

  @override
  String get networkNoAccountsHint => '點選右下角 + 新增 WebDAV / SMB / FTP 帳戶';

  @override
  String get homeSearchVideos => '搜尋影片';

  @override
  String get homeSearchFoldersAndVideos => '搜尋資料夾與影片';

  @override
  String get homeSortAndFields => '排序與欄位';

  @override
  String get homeSortAndView => '排序與檢視';

  @override
  String get homeNoVideosInFolder => '該資料夾沒有影片';

  @override
  String get homeNoMatchingVideos => '沒有匹配的影片';

  @override
  String get homeNoMatchingContent => '沒有匹配的內容';

  @override
  String get homeNoMatchingFolders => '沒有匹配的資料夾';

  @override
  String get homeRecentPlayed => '最近播放';

  @override
  String get homeOpenLink => '開啟連結';

  @override
  String homeFileGone(String title) {
    return '檔案不存在或已被移動：$title';
  }

  @override
  String get homePermissionHintInSettings => '請在系統設定中手動開啟儲存權限';

  @override
  String get homePermissionDeniedDetail => '儲存權限已被拒絕，需要到系統設定裡手動開啟';

  @override
  String get homePermissionNeeded => '需要授予儲存權限才能掃描影片';

  @override
  String get homeOpenSettings => '前往系統設定開啟';

  @override
  String get homeGrantPermission => '授予權限';

  @override
  String get homeNoVideosFound => '沒有找到影片';

  @override
  String get homeRescan => '重新掃描';

  @override
  String get homeRecheckPermission => '我已開啟，重新檢查';

  @override
  String get openLinkClipboardEmpty => '剪貼簿為空';

  @override
  String get openLinkInvalid => '連結無效，支援 http/https/rtmp/rtsp 等串流媒體協定';

  @override
  String get openLinkHint => '輸入影片直連網址，將線上播放';

  @override
  String get downloadClearFinished => '清除已完成';

  @override
  String get downloadClearFinishedDesc => '只清除已完成和失敗的下載記錄，不會刪除已下載的檔案。';

  @override
  String get downloadNoTasks => '暫無下載任務';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String get downloadStatusCompleted => '完成';

  @override
  String get downloadStatusFailed => '失敗';

  @override
  String get downloadStatusMerging => '合併';

  @override
  String get downloadStatusDownloading => '下載中';

  @override
  String get downloadStatusPending => '等待';

  @override
  String get downloadMergingCannotPause => '合併中，無法暫停';

  @override
  String castSearchStartFailed(String error) {
    return '投放搜尋啟動失敗：$error';
  }

  @override
  String castConnected(String device) {
    return '已投放至 $device';
  }

  @override
  String castFailed(String error) {
    return '投放失敗：$error';
  }

  @override
  String get castSearching => '正在搜尋投放裝置…';

  @override
  String get castNoDevicesFound => '未發現可投放裝置，請確認手機與電視連線同一個 WiFi 後重試。';

  @override
  String get colorEditorCustom => '自訂調色';

  @override
  String get colorEditorCollapseCustom => '收合自訂調色';

  @override
  String get directoryPickerUnreadable => '目錄不可讀或不存在';

  @override
  String get directoryPickerTitle => '選擇下載目錄';

  @override
  String get directoryPickerUp => '上層目錄';

  @override
  String get directoryPickerSelectThis => '選擇此目錄';

  @override
  String get directoryPickerEmpty => '該目錄下沒有子目錄';

  @override
  String get fileOpPin => '固定';

  @override
  String get fileOpUnpin => '取消固定';

  @override
  String get fileOpMultiSelect => '多選';

  @override
  String get fileOpNewName => '新名稱';

  @override
  String get fileOpNameHint => '副檔名之前的名稱';

  @override
  String fileOpLockedExt(String ext) {
    return '副檔名固定為 $ext，不可修改';
  }

  @override
  String get fileOpDeleteFolderVideosOnly => '僅刪除該資料夾內的影片檔案，其他檔案不會被刪除。';

  @override
  String fileOpDeleteSelectedVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '確定刪除選中的 $count 個影片嗎？',
    );
    return '$_temp0';
  }

  @override
  String fileOpDeleteSelectedMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '將刪除選中的 $count 項：資料夾只刪除裡面的影片檔案，其他檔案不會被刪除。',
    );
    return '$_temp0';
  }

  @override
  String get fileOpDeleteAllFiles => '刪除所有檔案';

  @override
  String get fileOpPreparing => '準備中…';

  @override
  String fileOpProgressItem(int current, int total) {
    return '第 $current/$total 項';
  }

  @override
  String fileOpProgressItems(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '$done / $_temp0';
  }

  @override
  String get fileOpProcessing => '處理中…';

  @override
  String fileOpBytesProgress(String done, String total, String percent) {
    return '$done / $total（$percent%）';
  }

  @override
  String get fileSelectionExit => '結束多選';

  @override
  String fileSelectionSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選 $count 項',
    );
    return '$_temp0';
  }

  @override
  String get fileSelectionOps => '檔案操作';

  @override
  String get fileSelectionInvert => '反選';

  @override
  String get folderTransferMoving => '正在移動…';

  @override
  String get folderTransferCopying => '正在複製…';

  @override
  String get folderActionCancelled => '已取消';

  @override
  String folderMovedTo(String title, String dest) {
    return '已移動「$title」到 $dest';
  }

  @override
  String folderCopiedTo(String title, String dest) {
    return '已複製「$title」到 $dest';
  }

  @override
  String folderActionMovedProgressFailed(int done, int total, String failures) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已移動 $done/$_temp0，失敗：$failures';
  }

  @override
  String folderActionCopiedProgressFailed(
    int done,
    int total,
    String failures,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已複製 $done/$_temp0，失敗：$failures';
  }

  @override
  String folderActionDeletedProgressFailed(
    int done,
    int total,
    String failures,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已刪除 $done/$_temp0，失敗：$failures';
  }

  @override
  String folderActionMovedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已移動 $done/$_temp0，失敗：$failures 等 $count 項';
  }

  @override
  String folderActionCopiedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已複製 $done/$_temp0，失敗：$failures 等 $count 項';
  }

  @override
  String folderActionDeletedProgressFailedMore(
    int done,
    int total,
    String failures,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 項',
    );
    return '已刪除 $done/$_temp0，失敗：$failures 等 $count 項';
  }

  @override
  String folderActionCancelledThenMoved(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 項',
    );
    return '已取消（已移動 $_temp0）';
  }

  @override
  String folderActionCancelledThenCopied(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 項',
    );
    return '已取消（已複製 $_temp0）';
  }

  @override
  String folderActionMovedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 項',
    );
    return '已移動 $_temp0到 $dest';
  }

  @override
  String folderActionCopiedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 項',
    );
    return '已複製 $_temp0到 $dest';
  }

  @override
  String get folderNameUnchanged => '名稱沒有變化';

  @override
  String folderRenamedTo(String newName) {
    return '已重新命名為 $newName';
  }

  @override
  String folderDeletedOne(String title) {
    return '已刪除「$title」';
  }

  @override
  String folderDeletedCount(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done 項',
    );
    return '已刪除 $_temp0';
  }

  @override
  String folderVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個影片',
    );
    return '$_temp0';
  }

  @override
  String get optionsSheetFolderSort => '資料夾排序方式';

  @override
  String get optionsSheetFolderSortDir => '資料夾排序方向';

  @override
  String get optionsSheetFolderFields => '資料夾顯示欄位';

  @override
  String get optionsSheetVideoSort => '影片排序方式';

  @override
  String get optionsSheetVideoSortDir => '影片排序方向';

  @override
  String get optionsSheetVideoFields => '影片顯示欄位';

  @override
  String get optionsSheetViewMode => '顯示模式';

  @override
  String get updatePrimarySource => '主下載站';

  @override
  String get updateBackupSource => '備用下載站';

  @override
  String updateLinkPending(String label) {
    return '$label連結待接入';
  }

  @override
  String updateOpenLinkFailed(String label) {
    return '無法開啟$label連結';
  }

  @override
  String updateNewVersion(String version) {
    return '發現新版本 $version';
  }

  @override
  String get updateIgnore => '忽略';

  @override
  String get updateLater => '稍後提醒';

  @override
  String get updateNow => '立即更新';

  @override
  String get updateChooseMethod => '選擇下載方式';

  @override
  String get updatePending => '待接入';

  @override
  String get updateChooseAsset => '選擇安裝包';

  @override
  String get updateAssetArm64 => '64 位';

  @override
  String get updateAssetArm64Hint => 'arm64-v8a · 絕大多數手機';

  @override
  String get updateAssetArmv7 => '32 位';

  @override
  String get updateAssetArmv7Hint => 'armeabi-v7a · 舊手機 / 電視盒子';

  @override
  String get updateAssetX86 => '模擬器';

  @override
  String get updateAssetX86Hint => 'x86_64 · 模擬器 / Windows 子系統';

  @override
  String get updateAssetRecommended => '推薦';

  @override
  String get updateAssetUnavailable => '本版本未提供';

  @override
  String get updateOtherWays => '其他下載方式';

  @override
  String get updateChannelTitle => '選擇下載方式';

  @override
  String get updateChannelMirror => '鏡像加速下載';

  @override
  String get updateChannelMirrorHint => '經加速站下載，國內可直接打開';

  @override
  String get updateChannelDirect => '直連 GitHub';

  @override
  String get updateChannelDirectHint => '需自備網路環境，國內可能打不開';

  @override
  String get updateChannelCustom => '自訂加速網址';

  @override
  String get updateChannelCustomHint => '填加速站地址，或含 url 佔位符時按模板替換';

  @override
  String get updateChannelInvalid => '請輸入以 http:// 或 https:// 開頭的地址';

  @override
  String get updateChannelRemember => '記住我的選擇';

  @override
  String get updateChannelConfirm => '下載';

  @override
  String get updateChannelSettings => '下載方式設定';

  @override
  String get updateBrowserTip => '將用瀏覽器下載，部分瀏覽器可能攔截安裝包';

  @override
  String get updateInstallPackage => '安裝包';

  @override
  String get settingsVault => '安全資料夾';

  @override
  String get settingsVaultDesc => '用密碼鎖住不想被看到的影片';

  @override
  String get vaultTitle => '安全資料夾';

  @override
  String get vaultUnlockTitle => '輸入密碼';

  @override
  String get vaultUnlockDesc => '輸入 4 位密碼進入安全資料夾。';

  @override
  String get vaultSetupTitle => '設定密碼';

  @override
  String get vaultSetupDesc => '設定 4 位數字密碼，之後每次進入都要輸入它。';

  @override
  String get vaultNewPinTitle => '設定新密碼';

  @override
  String get vaultNewPinDesc => '重新設定一個 4 位數字密碼。';

  @override
  String get vaultConfirmTitle => '再輸入一次';

  @override
  String get vaultConfirmDesc => '確認剛才輸入的密碼。';

  @override
  String get vaultQuestionTitle => '設定安全問題';

  @override
  String get vaultQuestionDesc => '忘記密碼時用它找回，答案不區分大小寫。';

  @override
  String get vaultAnswerTitle => '回答問題';

  @override
  String get vaultAnswerDesc => '答對即可重設密碼，答案不區分大小寫。';

  @override
  String get vaultPinWrong => '密碼錯誤';

  @override
  String get vaultPinMismatch => '兩次輸入的密碼不一致';

  @override
  String get vaultPinChanged => '密碼已修改，請用新密碼進入';

  @override
  String vaultLocked(int seconds) {
    return '錯誤次數過多，請 $seconds 秒後再試';
  }

  @override
  String get vaultForgot => '忘記密碼';

  @override
  String get vaultQuestionField => '安全問題';

  @override
  String get vaultQuestionHint => '例如：我的第一輛腳踏車是什麼顏色';

  @override
  String get vaultAnswerField => '答案';

  @override
  String get vaultSetupWarning => '注意：這些檔案在 App 私有目錄裡，解除安裝 App 會一併刪除，也不參與系統備份。';

  @override
  String get vaultSave => '儲存並進入';

  @override
  String get vaultFillAll => '請把問題和答案都填上';

  @override
  String get vaultAnswerWrong => '答案不對';

  @override
  String vaultYourQuestion(String question) {
    return '問題：$question';
  }

  @override
  String get vaultNoQuestion => '這個資料夾沒有設定安全問題，只能清除 App 資料重來（檔案會一起刪除）。';

  @override
  String get vaultConfirmAction => '確定';

  @override
  String get vaultMore => '更多';

  @override
  String get vaultChangePin => '修改密碼';

  @override
  String get vaultChangeQuestion => '修改安全問題';

  @override
  String get vaultNewPinLabel => '新密碼';

  @override
  String get vaultConfirmPinLabel => '確認新密碼';

  @override
  String get vaultPinLengthError => '密碼必須是 4 位數字';

  @override
  String get vaultQuestionChanged => '安全問題和答案已更新';

  @override
  String get vaultReset => '重置安全資料夾';

  @override
  String get vaultResetConfirmTitle => '重置安全資料夾？';

  @override
  String get vaultResetConfirmBody =>
      '此操作會清除安全資料夾的密碼，並銷毀其中的所有檔案（包括影片和資料夾），且無法復原。';

  @override
  String get vaultResetDone => '安全資料夾已重置';

  @override
  String get vaultResetFailed => '重置失敗，還有檔案沒刪掉';

  @override
  String get vaultPinHint => '4 位數字密碼';

  @override
  String get vaultFolderEmpty => '這個資料夾裡沒有影片';

  @override
  String get vaultFolder => '資料夾';

  @override
  String get vaultFileMissing => '檔案不見了，可能已被還原或刪除';

  @override
  String get vaultEmpty => '保險箱還是空的';

  @override
  String get vaultEmptyHint => '在首頁或資料夾頁長按影片/資料夾，選「移入安全資料夾」。';

  @override
  String get vaultSelectAll => '全選';

  @override
  String vaultSelectionCount(int count) {
    return '已選 $count 項';
  }

  @override
  String get vaultRestore => '還原';

  @override
  String get vaultRestoring => '正在還原…';

  @override
  String get vaultRestoreConfirmTitle => '還原到原位置？';

  @override
  String get vaultRestoreConfirmBody => '檔案會搬回原本的資料夾；原資料夾不在了就放到「下載」目錄。';

  @override
  String vaultRestored(int count) {
    return '已還原 $count 項';
  }

  @override
  String vaultRestoredPartial(int done, int failed) {
    return '已還原 $done 項，$failed 項失敗';
  }

  @override
  String get vaultDeleteForever => '永久刪除';

  @override
  String get vaultDeleteConfirmTitle => '永久刪除？';

  @override
  String get vaultDeleteConfirmBody => '這些檔案會被徹底刪除，無法復原。';

  @override
  String vaultDeleted(int count) {
    return '已刪除 $count 項';
  }

  @override
  String vaultDeleteFailed(String reason) {
    return '刪除失敗：$reason';
  }

  @override
  String get fileOpMoveToVault => '移入安全資料夾';

  @override
  String get vaultMoving => '正在移入安全資料夾…';

  @override
  String vaultMoved(int count) {
    return '已移入 $count 項';
  }

  @override
  String vaultMovedPartial(int done, int total, String reason) {
    return '已移入 $done/$total 項；失敗：$reason';
  }

  @override
  String get vaultNeedPinTitle => '先設定密碼';

  @override
  String get vaultNeedPinBody => '移入安全資料夾前需要先設定一個 4 位密碼。';

  @override
  String get vaultGoSetup => '去設定';

  @override
  String get vaultMoveIn => '移入';

  @override
  String get vaultMoveInConfirmTitle => '移入安全資料夾？';

  @override
  String get vaultMoveInConfirmBody =>
      '檔案會從原位置搬進 App 私有目錄，只有輸入密碼才能看到。解除安裝 App 會一起刪除這些檔案。';

  @override
  String get videoCardWatched => '已看完';

  @override
  String get videoCardUnwatched => '未觀看';

  @override
  String get biliCoverUnavailable => '嗶哩封面不可用（快取未命中且下載失敗）';

  @override
  String errorNetworkRequestFailed(String error) {
    return '網路請求失敗: $error';
  }

  @override
  String errorHttpRequestFailed(String status) {
    return '請求失敗（HTTP $status）';
  }

  @override
  String errorHttpSearchFailed(String status) {
    return '搜尋失敗（HTTP $status）';
  }

  @override
  String errorHttpDownloadFailed(String status) {
    return '下載失敗（HTTP $status）';
  }

  @override
  String get errorResponseNotJson => '回應不是 JSON 物件';

  @override
  String errorResponseParseFailed(String error) {
    return '回應解析失敗：$error';
  }

  @override
  String errorResponseDecodeFailed(String error) {
    return '回應解碼失敗：$error';
  }

  @override
  String errorDownloadFailed(String error) {
    return '下載失敗: $error';
  }

  @override
  String errorDownloadTooLarge(String received) {
    return '下載失敗：檔案過大（$received 位元組）';
  }

  @override
  String errorResponseTooLarge(String received, String max) {
    return '回應異常（已讀 $received 位元組，超過 $max 上限）';
  }

  @override
  String errorResponseTooLargeAborted(String received) {
    return '回應過大（$received 位元組），已放棄解析';
  }

  @override
  String get errorServerReturned => '伺服器回傳錯誤';

  @override
  String errorServerReturnedCode(String code) {
    return '伺服器回傳錯誤（code=$code）';
  }

  @override
  String get errorUnknown => '未知錯誤';

  @override
  String get errorNetworkConnectionMissing => '網路連線不存在';

  @override
  String get biliWbiKeyMissingPlay => '未取得 WBI 金鑰，無法解析播放位址';

  @override
  String get biliWbiKeyMissingSearch => '未取得 WBI 金鑰，無法搜尋';

  @override
  String get biliRiskControlTriggered => '觸發風控驗證（v_voucher），請稍後重試或切換網路';

  @override
  String get biliVideoNotFound => '影片不存在或無權存取';

  @override
  String get biliVideoNoAccess => '無權存取，可能需要登入或大會員';

  @override
  String get biliVideoVipRequired => '需要大會員權限';

  @override
  String get biliVideoRiskControlFailed => '風控驗證失敗，請稍後重試';

  @override
  String get biliVideoExclusive => '專屬影片，需開通相應權限';

  @override
  String get biliDownloadLinkUnrecognized =>
      '無法識別 B 站連結（支援 BV / av / ss / ep / 合集連結 / b23.tv 短鏈）';

  @override
  String get biliDownloadNoVideoParts => '未解析到影片分 P';

  @override
  String get biliDownloadBangumiNoEpisodes => '該番劇沒有可下載的集數';

  @override
  String get biliDownloadCollectionNoVideos => '該合集沒有可下載的影片';

  @override
  String get biliDownloadCollectionEmpty => '該合集暫無內容';

  @override
  String get biliDownloadNoDanmaku => '該集沒有彈幕';

  @override
  String get biliDownloadNoVideoStream => '未取得影片流';

  @override
  String get biliDownloadMergeFailed => '影音合併失敗';

  @override
  String get biliDownloadNetworkFailed => '網路請求失敗';

  @override
  String get biliDownloadWriteFailed => '寫入檔案失敗（磁碟空間或權限）';

  @override
  String biliDownloadWriteFailedDetail(String error) {
    return '寫入檔案失敗（磁碟空間或權限）：$error';
  }

  @override
  String get wyzieSearchNoSubtitles => '搜尋失敗（HTTP 400）';

  @override
  String get wyzieNoMatch => '未找到匹配的影視，請換個關鍵字';

  @override
  String get customSubtitleUrlInvalid => '自訂字幕位址無效（需要 http/https 位址）';

  @override
  String customSubtitleResponseUnparsable(String message) {
    return '無法解析該位址的回應：$message';
  }

  @override
  String get customSubtitleResponseNotJson => '回應不是合法 JSON';

  @override
  String get customSubtitleResponseNoList => '回應裡找不到字幕清單';

  @override
  String dandanServerUrlInvalid(String url) {
    return '伺服器位址無效（需以 http/https 開頭）: $url';
  }

  @override
  String get networkConnectTimeout => '連線逾時：伺服器無回應，請檢查位址與連接埠';

  @override
  String ftpRefusedConnection(String code) {
    return 'FTP 伺服器拒絕連線（代碼 $code）';
  }

  @override
  String get ftpResumeUnsupported => 'FTP 伺服器不支援續傳（REST）';

  @override
  String ftpTransferRejected(String code) {
    return 'FTP 伺服器拒絕檔案傳輸（代碼 $code）';
  }

  @override
  String ftpRootUnavailable(String code) {
    return 'FTP 根目錄不可用（代碼 $code）';
  }

  @override
  String get ftpLoginFailed => 'FTP 登入失敗，請檢查帳號密碼';

  @override
  String get ftpBinaryModeRejected => 'FTP 伺服器拒絕二進位模式';

  @override
  String ftpListFailed(String code) {
    return 'FTP 目錄列表失敗（代碼 $code）';
  }

  @override
  String get ftpConnectionClosed => 'FTP 連線被伺服器關閉';

  @override
  String get ftpUnexpectedResponse => 'FTP 伺服器回傳異常回應';

  @override
  String get ftpConnectionInterrupted => 'FTP 連線中斷';

  @override
  String get ftpPassiveUnsupported => 'FTP 伺服器不支援被動模式';

  @override
  String get ftpPassiveParseFailed => 'FTP 被動模式回應無法解析';

  @override
  String get webdavNotAFile => '檔案不存在或不是檔案';

  @override
  String get webdavTargetIsDirectory => '目標是一個目錄';

  @override
  String get webdavRangeIgnored => '伺服器忽略了分段請求，無法精確跳轉';

  @override
  String webdavRangeFailed(String status) {
    return '分段請求失敗（HTTP $status）';
  }

  @override
  String get webdavRangeStartMismatch => '伺服器回傳的分段起點與請求不一致';

  @override
  String webdavDownloadFailedAuth(String status) {
    return '下載失敗（HTTP $status，驗證失敗）';
  }

  @override
  String webdavDirectoryTooLarge(String mb) {
    return '目錄過大：回應超過 ${mb}MB';
  }

  @override
  String webdavRequestFailed(String status) {
    return 'WebDAV 請求失敗（HTTP $status）';
  }

  @override
  String webdavRequestFailedAuth(String status) {
    return 'WebDAV 請求失敗（HTTP $status，驗證失敗）';
  }

  @override
  String get smbNotConnected => 'SMB 尚未連線';

  @override
  String get smbAuthFailed => '使用者名稱或密碼錯誤';

  @override
  String get smbAccessDenied => '拒絕存取（權限不足）';

  @override
  String get smbPathNotFound => '路徑不存在';

  @override
  String get smbRequestFailed => 'SMB 請求失敗';

  @override
  String get netPathScheme => '網路路徑不能包含 URI scheme';

  @override
  String get netPathTooLong => '網路路徑過長';

  @override
  String get netPathTooManySegments => '網路路徑段數過多';

  @override
  String get netPathSegmentEmpty => '路徑段不能為空';

  @override
  String get netPathSegmentTooLong => '路徑段過長';

  @override
  String get netPathDotSegment => '網路路徑不能包含 . 或 ..';

  @override
  String get netPathSegmentSeparator => '路徑段不能包含分隔符';

  @override
  String get netPathSegmentControlChar => '路徑段不能包含控制字元';

  @override
  String get fileOpSourceMissing => '來源檔案不存在或已被移動';

  @override
  String fileOpWriteFailed(String name, String error) {
    return '寫入失敗：$name（$error）';
  }

  @override
  String get fileOpCopiedButDeleteFailed => '已複製到目標位置，但刪除原始檔案失敗，請手動清理';

  @override
  String fileOpRenameTempFailed(String error) {
    return '重新命名暫存檔案失敗：$error';
  }

  @override
  String get fileOpTargetExists => '同目錄下已存在同名檔案或資料夾';

  @override
  String fileOpRenameFailed(String error) {
    return '重新命名失敗：$error';
  }

  @override
  String get fileOpFileMissing => '檔案不存在或已被刪除';

  @override
  String fileOpDeleteFailed(String error) {
    return '刪除失敗：$error';
  }

  @override
  String get fileOpFolderMissing => '資料夾不存在或已被刪除';

  @override
  String get fileOpNoVideosInFolder => '該資料夾內沒有可刪除的影片檔案';

  @override
  String get fileOpSelectTargetFolder => '請選擇目標資料夾';

  @override
  String get fileOpTargetUnreadable => '目標資料夾不存在或不可讀';

  @override
  String get fileOpAlreadyInFolder => '該資料夾已經在這個目錄裡了';

  @override
  String get fileOpAlreadyInFolderVideo => '該影片已經在這個目錄裡了';

  @override
  String get fileOpIntoItself => '不能把資料夾複製或移動到它自己的子目錄裡';

  @override
  String get fileOpNameEmpty => '名稱不能為空';

  @override
  String get fileOpNameInvalid => '名稱不合法';

  @override
  String get fileOpNameHasSeparator => '名稱不能包含路徑分隔符';

  @override
  String get fileOpNameIllegalChars => '名稱不能包含 \\ / : * ? \" < > | 等字元';

  @override
  String get fileOpNameEmptyBeforeExt => '請輸入副檔名之前的名稱';

  @override
  String get commonGotIt => '知道了';

  @override
  String get commonErrorsSeparator => '；';

  @override
  String get playerEqualizerPresetFlat => '平直';

  @override
  String get playerEqualizerPresetDialogue => '對白增強';

  @override
  String get playerEqualizerPresetCinema => '電影';

  @override
  String get playerEqualizerPresetBass => '低音震撼';

  @override
  String get playerEqualizerPresetTreble => '高音清晰';

  @override
  String get playerEqualizerPresetNight => '柔和夜間';

  @override
  String get biliVipNormal => '普通會員';

  @override
  String get biliVipAnnual => '年度大會員';

  @override
  String get biliVipMember => '大會員';

  @override
  String biliPlaylistEpisode(String index) {
    return '第 $index 集';
  }

  @override
  String get subtitleUnknownName => '未知字幕';

  @override
  String get subtitleUnknownLanguage => '未知語言';

  @override
  String get danmakuServerDefaultName => '彈彈Play（預設）';

  @override
  String get danmakuServerAutoMatchBlocked => '請先停用彈彈Play 伺服器';

  @override
  String danmakuServerAutoMatchBlockedDetail(String name) {
    return '已啟用「$name」伺服器時不可開啟「切集自動匹配彈幕」，如需使用請先停用該伺服器';
  }

  @override
  String get danmakuMergePickLocal => '本機選取';

  @override
  String get danmakuMergePickCache => '快取選取';

  @override
  String get danmakuMergeOutputDir => '輸出目錄';

  @override
  String danmakuMergeSelectedTitle(int count) {
    return '待合併檔案（$count）';
  }

  @override
  String get danmakuMergeClear => '清除';

  @override
  String get danmakuMergeFileStatsLoading => '讀取中…';

  @override
  String get danmakuMergeFileUnreadable => '無法讀取';

  @override
  String danmakuMergeFileCount(int count) {
    return '$count 則';
  }

  @override
  String danmakuMergeFileLast(String last) {
    return '最晚彈幕 $last';
  }

  @override
  String get danmakuMergePreviewTitle => '彈幕預覽';

  @override
  String get danmakuMergePreviewLoading => '正在讀取彈幕…';

  @override
  String get danmakuMergePreviewEmpty => '沒有可預覽的彈幕';

  @override
  String get danmakuMergePreviewStatCount => '總數';

  @override
  String get danmakuMergePreviewStatFirst => '最早';

  @override
  String get danmakuMergePreviewStatLast => '最晚';

  @override
  String get danmakuMergePreviewSearchHint => '搜尋彈幕內容';

  @override
  String get danmakuMergePreviewNoMatch => '沒有符合的彈幕';

  @override
  String get danmakuMergePreviewSortAsc => '時間升序';

  @override
  String get danmakuMergePreviewSortDesc => '時間降序';

  @override
  String get danmakuMergePreviewJumpTime => '時間跳轉';

  @override
  String danmakuMergePreviewFromTime(String time) {
    return '從 $time 開始';
  }

  @override
  String get danmakuMergePreviewClearTime => '清除時間過濾';

  @override
  String get danmakuMergePreviewBackTop => '返回頂部';

  @override
  String get danmakuMergeJumpTimeTitle => '按時間跳轉';

  @override
  String get danmakuMergeJumpTimeHour => '時';

  @override
  String get danmakuMergeJumpTimeMinute => '分';

  @override
  String get danmakuMergeJumpTimeSecond => '秒';

  @override
  String get danmakuMergeJumpTimeInvalid => '請輸入有效的時、分、秒';

  @override
  String get danmakuMergeJumpTimeNone => '該時間之後沒有彈幕';

  @override
  String get danmakuMergeEmpty => '尚未新增彈幕檔案';

  @override
  String get danmakuMergeNeedTwo => '至少選擇兩個 XML 彈幕檔案';

  @override
  String get danmakuMergeAction => '合併並輸出';

  @override
  String get danmakuMergeGuide => '查看使用教學';

  @override
  String get danmakuMergeGuidePending => '使用教學連結待接入';

  @override
  String get danmakuMergeNameTitle => '輸出檔名';

  @override
  String get danmakuMergeNameLabel => '檔名';

  @override
  String get danmakuMergeNameInvalid => '檔名不能為空，也不能包含路徑分隔符';

  @override
  String get danmakuMergeMerging => '正在合併...';

  @override
  String get danmakuMergeRemove => '移除';

  @override
  String get danmakuMergeSourceLocal => '本機檔案';

  @override
  String get danmakuMergeSourceNetwork => '網路快取';

  @override
  String get danmakuMergeSourceBilibili => 'B 站快取';

  @override
  String get danmakuMergeDoneTitle => '合併完成';

  @override
  String danmakuMergeDoneCount(int count) {
    return '共合併 $count 則彈幕';
  }

  @override
  String danmakuMergeFailedWith(String error) {
    return '合併失敗：$error';
  }

  @override
  String danmakuMergeInvalidFile(String name) {
    return '彈幕檔案「$name」無法讀取或沒有可用的彈幕';
  }

  @override
  String get danmakuMergeLocalTitle => '選擇本機彈幕';

  @override
  String get danmakuMergeLocalEmpty => '目前目錄沒有 XML 彈幕檔案';

  @override
  String danmakuMergeAddSelected(int count) {
    return '新增（$count）';
  }

  @override
  String get danmakuMergeCacheTitle => '選擇已快取彈幕';

  @override
  String get danmakuMergeCacheLoading => '正在尋找已快取的彈幕…';

  @override
  String get danmakuMergeCacheEmpty => '還沒有已快取的彈幕';

  @override
  String get danmakuMergeCacheEmptyHint => '使用自動匹配或網路彈幕搜尋後，彈幕會快取到此處';

  @override
  String get danmakuSearchNoResult => '未找到相關番劇，請嘗試其他關鍵字';

  @override
  String danmakuSearchFailed(String errors) {
    return '搜尋失敗：$errors';
  }

  @override
  String get danmakuOffsetNone => '無偏移';

  @override
  String danmakuOffsetDelay(String time) {
    return '延後 $time';
  }

  @override
  String danmakuOffsetAdvance(String time) {
    return '提前 $time';
  }

  @override
  String get playerAudioFallbackNoTrack => '當前音軌無法播放，且沒有其他可切換的音軌';

  @override
  String playerAudioFallbackSwitched(String name) {
    return '當前音軌無法播放，已自動切換到「$name」';
  }

  @override
  String playerPlaybackFailed(String error) {
    return '播放失敗：$error';
  }

  @override
  String get playerAudioEffectsUnsupported => '當前播放核心不支援所選音效，已自動跳過';

  @override
  String playerDiagnosticsDuration(String minutes, String seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String playerDiagnosticsAvsyncAudioAhead(String value) {
    return '$value 音訊超前';
  }

  @override
  String playerDiagnosticsAvsyncVideoAhead(String value) {
    return '$value 影片超前';
  }

  @override
  String playerDiagnosticsWarnDroppedFrames(int dropped) {
    return '已丟幀 $dropped 幀：渲染跟不上，可嘗試降超分檔位或改硬解';
  }

  @override
  String get playerDiagnosticsWarnSoftwareDecode =>
      '當前為軟解（CPU 解碼）：高位元率/高解析度可能掉幀發熱';

  @override
  String playerDiagnosticsWarnAvsync(String value) {
    return '音畫不同步：$value';
  }

  @override
  String get cacheCategoryListThumbs => '影片清單封面縮圖';

  @override
  String get cacheCategoryNetworkDanmaku => '網路彈幕快取';

  @override
  String get cacheCategoryBiliCovers => '嗶哩封面快取';

  @override
  String get cacheCategoryOther => '其他快取';

  @override
  String get updateNoNotes => '暫無更新說明';

  @override
  String get buildInfoNoRevision => '本次建置未注入提交雜湊（需用 tools/ 裡的建置指令碼編譯）';

  @override
  String buildInfoCopied(String revision) {
    return '已複製 $revision';
  }

  @override
  String buildInfoCopiedDirty(String revision) {
    return '已複製 $revision（工作區有未提交變更）';
  }

  @override
  String get castDeviceOffline => '裝置已離線';

  @override
  String get castNoLanIpv4 => '未找到區域網路 IPv4 位址';

  @override
  String get castFileMissing => '檔案不存在';

  @override
  String get dolbyVisionHintTitle => '杜比視界影片';

  @override
  String get dolbyVisionHintBody =>
      '該影片為杜比視界（Dolby Vision）編碼。\n若畫面發綠/發紫，請在「播放設定 → 解碼」啟用 GPU-next 渲染並切換軟解；\n若仍無法解決，則該裝置可能不支援杜比視界播放。';

  @override
  String playerNetworkDanmakuLoadedManual(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime · $episode（$server）';
  }

  @override
  String playerNetworkDanmakuLoadedAuto(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime $episode（$server）';
  }

  @override
  String get playerDanmakuLocateNoEpisode => '未能從檔名識別集數，可用上方輸入框直接跳轉';

  @override
  String playerDanmakuLocateEpisodeMissing(String number) {
    return '未找到第 $number 集，可用上方輸入框直接跳轉';
  }

  @override
  String get legalAgreeCheckbox => '我已閱讀並同意以上隱私權政策';

  @override
  String get legalDisagreeExit => '不同意並退出';

  @override
  String legalAgreeWithCountdown(String seconds) {
    return '同意並繼續 ($seconds 秒)';
  }

  @override
  String get legalAgreeContinue => '同意並繼續';

  @override
  String get commonListSeparator => '、';

  @override
  String commonLabelWithColon(String label) {
    return '$label：';
  }

  @override
  String mediaInfoStreamsGroupTitle(String title) {
    return '【$title】';
  }

  @override
  String get settingsFontPreviewSample => '0123456789，。！？；：“”（）【】…·';

  @override
  String folderActionDestWithTarget(String dest, String target) {
    return '$dest：$target';
  }

  @override
  String fileOpItemIssue(String name, String reason) {
    return '「$name」$reason';
  }

  @override
  String fileOpItemFailed(String name, String reason) {
    return '$name：$reason';
  }

  @override
  String get commonColorCyan => '青色';

  @override
  String get commonColorGreen => '綠色';

  @override
  String get commonColorYellow => '黃色';

  @override
  String get commonDefault => '預設';

  @override
  String commonDeleteConfirm(String name) {
    return '確定刪除「$name」嗎？';
  }

  @override
  String commonDeleteConfirmIrreversible(String name) {
    return '確定刪除「$name」嗎？此操作無法復原。';
  }

  @override
  String get mediaInfoSampleRates => '取樣率';

  @override
  String get commonLanguage => '語言';

  @override
  String get downloadManagerTitle => '下載管理';

  @override
  String get biliVideoDownloadTitle => '影片下載';

  @override
  String get biliDanmakuDownloadTitle => '彈幕下載';

  @override
  String get biliSubtitleDownloadTitle => '字幕下載';

  @override
  String get commonQuality => '畫質';

  @override
  String playerDelaySeconds(String value) {
    return '$value 秒';
  }
}
