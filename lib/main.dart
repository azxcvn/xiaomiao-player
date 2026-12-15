import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:media_kit/media_kit.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_font_mode.dart';
import 'package:moumou/pages/home/home_page.dart';
import 'package:moumou/pages/player/player_page.dart';
import 'package:moumou/pages/settings/settings_page.dart';
import 'package:moumou/services/app_font_settings.dart';
import 'package:moumou/services/app_locale_settings.dart';
import 'package:moumou/services/bilibili/bili_account.dart';
import 'package:moumou/services/bookmark_service.dart';
import 'package:moumou/services/crash_log_service.dart';
import 'package:moumou/services/danmaku_server_settings.dart';
import 'package:moumou/services/danmaku_settings.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/dolby_vision_settings.dart';
import 'package:moumou/services/download/download_manager.dart';
import 'package:moumou/services/equalizer_settings.dart';
import 'package:moumou/services/chapter_skip_settings.dart';
import 'package:moumou/services/intro_outro_settings.dart';
import 'package:moumou/services/media_scan_settings.dart';
import 'package:moumou/services/network/network_connection_settings.dart';
import 'package:moumou/services/playback_history_service.dart';
import 'package:moumou/services/frame_gen_settings.dart';
import 'package:moumou/services/playback_progress_service.dart';
import 'package:moumou/services/pinned_folders_settings.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/services/privacy_policy_settings.dart';
import 'package:moumou/services/subtitle_settings.dart';
import 'package:moumou/services/super_resolution_service.dart';
import 'package:moumou/services/update/update_service.dart';
import 'package:moumou/services/update/update_settings.dart';
import 'package:moumou/services/view_settings.dart';
import 'package:moumou/services/wallpaper_settings.dart';
import 'package:moumou/theme/app_theme.dart';
import 'package:moumou/theme/theme_controller.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/utils/url_media.dart';
import 'package:moumou/services/vault/vault_service.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/widgets/app_frame.dart';
import 'package:moumou/widgets/capsule_nav_bar.dart';
import 'package:moumou/widgets/language_picker_dialog.dart';
import 'package:moumou/widgets/main_scaffold.dart';
import 'package:moumou/widgets/privacy_policy_dialog.dart';
import 'package:moumou/widgets/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 崩溃缓存机制：Dart 侧未捕获异常也写入崩溃日志目录（原生 CrashHandler
  // 负责 Java/Kotlin 崩溃；两者同目录，错误日志页统一查看/导出/复制）
  MediaKit.ensureInitialized();
  // 底部导航使用的 Material Symbols（Apache-2.0）：许可页登记
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'assets/icons/LICENSE-Material-Symbols.txt',
    );
    yield LicenseEntryWithLineBreaks(['Material Symbols'], license);
  });
  // FlutterError（框架层）异常也写日志 —— 必须先于 runApp 挂钩子
  final oldError = FlutterError.onError;
  FlutterError.onError = (details) {
    // 先**同步**打一行到控制台（logcat）：写崩溃文件走平台通道，一旦主线程被
    // 死循环/长布局占住，通道就没人处理，异常正文会整个丢掉——排查壁纸卡死时就
    // 是这个下场（文件里什么都没有，只能回头从 VM service 抠）
    debugPrint(
      '━━━ Flutter 异常 ${DateTime.now()} ━━━\n'
      '${details.exception}\n${details.stack ?? ''}\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━',
    );
    oldError?.call(details);
    CrashLogService.appendDartLog(
      '━━━ Flutter 异常 ${DateTime.now()} ━━━\n'
      '${details.exception}\n${details.stack ?? ''}\n'
      '━━━━━━━━━━━━━━━━━━━━━━━━',
    );
  };
  // 自定义字体必须在 runApp 前注册进引擎（loadFontFromList 只对当前进程有效，
  // 首次渲染该 family 前未注册会回落默认字体）。App 全局字体 + 弹幕自定义字体
  // 各注册一次（见 §4.12）。
  await AppFontSettings.instance.ensureLoaded();
  await AppFontSettings.instance.registerCurrentFont();
  await DanmakuSettings.instance.ensureLoaded();
  await _registerDanmakuFont();
  // 隐私政策同意状态：runApp 前加载，确保首帧即可读到正确状态
  // （首次启动未同意 → 启动门禁弹隐私弹窗）。
  await PrivacyPolicySettings.instance.ensureLoaded();
  // 界面语言偏好：runApp 前加载，确保首帧即按用户所选语言渲染
  // （键 app_locale，缺省/非法值一律回落简体中文）。
  await AppLocaleSettings.instance.ensureLoaded();
  // 更新设置：runApp 前加载，确保自动检查更新读正确开关/忽略版本状态。
  await UpdateSettings.instance.ensureLoaded();
  // 解码设置：必须 runApp 前 await —— 播放页 `initState` 是**同步**的，会用
  // `gpuNext` 决定 `VideoControllerConfiguration.vo`（gpu-next / gpu），没有
  // 机会 await。原先只在 `_MoumouAppState.initState` 里发起（异步、无人 await），
  // 于是「冷启动立刻播视频」时可能读到默认 false → 用户开了 GPU-next 却不生效
  // （同一竞态也会影响 open 前的渲染属性注入）。
  await DecodeSettings.instance.ensureLoaded();
  // 系统「自动旋转」开关：播放页进入时要**同步**决定初始方向（「跟随手机
  // 方向」），等一次通道往返就会先闪一帧错误方向，所以在这里先读一次填缓存
  // （进播放页时还会再刷新一次纠正：通知栏快捷开关改它不触发生命周期回调）。
  // 读不到时静默保留默认值（按跟随处理）。
  await DeviceServices.refreshAutoRotate();
  // Zone 层兜底：异步未捕获异常也写日志
  runZonedGuarded(
    () => runApp(const MoumouApp()),
    (error, stack) {
      CrashLogService.appendDartLog(
        '━━━ Zone 异常 ${DateTime.now()} ━━━\n$error\n$stack\n━━━━━━━━━━━━━━━━━━━━━━━━',
      );
    },
  );
}

