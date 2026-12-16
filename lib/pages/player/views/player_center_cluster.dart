import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/player_action.dart';
import 'package:moumou/pages/player/views/player_play_pause_button.dart';
import 'package:moumou/pages/player/views/player_pressable.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

/// 中央控制簇：左键 - 播放/暂停 - 右键（对称三键）。
///
/// 左右键可按设置换成快退/上一集与快进/下一集，也可隐藏；
/// 隐藏时保留占位，保证中间播放键始终在屏幕正中。
/// **中间播放/暂停键固定**，不参与隐藏/替换。
class PlayerCenterCluster extends StatelessWidget {
  final int seekSeconds;
  final bool playing;
  final VoidCallback onSeekBackward;
  final VoidCallback onSeekForward;
  final VoidCallback onTogglePlay;
  final PlayerCenterLeftAction leftAction;
  final PlayerCenterRightAction rightAction;
  final VoidCallback? onPreviousEpisode;
  final VoidCallback? onNextEpisode;
  final bool hasPrevious;
  final bool hasNext;

  const PlayerCenterCluster({
    super.key,
    required this.seekSeconds,
    required this.playing,
    required this.onSeekBackward,
    required this.onSeekForward,
    required this.onTogglePlay,
    this.leftAction = PlayerCenterLeftAction.seekBackward,
    this.rightAction = PlayerCenterRightAction.seekForward,
    this.onPreviousEpisode,
    this.onNextEpisode,
    this.hasPrevious = false,
    this.hasNext = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLeft(l10n),
        const SizedBox(width: 24),
        _BigPlayPauseButton(playing: playing, onPressed: onTogglePlay),
        const SizedBox(width: 24),
        _buildRight(l10n),
      ],
    );
  }

  Widget _buildLeft(AppLocalizations l10n) {
    switch (leftAction) {
      case PlayerCenterLeftAction.seekBackward:
        return _SideButton(
          // 48dp 触摸目标与原 IconButton 一致
          onTap: onSeekBackward,
          icon: MaterialSymbol.fastRewind,
          tooltip: l10n.playerSeekBackSeconds(seekSeconds),
        );
      case PlayerCenterLeftAction.previousEpisode:
        final enabled = hasPrevious && onPreviousEpisode != null;
        return _SideButton(
          onTap: enabled ? onPreviousEpisode : null,
          icon: MaterialSymbol.skipPrevious,
          tooltip: l10n.playerPreviousEpisode,
        );
      case PlayerCenterLeftAction.hidden:
        return const SizedBox(width: 48);
    }
  }

  Widget _buildRight(AppLocalizations l10n) {
    switch (rightAction) {
      case PlayerCenterRightAction.seekForward:
        return _SideButton(
          onTap: onSeekForward,
          icon: MaterialSymbol.fastForward,
          tooltip: l10n.playerSeekForwardSeconds(seekSeconds),
        );
      case PlayerCenterRightAction.nextEpisode:
        final enabled = hasNext && onNextEpisode != null;
        return _SideButton(
          onTap: enabled ? onNextEpisode : null,
          icon: MaterialSymbol.skipNext,
          tooltip: l10n.playerNextEpisode,
        );
      case PlayerCenterRightAction.hidden:
        return const SizedBox(width: 48);
    }
  }
}

/// 左右小键：固定 48dp 宽（40 图标 + 4×2 内边距）。
/// 不可用时图标置灰、点击无响应；占位宽度不变，保证整体对称。
class _SideButton extends StatelessWidget {
  final VoidCallback? onTap;
  final MaterialSymbol icon;
  final String tooltip;

  const _SideButton({
    required this.onTap,
    required this.icon,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return PlayerPressable(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: MaterialSymbolIcon(
            icon,
            color: onTap == null ? Colors.white38 : Colors.white,
            size: 40,
          ),
        ),
      ),
    );
  }
}

/// 中央大播放/暂停键：按压缩放反馈 + 图标切换动画
class _BigPlayPauseButton extends StatefulWidget {
  final bool playing;
  final VoidCallback onPressed;

  const _BigPlayPauseButton({required this.playing, required this.onPressed});

  @override
  State<_BigPlayPauseButton> createState() => _BigPlayPauseButtonState();
}

class _BigPlayPauseButtonState extends State<_BigPlayPauseButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.92),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: PlayerPlayPauseButton(
              playing: widget.playing,
              iconSize: 44,
            ),
          ),
        ),
      ),
    );
  }
}
