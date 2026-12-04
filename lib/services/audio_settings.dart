import 'package:flutter/foundation.dart';
import 'package:moumou/models/audio_track.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 音频延迟的步进（毫秒）：面板左右各按一次调整的幅度。
const int audioDelayStepMs = 100;

/// 音频延迟的上下限（毫秒）：±10 秒。
///
/// 音画不同步实际都落在一两秒内，留 10 秒余量足够；再大的值基本都是填错了。
const int audioDelayLimitMs = 10000;

/// 夹到合法区间：直接输入超界的值一律夹紧，不拒绝（[audioDelayLimitMs]）。
int clampAudioDelayMs(int ms) => ms.clamp(-audioDelayLimitMs, audioDelayLimitMs);

/// 写进 mpv `audio-delay` 的值（秒）：`0.3` / `-0.25` / `0`。
///
/// 与面板读数共用 [audioDelaySecondsText]，保证「看到的」和「写进去的」一致。
String audioDelayPropertyValue(int ms) => audioDelaySecondsText(ms);

/// 延迟读数（秒，不带单位与正负号）。
///
/// 整秒不写小数（`2`），其余最多两位小数并去掉末尾 0（`0.3` / `-0.25`）——
/// 与字幕延迟面板的读数规则一致。
String audioDelaySecondsText(int ms) {
  final seconds = ms / 1000;
  if (seconds == seconds.roundToDouble()) return seconds.toInt().toString();
  var text = seconds.toStringAsFixed(2);
  if (text.endsWith('0')) text = text.substring(0, text.length - 1);
  return text;
}

/// 音频声道 / 音频处理 / 音频延迟设置：全局持久化的音频输出状态。
///
/// 与 [EqualizerSettings] 同一套模式（ChangeNotifier + shared_preferences
/// 单例，播放页音频面板与 [AudioController] 共同监听）：
/// - **音频声道**：自动 / 安全自动 / 单声道 / 立体声 / 反向立体声（mpv
///   `audio-channels`，反向立体声走 `af` 滤镜，见 [audioChannelsPropertyValue]）；
/// - **音频处理**：音量标准化（`dynaudnorm`）/ 动态范围压缩（`acompressor`）；
/// - **音频延迟**：这里存的是**默认值**（毫秒），由音频面板的「设为默认」写入；
///   实际生效值由 [AudioController] 持有（面板调一次立刻生效，不必先存默认）。
///
/// ⚠️ 这两项原先与 [AudioController] 同生命周期（每次进播放器重置为
/// 安全自动/关/关）。用户反馈「选好声道与音频处理，退出再进就回到默认」，
/// 故改为**跨会话持久化**：选一次即记住，用户不主动改就一直生效。
class AudioSettings extends ChangeNotifier {
  static final AudioSettings instance = AudioSettings._();

  AudioSettings._();

  /// 加载去重（同 [EqualizerSettings.ensureLoaded]）
  Future<void>? _loadFuture;

  /// 确保已从磁盘加载完成（首次调用触发 load；并发调用共享同一 Future）
  Future<void> ensureLoaded() => _loadFuture ??= load();

  static const _keyChannels = 'audio_channels';
  static const _keyVolumeNormalization = 'audio_volume_normalization';
  static const _keyDrc = 'audio_drc';
  static const _keyAudioDelayMs = 'audio_delay_ms';

  /// 音频声道（默认安全自动）
  AudioChannels _channels = AudioChannels.autoSafe;

  /// 音量标准化开关（默认关闭）
  bool _volumeNormalization = false;

  /// 动态范围压缩开关（默认关闭）
  bool _drc = false;

  /// 默认音频延迟（毫秒，正数 = 声音延后；默认 0 = 不延迟）
  int _audioDelayMs = 0;

  AudioChannels get channels => _channels;
  bool get volumeNormalization => _volumeNormalization;
  bool get drc => _drc;
  int get audioDelayMs => _audioDelayMs;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    // 声道按枚举名反查：旧数据缺失/指向已删除档位时 [AudioChannels.byName]
    // 回落安全自动（与改动前的默认值一致）
    _channels = AudioChannels.byName(prefs.getString(_keyChannels));
    _volumeNormalization = prefs.getBool(_keyVolumeNormalization) ?? false;
    _drc = prefs.getBool(_keyDrc) ?? false;
    // 旧数据/手工改坏的值一律夹回合法区间
    _audioDelayMs = clampAudioDelayMs(prefs.getInt(_keyAudioDelayMs) ?? 0);
    notifyListeners();
  }

  /// 设置音频声道（写盘后由 [AudioController] 监听重应用 mpv 属性）。
  Future<void> setChannels(AudioChannels v) async {
    await ensureLoaded();
    if (_channels == v) return;
    _channels = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyChannels, v.name);
  }

  /// 设置音量标准化开关。
  Future<void> setVolumeNormalization(bool v) async {
    await ensureLoaded();
    if (_volumeNormalization == v) return;
    _volumeNormalization = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVolumeNormalization, v);
  }

  /// 设置动态范围压缩开关。
  Future<void> setDrc(bool v) async {
    await ensureLoaded();
    if (_drc == v) return;
    _drc = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDrc, v);
  }

  /// 设置默认音频延迟（毫秒，超出 ±[audioDelayLimitMs] 自动夹紧）。
  ///
  /// 「设为默认」用：写盘后下次进播放器按这个值生效；本次播放的即时值由
  /// [AudioController.setAudioDelayMs] 直接下发 mpv，不依赖这里。
  Future<void> setAudioDelayMs(int v) async {
    await ensureLoaded();
    final ms = clampAudioDelayMs(v);
    if (_audioDelayMs == ms) return;
    _audioDelayMs = ms;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAudioDelayMs, ms);
  }

  /// 测试用：恢复默认值（单例在测试间共享，避免状态泄漏）
  @visibleForTesting
  void reset() {
    _loadFuture = null;
    _channels = AudioChannels.autoSafe;
    _volumeNormalization = false;
    _drc = false;
    _audioDelayMs = 0;
    notifyListeners();
  }

  /// 序列化当前值（诊断 / 日志用，非持久化路径）
  @override
  String toString() =>
      'AudioSettings(channels: ${_channels.name}, '
      'volumeNormalization: $_volumeNormalization, drc: $_drc, '
      'audioDelayMs: $_audioDelayMs)';
}