/// 冷启动注册弹幕「自定义」字体（仅 custom 模式且已选字体时）。
Future<void> _registerDanmakuFont() async {
  final s = DanmakuSettings.instance;
  if (s.fontMode == DanmakuFontMode.custom &&
      s.customFontFamily != null &&
      s.customFontFile != null) {
    await AppFontSettings.registerFontFile(
      s.customFontFamily!,
      s.customFontFile!,
    );
  }
}

class MoumouApp extends StatefulWidget {
  const MoumouApp({super.key});

  @override
  State<MoumouApp> createState() => _MoumouAppState();
}

class _MoumouAppState extends State<MoumouApp> {
  final ThemeController _themeController = ThemeController();
  final ViewSettings _viewSettings = ViewSettings();

  /// 根 Navigator key：外部打开视频（系统「打开方式」）从 App 顶层 push
  /// 播放页用（widgets/ 层不 import pages/，故挂在这里，见 §3 分层）
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  // ── 主题构建缓存（P2-39）─────────────────────────────────────────
  // `AppTheme.light/dark/amoled` 每次都跑一遍 `flex_seed_scheme` 的 HCT 色板派生；
  // 这个 build 会被**任何**主题/字体监听者触发（拖字号滑杆时每帧一次）——不缓存就是
  // 每帧重算 2~3 套完整 ThemeData。这里按「输入判等」缓存：输入没变直接复用上次结果。
  // 缓存字段挂在 State 上而非包成服务：它只服务于这一个 build，无需全局可见（§4.1）。
  bool _hasThemeCache = false;
  ThemeData? _cachedLight;
  ThemeData? _cachedDark;
  Color? _cacheSeed;
  AppThemeMode? _cacheMode;
  FlexSchemeVariant? _cacheVariant;
  String? _cacheFontFamily;
  FontWeight? _cacheFontWeight;

