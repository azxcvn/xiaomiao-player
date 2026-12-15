import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/sleep_timer.dart';
import 'package:moumou/pages/player/player_session_state.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/player_option_chip.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 定时关闭面板内容（横屏通过 [showPlayerPanel] 右侧滑入、竖屏通过
/// [showPlayerBottomPanel] 底部弹出，横竖屏共用同一份内容）。
///
/// 预设与剩余时长都来自共享会话 [session]：横屏 / 竖屏 / 听视频是**同一份**
/// 定时状态，任一入口设置后另外两处同步生效，退出播放器才清空。
///
/// 两行胶囊与听视频倍速面板里的定时关闭区一致：
/// 第一行关闭 / 15 / 30 分钟，第二行 60 分钟 / 自定义 / 播完当前。
class PlayerSleepPanel extends StatelessWidget {
  final PlayerSessionState session;

  const PlayerSleepPanel({super.key, required this.session});

  /// 预设分两行三等分排列（顺序与 [SleepTimerPreset] 声明序一致）
  static const List<List<SleepTimerPreset>> rows = [
    [SleepTimerPreset.off, SleepTimerPreset.min15, SleepTimerPreset.min30],
    [
      SleepTimerPreset.min60,
      SleepTimerPreset.custom,
      SleepTimerPreset.trackEnd,
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final preset = session.sleepPreset;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows) ...[
                Row(
                  children: [
                    for (var i = 0; i < row.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: PlayerOptionChip(
                          label: sleepTimerPresetLabel(l10n, row[i]),
                          selected: preset == row[i],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          onTap: () => _select(context, row[i]),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
              ],
              // 播完当前显示固定提示，倒计时显示实时剩余时间
              if (preset != SleepTimerPreset.off) ...[
                const SizedBox(height: 4),
                SleepTimerRemainingLine(
                  trackEnd: preset == SleepTimerPreset.trackEnd,
                  trackEndHint: l10n.playerSleepEndOfTrackHint,
                  remaining: session.sleepRemaining,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _select(BuildContext context, SleepTimerPreset preset) async {
    if (preset == SleepTimerPreset.custom) {
      final minutes = await showCustomSleepTimerDialog(context);
      if (minutes == null) return;
      session.setSleepPreset(
        SleepTimerPreset.custom,
        custom: Duration(minutes: minutes),
      );
      return;
    }
    session.setSleepPreset(preset);
  }
}

/// 定时关闭的剩余时间行（视频面板与听视频倍速面板共用）。
///
/// 面板打开期间倒计时仍在走，所以订阅 [remaining] 实时刷新，而不是收一个
/// 打开瞬间的时长快照（旧实现「剩余时间定住不动」）。
class SleepTimerRemainingLine extends StatelessWidget {
  /// 「播完当前」模式：显示固定文案，不显示倒计时。
  final bool trackEnd;

  /// 「播完当前」的提示文案（听视频说「曲目」，播放器说「视频」）
  final String trackEndHint;

  /// 剩余时长（null = 倒计时已结束/未启动，按 0 显示）。
  final ValueListenable<Duration?> remaining;

  const SleepTimerRemainingLine({
    super.key,
    required this.trackEnd,
    required this.trackEndHint,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      color: Colors.white.withValues(alpha: 0.55),
      fontSize: 12,
    );
    if (trackEnd) {
      return Text(trackEndHint, textAlign: TextAlign.center, style: style);
    }
    return ValueListenableBuilder<Duration?>(
      valueListenable: remaining,
      builder: (_, value, _) => Text(
        l10n.audioSleepRemaining(
          formatDuration((value ?? Duration.zero).inMilliseconds),
        ),
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

/// 自定义定时关闭弹窗：滑杆选分钟（5 – 180，步进 5），确定返回分钟数。
Future<int?> showCustomSleepTimerDialog(BuildContext context) {
  int minutes = 30;
  final l10n = AppLocalizations.of(context);
  return showAppDialog<int>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        backgroundColor: const Color(0xFF23232C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.audioSleepCustomTitle,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.audioSleepMinutes(minutes),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            // 播放器暗色面板同款 Kazumi 滑杆（细轨 + 竖条手柄 + 末端圆点）
            SliderTheme(
              data: playerPanelSliderTheme(dialogContext),
              child: Slider(
                value: minutes.toDouble().clamp(5, 180),
                min: 5,
                max: 180,
                divisions: 35,
                onChanged: (v) => setDialogState(() => minutes = v.round()),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.commonCancel,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(minutes),
            child: Text(
              l10n.commonConfirm,
              style: TextStyle(
                color: playerPanelAccent(dialogContext),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
