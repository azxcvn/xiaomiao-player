/// 「自定义」控制栏页（横屏右侧面板与竖屏底部面板共用同一份实现）。
///
/// 内容：
/// - 上方 **5 格预览条**：用户选中的动作，顺序 = 播放页右上角从左到右；
///   长按拖动排序、点方块（或右下角 －）移除、未放满画空槽框；
/// - 下方 **可添加网格**（3–4 列，按宽度自适应）：点方块即添加，
///   槽位满 5 个时点方块弹提示；长按拖动调整「更多」面板内的顺序；
/// - **中央按钮**：左右键可设为快退/上一集、快进/下一集或隐藏，
///   中间播放/暂停固定；
/// - **左下角按钮**：可设为下一集或播放/暂停；
/// - 底部「重置控制栏」。
///
/// 增删都带**飞行动画**（[PlayerActionFlyAnimation]）：图标从下方方块沿弧线
/// 飞到上方槽位（移除时反向飞回），让「去哪了 / 从哪来」看得见。
///
/// ⚠️ 顺序很重要：先调 `flyTo/flyBack` 取旧布局的飞行起终点，再改设置 ——
/// 否则两端布局同时在变，落点会飞偏。
library;

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/player_action.dart';
import 'package:moumou/pages/player/views/player_action_grid.dart';
import 'package:moumou/pages/player/views/portrait_edit_panel.dart';
import 'package:moumou/pages/player/views/portrait_player_top_bar.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/widgets/player_option_chip.dart';

class PlayerCustomizePanel extends StatefulWidget {
  const PlayerCustomizePanel({super.key, this.portrait = false});

  /// 竖屏模式：过滤掉仅横屏可用的动作（如「按钮大小」，竖屏按钮尺寸固定）
  final bool portrait;

  @override
  State<PlayerCustomizePanel> createState() => _PlayerCustomizePanelState();
}