  /// 上次构建 ThemeData 时的「壁纸是否生效」。
  ///
  /// 只有这个**布尔**进缓存键：壁纸生效时页面底色要透明（见 `AppTheme`）。
  /// 缩放/位移/模糊/透明度这些滑杆数值**绝不能**进这里——它们每拖一帧都变，
  /// 会把 ThemeData 重建拉到每帧一次（P2-39 缓存的意义就没了）；那些数值只
  /// 影响 `WallpaperLayer`，由 AppFrame 侧监听 [WallpaperSettings] 重绘。
  bool _cacheWallpaperActive = false;

  /// 缓存键是否仍然有效（任一输入变化 → 需要重建 ThemeData）
  bool _themeInputsChanged(
    Color seed,
    AppThemeMode mode,
    FlexSchemeVariant variant,
    String? fontFamily,
    FontWeight? fontWeight,
    bool wallpaperActive,
  ) =>
      !_hasThemeCache ||
      _cacheSeed != seed ||
      _cacheMode != mode ||
      _cacheVariant != variant ||
      _cacheFontFamily != fontFamily ||
      _cacheFontWeight != fontWeight ||
      _cacheWallpaperActive != wallpaperActive;

  @override
  void initState() {
    super.initState();
    // 用 ensureLoaded 而非 load：外观页的 setMode/setSeedColor/setVariant/
    // setCustomColor/setDynamicColor 首行也 await ensureLoaded，与这里共享同一
    // load Future，防止「启动读盘未完成、用户刚选的主题/风格被 load 写回覆盖」
    // （§4.1/§7 的设置加载纪律；调色板风格迁移门控要求读到的启动期值可信）
    _themeController.ensureLoaded();
    // 自定义壁纸：与主题同源（壁纸生效时主题底色要透明），也用 ensureLoaded
    // 共享同一 load Future，避免「启动读盘未完成就渲染/切主题」
    WallpaperSettings.instance.ensureLoaded();
    // 用 ensureLoaded 而非 load：setter 侧的 ensureLoaded 与这里共享同一
    // load Future，防止「启动读盘未完成、用户已改排序/字段/视图模式被覆盖」
    // （P1-31，§4.1/§7 的设置加载纪律）
    _viewSettings.ensureLoaded();
    // 外部打开视频（注册为系统播放器，工作.md）：
    // - 热启动（onNewIntent）：原生推送 onExternalVideo → 取走并播放；
    // - 冷启动（onCreate intent 暂存原生侧）：首帧后取走并播放。
    DeviceServices.onExternalVideo = _consumePendingExternalVideo;
    // 首帧门禁：先确认隐私政策（未同意弹隐私弹窗），再消费冷启动外部视频。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onFirstFrame();
    });
    // 用 ensureLoaded 而非 load：播放页恢复进度时也用 ensureLoaded，
    // 两者共享同一 load Future，防止「main 的 load 未完成、播放页已读
    // 空缓存」的竞态（用户反馈：重启后恢复不了进度的根因）
    PlaybackProgressService.instance.ensureLoaded();
    // 用户书签：同样懒加载；播放页与书签面板读取前共享同一 load Future
    BookmarkService.instance.ensureLoaded();
    // 用 ensureLoaded 而非 load：setter 侧的 ensureLoaded 与这里共享同一
    // load Future，防止「启动加载未完成、用户已改设置被 load 覆盖」的竞态
    // （risk_audit #9）
    PlayerControlsSettings.instance.ensureLoaded();
    // 片头片尾设置：同 ensureLoaded 模式（面板 setter 与这里共享同一
    // load Future，防竞态）
    IntroOutroSettings.instance.ensureLoaded();
    // 章节跳段设置（工作.md 章节跳段）：同 ensureLoaded 模式，ChapterTracker
    // 构造时订阅、load/位置流读取（防竞态）
    ChapterSkipSettings.instance.ensureLoaded();
    // 字幕设置（工作.md 阶段1 第 3 点）：同 ensureLoaded 模式（面板 setter
    // 与这里共享同一 load Future，防竞态）
    SubtitleSettings.instance.ensureLoaded();
    // 媒体扫描设置：同 ensureLoaded 模式
    MediaScanSettings.instance.ensureLoaded();
    // 超分：同 ensureLoaded 模式（面板 setter 与这里共享同一 load Future，
    // 防止「启动 `load()` 的成员写回把用户刚选的档位覆盖」，P1-30）
    SuperResolutionService.instance.ensureLoaded();
    // 帧生成：同 ensureLoaded 模式（播放页 open 后要按「记忆」恢复开关状态，
    // 读盘未完成就判断会误判成关闭）
    FrameGenSettings.instance.ensureLoaded();
    // 解码设置（硬解/软解档位 + GPU-next/Vulkan）：`main()` 已在 runApp 前
    // **await** 加载完成，这里补 ensureLoaded 防测试/热重载路径竞态
    DecodeSettings.instance.ensureLoaded();
    // 音频均衡器设置（工作.md 均衡器功能）：同 ensureLoaded 模式，
    // AudioController 构造时订阅、applyAudioOptions 读取（防竞态）
    EqualizerSettings.instance.ensureLoaded();
    // 弹幕设置（阶段2）：同 ensureLoaded 模式，DanmakuController 构造时
    // 订阅并读取（面板 setter 与这里共享同一 load Future，防竞态）
    DanmakuSettings.instance.ensureLoaded();
    // 弹幕服务器设置（阶段3 网络弹幕）：同 ensureLoaded 模式，切集自动匹配
    // 与网络搜索读取服务器列表/开关（setter 与这里共享同一 load Future）
    DanmakuServerSettings.instance.ensureLoaded();
    // 网络存储账户（阶段4 网络存储）：同 ensureLoaded 模式，账户列表页
    // ListenableBuilder 订阅、账户增删改用 setter 与这里共享同一 load Future
    NetworkConnectionSettings.instance.ensureLoaded();
    // 播放历史（工作.md：播放历史记录功能）：同 ensureLoaded 模式；
    // 首页速拨「最近播放」与「历史记录」页读取
    PlaybackHistoryService.instance.ensureLoaded();
    // App 全局字体设置（工作.md 第 3 点）：同 ensureLoaded 模式；main() 已在
    // runApp 前 await 注册，这里补 ensureLoaded 防测试/热重载路径竞态
    AppFontSettings.instance.ensureLoaded();
    // 哔哩哔哩账号（工作.md 阶段一）：启动读凭证 + nav 自检（含 buvid 预取），
    // 异步执行不阻塞首帧；「我的」页监听其 ChangeNotifier 实时刷新登录态
    BiliAccount.instance.ensureLoaded();
    // 下载管理器（工作.md 第 2 点）：启动恢复持久化的下载记录，下载管理页
    // 不再「重启即清空」。
    DownloadManager.instance.ensureLoaded();
    // 隐私政策同意状态：main() 已在 runApp 前 await 加载，这里补 ensureLoaded
    // 防测试/热重载路径竞态（与其他设置服务同模式）。
    PrivacyPolicySettings.instance.ensureLoaded();
    // 界面语言偏好：main() 已在 runApp 前 await 加载，这里补 ensureLoaded
    // 防测试/热重载路径竞态（与其他设置服务同模式）。
    AppLocaleSettings.instance.ensureLoaded();
    // 更新设置：main() 已在 runApp 前 await 加载，这里补 ensureLoaded 防竞态。
    UpdateSettings.instance.ensureLoaded();
    // 杜比视界偏色提示设置（工作.md 迁移功能）：播放页检测杜比视界弹出
    // 引导前读取「不再提示」状态（setter 与这里共享同一 load Future）
    DolbyVisionSettings.instance.ensureLoaded();
    // 固定文件夹（工作.md：App 内文件管理）：首页/目录页排序前需读到固定集合，
    // 同 ensureLoaded 模式（点图钉与这里共享同一 load Future，防竞态）
    PinnedFoldersSettings.instance.ensureLoaded();
    // 安全文件夹：门禁设置 + 清单。清单要提前加载，否则播放历史里的
    // 「这条路径是否属于保险箱」判断会漏（见 utils/playback_history.dart）
    VaultSettings.instance.ensureLoaded();
    VaultService.instance.ensureLoaded();
  }

  @override
  void dispose() {
    DeviceServices.onExternalVideo = null;
    _themeController.dispose();
    _viewSettings.dispose();
    super.dispose();
  }

  // ── 外部打开视频（系统「打开方式」→ 本项目播放，工作.md）──

  /// 首帧门禁：先确认隐私政策，再安排自动检查更新，最后消费冷启动外部视频。
  Future<void> _onFirstFrame() async {
    final ok = await _ensurePrivacyAccepted();
    if (!ok) return; // 用户未同意 → 已退出应用
    _scheduleAutoUpdateCheck();
    await _consumePendingExternalVideo();
  }

  /// 启动 2 秒后自动检查更新（仅开关开启且未忽略该版本时弹窗）。
  void _scheduleAutoUpdateCheck() {
    Future.delayed(const Duration(seconds: 2), _autoCheckUpdate);
  }

  Future<void> _autoCheckUpdate() async {
    final settings = UpdateSettings.instance;
    if (!settings.autoUpdateEnabled) return;
    try {
      final info = await UpdateService.checkForUpdate();
      if (info == null) return;
      if (settings.isVersionIgnored(info.version)) return;
      final context = _navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await showUpdateDialog(context, info: info, settings: settings);
    } catch (_) {
      return; // 自动检查失败静默
    }
  }

  /// 确保隐私政策已同意；未同意时弹隐私弹窗（10 秒倒计时 + 勾选同意）。
  /// 返回 true 表示可继续进入应用，false 表示用户选择退出。
  Future<bool> _ensurePrivacyAccepted() async {
    if (PrivacyPolicySettings.instance.accepted) return true;
    final context = _navigatorKey.currentContext;
    if (context == null || !context.mounted) return false;
    final agreed = await showPrivacyPolicyDialog(context);
    if (agreed == true) {
      await PrivacyPolicySettings.instance.accept();
      // 首启语言选择：只有「这一次刚同意隐私政策」的**全新安装**才会走到这里。
      // 已同意过的老用户在上面就 return true 了，不进本分支 → 不弹语言窗、
      // 保持简体中文（用户已拍板，见 02-实施方案.md §1.7 A）。
      if (context.mounted) {
        await showLanguagePickerDialog(context);
      }
      return true;
    }
    // 取消：退出应用（Android 上结束当前 Activity）
    SystemNavigator.pop();
    return false;
  }

  /// 取走原生侧暂存的外部视频并播放（冷启动 + onNewIntent 推送共用入口）
  Future<void> _consumePendingExternalVideo() async {
    // 隐私政策未同意前不处理外部打开（防播放页盖过隐私门禁弹窗）
    if (!PrivacyPolicySettings.instance.accepted) return;
    final pending = await DeviceServices.takeExternalVideo();
    if (pending == null) return;
    final uri = pending['uri'] ?? '';
    if (uri.isEmpty) return;
    await _playExternalVideo(uri, fallbackTitle: pending['title'] ?? '');
  }

  Future<void> _playExternalVideo(
    String uri, {
    String fallbackTitle = '',
  }) async {
    // 解析为可播放路径（content:// 真实路径或缓存拷贝 / file:// / 流媒体直链）
    final resolved = await DeviceServices.resolveVideoUri(uri);
    if (resolved == null) {
      final context = _navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).mainVideoOpenFailed,
              ),
            ),
          );
      }
      return;
    }
    // 标题：原生解析的文件名优先；直链由 URL 提取；兜底路径最后一段
    var title = resolved.title;
    if (title.isEmpty) {
      title = isOnlineMedia(resolved.path)
          ? mediaTitleFromUrl(resolved.path)
          : resolved.path.split('/').where((s) => s.isNotEmpty).lastOrNull ??
              resolved.path;
    }
    if (title.isEmpty) title = fallbackTitle;
    if (!mounted) return;
    _navigatorKey.currentState?.push(
      playerPageRoute(PlayerPage(path: resolved.path, title: title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _themeController,
        AppFontSettings.instance,
        WallpaperSettings.instance,
        // 语言切换要立即生效：setLocale 的 notifyListeners 触发本 build，
        // MaterialApp.locale 随之更新（无需重启）
        AppLocaleSettings.instance,
      ]),
      builder: (context, _) {
        final seed = _themeController.seedColor;
        final mode = _themeController.mode;
        final variant = _themeController.variant;
        final fontFamily = AppFontSettings.instance.effectiveFamily;
        final fontWeight = AppFontSettings.instance.effectiveFontWeight;
        final wallpaperActive = WallpaperSettings.instance.active;

        // P2-39：输入未变则复用上次构建的 ThemeData（拖字号滑杆这类高频
        // rebuild 不再每帧重跑 flex_seed_scheme 的 HCT 派生）
        if (_themeInputsChanged(
          seed,
          mode,
          variant,
          fontFamily,
          fontWeight,
          wallpaperActive,
        )) {
          _cachedLight = AppTheme.light(
            seed,
            variant,
            fontFamily: fontFamily,
            fontWeight: fontWeight,
            wallpaperActive: wallpaperActive,
          );
          // AMOLED 模式下深色主题换成纯黑版本
          _cachedDark = mode == AppThemeMode.amoled
              ? AppTheme.amoled(
                  seed,
                  variant,
                  fontFamily: fontFamily,
                  fontWeight: fontWeight,
                  wallpaperActive: wallpaperActive,
                )
              : AppTheme.dark(
                  seed,
                  variant,
                  fontFamily: fontFamily,
                  fontWeight: fontWeight,
                  wallpaperActive: wallpaperActive,
                );
          _cacheSeed = seed;
          _cacheMode = mode;
          _cacheVariant = variant;
          _cacheFontFamily = fontFamily;
          _cacheFontWeight = fontWeight;
          _cacheWallpaperActive = wallpaperActive;
          _hasThemeCache = true;
        }
        final light = _cachedLight!;
        final dark = _cachedDark!;
        final themeMode = switch (mode) {
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
          AppThemeMode.amoled => ThemeMode.dark,
          AppThemeMode.system => ThemeMode.system,
        };

        return MaterialApp(
          // 应用名跟随语言（zh=小喵Player / en=Meow Player）
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // 非空 Locale，默认简体中文（不提供「跟随系统」）
          locale: AppLocaleSettings.instance.locale,
          debugShowCheckedModeBanner: false,
          theme: light,
          darkTheme: dark,
          themeMode: themeMode,
          // 根 Navigator key：外部打开视频从 App 顶层 push 播放页（见 initState）
          navigatorKey: _navigatorKey,
          // 全局框架：安全区 + 播放页全屏（详见 AppFrame）；
          // App 自定义字体启用时叠加整体字号缩放（仅 Flutter Text）
          builder: (context, child) {
            final scale = AppFontSettings.instance.effectiveTextScale;
            if ((scale - 1.0).abs() < 0.0001) {
              return AppFrame(child: child!);
            }
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: AppFrame(child: child!),
            );
          },
          // 路由观察者：AppFrame 据此检测播放页，切换全屏行为
          navigatorObservers: [AppFrameObserver.instance],
          // ⚠️ 导航文案必须用 **MaterialApp 之下**的 context 取：
          // `Localizations` 是 MaterialApp 建在自己内部的，用外层（本 builder 的）
          // context 调 `AppLocalizations.of()` 会拿到 null、它的 `!` 直接抛
          // "Null check operator used on a null value"（启动即崩，analyze 查不出）。
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return MainScaffold(
                items: [
                  CapsuleNavItem(
                    iconAsset: 'assets/icons/material_home_rounded_filled.svg',
                    label: l10n.navHome,
                    page: HomePage(viewSettings: _viewSettings),
                  ),
                  CapsuleNavItem(
                    // 「我的」页：账号 + 设置（对齐手机系统设置的信息架构），
                    // 图标用 Material Symbols Rounded Filled 的 person 占位
                    // （登录后可换成用户头像）
                    iconAsset: 'assets/icons/material_person_rounded_filled.svg',
                    label: l10n.navMine,
                    page: SettingsPage(controller: _themeController),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
