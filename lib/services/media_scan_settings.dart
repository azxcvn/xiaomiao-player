import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 文件夹黑白名单过滤模式
enum FolderFilterMode {
  /// 全部扫描：不限制文件夹
  none,

  /// 黑名单模式：排除指定文件夹及其子目录
  blacklist,

  /// 白名单模式：仅扫描指定文件夹及其子目录
  whitelist;

  static FolderFilterMode byName(String? name) {
    return FolderFilterMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => FolderFilterMode.none,
    );
  }
}

/// 媒体扫描与过滤设置（单例模式，ChangeNotifier + SharedPreferences 持久化）
///
/// 包含：
/// 1. 扫描包含 `.nomedia` 的文件夹（默认关闭，跳过 .nomedia 目录）；
/// 2. 扫描以 `.` 开头的隐藏文件夹（默认关闭，跳过 .开头 隐藏项）；
/// 3. 过滤短视频 / 小文件（低于阈值的视频不进媒体库，0 表示不限）；
/// 4. 文件夹黑白名单过滤（全部扫描 / 黑名单模式 / 白名单模式）；
/// 5. 黑名单 / 白名单文件夹路径列表维护。
class MediaScanSettings extends ChangeNotifier {
  static MediaScanSettings? _instance;
  static MediaScanSettings get instance =>
      _instance ??= MediaScanSettings._();

  /// 仅用于扫描全部视频的静态无过滤实例（与持久化黑白名单隔离，P2-26）
  static final MediaScanSettings unfiltered = _UnfilteredMediaScanSettings();

  MediaScanSettings._();

  static const _keyScanNoMedia = 'media_scan_no_media';
  static const _keyScanHiddenFolders = 'media_scan_hidden_folders';
  static const _keyFilterMode = 'media_scan_filter_mode';
  static const _keyBlacklist = 'media_scan_blacklist_folders';
  static const _keyWhitelist = 'media_scan_whitelist_folders';
  static const _keyMinVideoDuration = 'media_scan_min_video_duration_seconds';
  static const _keyMinFileSize = 'media_scan_min_file_size_bytes';

  bool _scanNoMedia = false;
  bool _scanHiddenFolders = false;
  FolderFilterMode _filterMode = FolderFilterMode.none;
  List<String> _blacklistFolders = [];
  List<String> _whitelistFolders = [];
  int _minVideoDurationSeconds = 0;
  int _minFileSizeBytes = 0;

  Future<void>? _loadFuture;

  bool get scanNoMedia => _scanNoMedia;
  bool get scanHiddenFolders => _scanHiddenFolders;
  FolderFilterMode get filterMode => _filterMode;
  List<String> get blacklistFolders => List.unmodifiable(_blacklistFolders);
  List<String> get whitelistFolders => List.unmodifiable(_whitelistFolders);

  /// 过滤短视频：低于该秒数的视频不显示（0 = 不限）
  int get minVideoDurationSeconds => _minVideoDurationSeconds;

  /// 过滤小文件：小于该字节数的文件不显示（0 = 不限）
  int get minFileSizeBytes => _minFileSizeBytes;

  /// 确保已从 SharedPreferences 完成加载
  Future<void> ensureLoaded() => _loadFuture ??= load();

