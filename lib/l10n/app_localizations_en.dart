// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Meow Player';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsThemeModeAmoled => 'AMOLED Black';

  @override
  String get settingsThemeColorSkyBlue => 'Sky Blue';

  @override
  String get settingsThemeColorBlue => 'Blue';

  @override
  String get settingsThemeColorLightBlue => 'Light Blue';

  @override
  String get settingsThemeColorIndigo => 'Indigo';

  @override
  String get settingsThemeColorTeal => 'Teal';

  @override
  String get settingsThemeColorMint => 'Mint';

  @override
  String get settingsThemeColorLightGreen => 'Light Green';

  @override
  String get settingsThemeColorLime => 'Lime';

  @override
  String get settingsThemeColorAmber => 'Amber';

  @override
  String get settingsThemeColorOrange => 'Orange';

  @override
  String get settingsThemeColorDeepOrange => 'Deep Orange';

  @override
  String get settingsThemeColorRed => 'Red';

  @override
  String get settingsThemeColorPink => 'Pink';

  @override
  String get settingsThemeColorHotPink => 'Hot Pink';

  @override
  String get settingsThemeColorViolet => 'Violet';

  @override
  String get settingsThemeColorPurple => 'Purple';

  @override
  String get settingsThemeColorDeepPurple => 'Deep Purple';

  @override
  String get settingsThemeColorBlueGrey => 'Blue Grey';

  @override
  String get settingsThemeColorBrown => 'Brown';

  @override
  String get settingsThemeColorGrey => 'Grey';

  @override
  String get settingsPaletteTonalSpot => 'Standard';

  @override
  String get settingsPaletteFidelity => 'Fidelity';

  @override
  String get settingsPaletteMonochrome => 'Monochrome';

  @override
  String get settingsPaletteNeutral => 'Neutral';

  @override
  String get settingsPaletteVibrant => 'Vibrant';

  @override
  String get settingsPaletteExpressive => 'Expressive';

  @override
  String get settingsPaletteContent => 'Soft';

  @override
  String get settingsPaletteRainbow => 'Rainbow';

  @override
  String get settingsPaletteFruitSalad => 'Fruit Salad';

  @override
  String get settingsPaletteCandyPop => 'Candy Pop';

  @override
  String get settingsPaletteChroma => 'Chroma';

  @override
  String get settingsPaletteHighContrast => 'High Contrast';

  @override
  String get settingsPaletteJolly => 'Jolly';

  @override
  String get settingsPaletteMaterial => 'Classic';

  @override
  String get settingsPaletteMaterial3Legacy => 'Legacy';

  @override
  String get settingsPaletteOneHue => 'One Hue';

  @override
  String get settingsPaletteSoft => 'Subtle';

  @override
  String get settingsPaletteUltraContrast => 'Ultra Contrast';

  @override
  String get settingsPaletteVivid => 'Vivid';

  @override
  String get settingsPaletteVividBackground => 'Vivid Background';

  @override
  String get settingsPaletteVividSurfaces => 'Vivid Surfaces';

  @override
  String get playerDoubleTapPause => 'Play/Pause';

  @override
  String get playerDoubleTapSeek => 'Seek back/forward';

  @override
  String get playerDoubleTapMixed => 'Mixed';

  @override
  String get playerOrientationPortrait => 'Lock portrait';

  @override
  String get playerOrientationLandscape => 'Lock landscape';

  @override
  String get playerVideoFitFill => 'Stretch';

  @override
  String get playerVideoFitCover => 'Crop';

  @override
  String get playerVideoFitFitWidth => 'Fit width';

  @override
  String get playerVideoFitFitHeight => 'Fit height';

  @override
  String get playerVideoFitNone => 'Original';

  @override
  String get playerVideoFitScaleDown => 'Scale down';

  @override
  String get playerActionSubtitle => 'Subtitles';

  @override
  String get playerActionAudio => 'Audio';

  @override
  String get playerActionAspect => 'Aspect';

  @override
  String get playerActionDecode => 'Decoding';

  @override
  String get playerActionChapter => 'Chapters';

  @override
  String get playerActionBookmark => 'Bookmarks';

  @override
  String get playerActionCast => 'Cast';

  @override
  String get playerActionPip => 'PiP';

  @override
  String get playerActionListen => 'Listen';

  @override
  String get playerActionLoop => 'Loop';

  @override
  String get playerActionIntroOutro => 'Intro/Outro';

  @override
  String get playerActionDiagnostics => 'Diagnostics';

  @override
  String get playerActionEqualizer => 'Equalizer';

  @override
  String get playerActionAbLoop => 'A-B Loop';

  @override
  String get playerActionFlip => 'Picture Flip';

  @override
  String get playerActionFrameGen => 'Frame generation';

  @override
  String get playerFrameGenEnable => 'Enable frame generation';

  @override
  String get playerFrameGenTargetFps => 'Target frame rate';

  @override
  String get playerFrameGenUnsupported =>
      'GPU-next + Vulkan are not enabled, so frame generation will not take effect. Turn both on in \"Playback settings → Decoding\" first.';

  @override
  String get playerFrameGenApplyHint =>
      'Changes are applied to mpv immediately; if the picture looks wrong, reopen the video or turn frame generation off.';

  @override
  String get playerRememberFrameGen => 'Remember frame generation';

  @override
  String get playerRememberFrameGenDesc =>
      'Keep the frame generation switch on when you open a video again';

  @override
  String get playerFrameGenHighFpsWarn =>
      'Target frame rates of 90 and above are demanding on performance';

  @override
  String get playerFrameGenExperimentalTitle => 'Enable frame generation';

  @override
  String get playerFrameGenExperimentalBody =>
      'Frame generation is highly experimental and does not look perfect on real devices:\n\n• Video is composited once more through a Flutter texture, so generated frames do not always land on the next refresh cycle — expect slight stutter rather than the even pacing of a native direct-to-surface renderer.\n• Motion analysis runs at a limited resolution, so fast motion, busy textures and subtitle edges may show ghosting or artifacts.\n• High target frame rates add significant GPU load: the device heats up, drains faster and may throttle during long playback.\n\nEnabling it means you accept these limits.';

  @override
  String get playerFrameGenExperimentalConfirm => 'Enable anyway';

  @override
  String get playerFrameGenAutoDisabled =>
      'GPU-Next and Vulkan have been turned off; reopen the video for it to take effect';

  @override
  String get commonName => 'Name';

  @override
  String get commonDate => 'Date';

  @override
  String get commonSize => 'Size';

  @override
  String get commonCount => 'Count';

  @override
  String get commonDuration => 'Duration';

  @override
  String get commonAscending => 'Ascending';

  @override
  String get commonDescending => 'Descending';

  @override
  String get commonPath => 'Path';

  @override
  String get commonResolution => 'Resolution';

  @override
  String get commonProgress => 'Progress';

  @override
  String get commonSubtitleIndicator => 'Subtitle';

  @override
  String get commonFrameRate => 'Frame rate';

  @override
  String get commonResolutionFrameRate => 'Resolution/Framerate';

  @override
  String get commonFullName => 'Full name';

  @override
  String get viewModeTree => 'Tree';

  @override
  String get viewModeList => 'List';

  @override
  String get superResolutionQualityFast => 'Smooth';

  @override
  String get superResolutionQualityFastDesc => 'Low GPU usage, speed first';

  @override
  String get superResolutionQualityBalanced => 'Balanced';

  @override
  String get superResolutionQualityBalancedDesc =>
      'Balanced speed and quality (recommended)';

  @override
  String get superResolutionQualityHigh => 'Sharp';

  @override
  String get superResolutionQualityHighDesc => 'High GPU usage, best quality';

  @override
  String get superResolutionModeOffDesc =>
      'Super resolution disabled, output the original picture';

  @override
  String get superResolutionModeA => 'Mode A';

  @override
  String get superResolutionModeADesc =>
      'Optimized for 1080p animation\nHigh blur, resampling artifacts';

  @override
  String get superResolutionModeB => 'Mode B';

  @override
  String get superResolutionModeBDesc =>
      'Optimized for 720p animation\nLow blur, downsampling ringing';

  @override
  String get superResolutionModeC => 'Mode C';

  @override
  String get superResolutionModeCDesc =>
      'Optimized for 480p animation\nHighest PSNR, low perceptual quality';

  @override
  String get superResolutionModeAPlus => 'Mode A+';

  @override
  String get superResolutionModeAPlusDesc =>
      'A+A two-pass upscale\nHighest perceptual quality, stronger line reconstruction (slower)';

  @override
  String get superResolutionModeBPlus => 'Mode B+';

  @override
  String get superResolutionModeBPlusDesc =>
      'B+B two-pass upscale\nHigh perceptual quality, better for 720p (slower)';

  @override
  String get superResolutionModeCPlus => 'Mode C+';

  @override
  String get superResolutionModeCPlusDesc =>
      'C+A two-pass upscale\nSlightly higher perceptual quality, improved 480p (slower)';

  @override
  String get decodeModeAutoSafeDesc =>
      'Pick a safe hardware decoder automatically';

  @override
  String get decodeModeHwCopy => 'HW';

  @override
  String get decodeModeHwCopyDesc =>
      'Force hardware decoding, compatible with subtitles and super resolution';

  @override
  String get decodeModeHwPlus => 'HW+';

  @override
  String get decodeModeHwPlusDesc =>
      'Direct path first, fall back automatically on failure';

  @override
  String get decodeModeSw => 'SW';

  @override
  String get decodeModeSwDesc => 'Pure CPU decoding';

  @override
  String get decodePresetFast => 'Fast';

  @override
  String get decodePresetFastDesc => 'Performance first';

  @override
  String get decodePresetStandardDesc => 'Standard configuration';

  @override
  String get decodePresetHighQuality => 'High quality';

  @override
  String get decodePresetHighQualityDesc => 'Quality first';

  @override
  String get decodePresetGpuHq => 'GPU high quality';

  @override
  String get decodePresetGpuHqDesc => 'High quality rendering';

  @override
  String get decodePresetLowLatency => 'Low latency';

  @override
  String get decodePresetLowLatencyDesc => 'Reduce buffering';

  @override
  String get decodePresetSwFast => 'SW fast';

  @override
  String get decodePresetSwFastDesc => 'Software decoding acceleration';

  @override
  String get chapterSkipIntro => 'Skip intro';

  @override
  String get chapterSkipRecap => 'Skip recap';

  @override
  String get chapterSkipOutro => 'Skip outro';

  @override
  String get chapterSkipCredits => 'Skip credits';

  @override
  String get chapterSkipColdOpen => 'Skip cold open';

  @override
  String get chapterSkipPreview => 'Skip preview';

  @override
  String get playlistSortNameAsc => 'Name ascending';

  @override
  String get playlistSortNameDesc => 'Name descending';

  @override
  String get playlistSortDateAsc => 'Date ascending';

  @override
  String get playlistSortDateDesc => 'Date descending';

  @override
  String get subtitleAlignLeft => 'Left';

  @override
  String get subtitleAlignRight => 'Right';

  @override
  String get subtitleBorderOutline => 'Outline';

  @override
  String get subtitleBorderBox => 'Background box';

  @override
  String get subtitlePresetWhite => 'White';

  @override
  String get subtitlePresetBlack => 'Black';

  @override
  String get subtitlePresetTranslucentBlack => 'Translucent black';

  @override
  String get subtitlePresetOpaqueBlack => 'Opaque black';

  @override
  String get subtitlePresetTranslucentWhite => 'Translucent white';

  @override
  String get subtitlePresetTranslucentBlue => 'Translucent blue';

  @override
  String get commonExternalTag => 'External';

  @override
  String get commonAuto => 'Auto';

  @override
  String get audioChannelAutoSafe => 'Auto safe';

  @override
  String get audioChannelMono => 'Mono';

  @override
  String get audioChannelStereo => 'Stereo';

  @override
  String get audioChannelReverseStereo => 'Reverse stereo';

  @override
  String audioTrackFallbackName(String id) {
    return 'Audio track $id';
  }

  @override
  String subtitleTrackFallbackName(String id) {
    return 'Track $id';
  }

  @override
  String get networkTierApi => 'API';

  @override
  String get networkTierText => 'Text';

  @override
  String get networkTierDownload => 'Download';

  @override
  String get networkTierStream => 'Stream';

  @override
  String get commonOff => 'Off';

  @override
  String get danmakuColorModeSource => 'Follow danmaku color';

  @override
  String get danmakuColorModeRandom => 'Random gradient';

  @override
  String get danmakuColorModeFixed => 'Custom color';

  @override
  String get danmakuFontModeFollowSystem => 'Follow system font';

  @override
  String get danmakuFontModeFollowApp => 'Follow app font';

  @override
  String get danmakuFontModeCustom => 'Custom font';

  @override
  String get loopModeLoopAll => 'Loop list';

  @override
  String get loopModeRepeatOne => 'Repeat one';

  @override
  String get wallpaperScaleFit => 'Fit';

  @override
  String get wallpaperScaleFill => 'Fill';

  @override
  String get subtitleSourceWyzie => 'Wyzie subtitles';

  @override
  String get subtitleSourceCustom => 'Custom subtitle URL';

  @override
  String get navHome => 'Home';

  @override
  String get navMine => 'Mine';

  @override
  String get commonLogin => 'Sign in';

  @override
  String get commonConfirm => 'OK';

  @override
  String get commonDanmaku => 'Danmaku';

  @override
  String get commonDownload => 'Download';

  @override
  String get biliAccount => 'Bilibili account';

  @override
  String get settingsGroupAppearance => 'Appearance';

  @override
  String get settingsAppearanceAndFont => 'Appearance & font';

  @override
  String get settingsAppearanceAndFontDesc => 'Adjust app appearance and font';

  @override
  String get settingsGroupPlayback => 'Playback';

  @override
  String get settingsPlayerSettings => 'Playback settings';

  @override
  String get settingsPlayerSettingsDesc => 'Adjust playback settings';

  @override
  String get settingsPlaybackHistory => 'History';

  @override
  String get settingsPlaybackHistoryDesc => 'View and manage playback history';

  @override
  String get settingsGroupMediaLibrary => 'Media library';

  @override
  String get settingsMediaScan => 'Media scan & filters';

  @override
  String get settingsMediaScanDesc => 'Scan rules and folder filters';

  @override
  String get settingsDanmakuServer => 'Danmaku servers';

  @override
  String get settingsDanmakuServerDesc =>
      'Network danmaku servers and per-episode auto match';

  @override
  String get settingsDanmakuMerge => 'Merge danmaku files';

  @override
  String get settingsDanmakuMergeDesc =>
      'Merge multiple XML danmaku files into one';

  @override
  String get settingsDanmakuDownloadDesc => 'Bilibili danmaku download';

  @override
  String get settingsVideoDownloadDesc => 'Bilibili video download';

  @override
  String get settingsSubtitleDownloadDesc => 'Movie & TV subtitle download';

  @override
  String get settingsDownloadManagerDesc => 'View download progress';

  @override
  String get settingsGroupOther => 'Other';

  @override
  String get settingsDeviceInfo => 'Device info';

  @override
  String get settingsDeviceInfoDesc => 'Hardware and codec capability check';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutDesc => 'Version info and tools';

  @override
  String get settingsLoginRequired => 'Sign in to your Bilibili account first';

  @override
  String get settingsLanguage => 'Language settings';

  @override
  String get languageNameZh => '简体中文';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get languagePickerTitle => 'Choose Language';

  @override
  String get mainVideoOpenFailed => 'Cannot open this video';

  @override
  String get commonTime => 'Time';

  @override
  String get settingsPlayerGroupGesture => 'Gestures';

  @override
  String get settingsPlayerVolumeSensitivity => 'Volume sensitivity';

  @override
  String get settingsPlayerBrightnessSensitivity => 'Brightness sensitivity';

  @override
  String get settingsPlayerGroupOrientation => 'Video orientation';

  @override
  String get settingsPlayerOrientationFollowVideo => 'Follow video orientation';

  @override
  String get settingsPlayerOrientationAlwaysPortrait => 'Always portrait';

  @override
  String get settingsPlayerOrientationAlwaysLandscape => 'Always landscape';

  @override
  String get settingsPlayerUiFollowGravity => 'Rotate UI with gravity';

  @override
  String get settingsPlayerGroupTopInfo => 'Top info';

  @override
  String get settingsPlayerShowTimeDesc => 'Show current time';

  @override
  String get settingsPlayerBattery => 'Battery';

  @override
  String get settingsPlayerShowBatteryDesc => 'Show battery level';

  @override
  String get settingsPlayerNetSpeed => 'Network speed';

  @override
  String get settingsPlayerShowNetSpeedDesc => 'Show live network speed';

  @override
  String get settingsPlayerDataType => 'Data type';

  @override
  String get settingsPlayerShowDataTypeDesc => 'Show Wi-Fi / mobile data';

  @override
  String get settingsPlayerGroupBehavior => 'Playback behavior';

  @override
  String get settingsPlayerPersistentProgressBar => 'Always show progress line';

  @override
  String get settingsPlayerPersistentProgressBarDesc =>
      'Show a thin line at the bottom when controls are hidden';

  @override
  String get settingsPlayerChapterProgressBar => 'Show chapter progress bar';

  @override
  String get settingsPlayerChapterProgressBarDesc =>
      'Mark chapters on the progress bar and show chapter names';

  @override
  String get settingsPlayerBookmarkMarkers => 'Show bookmark markers';

  @override
  String get settingsPlayerBookmarkMarkersDesc =>
      'Show bookmark flags on the main progress bar';

  @override
  String get settingsPlayerGroupChapterBar => 'Chapter progress bar';

  @override
  String get settingsPlayerSeekBarStyleClassic => 'Classic';

  @override
  String get settingsPlayerSeekBarStyleClassicDesc =>
      'One thin line, quietly on';

  @override
  String get settingsPlayerSeekBarStyleSegmented => 'Segmented';

  @override
  String get settingsPlayerSeekBarStyleSegmentedDesc =>
      'A page for every chapter';

  @override
  String get settingsPlayerSeekBarStyleCapsule => 'Capsule';

  @override
  String get settingsPlayerSeekBarStyleCapsuleDesc =>
      'Light filling in, slowly';

  @override
  String get settingsPlayerThumbnailPreview => 'Progress bar thumbnails';

  @override
  String get settingsPlayerThumbnailPreviewDesc =>
      'Preview the frame while dragging the progress bar';

  @override
  String get settingsPlayerRememberSpeed => 'Remember last speed';

  @override
  String get settingsPlayerRememberSpeedDesc =>
      'Restore the last playback speed automatically';

  @override
  String get settingsPlayerSaveVolumeToSystem => 'Save volume to system';

  @override
  String get settingsPlayerSaveVolumeToSystemDesc =>
      'Write the volume back to the system on exit';

  @override
  String get settingsPlayerPinchToZoom => 'Pinch to zoom';

  @override
  String get settingsPlayerPinchToZoomDesc =>
      'Allow two-finger pinch to shrink the picture';

  @override
  String get settingsPlayerButtonBackground => 'Button background';

  @override
  String get settingsPlayerButtonBackgroundDesc =>
      'Add a translucent background to control buttons';

  @override
  String get settingsPlayerAutoNext => 'Auto play next';

  @override
  String get settingsPlayerAutoNextDesc =>
      'Play the next episode automatically';

  @override
  String get settingsPlayerAutoExit => 'Exit when finished';

  @override
  String get settingsPlayerAutoExitDesc => 'Exit after the last video finishes';

  @override
  String get settingsPlayerSpeedIndicator => 'Speed indicator';

  @override
  String get settingsPlayerSpeedIndicatorDesc =>
      'Show the speed hint at the top while long-pressing';

  @override
  String get settingsPlayerUiAnimations => 'UI animations';

  @override
  String get settingsPlayerUiAnimationsDesc =>
      'Enter/exit animations for controls and panels';

  @override
  String get settingsPlayerLockExemptDoubleTap =>
      'Allow double tap when locked';

  @override
  String get settingsPlayerLockExemptDoubleTapDesc =>
      'Allow double-tap play/pause while the controls are locked';

  @override
  String get settingsPlayerVolumeBoost => 'Volume boost';

  @override
  String get settingsPlayerVolumeBoostDesc =>
      'Keep amplifying after system volume is maxed';

  @override
  String get settingsPlayerWatchThreshold => 'Watch progress threshold';

  @override
  String get settingsPlayerEnableGpuNext => 'Enable GPU-next';

  @override
  String get settingsPlayerGpuNextDesc => 'Use the new libplacebo renderer';

  @override
  String get settingsPlayerEnableVulkan => 'Enable Vulkan';

  @override
  String get settingsPlayerVulkanDesc => 'Prefer Vulkan rendering';

  @override
  String get settingsPlayerVulkanNeedsGpuNext =>
      'Enable \"GPU-next\" above first: Vulkan only applies to the GPU-next renderer';

  @override
  String get settingsPlayerRestartHint =>
      'Takes effect after restarting the player (reopening the video);';

  @override
  String get settingsPlayerNoBlackScreenHint =>
      'Falls back to OpenGL automatically if the device or driver does not support it, no black screen';

  @override
  String get commonEnable => 'Enable';

  @override
  String get commonTurnOn => 'Turn on';

  @override
  String get settingsPlayerLockExemptDialogTitle =>
      'Enable double tap when locked';

  @override
  String get settingsPlayerLockExemptDialogBody =>
      'Once enabled, double-tapping the screen pauses or plays while the controls are locked.\n\nOnly this single gesture is exempted: swipe left/right to seek, swipe up/down for volume and brightness, and long-press for speed still do not work while locked; a single tap to show the unlock button is unaffected either.\n\nLocking exists to prevent accidental touches, so keep it off if your video pauses by accident in a pocket or bag.';

  @override
  String get settingsPlayerGravityDialogTitle =>
      'Turn on rotate UI with gravity';

  @override
  String get settingsPlayerGravityDialogBody =>
      'Requires both conditions:\n1. \'Auto-rotate\' is enabled in the system settings;\n2. \'Video orientation\' on this page is set to \'Follow video orientation\'.\n\nWith both met, turning this on makes the player follow the phone orientation (portrait when held upright, landscape when turned sideways). If they are not met, playback still follows \'Video orientation\' and this switch has no effect.\n\n\'Always portrait / Always landscape\' are explicit choices and are not affected by this switch.';

  @override
  String get settingsPlayerGpuNextWarning =>
      'Super resolution will be unavailable after enabling;\ntry software decoding to play Dolby Vision videos.\n\nContinue?';

  @override
  String get settingsPlayerVulkanWarning =>
      'Video output prefers Vulkan; if the device or driver does not support it, it falls back to OpenGL automatically with no black screen.\n\nWith Vulkan enabled, \'HW+\' uses hardware copy instead of direct playback; reopen the video to apply.';

  @override
  String get commonSeconds => 's';

  @override
  String commonSecondsValue(int value) {
    return '$value s';
  }

  @override
  String get settingsPlayerLongPressSpeed => 'Long-press speed';

  @override
  String get settingsPlayerLongPressSpeedDesc =>
      'Temporarily change speed by long-pressing; slide left or right to adjust';

  @override
  String settingsPlayerSeekRange(int max) {
    return '1 – $max s';
  }

  @override
  String get settingsPlayerSeekSeconds => 'Seek duration';

  @override
  String get settingsPlayerTapValueHint =>
      'Tap the value to set custom seconds';

  @override
  String get settingsPlayerWatchThresholdTitle =>
      '\'Watched\' progress threshold';

  @override
  String get settingsPlayerWatchThresholdDesc =>
      'Reaching this ratio marks the video as watched';

  @override
  String get settingsPlayerBoostCap => 'Boost cap';

  @override
  String settingsPlayerBoostCapDesc(int percent) {
    return 'Up to $percent% volume';
  }

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSave => 'Save';

  @override
  String get commonMoreActions => 'More actions';

  @override
  String get commonDontAskAgain => 'Don\'t ask again';

  @override
  String get commonDontRemindAgain => 'Don\'t remind again';

  @override
  String get commonTurnOnShort => 'Turn on';

  @override
  String get danmakuServerAdd => 'Add server';

  @override
  String get danmakuServerIntro =>
      'Enabled servers are used for both danmaku search and auto-matching; results appear in real time in the order each server returns';

  @override
  String get danmakuServerGroupServers => 'Servers';

  @override
  String get danmakuServerDelete => 'Delete server';

  @override
  String get danmakuServerDedupe => 'Deduplicate search results';

  @override
  String get danmakuServerDedupeOnDesc =>
      'Duplicate shows are merged into one, keeping the entry with the most episodes';

  @override
  String get danmakuServerDedupeOffDesc =>
      'Each server\'s results are shown separately so you can pick a source';

  @override
  String get danmakuServerDedupeDialogTitle => 'Turn on search deduplication?';

  @override
  String get danmakuServerDedupeDialogBody =>
      'Results from each server still appear immediately; this does not wait for all of them.\nThe same show is kept only once; if a later server returns more episodes, it replaces the earlier entry.\nSo one server\'s result may not appear on its own — that does not mean it found nothing, it was merged by deduplication.';

  @override
  String get danmakuServerAutoMatch => 'Auto-match danmaku per episode';

  @override
  String get danmakuServerAutoMatchDesc =>
      'Match and load the danmaku of the corresponding episode';

  @override
  String get danmakuServerBuiltIn =>
      'Built-in server, cannot be edited or deleted';

  @override
  String get danmakuServerEdit => 'Edit server';

  @override
  String get danmakuServerNameLabel => 'Server name';

  @override
  String get danmakuServerNameHint => 'e.g. My server';

  @override
  String get danmakuServerUrlLabel => 'Server URL';

  @override
  String get danmakuServerNoBrowser => 'No browser available';

  @override
  String get danmakuServerHelpLink => 'How to get a server URL';

  @override
  String get mediaScanGroupRules => 'Scan rules';

  @override
  String get mediaScanNoMedia => 'Include .nomedia folders';

  @override
  String get mediaScanNoMediaDesc => 'Scan folders the system ignores';

  @override
  String get mediaScanHiddenFolders => 'Include hidden folders starting with .';

  @override
  String get mediaScanHiddenFoldersDesc => 'Scan hidden files';

  @override
  String get mediaScanMinDuration => 'Filter short videos';

  @override
  String get mediaScanMinDurationDesc =>
      'Ignore videos shorter than the chosen length when scanning';

  @override
  String get mediaScanMinFileSize => 'Filter small files';

  @override
  String get mediaScanMinFileSizeDesc =>
      'Ignore files smaller than the chosen size when scanning';

  @override
  String get mediaScanNoLimit => 'No limit';

  @override
  String get mediaScanGroupFilterMode => 'Folder filter mode';

  @override
  String get mediaScanAll => 'Scan everything';

  @override
  String get mediaScanAllDesc => 'Scan every folder that is not skipped';

  @override
  String get mediaScanBlacklist => 'Blacklist';

  @override
  String get mediaScanBlacklistDesc => 'Exclude the folders you pick';

  @override
  String get mediaScanWhitelist => 'Whitelist';

  @override
  String get mediaScanWhitelistDesc => 'Only scan the folders you pick';

  @override
  String get mediaScanBlacklistList => 'Blacklisted folders';

  @override
  String get mediaScanWhitelistList => 'Whitelisted folders';

  @override
  String get mediaScanAddFolder => 'Add folder';

  @override
  String get mediaScanBlacklistEmpty =>
      'No blacklisted folder yet (nothing is excluded)';

  @override
  String get mediaScanWhitelistEmpty =>
      'No whitelisted folder yet (everything is shown by default)';

  @override
  String get mediaScanNoMediaDialogTitle => 'Heads-up';

  @override
  String get mediaScanNoMediaDialogBody =>
      'This feature scans .nomedia folders that the system ignores by default.\n\nOnce enabled, cached videos, temporary files or stickers from some apps may also show up in the media list. Continue?';

  @override
  String get mediaScanAddBlacklistFolder => 'Add blacklisted folder';

  @override
  String get mediaScanAddWhitelistFolder => 'Add whitelisted folder';

  @override
  String get mediaScanPickBlacklistHint =>
      'Pick the media folders to exclude (tap to add):';

  @override
  String get mediaScanPickWhitelistHint =>
      'Pick the media folders to keep scanning (tap to add):';

  @override
  String get mediaScanNoMoreFolders => 'No more media folders found';

  @override
  String mediaScanFolderItemSubtitle(String path, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$path\n$_temp0';
  }

  @override
  String get mediaScanBrowseOther => 'Browse other folders on the device...';

  @override
  String get mediaScanPickFolder => 'Pick a folder';

  @override
  String get mediaScanGoUp => 'Up one level';

  @override
  String get mediaScanNoSubfolders => 'No subfolder in this directory';

  @override
  String mediaScanPickCurrentFolder(String name) {
    return 'Select current folder ($name)';
  }

  @override
  String get settingsErrorLogTitle => 'Error Logs';

  @override
  String get settingsErrorLogRefreshRealtime => 'Refresh (live)';

  @override
  String settingsErrorLogSavePath(String path) {
    return 'Log folder:\n$path';
  }

  @override
  String settingsErrorLogGroupCount(int count) {
    return 'Crash logs ($count)';
  }

  @override
  String get settingsErrorLogEmpty => 'No error logs';

  @override
  String get settingsErrorLogEmptyDesc =>
      'Logs are recorded here automatically when the app crashes';

  @override
  String get settingsErrorLogCopy => 'Copy';

  @override
  String get settingsErrorLogExport => 'Export';

  @override
  String get settingsErrorLogCopied => 'Log copied to clipboard';

  @override
  String get settingsErrorLogExportFailed => 'Export failed';

  @override
  String settingsErrorLogExportedTo(String path) {
    return 'Exported to\n$path';
  }

  @override
  String get settingsErrorLogDeleteTitle => 'Delete log';

  @override
  String get settingsErrorLogDeleted => 'Deleted';

  @override
  String get settingsErrorLogDeleteFailed => 'Delete failed';

  @override
  String get settingsErrorLogClearAll => 'Clear all logs';

  @override
  String settingsErrorLogClearAllConfirm(int count) {
    return 'All $count log files will be deleted. This cannot be undone.';
  }

  @override
  String get settingsErrorLogClearedAll => 'All logs cleared';

  @override
  String get settingsErrorLogClearFailed => 'Clear failed';

  @override
  String get settingsFontTitle => 'App font settings';

  @override
  String get settingsFontEnable => 'Use custom font';

  @override
  String get settingsFontEnabledDesc => 'On: using the font imported below';

  @override
  String get settingsFontDisabledDesc => 'Off: following the system font';

  @override
  String get settingsFontPreviewText =>
      'Let life be beautiful like summer flowers and death like autumn leaves.\nI wrote your name on the leaves, and the wind blew it away;\nI wrote your name on the sand, and the waves washed it away;';

  @override
  String get settingsFontPreviewHint => 'Some fonts may not take effect';

  @override
  String get settingsFontGroupFont => 'Font';

  @override
  String get settingsFontSizeLabel => 'Font size';

  @override
  String get settingsFontWeightLabel => 'Font weight';

  @override
  String get settingsFontWeightThin => 'Thin';

  @override
  String get settingsFontWeightExtraLight => 'Extra light';

  @override
  String get settingsFontWeightLight => 'Light';

  @override
  String get settingsFontWeightRegular => 'Regular';

  @override
  String get settingsFontWeightMedium => 'Medium';

  @override
  String get settingsFontWeightSemiBold => 'Semi bold';

  @override
  String get settingsFontWeightBold => 'Bold';

  @override
  String get settingsFontWeightExtraBold => 'Extra bold';

  @override
  String get settingsFontWeightBlack => 'Black';

  @override
  String get settingsFontImport => 'Import font';

  @override
  String get settingsFontImporting => 'Importing...';

  @override
  String settingsFontCurrent(String name) {
    return 'Current font: $name';
  }

  @override
  String get settingsFontPickHint => 'Tap to choose a .ttf/.otf font file';

  @override
  String get settingsFontReselect => 'Choose again';

  @override
  String get settingsFontReset => 'Reset size and weight';

  @override
  String get settingsFontParseFailed =>
      'Could not read the font, please try another file';

  @override
  String settingsFontApplied(String name) {
    return 'Font applied: $name';
  }

  @override
  String get settingsAboutGroupInfo => 'Information';

  @override
  String get settingsAboutGroupTools => 'Tools';

  @override
  String get settingsAboutGroupUpdate => 'Update';

  @override
  String get settingsAboutLicenses => 'Licenses';

  @override
  String get settingsAboutLicensesDesc =>
      'View all open-source licenses used by this app';

  @override
  String get settingsAboutUserAgreement => 'User Agreement';

  @override
  String get settingsAboutUserAgreementDesc =>
      'Preview the user agreement and privacy policy';

  @override
  String get settingsAboutCacheManagement => 'Cache Management';

  @override
  String get settingsAboutCacheManagementDesc =>
      'View and clear each kind of cache';

  @override
  String get settingsAboutErrorLogDesc => 'View / export / copy crash logs';

  @override
  String get settingsAboutCheckUpdate => 'Check for updates';

  @override
  String get settingsAboutCheckUpdateDesc =>
      'Check whether a new version is available';

  @override
  String get settingsAboutAutoCheckUpdate => 'Check automatically';

  @override
  String get settingsAboutAutoCheckUpdateDesc =>
      'Check for a new version on startup';

  @override
  String get settingsSupportGroup => 'Support';

  @override
  String get settingsSupportCoffee => 'Buy me a coffee';

  @override
  String get settingsSupportCoffeeDesc =>
      'If you enjoy this app, consider supporting its development.';

  @override
  String get settingsSupportDialogNote =>
      'Donations are completely voluntary. Whether or not you donate, feature development and bug fixes are unaffected; donors and other users are treated the same.';

  @override
  String get settingsSupportAntiCounterfeitTitle => 'Authenticity check';

  @override
  String get settingsSupportAntiCounterfeitDesc =>
      'When paying, make sure the avatar matches the QR code center and the last character of the payee\'s name is “黔”. If not, you may have a modified copy—do not pay.';

  @override
  String get settingsSupportWechat => 'WeChat';

  @override
  String get settingsSupportAlipay => 'Alipay';

  @override
  String get settingsSupportSave => 'Save';

  @override
  String get settingsSupportSaved => 'Payment QR code saved to the gallery';

  @override
  String get settingsSupportClose => 'Close';

  @override
  String get settingsAboutFeedbackSubject => 'Player feedback';

  @override
  String get settingsAboutNoEmailApp => 'No email app available';

  @override
  String get settingsAboutGithubPending => 'GitHub page URL is not set yet';

  @override
  String get settingsAboutCannotOpenLink => 'Could not open the link';

  @override
  String get settingsAboutUpToDate => 'You are on the latest version';

  @override
  String get settingsAboutCheckUpdateFailed =>
      'Update check failed, please try again later';

  @override
  String get settingsAboutSendFeedback => 'Send feedback';

  @override
  String get settingsAboutAppNameLoading => 'Loading';

  @override
  String get settingsLicenseOpenSource => 'Open-source licenses';

  @override
  String get settingsLicenseEmpty => 'No license information';

  @override
  String get settingsLicenseVersionLoading => 'Loading version';

  @override
  String settingsLicenseCount(int count) {
    return '$count licenses';
  }

  @override
  String settingsLicenseParagraphCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count license paragraphs',
      one: '1 license paragraph',
    );
    return '$_temp0';
  }

  @override
  String get settingsLicenseCopy => 'Copy license text';

  @override
  String get settingsLicenseCopied => 'License text copied';

  @override
  String get settingsLicenseLoadFailed => 'Could not load license information';

  @override
  String get settingsAppearanceMode => 'Appearance mode';

  @override
  String get settingsAppearanceThemeColor => 'Theme color';

  @override
  String get settingsAppearancePaletteVariant => 'Palette style';

  @override
  String get settingsAppearanceCustomFontDesc => 'Customize the global font';

  @override
  String get settingsAppearanceGroupWallpaper => 'Wallpaper';

  @override
  String get settingsAppearanceDynamicColor => 'Dynamic';

  @override
  String get settingsAppearanceSdkTooLow =>
      'Your Android version is too old for this feature';

  @override
  String get settingsAppearanceReadWallpaperFailed =>
      'Could not read the wallpaper color';

  @override
  String get settingsAppearanceCustomColorTitle => 'Custom theme color';

  @override
  String get settingsAppearanceNoImagePicker =>
      'No system image picker is available on this device';

  @override
  String get settingsAppearanceWallpaperTitle => 'Custom wallpaper';

  @override
  String get settingsAppearanceWallpaperActiveDesc =>
      'Shown behind page content and the top bar';

  @override
  String get settingsAppearanceWallpaperPickDesc =>
      'Pick an image to lay behind page content and the top bar';

  @override
  String get settingsAppearanceReplaceWallpaper => 'Replace';

  @override
  String get settingsAppearanceChooseWallpaper => 'Choose wallpaper';

  @override
  String get settingsAppearanceAdjustWallpaper => 'Adjust';

  @override
  String get settingsAppearanceCardOpacity => 'Card background opacity';

  @override
  String settingsAppearanceCardOpacityDesc(int percent) {
    return 'Adjust the opacity of grouped card backgrounds ($percent%)';
  }

  @override
  String get settingsAppearanceCardOpacityInactive =>
      'Available after choosing a custom wallpaper';

  @override
  String get settingsDecoderBasicInfo => 'Basic information';

  @override
  String get settingsDecoderMimeType => 'MIME type';

  @override
  String get settingsDecoderCanonicalName => 'Canonical name';

  @override
  String get settingsDecoderType => 'Type';

  @override
  String get settingsDecoderVideoCodec => 'Video decoder';

  @override
  String get settingsDecoderAudioCodec => 'Audio decoder';

  @override
  String get settingsDecoderAcceleration => 'Acceleration';

  @override
  String get settingsDecoderHardwareAcceleration => 'Hardware accelerated';

  @override
  String get settingsDecoderSoftware => 'Software';

  @override
  String get settingsDecoderAlias => 'Alias';

  @override
  String get settingsDecoderYes => 'Yes';

  @override
  String get settingsDecoderBitrateRange => 'Bitrate range';

  @override
  String get settingsDecoderResolutionCapability => 'Resolution & capability';

  @override
  String get settingsDecoderMaxResolution => 'Max resolution';

  @override
  String get settingsDecoderMinResolution => 'Min resolution';

  @override
  String get settingsDecoderAlignment => 'Alignment';

  @override
  String get settingsDecoderMaxInstances => 'Max instances';

  @override
  String get settingsDecoderAudioCapability => 'Audio capability';

  @override
  String get settingsDecoderMaxChannels => 'Max channels';

  @override
  String get settingsDecoderHardwareFeatures => 'Hardware features';

  @override
  String get settingsDecoderColorFormats => 'Color formats';

  @override
  String get settingsDecoderProfiles => 'Supported profile / level';

  @override
  String get settingsCacheGroupTitle => 'Cache';

  @override
  String get settingsCacheReading => 'Reading…';

  @override
  String settingsCacheClearCategoryTitle(String label) {
    return 'Clear $label';
  }

  @override
  String settingsCacheClearCategoryBody(String label, String size) {
    return 'This deletes the $label cache ($size). Continue?';
  }

  @override
  String settingsCacheCategoryCleared(String label) {
    return 'Cleared $label';
  }

  @override
  String get settingsCacheClearFailed => 'Failed to clear';

  @override
  String get settingsCacheClearAllTitle => 'Clear all caches';

  @override
  String settingsCacheClearAllBody(String size, String items) {
    return 'This deletes all caches ($size in total):\n$items\n\nThis cannot be undone.';
  }

  @override
  String get settingsCacheConfirmAgainTitle => 'Confirm again';

  @override
  String get settingsCacheConfirmAgainBody => 'Clear all caches?';

  @override
  String get settingsCacheAllCleared => 'All caches cleared';

  @override
  String settingsCacheClearAllButton(String size) {
    return 'Clear all caches ($size)';
  }

  @override
  String get settingsCacheFooterNote =>
      'List cover thumbnails are regenerated on the next scan; progress bar thumbnails live in memory only and are freed when the player page closes, so they take no storage.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonVideo => 'Video';

  @override
  String get commonAll => 'All';

  @override
  String get settingsDeviceUnsupported => 'Unsupported';

  @override
  String get settingsDeviceUnknown => 'Unknown device';

  @override
  String get settingsDeviceHdrCapability => 'Screen HDR capability';

  @override
  String get settingsDeviceHdrUnsupported =>
      'This screen does not support HDR (or the system does not report HDR capability)';

  @override
  String get settingsDeviceKeyVideoEncoders => 'Key video encoders';

  @override
  String get settingsDeviceDecoderList => 'Decoder list';

  @override
  String settingsDeviceDecoderSummary(int hw, int sw, int video, int audio) {
    return 'HW $hw · SW $sw · Video $video · Audio $audio';
  }

  @override
  String get settingsDeviceSearchHint =>
      'Search decoders (name / MIME / format / profile)';

  @override
  String get settingsDeviceNoMatchingDecoder => 'No matching decoder';

  @override
  String settingsDeviceChannels(int count) {
    return '$count channels';
  }

  @override
  String get settingsDeviceCapabilityError =>
      'Could not read device capabilities (the native channel may be unsupported)';

  @override
  String get settingsDeviceGroupSoftware => 'Software versions';

  @override
  String get settingsDeviceGroupSystem => 'System specs';

  @override
  String get settingsDeviceAppVersion => 'App version';

  @override
  String get settingsDeviceBrand => 'Brand';

  @override
  String get settingsDeviceCodename => 'Device codename';

  @override
  String get settingsDeviceCpuAbi => 'CPU ABI';

  @override
  String get settingsDeviceCpuCores => 'CPU cores';

  @override
  String get settingsDeviceRam => 'RAM';

  @override
  String get settingsDeviceOpenGlEs => 'OpenGL ES';

  @override
  String get settingsDeviceMpvRendererBuild => 'mpv renderer backend';

  @override
  String get settingsDeviceVulkan => 'Vulkan';

  @override
  String get settingsDeviceGpuRenderer => 'GPU renderer';

  @override
  String get settingsDeviceBoard => 'Board';

  @override
  String get settingsDeviceKernel => 'Kernel';

  @override
  String get settingsDeviceMpvVersion => 'MPV version';

  @override
  String get settingsDeviceFfmpegVersion => 'FFmpeg version';

  @override
  String get settingsDeviceLibplaceboVersion => 'libplacebo version';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonCenter => 'Center';

  @override
  String get settingsHistoryClearAllTitle => 'Clear history';

  @override
  String get settingsHistoryClearAllBodyWithProgress =>
      'Clear all playback history?\n\nThis also clears all playback progress (including \'watched\' marks) and cannot be undone.';

  @override
  String get settingsHistoryClearAllBody =>
      'Clear all playback history? This cannot be undone.';

  @override
  String get settingsHistoryClearAllTooltip => 'Clear all history';

  @override
  String get settingsHistoryEnabled => 'Playback history';

  @override
  String get settingsHistoryEnabledDesc =>
      'New plays are no longer recorded when off';

  @override
  String get settingsHistoryClearProgressOnDelete =>
      'Clear progress when deleting history';

  @override
  String get settingsHistoryClearProgressOnDeleteDesc =>
      'The two data sets stay independent when off';

  @override
  String get settingsHistoryClearProgressOnDesc =>
      'When on, deleting a history entry also clears that video\'s playback progress';

  @override
  String get settingsHistoryClearProgressBlocked =>
      'Turn on \'Playback history\' above first; while off nothing is recorded but playback progress is always kept';

  @override
  String get settingsHistoryEmpty => 'No playback history';

  @override
  String get settingsHistoryEmptyDisabled =>
      'No playback history (recording is off)';

  @override
  String get settingsHistoryDeleteEntryWithProgress =>
      'Delete this entry (also clears playback progress)';

  @override
  String get settingsHistoryDeleteEntry => 'Delete this entry';

  @override
  String get settingsWallpaperSaveFailed =>
      'Could not save the wallpaper, please pick the image again';

  @override
  String get settingsWallpaperAdjustTitle => 'Adjust wallpaper';

  @override
  String get settingsWallpaperSave => 'Save wallpaper';

  @override
  String get settingsWallpaperDragHint => 'Drag to reposition, pinch to zoom.';

  @override
  String get settingsWallpaperScale => 'Zoom';

  @override
  String get settingsWallpaperOffsetX => 'Horizontal position';

  @override
  String get settingsWallpaperOpacity => 'Opacity';

  @override
  String get settingsWallpaperImageUnavailable =>
      'The image is no longer available, please pick it again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonMore => 'More';

  @override
  String get commonPlay => 'Play';

  @override
  String get commonPause => 'Pause';

  @override
  String get commonPlaying => 'Playing';

  @override
  String get commonSearch => 'Search';

  @override
  String get settingsSearchTitle => 'Search settings';

  @override
  String get settingsSearchHint => 'Search settings…';

  @override
  String get settingsSearchNoResult => 'No matching settings found';

  @override
  String get settingsSearchHistory => 'Recent searches';

  @override
  String get commonClearAll => 'Clear';

  @override
  String get commonNone => 'None';

  @override
  String get commonNotSet => 'Not set';

  @override
  String get commonCustom => 'Custom';

  @override
  String get commonJump => 'Go';

  @override
  String get commonSortBy => 'Sort by';

  @override
  String get commonGoUp => 'Up';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonOneKeyReset => 'Reset all';

  @override
  String get commonRestoreDefaults => 'Restore defaults';

  @override
  String get commonLoadingDots => 'Loading...';

  @override
  String get commonTitle => 'Title';

  @override
  String get commonBlur => 'Blur';

  @override
  String get commonEpisodeUnit => 'ep';

  @override
  String playerAutoLoadedSubtitle(String fileName) {
    return 'Subtitles auto-loaded: $fileName';
  }

  @override
  String playerAutoLoadedDanmaku(String fileName) {
    return 'Danmaku auto-loaded: $fileName';
  }

  @override
  String playerDanmakuLoaded(String message) {
    return 'Danmaku loaded: $message';
  }

  @override
  String playerQualityUnavailableSwitched(String name) {
    return 'That quality is unavailable; switched to $name';
  }

  @override
  String playerQualitySwitchFailed(String error) {
    return 'Failed to switch quality: $error';
  }

  @override
  String playerScreenshotFailed(String error) {
    return 'Screenshot failed: $error';
  }

  @override
  String get playerScreenshotNoImage => 'Screenshot failed: no image captured';

  @override
  String get playerSavedToGallery => 'Saved to gallery';

  @override
  String playerScreenshotSaveFailed(String error) {
    return 'Failed to save screenshot: $error';
  }

  @override
  String get playerDanmakuSettings => 'Danmaku settings';

  @override
  String get playerSkippedIntro => 'Intro skipped';

  @override
  String get playerSkippedOutro => 'Outro skipped';

  @override
  String get playerNoNetworkCannotSwitch =>
      'No network connection; cannot switch';

  @override
  String playerSwitchFailed(String error) {
    return 'Switch failed: $error';
  }

  @override
  String get playerResolveUrlFailed => 'Failed to resolve the playback URL';

  @override
  String playerSwitchEpisodeFailed(String error) {
    return 'Failed to switch episode: $error';
  }

  @override
  String get playerPlaybackSpeed => 'Playback speed';

  @override
  String get playerSuperResolution => 'Super resolution';

  @override
  String get playerPostProcess => 'Picture enhancement';

  @override
  String get playerPostProcessEnable => 'Enable post-processing';

  @override
  String get playerPostProcessBasic => 'Basic adjustments';

  @override
  String get playerPostProcessEffects => 'Picture effects';

  @override
  String get playerPostProcessResetAll => 'Reset all';

  @override
  String get playerPostProcessBrightness => 'Brightness';

  @override
  String get playerPostProcessContrast => 'Contrast';

  @override
  String get playerPostProcessGamma => 'Gamma';

  @override
  String get playerPostProcessSaturation => 'Saturation';

  @override
  String get playerPostProcessHue => 'Hue';

  @override
  String get playerPostProcessSharpen => 'Sharpen';

  @override
  String get playerPostProcessDenoise => 'Denoise';

  @override
  String get playerPostProcessDeband => 'Deband';

  @override
  String get playerPostProcessVignette => 'Vignette';

  @override
  String get playerPostProcessScanlines => 'Scanlines';

  @override
  String get playerPostProcessNatural => 'Natural colors';

  @override
  String get playerPostProcessAmount => 'Amount';

  @override
  String get playerPostProcessThreshold => 'Threshold';

  @override
  String get playerPostProcessRange => 'Range';

  @override
  String get playerPostProcessGrain => 'Grain';

  @override
  String get playerPostProcessAspect => 'Aspect ratio';

  @override
  String get playerPostProcessDensity => 'Density';

  @override
  String get playerPostProcessLuma => 'Luma curve';

  @override
  String get playerPostProcessChroma => 'Chroma';

  @override
  String get playerPostProcessBloom => 'Bloom';

  @override
  String get playerPostProcessCartoon => 'Cartoon';

  @override
  String get playerPostProcessWhiteBalance => 'White balance';

  @override
  String get playerPostProcessTemperature => 'Temperature';

  @override
  String get playerPostProcessTint => 'Tint';

  @override
  String get playerPostProcessLevels => 'Levels';

  @override
  String get playerPostProcessInBlack => 'Input black';

  @override
  String get playerPostProcessInWhite => 'Input white';

  @override
  String get playerPostProcessFilmic => 'Filmic curve';

  @override
  String get playerPostProcessExposure => 'Exposure';

  @override
  String get playerPostProcessToe => 'Toe';

  @override
  String get playerPostProcessShoulder => 'Shoulder';

  @override
  String get playerPostProcessFilmGrain => 'Film grain';

  @override
  String get playerPostProcessSize => 'Size';

  @override
  String get playerPostProcessSpread => 'Spread';

  @override
  String get playerPostProcessSoftness => 'Softness';

  @override
  String get playerPostProcessIterations => 'Iterations';

  @override
  String get playerPostProcessGpuNextHint =>
      'Built-in sharpening is unavailable with the GPU-next renderer; switch back to the default renderer';

  @override
  String get playerPresetEffects => 'Presets';

  @override
  String get playerPresetCustom => 'Custom';

  @override
  String get playerPresetModified => 'Edited';

  @override
  String get playerPresetGroupClean => 'Clean';

  @override
  String get playerPresetGroupFilm => 'Film';

  @override
  String get playerPresetGroupTv => 'Old TV';

  @override
  String get playerPresetGroupLowBitrate => 'Low bitrate';

  @override
  String get playerPresetGroupStreaming => 'Streaming';

  @override
  String get playerPresetGroupStyle => 'Style';

  @override
  String get playerPresetLight => 'Light';

  @override
  String get playerPresetStandard => 'Medium';

  @override
  String get playerPresetStrong => 'Strong';

  @override
  String get playerPresetCinematic => 'Cinematic';

  @override
  String get playerPresetSoft => 'Soft';

  @override
  String get playerPresetRetro => 'Retro';

  @override
  String get playerAspectRatio => 'Aspect ratio';

  @override
  String get playerCastUnsupportedSource =>
      'Casting this source is not supported yet';

  @override
  String get playerFeatureNotPlaced => 'Not placed';

  @override
  String get playerFeatureComingSoon => 'Coming soon';

  @override
  String get playerCustomizeControlBar => 'Customize';

  @override
  String get playerButtonSize => 'Button size';

  @override
  String get playerButtonSpacing => 'Button spacing';

  @override
  String get playerButtonSizeHint =>
      'Affects the size and spacing of landscape control bar buttons only';

  @override
  String get playerAddableHint =>
      'Long-press and drag the icons below to reorder the buttons in the More panel';

  @override
  String get playerActionsEnabledHint =>
      'Enabled (long-press to drag and reorder)';

  @override
  String get playerNoEnabledActions => 'No actions enabled yet; add one below';

  @override
  String get playerAddable => 'Available';

  @override
  String playerMaxActions(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Up to $max actions',
      one: 'Up to 1 action',
    );
    return '$_temp0';
  }

  @override
  String get playerResetControlBar => 'Reset';

  @override
  String get playerDanmakuNetwork => 'Online danmaku';

  @override
  String get playerDanmakuLoadFailed => 'Failed to load danmaku';

  @override
  String get playerDanmakuMatching => 'Matching danmaku, please wait…';

  @override
  String get playerDanmakuNoMatch => 'No matching danmaku found';

  @override
  String get playerDanmakuPickMatch => 'Choose a match';

  @override
  String get playerPipUnsupported =>
      'Picture-in-picture is not supported on this device';

  @override
  String get playerPipFailed => 'Failed to enter picture-in-picture';

  @override
  String get playerPlaylist => 'Playlist';

  @override
  String get playerPlaylistFollowMain => 'Follow main';

  @override
  String get playerLock => 'Lock';

  @override
  String get playerUnlock => 'Unlock';

  @override
  String get playerScreenshot => 'Screenshot';

  @override
  String get playerRestoreView => 'Restore view';

  @override
  String get playerAudioTrack => 'Audio track';

  @override
  String get playerNoAudioTrackHint =>
      'This video has no audio track; you can import an external one below';

  @override
  String get playerExternalAudioTrack => 'External audio track';

  @override
  String get playerImportExternalAudioTrack => 'Import external audio track';

  @override
  String get playerTempEffectHint =>
      'Temporary; not kept after you leave the player';

  @override
  String get playerAudioChannel => 'Audio channel';

  @override
  String get playerAudioProcessing => 'Audio processing';

  @override
  String get playerVolumeNormalize => 'Volume normalization';

  @override
  String get playerDynamicRangeCompress => 'Dynamic range compression';

  @override
  String get playerAudioDelay => 'Audio delay';

  @override
  String get playerAudioDelayHint =>
      'Positive delays the sound, negative advances it';

  @override
  String get playerAudioDelaySetDefault => 'Set as default';

  @override
  String get playerAudioDelayDefaultSaved => 'Saved as default audio delay';

  @override
  String get playerPickAudioFile => 'Choose an audio file';

  @override
  String get playerExternalAudioImported => 'External audio track imported';

  @override
  String get playerImportFailedCheckFormat =>
      'Import failed; check the file format';

  @override
  String get playerRemoveAudioTrack => 'Remove the imported audio track';

  @override
  String get audioPlaybackSpeed => 'Playback speed';

  @override
  String get audioRepeatOff => 'Repeat off';

  @override
  String get audioRepeatSingle => 'Repeat one';

  @override
  String get audioSleepTimer => 'Sleep timer';

  @override
  String get audioSleepEndOfTrack => 'After track';

  @override
  String get audioSleepEndOfTrackHint =>
      'Will stop after the current track ends';

  @override
  String audioSleepRemaining(String time) {
    return '$time left';
  }

  @override
  String get audioSleepCustomTitle => 'Custom sleep timer';

  @override
  String audioSleepMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get playerActionSleep => 'Sleep timer';

  @override
  String get playerSleepEndOfTrackHint =>
      'Will stop after the current video ends';

  @override
  String get audioShuffle => 'Shuffle';

  @override
  String playerPlaylistWithCount(int count) {
    return 'Playlist ($count)';
  }

  @override
  String get playerEqualizerEnable => 'Enable equalizer';

  @override
  String get playerEqualizerDesc =>
      'Adjust band gain, bass boost and virtual surround';

  @override
  String get playerPreset => 'Preset';

  @override
  String get playerEqualizerBands => 'Band adjustment';

  @override
  String get playerEqualizerBass => 'Bass boost';

  @override
  String get playerEqualizerSurround => 'Virtual surround';

  @override
  String get playerBiliNoEpisodes => 'No episode list available';

  @override
  String playerBiliTotalEpisodes(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String playerBiliCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Episode $current of $total',
      one: 'Episode $current of 1',
    );
    return '$_temp0';
  }

  @override
  String get playerBiliFreeLimited => 'Free for a limited time';

  @override
  String get playerBiliPreview => 'Preview';

  @override
  String get playerBiliSeasonOrder => 'Season order';

  @override
  String get playerNextEpisode => 'Next episode';

  @override
  String get playerPreviousEpisode => 'Previous episode';

  @override
  String get playerCenterButtons => 'Center buttons';

  @override
  String get playerCenterLeft => 'Left';

  @override
  String get playerCenterRight => 'Right';

  @override
  String get playerCenterHidden => 'Hidden';

  @override
  String get playerCenterFixedHint =>
      'The center play/pause button is fixed and can\'t be hidden or replaced';

  @override
  String get playerBottomLeftButton => 'Bottom-left button';

  @override
  String get playerBottomLeftPlayPause => 'Play/Pause';

  @override
  String get playerCastSelectScreen => 'Choose a screen';

  @override
  String get playerSeekBackward => 'Rewind';

  @override
  String get playerSeekForward => 'Forward';

  @override
  String playerSeekBackSeconds(int seconds) {
    return 'Rewind ${seconds}s';
  }

  @override
  String playerSeekForwardSeconds(int seconds) {
    return 'Forward ${seconds}s';
  }

  @override
  String get playerChapterPanelTitle => 'Chapter skip';

  @override
  String get playerNoChapters => 'This video has no chapter info';

  @override
  String playerBookmarkAtTime(String time) {
    return 'Bookmark at $time';
  }

  @override
  String get playerBookmarkAdd => 'Add';

  @override
  String get playerBookmarkEmpty => 'No bookmarks yet';

  @override
  String get playerBookmarkEmptyHint =>
      'Drag the progress bar to pick a frame, then tap Add';

  @override
  String get playerBookmarkNameLabel => 'Bookmark name';

  @override
  String get playerBookmarkNameHint => 'Leave empty for the default name';

  @override
  String playerBookmarkStepSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get playerBookmarkStepSetting => 'Set seek step';

  @override
  String playerChapterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String playerChapterNumber(int number) {
    return 'Chapter $number';
  }

  @override
  String get playerChapterSkipAuto => 'Auto skip';

  @override
  String get playerChapterSkipAutoDesc =>
      'Jump to the end of the segment automatically; when off, only the skip chip appears';

  @override
  String get playerChapterSkipCustomKeywords => 'Custom keywords';

  @override
  String get playerChapterSkipKeywordsHint =>
      'Matched against chapter titles; separate with commas, semicolons or new lines';

  @override
  String get playerIntroKeywords => 'Intro keywords';

  @override
  String get playerIntroKeywordsHint => 'e.g. ap, op, opening';

  @override
  String get playerOutroKeywords => 'Outro keywords';

  @override
  String get playerOutroKeywordsHint => 'e.g. ed, ending, credits';

  @override
  String get playerChapterSkipKeywordOwnerHint =>
      'Which slot you type a keyword into decides its type: in \"Intro keywords\" it counts as an intro, in \"Outro keywords\" as an outro. When a title matches several types, a fixed priority decides (recap > cold open > credits > preview > outro > intro).';

  @override
  String get playerDanmakuClose => 'Turn off danmaku';

  @override
  String get playerDanmakuOpen => 'Turn on danmaku';

  @override
  String get playerEpisodeInvalidInput => 'Enter an episode number (digits)';

  @override
  String playerEpisodeNotFound(int number) {
    return 'There is no episode $number';
  }

  @override
  String playerEpisodeTotalFromServer(int total, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total episodes · from $server',
      one: '1 episode · from $server',
    );
    return '$_temp0';
  }

  @override
  String get playerJumpToEpisode => 'Jump to';

  @override
  String get playerEpisodeNumber => 'Episode number';

  @override
  String playerEpisodeBadge(String number) {
    return 'Ep $number';
  }

  @override
  String get playerDanmakuNetworkSearchHint => 'Enter an anime title';

  @override
  String get playerDanmakuStopSearch => 'Stop search';

  @override
  String playerDanmakuResultCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String playerDanmakuSearchingWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return 'Searching · $_temp0 found';
  }

  @override
  String playerDanmakuSearchStoppedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return 'Search stopped · $_temp0 in total';
  }

  @override
  String playerDanmakuPartialServerFailed(String errors) {
    return 'Some servers failed to search: $errors';
  }

  @override
  String get playerDanmakuSearching => 'Searching…';

  @override
  String get playerDanmakuNetworkInputHint =>
      'Enter keywords to search online danmaku';

  @override
  String playerEpisodeCountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuLocal => 'Local danmaku';

  @override
  String get playerDanmakuNetworkComingSoon =>
      '\"Online danmaku\" is coming soon';

  @override
  String get playerDanmakuAutoMatch => 'Auto match';

  @override
  String get playerDanmakuAutoMatchComingSoon =>
      '\"Auto match\" is coming soon';

  @override
  String get playerPickDanmakuFile => 'Choose a danmaku file';

  @override
  String playerLocalDanmakuLoaded(String name) {
    return 'Local danmaku loaded: $name';
  }

  @override
  String get playerDanmakuLoadFailedCheckFormat =>
      'Failed to load danmaku; check the file format';

  @override
  String get playerDanmakuStyle => 'Danmaku style';

  @override
  String get playerDanmakuFontSize => 'Danmaku font size';

  @override
  String get playerDanmakuSpeed => 'Danmaku speed';

  @override
  String get playerDanmakuSpeedDesc =>
      'The smaller the value, the faster the danmaku';

  @override
  String get playerStrokeWidth => 'Stroke width';

  @override
  String get playerOpacity => 'Opacity';

  @override
  String get playerDanmakuConfig => 'Danmaku config';

  @override
  String get playerDanmakuDisplayArea => 'Display area';

  @override
  String get playerDanmakuLineHeight => 'Danmaku line height';

  @override
  String get playerDanmakuTop => 'Top danmaku';

  @override
  String get playerDanmakuBottom => 'Bottom danmaku';

  @override
  String get playerDanmakuScroll => 'Scrolling danmaku';

  @override
  String get playerDanmakuMassive => 'Massive danmaku';

  @override
  String get playerDanmakuMassiveDesc =>
      'Draw overlapping when tracks are full so excess danmaku is no longer dropped';

  @override
  String get playerDanmakuDedupe => 'Deduplicate danmaku';

  @override
  String get playerDanmakuDedupeDesc =>
      'Identical danmaku at the same time merge into one';

  @override
  String get playerDanmakuMerge => 'Merge danmaku';

  @override
  String get playerDanmakuMergeDesc =>
      'Merge identical danmaku at different times and count them';

  @override
  String get playerDanmakuOffset => 'Danmaku offset';

  @override
  String get playerDanmakuTimelineOffset => 'Timeline offset';

  @override
  String get playerDanmakuAdvanceOneSecond => '1 s earlier';

  @override
  String get playerDanmakuDelayOneSecond => '1 s later';

  @override
  String get playerDanmakuResetOffset => 'Reset offset';

  @override
  String get playerDanmakuFont => 'Danmaku font';

  @override
  String get danmakuColorModeSourceDesc =>
      'Keep each danmaku\'s own color (including VIP gradient colors)';

  @override
  String get danmakuColorModeRandomDesc =>
      'Ignore file colors; color each danmaku randomly from the color wheel';

  @override
  String get danmakuColorModeFixedDesc =>
      'Pick randomly from the colors selected below';

  @override
  String playerDanmakuPaletteMaxHint(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Up to $max colors',
      one: 'Up to 1 color',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuPaletteTitle =>
      'Danmaku colors (multi-select, used at random)';

  @override
  String get playerDanmakuColorExists => 'This color is already in the palette';

  @override
  String playerDanmakuPaletteFull(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'All $max colors selected',
      one: 'All 1 color selected',
    );
    return '$_temp0';
  }

  @override
  String get playerDanmakuAddToPalette => 'Add to palette';

  @override
  String playerDanmakuPaletteSelected(int selected, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max colors',
      one: '1 color',
    );
    return '$selected of $_temp0 selected';
  }

  @override
  String get playerDanmakuBlockWords => 'Blocked words';

  @override
  String get playerDanmakuBlockWordsHint => 'Enter keywords to block';

  @override
  String playerFontsImported(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total typefaces',
      one: '1 typeface',
    );
    return 'Imported $count font files, $_temp0 in total';
  }

  @override
  String get playerPickFontDir => 'Choose a font folder';

  @override
  String get playerFontDirImportHint =>
      'Tap to import a folder containing .ttf/.otf fonts';

  @override
  String playerFontsLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count typefaces loaded',
      one: '1 typeface loaded',
    );
    return '$_temp0';
  }

  @override
  String get playerPickFont => 'Choose a font';

  @override
  String get playerRestartRequired => 'Restart required';

  @override
  String get playerDecodeRestartBody =>
      'Decode settings changed. They take effect after restarting the app.\n\nRestart now?';

  @override
  String get playerRestartLater => 'Restart later';

  @override
  String get playerRestartNow => 'Restart now';

  @override
  String get playerDecodePreset => 'Decode preset';

  @override
  String get playerDecodePresetDesc =>
      'Takes effect after restarting the app; you can restart now';

  @override
  String get playerDecodeHwPlusDesc =>
      'When \"HW+\" passthrough is unavailable, the core falls back to HW decode, then SW decode';

  @override
  String get playerDiagnosticsContainer => 'Container';

  @override
  String get playerDiagnosticsAudioCodec => 'Audio codec';

  @override
  String get playerDiagnosticsVideoOutput => 'Video output';

  @override
  String get playerDiagnosticsSyncMode => 'Sync mode';

  @override
  String get playerDiagnosticsPixelFormat => 'Pixel format';

  @override
  String get playerDiagnosticsContainerFps => 'Container frame rate';

  @override
  String get playerDiagnosticsActualFps => 'Actual frame rate';

  @override
  String get playerDiagnosticsVideoBitrate => 'Video bitrate';

  @override
  String get playerDiagnosticsAudioParams => 'Audio parameters';

  @override
  String get playerDiagnosticsAudioBitrate => 'Audio bitrate';

  @override
  String get playerDiagnosticsAvSync => 'A/V sync';

  @override
  String get playerDiagnosticsCacheGroup => 'Cache & dropped frames';

  @override
  String get playerDiagnosticsBufferDuration => 'Buffer duration';

  @override
  String get playerDiagnosticsPlayableDuration => 'Playable duration';

  @override
  String get playerDiagnosticsCacheUsage => 'Cache usage';

  @override
  String get playerDiagnosticsDownlinkRate => 'Downlink rate';

  @override
  String get playerDiagnosticsDroppedFrames => 'Dropped frames';

  @override
  String get playerDiagnosticsDecodeDropped => 'Decode dropped frames';

  @override
  String get playerDiagnosticsDelayedFrames => 'Delayed frames';

  @override
  String get playerDiagnosticsAutoRefreshHint =>
      'Refreshes every second · data comes from mpv runtime properties';

  @override
  String get playerDiagnosticsReadFailed =>
      'Cannot read player properties (the player may not be ready or may be stuck)';

  @override
  String playerDiagnosticsFailedValue(String keys) {
    return 'Read failed: $keys (showing the last successful value)';
  }

  @override
  String playerDiagnosticsFailedValueMore(String keys, int count) {
    return 'Read failed: $keys and $count items in total (showing the last successful values)';
  }

  @override
  String get playerIntroRange => 'Intro range';

  @override
  String get playerOutroRange => 'Outro range';

  @override
  String get playerRangeHint =>
      'Drag or type to set the time; adjust the range above as needed';

  @override
  String get playerSetToCurrentTime => 'Set to current time';

  @override
  String get playerSetToRemainingTime => 'Set to current remaining time';

  @override
  String get playerEnableIntroOutroSkip => 'Enable intro/outro skipping';

  @override
  String get playerIntroOutroSkipDesc =>
      'Skip intro/outro by setting the seconds manually';

  @override
  String get playerAbLoopDesc => 'Loop playback between points A and B';

  @override
  String get playerAbLoopPointA => 'Point A';

  @override
  String get playerAbLoopPointB => 'Point B';

  @override
  String get playerAbLoopSetA => 'Set A';

  @override
  String get playerAbLoopSetB => 'Set B';

  @override
  String get playerAbLoopUnset => 'Not set';

  @override
  String playerAbLoopCurrent(String time) {
    return 'Current position $time';
  }

  @override
  String get playerAbLoopClear => 'Clear A-B loop';

  @override
  String get playerFlipHorizontal => 'Flip horizontally';

  @override
  String get playerFlipVertical => 'Flip vertically';

  @override
  String get playerFlipDesc =>
      'Mirrors the picture and subtitles; danmaku stays upright';

  @override
  String get playerNoOtherVideos => 'No other videos in this folder';

  @override
  String get playerNoQuality => 'No quality available';

  @override
  String get playerQualitySwitchHint =>
      'Switching quality restarts playback and keeps your progress';

  @override
  String get playerResumeIndicator => 'Resumed from your last position';

  @override
  String get playerRestartFromBeginning => 'Start over';

  @override
  String playerSpeedPlaying(String speed) {
    return 'Playing at ${speed}x';
  }

  @override
  String get playerSpeedSwipeHint =>
      'Swipe left or right to adjust the temporary speed';

  @override
  String get playerSpeedAlreadyInPresets => 'This speed is already a preset';

  @override
  String playerSpeedPresetLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Custom presets are limited to $max',
      one: 'Custom presets are limited to 1',
    );
    return '$_temp0';
  }

  @override
  String get playerMyPresets => 'My presets';

  @override
  String get playerPreciseSpeed => 'Precise speed';

  @override
  String get playerApplyTemporarily => 'Apply temporarily';

  @override
  String get playerAddToPresets => 'Add to presets';

  @override
  String get playerSpeedReset => 'Reset';

  @override
  String get playerResetPresets => 'Reset presets';

  @override
  String get playerMode => 'Mode';

  @override
  String get playerSuperResolutionQuality => 'Super resolution quality';

  @override
  String get playerAnime4kLineFilters => 'Line processing';

  @override
  String get playerAnime4kLineDarken => 'Line darken';

  @override
  String get playerAnime4kLineDarkenDesc => 'Make lines darker and clearer';

  @override
  String get playerAnime4kLineThin => 'Line thin';

  @override
  String get playerAnime4kLineThinDesc => 'Make lines thinner';

  @override
  String get playerAnime4kDeblur => 'Deblur';

  @override
  String get playerAnime4kDeblurDesc => 'Make blurry video clearer';

  @override
  String get playerAnime4kDisabledAt4k =>
      'Super resolution is disabled for 4K/8K video';

  @override
  String get playerAnime4kDisabledAtGpuNext =>
      'Super resolution is unavailable while GPU-Next rendering is enabled';

  @override
  String get playerRememberSuperResolution => 'Remember super resolution mode';

  @override
  String get playerRememberSuperResolutionDesc =>
      'Automatically apply the last super resolution mode and quality';

  @override
  String get playerSubtitleTracks => 'Subtitle tracks';

  @override
  String get playerNoSubtitleHint =>
      'This video has no subtitles; you can import an external one below';

  @override
  String get playerSubtitleOff => 'Turn off subtitles';

  @override
  String get playerExternalSubtitle => 'External subtitle';

  @override
  String get playerImportExternalSubtitle => 'Import external subtitle';

  @override
  String get playerSubtitleSettings => 'Subtitle settings';

  @override
  String get playerSubtitleDelay => 'Subtitle delay';

  @override
  String get playerSubtitleStyle => 'Subtitle style';

  @override
  String get playerSubtitleMisc => 'Subtitle misc';

  @override
  String get playerSubtitleFont => 'Subtitle font';

  @override
  String get playerPickSubtitleFile => 'Choose a subtitle file';

  @override
  String get playerExternalSubtitleImported => 'External subtitle imported';

  @override
  String get playerRemoveSubtitle => 'Remove the imported subtitle';

  @override
  String get playerQuickAdjust => 'Quick adjust';

  @override
  String get playerResetToZeroSeconds => 'Reset to 0 s';

  @override
  String get playerTextColor => 'Text color';

  @override
  String get playerStrokeColor => 'Stroke color';

  @override
  String get playerBackgroundColor => 'Background color';

  @override
  String get playerBackgroundBoxSize => 'Background box size';

  @override
  String get playerTextEffects => 'Text effects';

  @override
  String get playerBold => 'Bold';

  @override
  String get playerItalic => 'Italic';

  @override
  String get playerLetterSpacing => 'Letter spacing';

  @override
  String get playerPreferChineseSubtitle => 'Prefer Chinese subtitle tracks';

  @override
  String get playerPreferChineseSubtitleDesc =>
      'Enable Chinese tracks by default (signs/songs and bilingual ones take priority); manual picks are kept';

  @override
  String get playerSubtitleTrackAutoDesc =>
      'Let the core pick (usually the first track in the file)';

  @override
  String get playerForceOverrideStyle => 'Force override embedded styles';

  @override
  String get playerForceOverrideStyleDesc =>
      'Render subtitles using the settings above';

  @override
  String get playerStyleFromSubtitleDesc =>
      'Use the subtitle\'s own styles and fonts';

  @override
  String get playerResetAllStyles => 'Reset all styles';

  @override
  String get playerAssLimitTitle => 'Limitations of embedded ASS subtitles';

  @override
  String get playerAssLimitBoldItalicBlur => 'Bold / italic / blur';

  @override
  String get playerAssLimitNoEffect =>
      'No effect even with override on (mpv rendering limit)';

  @override
  String get playerAssLimitStyleItems =>
      'Color / stroke / background / size / position / letter spacing';

  @override
  String get playerAssLimitTakesEffect => 'Takes effect with override on';

  @override
  String get playerAssLimitTextFormats => 'Text subtitles such as SRT / VTT';

  @override
  String get playerAssLimitAllEffective => 'All styles apply directly';

  @override
  String get playerSubtitleScalePosition => 'Subtitle scale & position';

  @override
  String get playerScaleRatio => 'Scale';

  @override
  String get playerVerticalPosition => 'Vertical position';

  @override
  String playerVerticalPositionValue(int value) {
    return '$value (100 = bottom of the window)';
  }

  @override
  String get playerResetScalePosition => 'Reset scale & position';

  @override
  String playerFontsRefreshed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count typefaces',
      one: '1 typeface',
    );
    return 'Refreshed, $_temp0 in total';
  }

  @override
  String get playerFontDirCleared => 'Font folder cleared';

  @override
  String get playerFontChangeHint =>
      'Font changes take effect after leaving and re-entering the player';

  @override
  String get playerFontDir => 'Font folder';

  @override
  String get playerFontDirPickHint =>
      'Tap to choose a folder containing .ttf/.otf fonts';

  @override
  String get playerFontDirClear => 'Clear folder';

  @override
  String get playerCurrentFont => 'Current font';

  @override
  String get playerDefaultFont => 'Default font';

  @override
  String get playerPickFontDirFirst => 'Choose a font folder first';

  @override
  String get playerFollowSystemFonts => 'Follow system fonts';

  @override
  String get playerFontChangeHintFull =>
      'Font changes take effect after leaving and re-entering the player; for embedded ASS subtitles, font settings only take effect when \"Force override embedded styles\" is on.';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonPaste => 'Paste';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonExpand => 'Expand';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String get commonSelectAll => 'Select all';

  @override
  String get commonDeselectAll => 'Deselect all';

  @override
  String get commonTest => 'Test';

  @override
  String get commonTestConnection => 'Test connection';

  @override
  String get commonTesting => 'Testing…';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get commonMove => 'Move';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonResume => 'Resume';

  @override
  String get commonOrderAsc => 'Ascending';

  @override
  String get commonOrderDesc => 'Descending';

  @override
  String get commonSaveFailed => 'Save failed';

  @override
  String commonSaveFailedWith(String error) {
    return 'Save failed: $error';
  }

  @override
  String get commonConnectOk => 'Connected';

  @override
  String commonConnectFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get commonCancelSearch => 'Cancel search';

  @override
  String get commonClearSearch => 'Clear search';

  @override
  String get biliIndexTitle => 'Index';

  @override
  String get biliRecommend => 'Recommended';

  @override
  String get biliBangumi => 'Bilibili anime';

  @override
  String get biliParseLink => 'Parse link';

  @override
  String get biliParse => 'Parse';

  @override
  String get biliNothingHere => 'Nothing here yet';

  @override
  String get biliTimeline => 'Anime schedule';

  @override
  String get biliToday => 'Today';

  @override
  String get biliWeekdayMon => 'Monday';

  @override
  String get biliWeekdayTue => 'Tuesday';

  @override
  String get biliWeekdayWed => 'Wednesday';

  @override
  String get biliWeekdayThu => 'Thursday';

  @override
  String get biliWeekdayFri => 'Friday';

  @override
  String get biliWeekdaySat => 'Saturday';

  @override
  String get biliWeekdaySun => 'Sunday';

  @override
  String get biliFollowed => 'Following';

  @override
  String get biliLinkUnrecognized =>
      'Unrecognized link (ss/ep/BV/av numbers and b23.tv short links are supported)';

  @override
  String get biliParseBangumiLink => 'Parse anime link';

  @override
  String get biliPasteAnimeLinkHint =>
      'Paste an anime/video link or a b23.tv short link';

  @override
  String get biliSearchAnime => 'Search anime';

  @override
  String get biliSearchAnimeHint => 'Enter keywords to search anime';

  @override
  String get biliNoAnimeFound => 'No anime found';

  @override
  String get biliSeasonDetail => 'Anime details';

  @override
  String get biliNoEpisodeSelection => 'No episodes yet';

  @override
  String get biliViewAll => 'View all';

  @override
  String get biliSelectEpisode => 'Episodes';

  @override
  String biliRating(String score) {
    return 'Rating $score';
  }

  @override
  String biliCountHundredMillion(String value) {
    return '$value hundred million';
  }

  @override
  String biliCountTenThousand(String value) {
    return '$value ten thousand';
  }

  @override
  String get biliIntro => 'Synopsis';

  @override
  String get biliMultiSeason => 'Seasons';

  @override
  String biliEpisodeNo(int number) {
    return 'Episode $number';
  }

  @override
  String get biliVideoFallbackTitle => 'Bilibili video';

  @override
  String biliPlayFailed(String error) {
    return 'Playback failed: $error';
  }

  @override
  String get biliLevel => 'Level';

  @override
  String get biliAssets => 'Assets';

  @override
  String get biliCoins => 'Coins';

  @override
  String get biliCoinsDesc => 'Used for tipping coins';

  @override
  String get biliSignOut => 'Sign out';

  @override
  String get biliMaxLevel => 'Max level';

  @override
  String biliExpValue(int current, int next) {
    return 'EXP $current / $next';
  }

  @override
  String get biliSignOutConfirm => 'Sign out of your Bilibili account?';

  @override
  String get biliSignOutAction => 'Sign out';

  @override
  String get biliLoginQrLoading => 'Getting the QR code...';

  @override
  String get biliLoginScanHint => 'Scan with the Bilibili app';

  @override
  String get biliLoginQrFailed => 'Failed to get the QR code. Try again';

  @override
  String get biliLoginQrRefreshing => 'The QR code expired. Refreshing...';

  @override
  String get biliLoginScannedConfirm => 'Scanned. Please confirm on your phone';

  @override
  String get biliLoginCredentialFailed =>
      'Failed to get the sign-in credentials. Try again';

  @override
  String biliLoginSuccess(String nickname) {
    return 'Signed in as $nickname';
  }

  @override
  String get biliLoginFailedRetry => 'Sign-in failed. Try again';

  @override
  String get biliQrSavedToGallery => 'QR code saved to the gallery';

  @override
  String get biliClientNotFound => 'The Bilibili app was not found';

  @override
  String get biliPasteCookieFirst => 'Paste a cookie first';

  @override
  String get biliCookieInvalid =>
      'Sign-in failed: the cookie is invalid or has expired';

  @override
  String get biliCookieMissingSessdata =>
      'Sign-in failed: the cookie has no SESSDATA';

  @override
  String get biliLoginCredentialParseFailed =>
      'Failed to parse the sign-in credential (no SESSDATA)';

  @override
  String get biliLoginTitle => 'Bilibili sign-in';

  @override
  String get biliLoginQrTab => 'QR code';

  @override
  String get biliLoginCookieTab => 'Cookie';

  @override
  String biliLoginRemaining(int seconds) {
    return 'Valid for another ${seconds}s';
  }

  @override
  String get biliQrRefresh => 'Refresh QR code';

  @override
  String get biliSaveToGallery => 'Save to gallery';

  @override
  String get biliOpenApp => 'Open the Bilibili app';

  @override
  String get biliOpenAppDesc =>
      'The \"Open Bilibili\" button launches the installed Bilibili app so you can confirm the scan there.';

  @override
  String get biliCookieLoginDesc =>
      'Copy a cookie from your browser and paste it here (a fallback when QR sign-in fails)';

  @override
  String get biliLoggingIn => 'Signing in...';

  @override
  String get biliCookiePrivacy =>
      'The cookie is stored encrypted on this device only; it is never uploaded or logged.';

  @override
  String get downloadSetDirFirst => 'Choose a download folder first';

  @override
  String get downloadDirGone =>
      'The download folder no longer exists; choose it again';

  @override
  String biliDanmakuTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count danmaku download tasks',
      one: 'Added 1 danmaku download task',
    );
    return '$_temp0';
  }

  @override
  String biliVideoTasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count video download tasks',
      one: 'Added 1 video download task',
    );
    return '$_temp0';
  }

  @override
  String get biliPasteVideoLinkHint =>
      'Paste a Bilibili video/anime link (BV / av / ss / ep / b23.tv)';

  @override
  String get biliPasteThenParse => 'Paste a link, then tap \"Parse\"';

  @override
  String get downloadNoDir => 'No download folder';

  @override
  String get downloadSetDir => 'Set folder';

  @override
  String biliEpisodesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes selected',
      one: '1 episode selected',
    );
    return '$_temp0';
  }

  @override
  String biliEpisodesSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total episodes',
      one: '1 episode',
    );
    return '$selected of $_temp0 selected';
  }

  @override
  String biliDownloadDanmaku(int count) {
    return 'Download danmaku ($count)';
  }

  @override
  String biliDownloadVideo(int count) {
    return 'Download video ($count)';
  }

  @override
  String get biliSyncDanmaku => 'Download danmaku too';

  @override
  String get subtitleSourceSection => 'Subtitle source';

  @override
  String get subtitleWyzieDesc =>
      'Searches via sub.wyzie.io; an API key is required';

  @override
  String get subtitleCustomDesc =>
      'Add multiple endpoints; titles are sent to the active one';

  @override
  String get subtitleCustomEndpointSection => 'Added endpoints';

  @override
  String get subtitleCustomEndpointAdd => 'Add endpoint';

  @override
  String get subtitleCustomEndpointEdit => 'Edit endpoint';

  @override
  String get subtitleCustomEndpointDelete => 'Delete endpoint';

  @override
  String get subtitleCustomEndpointNameLabel => 'Endpoint name';

  @override
  String get subtitleCustomEndpointNameHint => 'e.g. My endpoint';

  @override
  String get subtitleCustomEndpointDefaultName => 'Custom endpoint';

  @override
  String get subtitleCustomEndpointEmpty => 'No custom endpoints yet';

  @override
  String get subtitleCustomEndpointEmptyHint =>
      'Tap the + button at the bottom right to add one';

  @override
  String get subtitleWyzieParams => 'Wyzie parameters';

  @override
  String get subtitleWyzieApiKey => 'WYZIE API key';

  @override
  String get subtitleWyzieSources => 'Wyzie sources';

  @override
  String get subtitleLanguage => 'Subtitle language';

  @override
  String get subtitlePreferredFormat => 'Preferred format';

  @override
  String get subtitlePreferredEncoding => 'Preferred encoding';

  @override
  String get subtitleApiEndpoint => 'Endpoint';

  @override
  String get subtitleTesting => 'Testing…';

  @override
  String get subtitleTestNoResult => 'Connected, but no subtitles were found';

  @override
  String subtitleTestOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtitles',
      one: '1 subtitle',
    );
    return 'Connected; $_temp0 found';
  }

  @override
  String subtitleTestFailed(String error) {
    return 'Test failed: $error';
  }

  @override
  String get subtitleAllSources => 'All sources';

  @override
  String get subtitleAllLanguages => 'All languages';

  @override
  String get subtitleAllFormats => 'All formats';

  @override
  String get subtitleAllEncodings => 'All encodings';

  @override
  String get subtitlePasteKeyHint => 'Paste the key (wyzie-…)';

  @override
  String get subtitleHowToGetKey => 'How to get a key';

  @override
  String subtitleKeyType(String type) {
    return 'Key type: $type';
  }

  @override
  String get subtitleKeyInvalid => 'Invalid key';

  @override
  String get subtitleFreeSource => 'Free sources';

  @override
  String get subtitlePaidSource => 'Paid sources';

  @override
  String subtitlePlaceholderHelp(String placeholder) {
    return 'Use $placeholder as the title placeholder; without it the title is appended to the end.';
  }

  @override
  String get subtitleHowToCustomEndpoint => 'How to use a custom endpoint';

  @override
  String get subtitleTestNameHint => 'Enter a title (e.g. Your Name)';

  @override
  String get subtitleTestNameDesc =>
      'Requests once with this title to see whether subtitles can be found.';

  @override
  String subtitleTestActiveEndpoint(String name) {
    return 'Active endpoint: $name';
  }

  @override
  String get subtitleSetWyzieKeyFirst => 'Set the WYZIE API key first';

  @override
  String get subtitleSetCustomUrlFirst =>
      'Enable a custom subtitle endpoint first';

  @override
  String subtitleDownloadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subtitles',
      one: '1 subtitle',
    );
    return 'Downloaded $_temp0';
  }

  @override
  String subtitleDownloadResult(int ok, int fail) {
    return 'Download finished: $ok succeeded, $fail failed';
  }

  @override
  String get subtitleSearchHint =>
      'Enter a movie/TV title or an IMDB / TMDB ID';

  @override
  String get subtitleBackToSettings => 'Back to settings';

  @override
  String get subtitleNoResultHint =>
      'No subtitles found. Try another keyword or adjust the subtitle settings';

  @override
  String get subtitleDownloadSettings => 'Subtitle download settings';

  @override
  String get subtitleCurrentSource => 'Current source';

  @override
  String get subtitleSearchHintShort =>
      'Enter keywords and tap \"OK\" to search';

  @override
  String subtitleResultHeader(String query, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$query · $_temp0';
  }

  @override
  String get subtitleSearchAgain => 'Search again';

  @override
  String subtitleSelectedOfTotal(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total results',
      one: '1 result',
    );
    return '$selected of $_temp0 selected';
  }

  @override
  String get subtitleUnknownSource => 'Unknown source';

  @override
  String get subtitleDownloadingNow => 'Downloading…';

  @override
  String subtitleDownloadButton(int count) {
    return 'Download subtitles ($count)';
  }

  @override
  String get mediaInfoItem => 'Media info';

  @override
  String get mediaInfoCopied => 'Media info copied';

  @override
  String mediaInfoTitleWithName(String title) {
    return 'Media info - $title';
  }

  @override
  String get mediaInfoGeneralHeader => '[General]';

  @override
  String get mediaInfoVideoStreams => 'Video streams';

  @override
  String get mediaInfoAudioStreams => 'Audio streams';

  @override
  String get mediaInfoSubtitleStreams => 'Subtitle streams';

  @override
  String get mediaInfoFetchFailed => 'Failed to load media info';

  @override
  String get mediaInfoGeneral => 'General';

  @override
  String get mediaInfoFormat => 'Format';

  @override
  String get mediaInfoFormatVersion => 'Format version';

  @override
  String get mediaInfoFileSize => 'File size';

  @override
  String get mediaInfoOverallBitrate => 'Overall bitrate';

  @override
  String get mediaInfoEncodedDate => 'Encoded date';

  @override
  String get mediaInfoWritingApp => 'Writing application';

  @override
  String get mediaInfoWritingLibrary => 'Writing library';

  @override
  String mediaInfoVideoStreamNo(int index) {
    return 'Video stream #$index';
  }

  @override
  String mediaInfoAudioStreamNo(int index) {
    return 'Audio stream #$index';
  }

  @override
  String mediaInfoSubtitleStreamNo(int index) {
    return 'Subtitle stream #$index';
  }

  @override
  String get mediaInfoNoInfo => 'No media info available';

  @override
  String get mediaInfoCodec => 'Codec';

  @override
  String get mediaInfoProfile => 'Profile';

  @override
  String get mediaInfoCodecId => 'Codec ID';

  @override
  String get mediaInfoWidth => 'Width';

  @override
  String get mediaInfoHeight => 'Height';

  @override
  String get mediaInfoAspectRatio => 'Aspect ratio';

  @override
  String get mediaInfoFrameRateMode => 'Frame rate mode';

  @override
  String get mediaInfoBitrate => 'Bitrate';

  @override
  String get mediaInfoBitDepth => 'Bit depth';

  @override
  String get mediaInfoColorSpace => 'Color space';

  @override
  String get mediaInfoChromaSubsampling => 'Chroma subsampling';

  @override
  String get mediaInfoHdrFormat => 'HDR format';

  @override
  String get mediaInfoChannels => 'Channels';

  @override
  String get mediaInfoStreamSize => 'Stream size';

  @override
  String get mediaInfoStream => 'Stream';

  @override
  String get networkStorageTitle => 'Network storage';

  @override
  String get networkHostInputRequired => 'Enter the host address first';

  @override
  String get networkPortInvalid => 'The port must be 1-65535';

  @override
  String networkDefaultPortWithSynology(String port) {
    return 'Default $port (Synology 5005/5006)';
  }

  @override
  String networkDefaultPort(String port) {
    return 'Default $port';
  }

  @override
  String get networkEditAccount => 'Edit account';

  @override
  String get networkAddAccount => 'Add account';

  @override
  String get networkDisplayName => 'Display name';

  @override
  String get networkDisplayNameHint => 'e.g. Home NAS';

  @override
  String get networkNameRequired => 'Enter a name';

  @override
  String get networkProtocolLabel => 'Protocol';

  @override
  String get networkHostLabel => 'Host';

  @override
  String get networkHostHint => 'IP or domain';

  @override
  String get networkHostRequiredInput => 'Enter the host address';

  @override
  String get networkPortLabel => 'Port';

  @override
  String get networkPathDefaultHint => 'Defaults to /';

  @override
  String get networkAnonymous => 'Anonymous';

  @override
  String get networkAnonymousDesc => 'Enable for anonymous FTP / SMB access';

  @override
  String get networkUseHttps => 'Use HTTPS';

  @override
  String get networkUseHttpsDesc =>
      'Use an encrypted connection (default port 443)';

  @override
  String get networkUsername => 'Username';

  @override
  String get networkPassword => 'Password';

  @override
  String get networkHidePassword => 'Hide password';

  @override
  String get networkShowPassword => 'Show password';

  @override
  String networkSortByBoth(String field, String order) {
    return '$field $order';
  }

  @override
  String get networkSearchCurrentDir => 'Search this folder';

  @override
  String get networkRefreshCurrentDir => 'Refresh this folder';

  @override
  String get networkBackToRoot => 'Back to the share root';

  @override
  String get networkShowHiddenFiles => 'Show hidden files';

  @override
  String get networkNoMatchingFiles => 'No matching files';

  @override
  String get networkDirEmpty => 'This folder is empty';

  @override
  String get networkOnlyHiddenFiles => 'Only hidden files here';

  @override
  String get networkBackUp => 'Go up one level';

  @override
  String get networkModifiedTime => 'Modified';

  @override
  String get networkServerNotProvided => 'Not provided by the server';

  @override
  String get networkLocation => 'Location';

  @override
  String get networkConnectionLabel => 'Connection';

  @override
  String get networkDeleteAccount => 'Delete account';

  @override
  String get networkNoAccounts => 'No network storage accounts yet';

  @override
  String get networkNoAccountsHint =>
      'Tap + in the bottom right to add a WebDAV / SMB / FTP account';

  @override
  String get homeSearchVideos => 'Search videos';

  @override
  String get homeSearchFoldersAndVideos => 'Search folders and videos';

  @override
  String get homeSortAndFields => 'Sort & fields';

  @override
  String get homeSortAndView => 'Sort & view';

  @override
  String get homeNoVideosInFolder => 'No videos in this folder';

  @override
  String get homeNoMatchingVideos => 'No matching videos';

  @override
  String get homeNoMatchingContent => 'No matching content';

  @override
  String get homeNoMatchingFolders => 'No matching folders';

  @override
  String get homeRecentPlayed => 'Recently played';

  @override
  String get homeOpenLink => 'Open link';

  @override
  String homeFileGone(String title) {
    return 'The file no longer exists or was moved: $title';
  }

  @override
  String get homePermissionHintInSettings =>
      'Enable the storage permission in system settings';

  @override
  String get homePermissionDeniedDetail =>
      'Storage permission was denied. Enable it in system settings';

  @override
  String get homePermissionNeeded =>
      'Storage permission is required to scan videos';

  @override
  String get homeOpenSettings => 'Open settings';

  @override
  String get homeGrantPermission => 'Grant permission';

  @override
  String get homeNoVideosFound => 'No videos found';

  @override
  String get homeRescan => 'Rescan';

  @override
  String get homeRecheckPermission => 'I\'ve enabled it — check again';

  @override
  String get openLinkClipboardEmpty => 'The clipboard is empty';

  @override
  String get openLinkInvalid =>
      'Invalid link. http/https/rtmp/rtsp streaming URLs are supported';

  @override
  String get openLinkHint => 'Enter a direct video URL to play it online';

  @override
  String get downloadClearFinished => 'Clear finished';

  @override
  String get downloadClearFinishedDesc =>
      'Removes finished and failed records only; downloaded files are kept.';

  @override
  String get downloadNoTasks => 'No download tasks';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get downloadStatusCompleted => 'Completed';

  @override
  String get downloadStatusFailed => 'Failed';

  @override
  String get downloadStatusMerging => 'Merging';

  @override
  String get downloadStatusDownloading => 'Downloading';

  @override
  String get downloadStatusPending => 'Pending';

  @override
  String get downloadMergingCannotPause => 'Merging — cannot pause';

  @override
  String castSearchStartFailed(String error) {
    return 'Failed to start the cast search: $error';
  }

  @override
  String castConnected(String device) {
    return 'Casting to $device';
  }

  @override
  String castFailed(String error) {
    return 'Casting failed: $error';
  }

  @override
  String get castSearching => 'Searching for cast devices…';

  @override
  String get castNoDevicesFound =>
      'No cast devices found. Make sure your phone and TV are on the same Wi-Fi and try again.';

  @override
  String get colorEditorCustom => 'Custom color';

  @override
  String get colorEditorCollapseCustom => 'Collapse custom color';

  @override
  String get directoryPickerUnreadable =>
      'The folder is unreadable or does not exist';

  @override
  String get directoryPickerTitle => 'Choose a download folder';

  @override
  String get directoryPickerUp => 'Parent folder';

  @override
  String get directoryPickerSelectThis => 'Choose this folder';

  @override
  String get directoryPickerEmpty => 'No subfolders here';

  @override
  String get fileOpPin => 'Pin';

  @override
  String get fileOpUnpin => 'Unpin';

  @override
  String get fileOpMultiSelect => 'Select multiple';

  @override
  String get fileOpNewName => 'New name';

  @override
  String get fileOpNameHint => 'Name without the extension';

  @override
  String fileOpLockedExt(String ext) {
    return 'The extension is fixed to $ext and cannot be changed';
  }

  @override
  String get fileOpDeleteFolderVideosOnly =>
      'Only video files inside this folder are deleted; other files are kept.';

  @override
  String fileOpDeleteSelectedVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected videos',
      one: 'selected video',
    );
    return 'Delete the $_temp0?';
  }

  @override
  String fileOpDeleteSelectedMixed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected items',
      one: '1 selected item',
    );
    return 'This will delete $_temp0: for folders only the videos inside are removed, other files are kept.';
  }

  @override
  String get fileOpDeleteAllFiles => 'Delete all files';

  @override
  String get fileOpPreparing => 'Preparing…';

  @override
  String fileOpProgressItem(int current, int total) {
    return 'Item $current/$total';
  }

  @override
  String fileOpProgressItems(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total items',
      one: '1 item',
    );
    return '$done / $_temp0';
  }

  @override
  String get fileOpProcessing => 'Processing…';

  @override
  String fileOpBytesProgress(String done, String total, String percent) {
    return '$done / $total ($percent%)';
  }

  @override
  String get fileSelectionExit => 'Exit selection';

  @override
  String fileSelectionSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get fileSelectionOps => 'File actions';

  @override
  String get fileSelectionInvert => 'Invert selection';

  @override
  String get folderTransferMoving => 'Moving…';

  @override
  String get folderTransferCopying => 'Copying…';

  @override
  String get folderActionCancelled => 'Cancelled';

  @override
  String folderMovedTo(String title, String dest) {
    return 'Moved \"$title\" to $dest';
  }

  @override
  String folderCopiedTo(String title, String dest) {
    return 'Copied \"$title\" to $dest';
  }

  @override
  String folderActionMovedProgressFailed(int done, int total, String failures) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total items',
      one: '1 item',
    );
    return 'Moved $done/$_temp0, failed: $failures';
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
      other: '$total items',
      one: '1 item',
    );
    return 'Copied $done/$_temp0, failed: $failures';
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
      other: '$total items',
      one: '1 item',
    );
    return 'Deleted $done/$_temp0, failed: $failures';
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
      other: '$total items',
      one: '1 item',
    );
    return 'Moved $done/$_temp0, failed: $failures and $count in total';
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
      other: '$total items',
      one: '1 item',
    );
    return 'Copied $done/$_temp0, failed: $failures and $count in total';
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
      other: '$total items',
      one: '1 item',
    );
    return 'Deleted $done/$_temp0, failed: $failures and $count in total';
  }

  @override
  String folderActionCancelledThenMoved(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done items',
      one: '1 item',
    );
    return 'Cancelled (moved $_temp0)';
  }

  @override
  String folderActionCancelledThenCopied(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done items',
      one: '1 item',
    );
    return 'Cancelled (copied $_temp0)';
  }

  @override
  String folderActionMovedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done items',
      one: '1 item',
    );
    return 'Moved $_temp0 to $dest';
  }

  @override
  String folderActionCopiedCount(int done, String dest) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done items',
      one: '1 item',
    );
    return 'Copied $_temp0 to $dest';
  }

  @override
  String get folderNameUnchanged => 'The name is unchanged';

  @override
  String folderRenamedTo(String newName) {
    return 'Renamed to $newName';
  }

  @override
  String folderDeletedOne(String title) {
    return 'Deleted \"$title\"';
  }

  @override
  String folderDeletedCount(int done) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done items',
      one: '1 item',
    );
    return 'Deleted $_temp0';
  }

  @override
  String folderVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get optionsSheetFolderSort => 'Folder sort by';

  @override
  String get optionsSheetFolderSortDir => 'Folder sort order';

  @override
  String get optionsSheetFolderFields => 'Folder fields';

  @override
  String get optionsSheetVideoSort => 'Video sort by';

  @override
  String get optionsSheetVideoSortDir => 'Video sort order';

  @override
  String get optionsSheetVideoFields => 'Video fields';

  @override
  String get optionsSheetViewMode => 'View mode';

  @override
  String get updatePrimarySource => 'Primary download site';

  @override
  String get updateBackupSource => 'Backup download site';

  @override
  String updateLinkPending(String label) {
    return 'The $label link is not available yet';
  }

  @override
  String updateOpenLinkFailed(String label) {
    return 'Cannot open the $label link';
  }

  @override
  String updateNewVersion(String version) {
    return 'New version $version available';
  }

  @override
  String get updateIgnore => 'Ignore';

  @override
  String get updateLater => 'Remind me later';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateChooseMethod => 'Choose a download method';

  @override
  String get updatePending => 'Not available yet';

  @override
  String get updateChooseAsset => 'Choose a package';

  @override
  String get updateAssetArm64 => '64-bit';

  @override
  String get updateAssetArm64Hint => 'arm64-v8a · Most phones';

  @override
  String get updateAssetArmv7 => '32-bit';

  @override
  String get updateAssetArmv7Hint => 'armeabi-v7a · Older phones / TV boxes';

  @override
  String get updateAssetX86 => 'Emulator';

  @override
  String get updateAssetX86Hint => 'x86_64 · Emulators / Windows Subsystem';

  @override
  String get updateAssetRecommended => 'Recommended';

  @override
  String get updateAssetUnavailable => 'Not included in this release';

  @override
  String get updateOtherWays => 'Other download methods';

  @override
  String get updateChannelTitle => 'Choose a download method';

  @override
  String get updateChannelMirror => 'Mirror download';

  @override
  String get updateChannelMirrorHint =>
      'Downloads through a mirror; opens fine in mainland China';

  @override
  String get updateChannelDirect => 'Direct from GitHub';

  @override
  String get updateChannelDirectHint =>
      'Needs your own network setup; may not open in mainland China';

  @override
  String get updateChannelCustom => 'Custom mirror URL';

  @override
  String get updateChannelCustomHint =>
      'Paste a mirror address; with a url placeholder it is used as a template';

  @override
  String get updateChannelInvalid =>
      'Enter an address starting with http:// or https://';

  @override
  String get updateChannelRemember => 'Remember my choice';

  @override
  String get updateChannelConfirm => 'Download';

  @override
  String get updateChannelSettings => 'Download method settings';

  @override
  String get updateBrowserTip =>
      'Downloads in your browser; some browsers may block APK files';

  @override
  String get updateInstallPackage => 'package';

  @override
  String get settingsVault => 'Secure folder';

  @override
  String get settingsVaultDesc => 'Lock videos behind a PIN';

  @override
  String get vaultTitle => 'Secure folder';

  @override
  String get vaultUnlockTitle => 'Enter PIN';

  @override
  String get vaultUnlockDesc =>
      'Enter your 4-digit PIN to open the secure folder.';

  @override
  String get vaultSetupTitle => 'Set a PIN';

  @override
  String get vaultSetupDesc =>
      'Choose a 4-digit PIN; you will need it every time you open the secure folder.';

  @override
  String get vaultNewPinTitle => 'Set a new PIN';

  @override
  String get vaultNewPinDesc => 'Choose a new 4-digit PIN.';

  @override
  String get vaultConfirmTitle => 'Enter it again';

  @override
  String get vaultConfirmDesc => 'Confirm the PIN you just typed.';

  @override
  String get vaultQuestionTitle => 'Security question';

  @override
  String get vaultQuestionDesc =>
      'Used to recover a forgotten PIN; the answer is case-insensitive.';

  @override
  String get vaultAnswerTitle => 'Answer the question';

  @override
  String get vaultAnswerDesc =>
      'A correct answer lets you set a new PIN; case-insensitive.';

  @override
  String get vaultPinWrong => 'Wrong PIN';

  @override
  String get vaultPinMismatch => 'The two PINs do not match';

  @override
  String get vaultPinChanged => 'PIN changed — use the new one';

  @override
  String vaultLocked(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s';
  }

  @override
  String get vaultForgot => 'Forgot PIN';

  @override
  String get vaultQuestionField => 'Question';

  @override
  String get vaultQuestionHint => 'e.g. What colour was my first bike';

  @override
  String get vaultAnswerField => 'Answer';

  @override
  String get vaultSetupWarning =>
      'Note: these files live in the app\'s private storage. Uninstalling the app deletes them, and they are not included in system backups.';

  @override
  String get vaultSave => 'Save and continue';

  @override
  String get vaultFillAll => 'Fill in both the question and the answer';

  @override
  String get vaultAnswerWrong => 'Wrong answer';

  @override
  String vaultYourQuestion(String question) {
    return 'Question: $question';
  }

  @override
  String get vaultNoQuestion =>
      'This secure folder has no security question; only clearing the app data resets it (the files go with it).';

  @override
  String get vaultConfirmAction => 'OK';

  @override
  String get vaultMore => 'More';

  @override
  String get vaultChangePin => 'Change PIN';

  @override
  String get vaultChangeQuestion => 'Change security question';

  @override
  String get vaultNewPinLabel => 'New PIN';

  @override
  String get vaultConfirmPinLabel => 'Confirm new PIN';

  @override
  String get vaultPinLengthError => 'The PIN must be 4 digits';

  @override
  String get vaultQuestionChanged => 'Security question updated';

  @override
  String get vaultReset => 'Reset secure folder';

  @override
  String get vaultResetConfirmTitle => 'Reset the secure folder?';

  @override
  String get vaultResetConfirmBody =>
      'This clears the PIN and permanently deletes every file inside the secure folder, videos and folders alike. It cannot be undone.';

  @override
  String get vaultResetDone => 'Secure folder reset';

  @override
  String get vaultResetFailed =>
      'Reset failed — some files could not be deleted';

  @override
  String get vaultPinHint => '4-digit PIN';

  @override
  String get vaultFolderEmpty => 'No videos in this folder';

  @override
  String get vaultFolder => 'Folder';

  @override
  String get vaultFileMissing => 'File is gone (restored or deleted)';

  @override
  String get vaultEmpty => 'The secure folder is empty';

  @override
  String get vaultEmptyHint =>
      'Long-press a video or folder on the home screen and choose \"Move to secure folder\".';

  @override
  String get vaultSelectAll => 'Select all';

  @override
  String vaultSelectionCount(int count) {
    return '$count selected';
  }

  @override
  String get vaultRestore => 'Restore';

  @override
  String get vaultRestoring => 'Restoring…';

  @override
  String get vaultRestoreConfirmTitle => 'Restore to the original folder?';

  @override
  String get vaultRestoreConfirmBody =>
      'Files go back to their original folders; if a folder is gone they land in Download.';

  @override
  String vaultRestored(int count) {
    return 'Restored $count';
  }

  @override
  String vaultRestoredPartial(int done, int failed) {
    return 'Restored $done, $failed failed';
  }

  @override
  String get vaultDeleteForever => 'Delete forever';

  @override
  String get vaultDeleteConfirmTitle => 'Delete forever?';

  @override
  String get vaultDeleteConfirmBody =>
      'These files will be permanently deleted and cannot be recovered.';

  @override
  String vaultDeleted(int count) {
    return 'Deleted $count';
  }

  @override
  String vaultDeleteFailed(String reason) {
    return 'Delete failed: $reason';
  }

  @override
  String get fileOpMoveToVault => 'Move to secure folder';

  @override
  String get vaultMoving => 'Moving to the secure folder…';

  @override
  String vaultMoved(int count) {
    return 'Moved $count';
  }

  @override
  String vaultMovedPartial(int done, int total, String reason) {
    return 'Moved $done/$total; failures: $reason';
  }

  @override
  String get vaultNeedPinTitle => 'Set a PIN first';

  @override
  String get vaultNeedPinBody =>
      'You need a 4-digit PIN before moving files into the secure folder.';

  @override
  String get vaultGoSetup => 'Set it up';

  @override
  String get vaultMoveIn => 'Move';

  @override
  String get vaultMoveInConfirmTitle => 'Move to the secure folder?';

  @override
  String get vaultMoveInConfirmBody =>
      'Files move out of their original location into the app\'s private storage and only show up after entering the PIN. Uninstalling the app deletes them.';

  @override
  String get videoCardWatched => 'Watched';

  @override
  String get videoCardUnwatched => 'Unwatched';

  @override
  String get biliCoverUnavailable =>
      'Bilibili cover unavailable (cache miss and download failed)';

  @override
  String errorNetworkRequestFailed(String error) {
    return 'Network request failed: $error';
  }

  @override
  String errorHttpRequestFailed(String status) {
    return 'Request failed (HTTP $status)';
  }

  @override
  String errorHttpSearchFailed(String status) {
    return 'Search failed (HTTP $status)';
  }

  @override
  String errorHttpDownloadFailed(String status) {
    return 'Download failed (HTTP $status)';
  }

  @override
  String get errorResponseNotJson => 'The response is not a JSON object';

  @override
  String errorResponseParseFailed(String error) {
    return 'Failed to parse the response: $error';
  }

  @override
  String errorResponseDecodeFailed(String error) {
    return 'Failed to decode the response: $error';
  }

  @override
  String errorDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String errorDownloadTooLarge(String received) {
    return 'Download failed: the file is too large ($received bytes)';
  }

  @override
  String errorResponseTooLarge(String received, String max) {
    return 'Unexpected response (read $received bytes, exceeding the $max limit)';
  }

  @override
  String errorResponseTooLargeAborted(String received) {
    return 'The response is too large ($received bytes); parsing aborted';
  }

  @override
  String get errorServerReturned => 'The server returned an error';

  @override
  String errorServerReturnedCode(String code) {
    return 'The server returned an error (code=$code)';
  }

  @override
  String get errorUnknown => 'Unknown error';

  @override
  String get errorNetworkConnectionMissing =>
      'The network connection does not exist';

  @override
  String get biliWbiKeyMissingPlay =>
      'Could not obtain the WBI key; unable to resolve the playback URL';

  @override
  String get biliWbiKeyMissingSearch =>
      'Could not obtain the WBI key; unable to search';

  @override
  String get biliRiskControlTriggered =>
      'Risk-control verification triggered (v_voucher); try again later or switch networks';

  @override
  String get biliVideoNotFound =>
      'The video does not exist or access is denied';

  @override
  String get biliVideoNoAccess =>
      'Access denied; signing in or a premium membership may be required';

  @override
  String get biliVideoVipRequired => 'A premium membership is required';

  @override
  String get biliVideoRiskControlFailed =>
      'Risk-control verification failed; try again later';

  @override
  String get biliVideoExclusive =>
      'This is an exclusive video; the corresponding access is required';

  @override
  String get biliDownloadLinkUnrecognized =>
      'Unrecognized Bilibili link (BV / av / ss / ep / collection links and b23.tv short links are supported)';

  @override
  String get biliDownloadNoVideoParts => 'No video parts were resolved';

  @override
  String get biliDownloadBangumiNoEpisodes =>
      'This anime has no downloadable episodes';

  @override
  String get biliDownloadCollectionNoVideos =>
      'This collection has no downloadable videos';

  @override
  String get biliDownloadCollectionEmpty => 'This collection is empty';

  @override
  String get biliDownloadNoDanmaku => 'This episode has no danmaku';

  @override
  String get biliDownloadNoVideoStream => 'No video stream was obtained';

  @override
  String get biliDownloadMergeFailed => 'Failed to merge audio and video';

  @override
  String get biliDownloadNetworkFailed => 'Network request failed';

  @override
  String get biliDownloadWriteFailed =>
      'Failed to write the file (disk space or permissions)';

  @override
  String biliDownloadWriteFailedDetail(String error) {
    return 'Failed to write the file (disk space or permissions): $error';
  }

  @override
  String get wyzieSearchNoSubtitles => 'Search failed (HTTP 400)';

  @override
  String get wyzieNoMatch => 'No matching title found; try another keyword';

  @override
  String get customSubtitleUrlInvalid =>
      'Invalid custom subtitle address (an http/https address is required)';

  @override
  String customSubtitleResponseUnparsable(String message) {
    return 'Could not parse the response from this address: $message';
  }

  @override
  String get customSubtitleResponseNotJson => 'The response is not valid JSON';

  @override
  String get customSubtitleResponseNoList =>
      'No subtitle list was found in the response';

  @override
  String dandanServerUrlInvalid(String url) {
    return 'Invalid server address (must start with http/https): $url';
  }

  @override
  String get networkConnectTimeout =>
      'Connection timed out: the server did not respond; check the address and port';

  @override
  String ftpRefusedConnection(String code) {
    return 'The FTP server refused the connection (code $code)';
  }

  @override
  String get ftpResumeUnsupported =>
      'The FTP server does not support resuming downloads (REST)';

  @override
  String ftpTransferRejected(String code) {
    return 'The FTP server rejected the file transfer (code $code)';
  }

  @override
  String ftpRootUnavailable(String code) {
    return 'The FTP root directory is unavailable (code $code)';
  }

  @override
  String get ftpLoginFailed =>
      'FTP sign-in failed; check the account and password';

  @override
  String get ftpBinaryModeRejected => 'The FTP server rejected binary mode';

  @override
  String ftpListFailed(String code) {
    return 'Failed to list the FTP directory (code $code)';
  }

  @override
  String get ftpConnectionClosed =>
      'The FTP connection was closed by the server';

  @override
  String get ftpUnexpectedResponse =>
      'The FTP server returned an unexpected response';

  @override
  String get ftpConnectionInterrupted => 'The FTP connection was interrupted';

  @override
  String get ftpPassiveUnsupported =>
      'The FTP server does not support passive mode';

  @override
  String get ftpPassiveParseFailed =>
      'Could not parse the FTP passive-mode response';

  @override
  String get webdavNotAFile => 'The file does not exist or is not a file';

  @override
  String get webdavTargetIsDirectory => 'The target is a directory';

  @override
  String get webdavRangeIgnored =>
      'The server ignored the range request; precise seeking is unavailable';

  @override
  String webdavRangeFailed(String status) {
    return 'The range request failed (HTTP $status)';
  }

  @override
  String get webdavRangeStartMismatch =>
      'The range start returned by the server does not match the request';

  @override
  String webdavDownloadFailedAuth(String status) {
    return 'Download failed (HTTP $status, authentication failed)';
  }

  @override
  String webdavDirectoryTooLarge(String mb) {
    return 'The directory is too large: the response exceeded ${mb}MB';
  }

  @override
  String webdavRequestFailed(String status) {
    return 'The WebDAV request failed (HTTP $status)';
  }

  @override
  String webdavRequestFailedAuth(String status) {
    return 'The WebDAV request failed (HTTP $status, authentication failed)';
  }

  @override
  String get smbNotConnected => 'SMB is not connected';

  @override
  String get smbAuthFailed => 'Incorrect user name or password';

  @override
  String get smbAccessDenied => 'Access denied (insufficient permissions)';

  @override
  String get smbPathNotFound => 'The path does not exist';

  @override
  String get smbRequestFailed => 'The SMB request failed';

  @override
  String get netPathScheme => 'The network path must not contain a URI scheme';

  @override
  String get netPathTooLong => 'The network path is too long';

  @override
  String get netPathTooManySegments => 'The network path has too many segments';

  @override
  String get netPathSegmentEmpty => 'A path segment must not be empty';

  @override
  String get netPathSegmentTooLong => 'A path segment is too long';

  @override
  String get netPathDotSegment =>
      'The network path must not contain \".\" or \"..\"';

  @override
  String get netPathSegmentSeparator =>
      'A path segment must not contain a separator';

  @override
  String get netPathSegmentControlChar =>
      'A path segment must not contain control characters';

  @override
  String get fileOpSourceMissing =>
      'The source file does not exist or has been moved';

  @override
  String fileOpWriteFailed(String name, String error) {
    return 'Failed to write: $name ($error)';
  }

  @override
  String get fileOpCopiedButDeleteFailed =>
      'Copied to the destination, but the original file could not be deleted; please clean up manually';

  @override
  String fileOpRenameTempFailed(String error) {
    return 'Failed to rename the temporary file: $error';
  }

  @override
  String get fileOpTargetExists =>
      'A file or folder with the same name already exists in this folder';

  @override
  String fileOpRenameFailed(String error) {
    return 'Rename failed: $error';
  }

  @override
  String get fileOpFileMissing => 'The file does not exist or has been deleted';

  @override
  String fileOpDeleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get fileOpFolderMissing =>
      'The folder does not exist or has been deleted';

  @override
  String get fileOpNoVideosInFolder =>
      'This folder has no video files to delete';

  @override
  String get fileOpSelectTargetFolder => 'Choose a destination folder';

  @override
  String get fileOpTargetUnreadable =>
      'The destination folder does not exist or is unreadable';

  @override
  String get fileOpAlreadyInFolder =>
      'This folder is already in that directory';

  @override
  String get fileOpAlreadyInFolderVideo =>
      'This video is already in that directory';

  @override
  String get fileOpIntoItself =>
      'A folder cannot be copied or moved into its own subfolder';

  @override
  String get fileOpNameEmpty => 'The name must not be empty';

  @override
  String get fileOpNameInvalid => 'The name is not valid';

  @override
  String get fileOpNameHasSeparator =>
      'The name must not contain a path separator';

  @override
  String get fileOpNameIllegalChars =>
      'The name must not contain characters such as \\ / : * ? \" < > |';

  @override
  String get fileOpNameEmptyBeforeExt => 'Enter the name before the extension';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonErrorsSeparator => '; ';

  @override
  String get playerEqualizerPresetFlat => 'Flat';

  @override
  String get playerEqualizerPresetDialogue => 'Dialogue boost';

  @override
  String get playerEqualizerPresetCinema => 'Cinema';

  @override
  String get playerEqualizerPresetBass => 'Bass boost';

  @override
  String get playerEqualizerPresetTreble => 'Treble boost';

  @override
  String get playerEqualizerPresetNight => 'Night mode';

  @override
  String get biliVipNormal => 'Regular member';

  @override
  String get biliVipAnnual => 'Annual premium member';

  @override
  String get biliVipMember => 'Premium member';

  @override
  String biliPlaylistEpisode(String index) {
    return 'Episode $index';
  }

  @override
  String get subtitleUnknownName => 'Unknown subtitle';

  @override
  String get subtitleUnknownLanguage => 'Unknown language';

  @override
  String get danmakuServerDefaultName => 'Dandanplay (default)';

  @override
  String get danmakuServerAutoMatchBlocked =>
      'Disable the Dandanplay server first';

  @override
  String danmakuServerAutoMatchBlockedDetail(String name) {
    return 'Cannot enable \"Auto-match danmaku on episode change\" while the \"$name\" server is enabled; disable that server first';
  }

  @override
  String get danmakuMergePickLocal => 'Local file';

  @override
  String get danmakuMergePickCache => 'Cached file';

  @override
  String get danmakuMergeOutputDir => 'Output folder';

  @override
  String danmakuMergeSelectedTitle(int count) {
    return 'Files to merge ($count)';
  }

  @override
  String get danmakuMergeClear => 'Clear';

  @override
  String get danmakuMergeFileStatsLoading => 'Loading...';

  @override
  String get danmakuMergeFileUnreadable => 'Unreadable';

  @override
  String danmakuMergeFileCount(int count) {
    return '$count entries';
  }

  @override
  String danmakuMergeFileLast(String last) {
    return 'Latest danmaku $last';
  }

  @override
  String get danmakuMergePreviewTitle => 'Danmaku preview';

  @override
  String get danmakuMergePreviewLoading => 'Loading danmaku...';

  @override
  String get danmakuMergePreviewEmpty => 'No danmaku to preview';

  @override
  String get danmakuMergePreviewStatCount => 'Total';

  @override
  String get danmakuMergePreviewStatFirst => 'First';

  @override
  String get danmakuMergePreviewStatLast => 'Last';

  @override
  String get danmakuMergePreviewSearchHint => 'Search danmaku';

  @override
  String get danmakuMergePreviewNoMatch => 'No matching danmaku';

  @override
  String get danmakuMergePreviewSortAsc => 'Oldest first';

  @override
  String get danmakuMergePreviewSortDesc => 'Newest first';

  @override
  String get danmakuMergePreviewJumpTime => 'Jump to time';

  @override
  String danmakuMergePreviewFromTime(String time) {
    return 'From $time';
  }

  @override
  String get danmakuMergePreviewClearTime => 'Clear time filter';

  @override
  String get danmakuMergePreviewBackTop => 'Back to top';

  @override
  String get danmakuMergeJumpTimeTitle => 'Jump to time';

  @override
  String get danmakuMergeJumpTimeHour => 'Hour';

  @override
  String get danmakuMergeJumpTimeMinute => 'Minute';

  @override
  String get danmakuMergeJumpTimeSecond => 'Second';

  @override
  String get danmakuMergeJumpTimeInvalid =>
      'Enter a valid hour, minute, and second';

  @override
  String get danmakuMergeJumpTimeNone => 'No danmaku at or after that time';

  @override
  String get danmakuMergeEmpty => 'No danmaku files added yet';

  @override
  String get danmakuMergeNeedTwo => 'Select at least two XML danmaku files';

  @override
  String get danmakuMergeAction => 'Merge and export';

  @override
  String get danmakuMergeGuide => 'View tutorial';

  @override
  String get danmakuMergeGuidePending => 'Tutorial link not configured yet';

  @override
  String get danmakuMergeNameTitle => 'Output file name';

  @override
  String get danmakuMergeNameLabel => 'File name';

  @override
  String get danmakuMergeNameInvalid =>
      'File name cannot be empty or contain path separators';

  @override
  String get danmakuMergeMerging => 'Merging...';

  @override
  String get danmakuMergeRemove => 'Remove';

  @override
  String get danmakuMergeSourceLocal => 'Local file';

  @override
  String get danmakuMergeSourceNetwork => 'Network cache';

  @override
  String get danmakuMergeSourceBilibili => 'Bilibili cache';

  @override
  String get danmakuMergeDoneTitle => 'Merge complete';

  @override
  String danmakuMergeDoneCount(int count) {
    return 'Merged $count danmaku entries';
  }

  @override
  String danmakuMergeFailedWith(String error) {
    return 'Merge failed: $error';
  }

  @override
  String danmakuMergeInvalidFile(String name) {
    return 'Cannot read danmaku file “$name” or it has no usable entries';
  }

  @override
  String get danmakuMergeLocalTitle => 'Select local danmaku';

  @override
  String get danmakuMergeLocalEmpty => 'No XML danmaku files in this folder';

  @override
  String danmakuMergeAddSelected(int count) {
    return 'Add ($count)';
  }

  @override
  String get danmakuMergeCacheTitle => 'Select cached danmaku';

  @override
  String get danmakuMergeCacheLoading => 'Looking for cached danmaku...';

  @override
  String get danmakuMergeCacheEmpty => 'No cached danmaku yet';

  @override
  String get danmakuMergeCacheEmptyHint =>
      'After auto match or a network danmaku search, danmaku will be cached here';

  @override
  String get danmakuSearchNoResult =>
      'No matching anime found; try other keywords';

  @override
  String danmakuSearchFailed(String errors) {
    return 'Search failed: $errors';
  }

  @override
  String get danmakuOffsetNone => 'No offset';

  @override
  String danmakuOffsetDelay(String time) {
    return 'Delayed $time';
  }

  @override
  String danmakuOffsetAdvance(String time) {
    return 'Advanced $time';
  }

  @override
  String get playerAudioFallbackNoTrack =>
      'The current audio track cannot be played and there is no other track to switch to';

  @override
  String playerAudioFallbackSwitched(String name) {
    return 'The current audio track cannot be played; switched to \"$name\" automatically';
  }

  @override
  String playerPlaybackFailed(String error) {
    return 'Playback failed: $error';
  }

  @override
  String get playerAudioEffectsUnsupported =>
      'Some audio effects aren\'t supported by the playback core and were skipped';

  @override
  String playerDiagnosticsDuration(String minutes, String seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String playerDiagnosticsAvsyncAudioAhead(String value) {
    return '$value audio ahead';
  }

  @override
  String playerDiagnosticsAvsyncVideoAhead(String value) {
    return '$value video ahead';
  }

  @override
  String playerDiagnosticsWarnDroppedFrames(int dropped) {
    return 'Dropped $dropped frames: rendering cannot keep up; try a lower super-resolution level or switch to hardware decoding';
  }

  @override
  String get playerDiagnosticsWarnSoftwareDecode =>
      'Currently using software decoding (CPU): high bitrate or high resolution may cause dropped frames and heat';

  @override
  String playerDiagnosticsWarnAvsync(String value) {
    return 'Audio and video are out of sync: $value';
  }

  @override
  String get cacheCategoryListThumbs => 'Video list cover thumbnails';

  @override
  String get cacheCategoryNetworkDanmaku => 'Online danmaku cache';

  @override
  String get cacheCategoryBiliCovers => 'Bilibili cover cache';

  @override
  String get cacheCategoryOther => 'Other caches';

  @override
  String get updateNoNotes => 'No release notes available';

  @override
  String get buildInfoNoRevision =>
      'This build has no commit hash injected (build it with the script in tools/)';

  @override
  String buildInfoCopied(String revision) {
    return 'Copied $revision';
  }

  @override
  String buildInfoCopiedDirty(String revision) {
    return 'Copied $revision (uncommitted changes in the working tree)';
  }

  @override
  String get castDeviceOffline => 'The device is offline';

  @override
  String get castNoLanIpv4 => 'No LAN IPv4 address was found';

  @override
  String get castFileMissing => 'The file does not exist';

  @override
  String get dolbyVisionHintTitle => 'Dolby Vision video';

  @override
  String get dolbyVisionHintBody =>
      'This video is encoded in Dolby Vision.\nIf the picture looks green or purple, enable GPU-next rendering and switch to software decoding in \"Playback settings → Decoding\".\nIf that does not help, this device may not support Dolby Vision playback.';

  @override
  String playerNetworkDanmakuLoadedManual(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime · $episode ($server)';
  }

  @override
  String playerNetworkDanmakuLoadedAuto(
    String anime,
    String episode,
    String server,
  ) {
    return '$anime $episode ($server)';
  }

  @override
  String get playerDanmakuLocateNoEpisode =>
      'Could not detect an episode number from the file name; use the input above to jump';

  @override
  String playerDanmakuLocateEpisodeMissing(String number) {
    return 'Episode $number was not found; use the input above to jump';
  }

  @override
  String get legalAgreeCheckbox =>
      'I have read and agree to the privacy policy above';

  @override
  String get legalDisagreeExit => 'Disagree and exit';

  @override
  String legalAgreeWithCountdown(String seconds) {
    return 'Agree and continue (${seconds}s)';
  }

  @override
  String get legalAgreeContinue => 'Agree and continue';

  @override
  String get commonListSeparator => ', ';

  @override
  String commonLabelWithColon(String label) {
    return '$label: ';
  }

  @override
  String mediaInfoStreamsGroupTitle(String title) {
    return '[$title]';
  }

  @override
  String get settingsFontPreviewSample => '0123456789 ,.!?;:\"()[]...·';

  @override
  String folderActionDestWithTarget(String dest, String target) {
    return '$dest: $target';
  }

  @override
  String fileOpItemIssue(String name, String reason) {
    return '\"$name\": $reason';
  }

  @override
  String fileOpItemFailed(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get commonColorCyan => 'Cyan';

  @override
  String get commonColorGreen => 'Green';

  @override
  String get commonColorYellow => 'Yellow';

  @override
  String get commonDefault => 'Default';

  @override
  String commonDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String commonDeleteConfirmIrreversible(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String get mediaInfoSampleRates => 'Sample rates';

  @override
  String get commonLanguage => 'Language';

  @override
  String get downloadManagerTitle => 'Download manager';

  @override
  String get biliVideoDownloadTitle => 'Video download';

  @override
  String get biliDanmakuDownloadTitle => 'Danmaku download';

  @override
  String get biliSubtitleDownloadTitle => 'Subtitle download';

  @override
  String get commonQuality => 'Quality';

  @override
  String playerDelaySeconds(String value) {
    return '$value s';
  }
}
