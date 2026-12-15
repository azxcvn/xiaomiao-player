/// 定时关闭预设（播放器横屏 / 竖屏 / 听视频共用）。
///
/// **顺序即持久化语义**（暂未持久化，但保持稳定）：关闭 / 15 分钟 / 30 分钟 /
/// 60 分钟 / 自定义 / 播完当前。名称在 `lib/l10n/label_maps.dart` 的
/// [sleepTimerPresetLabel]。
enum SleepTimerPreset {
  off(Duration.zero),
  min15(Duration(minutes: 15)),
  min30(Duration(minutes: 30)),
  min60(Duration(minutes: 60)),
  custom(Duration.zero),
  trackEnd(Duration.zero);

  final Duration duration;
  const SleepTimerPreset(this.duration);
}