  /// 从持久化加载所有设置
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _scanNoMedia = prefs.getBool(_keyScanNoMedia) ?? false;
    _scanHiddenFolders = prefs.getBool(_keyScanHiddenFolders) ?? false;
    _filterMode = FolderFilterMode.byName(prefs.getString(_keyFilterMode));
    _blacklistFolders = prefs.getStringList(_keyBlacklist) ?? [];
    _whitelistFolders = prefs.getStringList(_keyWhitelist) ?? [];
    final minDuration = prefs.getInt(_keyMinVideoDuration) ?? 0;
    _minVideoDurationSeconds = minDuration < 0 ? 0 : minDuration;
    final minSize = prefs.getInt(_keyMinFileSize) ?? 0;
    _minFileSizeBytes = minSize < 0 ? 0 : minSize;
    notifyListeners();
  }

  /// 切换「扫描包含 .nomedia 的文件夹」
  Future<void> setScanNoMedia(bool value) async {
    await ensureLoaded();
    if (_scanNoMedia == value) return;
    _scanNoMedia = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyScanNoMedia, value);
  }

  /// 切换「扫描以 . 开头的隐藏文件夹」
  Future<void> setScanHiddenFolders(bool value) async {
    await ensureLoaded();
    if (_scanHiddenFolders == value) return;
    _scanHiddenFolders = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyScanHiddenFolders, value);
  }

  /// 切换黑白名单过滤模式
  Future<void> setFilterMode(FolderFilterMode mode) async {
    await ensureLoaded();
    if (_filterMode == mode) return;
    _filterMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFilterMode, mode.name);
  }

  /// 设置过滤短视频的时长阈值（秒，0 = 不限）
  Future<void> setMinVideoDurationSeconds(int seconds) async {
    await ensureLoaded();
    final value = seconds < 0 ? 0 : seconds;
    if (_minVideoDurationSeconds == value) return;
    _minVideoDurationSeconds = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyMinVideoDuration, value);
  }

  /// 设置过滤小文件的大小阈值（字节，0 = 不限）
  Future<void> setMinFileSizeBytes(int bytes) async {
    await ensureLoaded();
    final value = bytes < 0 ? 0 : bytes;
    if (_minFileSizeBytes == value) return;
    _minFileSizeBytes = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyMinFileSize, value);
  }

  /// 添加一个黑名单文件夹
  Future<void> addBlacklistFolder(String folderPath) async {
    final norm = _normalizePath(folderPath);
    if (norm.isEmpty) return;
    await ensureLoaded();
    if (!_blacklistFolders.contains(norm)) {
      _blacklistFolders = [..._blacklistFolders, norm];
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyBlacklist, _blacklistFolders);
    }
  }

  /// 移除一个黑名单文件夹
  Future<void> removeBlacklistFolder(String folderPath) async {
    final norm = _normalizePath(folderPath);
    await ensureLoaded();
    if (_blacklistFolders.contains(norm)) {
      _blacklistFolders =
          _blacklistFolders.where((p) => p != norm).toList();
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyBlacklist, _blacklistFolders);
    }
  }

  /// 添加一个白名单文件夹
  Future<void> addWhitelistFolder(String folderPath) async {
    final norm = _normalizePath(folderPath);
    if (norm.isEmpty) return;
    await ensureLoaded();
    if (!_whitelistFolders.contains(norm)) {
      _whitelistFolders = [..._whitelistFolders, norm];
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyWhitelist, _whitelistFolders);
    }
  }

  /// 移除一个白名单文件夹
  Future<void> removeWhitelistFolder(String folderPath) async {
    final norm = _normalizePath(folderPath);
    await ensureLoaded();
    if (_whitelistFolders.contains(norm)) {
      _whitelistFolders =
          _whitelistFolders.where((p) => p != norm).toList();
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyWhitelist, _whitelistFolders);
    }
  }

  /// 判定某个视频或文件夹路径是否符合当前的黑白名单过滤规则
  ///
  /// - `FolderFilterMode.none`：全部允许通过；
  /// - `FolderFilterMode.blacklist`：只要命中黑名单文件夹（或其子路径），返回 false；
  /// - `FolderFilterMode.whitelist`：仅命中白名单文件夹（或其子路径）时返回 true，未配置白名单时默认放行。
  bool isPathAllowed(String path) {
    if (path.isEmpty) return true;
    final norm = _normalizePath(path);

    switch (_filterMode) {
      case FolderFilterMode.none:
        return true;

      case FolderFilterMode.blacklist:
        for (final b in _blacklistFolders) {
          if (_isSubPathOrSame(norm, b)) {
            return false;
          }
        }
        return true;

      case FolderFilterMode.whitelist:
        if (_whitelistFolders.isEmpty) return true;
        for (final w in _whitelistFolders) {
          if (_isSubPathOrSame(norm, w)) {
            return true;
          }
        }
        return false;
    }
  }

  /// 视频是否通过时长 / 大小过滤。
  ///
  /// 阈值 0 表示不限；时长或大小未知（<= 0）的条目保留，避免因为还没解析出
  /// 元数据就把视频误过滤掉。
  bool isVideoAllowed({required int durationMs, required int size}) {
    final minDuration = minVideoDurationSeconds;
    if (minDuration > 0 && durationMs > 0 && durationMs < minDuration * 1000) {
      return false;
    }
    final minSize = minFileSizeBytes;
    if (minSize > 0 && size > 0 && size < minSize) {
      return false;
    }
    return true;
  }

  /// 判断 targetPath 是否等于 parentPath 或为 parentPath 的子级
  static bool _isSubPathOrSame(String targetPath, String parentPath) {
    final t = _normalizePath(targetPath);
    final p = _normalizePath(parentPath);
    if (t == p) return true;
    return t.startsWith('$p/');
  }

  /// 归一化路径：转为小写、折叠多余斜杠、去掉尾部斜杠
  static String _normalizePath(String? path) {
    if (path == null) return '';
    var raw = path.trim().replaceAll('\\', '/');
    raw = raw.replaceAll(RegExp(r'/+'), '/');
    if (raw.length > 1 && raw.endsWith('/')) {
      raw = raw.substring(0, raw.length - 1);
    }
    return raw;
  }

  /// 测试用：重置所有状态
  @visibleForTesting
  void reset() {
    _loadFuture = null;
    _scanNoMedia = false;
    _scanHiddenFolders = false;
    _filterMode = FolderFilterMode.none;
    _blacklistFolders = [];
    _whitelistFolders = [];
    _minVideoDurationSeconds = 0;
    _minFileSizeBytes = 0;
    notifyListeners();
  }
}

/// 静态无过滤扫描特化实现（P2-26）：
/// - 过滤模式恒为 none
/// - 黑白名单恒为空
/// - 路径判定恒为允许
/// - load() 仅加载 .nomedia 与隐藏文件夹开关，绝不从磁盘加载黑白名单与过滤模式
class _UnfilteredMediaScanSettings extends MediaScanSettings {
  _UnfilteredMediaScanSettings() : super._();

  @override
  FolderFilterMode get filterMode => FolderFilterMode.none;

  @override
  List<String> get blacklistFolders => const [];

  @override
  List<String> get whitelistFolders => const [];

  @override
  bool isPathAllowed(String path) => true;

  @override
  int get minVideoDurationSeconds => 0;

  @override
  int get minFileSizeBytes => 0;

  @override
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _scanNoMedia = prefs.getBool(MediaScanSettings._keyScanNoMedia) ?? false;
    _scanHiddenFolders =
        prefs.getBool(MediaScanSettings._keyScanHiddenFolders) ?? false;
    notifyListeners();
  }
}
