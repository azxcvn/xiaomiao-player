import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/pages/player/views/player_pressable.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

/// 播放页右侧竖排操作按钮：截图 + 锁定（对齐 Kazumi 的左侧控制栏布局）。
///
/// 两个按钮**固定自带「矩形圆角灰黑色背景」**（Colors.black45 + 圆角 12），
/// 不受设置内「按钮背景」选项控制 —— 该选项只作用于顶栏/底栏图标。
class PlayerRightActions extends StatelessWidget {
  final bool locked;
  final VoidCallback onScreenshot;
  final VoidCallback onToggleLock;

  const PlayerRightActions({
    super.key,
    required this.locked,
    required this.onScreenshot,
    required this.onToggleLock,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 截图（锁定后隐藏，避免误触）
        if (!locked) ...[
          _FixedBackgroundButton(
            icon: MaterialSymbol.photoCamera,
            tooltip: l10n.playerScreenshot,
            onPressed: onScreenshot,
          ),
          const SizedBox(height: 12),
        ],
        _FixedBackgroundButton(
          // 这是「锁定」动作，固定用上锁图标；锁定后由左右解锁按钮接管
          // （那里才用解锁图标），这里不随状态切换，避免淡出时闪一下图标。
          icon: MaterialSymbol.lock,
          tooltip: l10n.playerLock,
          onPressed: onToggleLock,
        ),
      ],
    );
  }
}

/// 固定灰黑圆角背景的圆形按钮（截图/锁定专用），带按压缩放反馈
class _FixedBackgroundButton extends StatelessWidget {
  final MaterialSymbol icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _FixedBackgroundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PlayerPressable(
      onTap: onPressed,
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
          ),
          child: MaterialSymbolIcon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
