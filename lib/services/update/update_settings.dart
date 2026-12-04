import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App 更新设置（工作.md：更新功能）。
///
/// 全局单例（同 [IntroOutroSettings] 模式），ChangeNotifier +
/// shared_preferences 持久化：
/// - [autoUpdateEnabled]：自动检查更新开关（开启后每次启动 2 秒后自动检查）；
/// - [ignoredVersion]：用户「忽略本版本」的版本号（自动检查不弹该版本）；
/// - [mirrorPrefix]：下载加速前缀（默认 [defaultMirrorPrefix]，可换成自建/其他加速站）；
/// - [preferredChannel]：记住的下载通道（空 = 每次询问）。
class UpdateSettings extends ChangeNotifier {
  static final UpdateSettings instance = UpdateSettings._();

  UpdateSettings._();

  /// 内置默认 GitHub 加速前缀（国内直连 GitHub 慢/打不开时的兜底通道）
  static const String defaultMirrorPrefix = 'https://cdn.gh-proxy.org/';

  /// 下载通道标识：镜像加速（用 [mirrorPrefix]）
  static const String channelMirror = 'mirror';

  /// 下载通道标识：直连 GitHub
  static const String channelDirect = 'direct';

  /// 下载通道标识：自定义加速（用用户填的 [mirrorPrefix]）
  static const String channelCustom = 'custom';

  /// 加载去重（同其他设置服务）：setter 在写入前 await [ensureLoaded]。
  Future<void>? _loadFuture;

  /// 确保已从磁盘加载完成（首次调用触发 load；并发调用共享同一 Future）
  Future<void> ensureLoaded() => _loadFuture ??= load();

  static const _keyAutoUpdate = 'update_auto_enabled';
  static const _keyIgnoredVersion = 'update_ignored_version';
  static const _keyMirrorPrefix = 'update_mirror_prefix';
  static const _keyPreferredChannel = 'update_preferred_channel';

  /// 自动检查更新开关（默认开启）
  bool _autoUpdateEnabled = true;

  /// 用户忽略的版本号（空字符串 = 未忽略）
  String _ignoredVersion = '';

  /// 加速前缀（默认内置 gh-proxy；空 = 不用加速）
  String _mirrorPrefix = defaultMirrorPrefix;

  /// 记住的下载通道（空 = 每次询问；见 [channelMirror] / [channelDirect] / [channelCustom]）
  String _preferredChannel = '';

  bool get autoUpdateEnabled => _autoUpdateEnabled;
  String get ignoredVersion => _ignoredVersion;
  String get mirrorPrefix => _mirrorPrefix;
  String get preferredChannel => _preferredChannel;

  /// 是否已记住下载通道（是则点分包不再询问，直接用 [preferredChannel]）
  bool get hasPreferredChannel => _preferredChannel.isNotEmpty;

  /// 该版本是否已被用户「忽略本版本」
  bool isVersionIgnored(String version) =>
      _ignoredVersion.isNotEmpty && _ignoredVersion == version;

  /// 启动时加载（main.dart 在 runApp 前 await，确保自动检查读正确状态）
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _autoUpdateEnabled = prefs.getBool(_keyAutoUpdate) ?? true;
    _ignoredVersion = prefs.getString(_keyIgnoredVersion) ?? '';
    final prefix = prefs.getString(_keyMirrorPrefix);
    _mirrorPrefix =
        prefix == null || prefix.trim().isEmpty ? defaultMirrorPrefix : prefix;
    _preferredChannel = prefs.getString(_keyPreferredChannel) ?? '';
    notifyListeners();
  }

  Future<void> setAutoUpdateEnabled(bool value) async {
    await ensureLoaded();
    if (_autoUpdateEnabled == value) return;
    _autoUpdateEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoUpdate, value);
  }

  /// 用户点「忽略本版本」：记录该版本，自动检查不再弹。
  Future<void> ignoreVersion(String version) async {
    await ensureLoaded();
    if (_ignoredVersion == version) return;
    _ignoredVersion = version;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyIgnoredVersion, version);
  }

  /// 保存加速前缀（空串 = 不用加速，回落到直连）
  Future<void> setMirrorPrefix(String value) async {
    await ensureLoaded();
    final next = value.trim();
    if (_mirrorPrefix == next) return;
    _mirrorPrefix = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMirrorPrefix, next);
  }

  /// 记住下载通道（下次点分包直接用它，不再弹选择）
  Future<void> setPreferredChannel(String channel) async {
    await ensureLoaded();
    if (_preferredChannel == channel) return;
    _preferredChannel = channel;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPreferredChannel, channel);
  }

  /// 取消记住（下次点分包重新询问）
  Future<void> clearPreferredChannel() => setPreferredChannel('');

  /// 测试用：恢复默认值（单例在测试间共享，避免状态泄漏）
  @visibleForTesting
  void resetForTest() {
    _loadFuture = null; // 下次 setter 重新触发 load（读当前 mock prefs）
    _autoUpdateEnabled = true;
    _ignoredVersion = '';
    _mirrorPrefix = defaultMirrorPrefix;
    _preferredChannel = '';
    notifyListeners();
  }
}