class _PlayerCustomizePanelState extends State<PlayerCustomizePanel> {
  final PlayerActionFlyAnimationController _fly =
      PlayerActionFlyAnimationController();

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: PlayerControlsSettings.instance,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final settings = PlayerControlsSettings.instance;
        final all = settings.topActions;
        // 竖屏不展示「按钮大小」这类仅横屏动作
        final enabled = widget.portrait
            ? all.where((a) => !a.landscapeOnly).toList()
            : all.toList();
        final disabled = settings.moreActions
            .where((a) => !(widget.portrait && a.landscapeOnly))
            .toList();
        final full = enabled.length >= PortraitPlayerTopBar.maxPortraitSlots;
        return PlayerActionFlyAnimation(
          controller: _fly,
          // 飞行进度变化（开始/结束）时重建，让目标槽位图标隐身/显形
          onFlyingChanged: () => setState(() {}),
          // 整页一个滚动视图（预览条 + 可添加网格 + 重置一起滚）
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PlayerPanelSectionLabel(l10n.playerActionsEnabledHint),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: PlayerActionPreviewRow(
                    slots: enabled,
                    onReorder: (o, n) {
                      // 竖屏展示列表是过滤后的子集，映射回完整列表的下标
                      final from = all.indexOf(enabled[o]);
                      final to = n < enabled.length
                          ? all.indexOf(enabled[n])
                          : all.length - 1;
                      settings.reorderTopAction(from, to);
                    },
                    onRemove: (a) {
                      // 先取源槽位位置（此刻列表还没变），再改数据
                      _fly.flyBack(a, atIndex: enabled.indexOf(a));
                      settings.removeTopAction(a);
                    },
                    keyOf: _fly.slotKey,
                    isSlotHidden: _fly.isSlotHidden,
                  ),
                ),
                const Divider(height: 14, color: Colors.white12),
                if (disabled.isNotEmpty) ...[
                  PlayerPanelSectionLabel(l10n.playerAddable),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
                    child: Text(
                      l10n.playerAddableHint,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  PlayerActionReorderGrid(
                    actions: disabled,
                    onReorder: settings.setMoreOrder,
                    tileBuilder: (a, tileWidth, tileHeight, feedback) =>
                        PlayerActionGridTile(
                      key: feedback ? null : _fly.tileKey(a),
                      icon: a.icon,
                      label: playerTopActionLabel(l10n, a),
                      badge: feedback
                          ? null
                          : Icon(
                              Icons.add_circle,
                              size: 18,
                              color: scheme.primary,
                            ),
                      width: tileWidth,
                      height: tileHeight,
                      onTap: feedback
                          ? null
                          : () {
                              if (full) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        l10n.playerMaxActions(
                                          PlayerControlsSettings.maxTopActions,
                                        ),
                                      ),
                                      duration: const Duration(
                                        milliseconds: 1500,
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                              } else {
                                // 先取落点（此刻那个空槽还在），再改数据
                                _fly.flyTo(a, atIndex: enabled.length);
                                settings.addTopAction(a);
                              }
                            },
                    ),
                  ),
                ],
                const Divider(height: 14, color: Colors.white12),
                PlayerPanelSectionLabel(l10n.playerCenterButtons),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CenterOptionRow(
                        label: l10n.playerCenterLeft,
                        children: [
                          for (final action in const [
                            PlayerCenterLeftAction.seekBackward,
                            PlayerCenterLeftAction.previousEpisode,
                            PlayerCenterLeftAction.hidden,
                          ])
                            PlayerOptionChip(
                              label: switch (action) {
                                PlayerCenterLeftAction.seekBackward =>
                                  l10n.playerSeekBackward,
                                PlayerCenterLeftAction.previousEpisode =>
                                  l10n.playerPreviousEpisode,
                                PlayerCenterLeftAction.hidden =>
                                  l10n.playerCenterHidden,
                              },
                              selected: settings.centerLeftAction == action,
                              onTap: () =>
                                  settings.setCenterLeftAction(action),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _CenterOptionRow(
                        label: l10n.playerCenterRight,
                        children: [
                          for (final action in const [
                            PlayerCenterRightAction.seekForward,
                            PlayerCenterRightAction.nextEpisode,
                            PlayerCenterRightAction.hidden,
                          ])
                            PlayerOptionChip(
                              label: switch (action) {
                                PlayerCenterRightAction.seekForward =>
                                  l10n.playerSeekForward,
                                PlayerCenterRightAction.nextEpisode =>
                                  l10n.playerNextEpisode,
                                PlayerCenterRightAction.hidden =>
                                  l10n.playerCenterHidden,
                              },
                              selected: settings.centerRightAction == action,
                              onTap: () =>
                                  settings.setCenterRightAction(action),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.playerCenterFixedHint,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 14, color: Colors.white12),
                PlayerPanelSectionLabel(l10n.playerBottomLeftButton),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: PlayerOptionChip(
                          label: l10n.playerNextEpisode,
                          selected: settings.bottomLeftAction ==
                              PlayerBottomLeftAction.nextEpisode,
                          onTap: () => settings.setBottomLeftAction(
                            PlayerBottomLeftAction.nextEpisode,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: PlayerOptionChip(
                          label: l10n.playerBottomLeftPlayPause,
                          selected: settings.bottomLeftAction ==
                              PlayerBottomLeftAction.playPause,
                          onTap: () => settings.setBottomLeftAction(
                            PlayerBottomLeftAction.playPause,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.white12),
                PortraitPanelActionTile(
                  icon: Icons.restart_alt,
                  label: l10n.playerResetControlBar,
                  onTap: settings.resetTopActions,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 中央按钮一行选项：左侧小标签 + 右侧选项胶囊（窄面板下自动换行）。
class _CenterOptionRow extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _CenterOptionRow({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: children,
          ),
        ),
      ],
    );
  }
}
