/// 帧生成（MEMC）面板内容（横屏右侧面板 / 竖屏底部面板共用）。
///
/// 一级面板：总开关 + 目标帧率档位 + 「记忆帧生成」开关。设置存在
/// [FrameGenSettings]（全局持久化），每次改动都会通过 [onApply] 立刻写进 mpv 的
/// `options/motion-interpolation`——运行时可切换，不需要重开视频。
///
/// 前置条件：渲染器必须是 `vo=gpu-next` 且后端是 Vulkan（[DecodeSettings] 里
/// 两个开关）。条件不满足时总开关置灰不可开，面板顶部给一条提示，但目标帧率
/// 档位仍可先设好。
///
/// 开关语义：
/// - 开启前弹实验性确认（真机效果不完美 + 高帧率发热），确认后才写设置；
/// - 关闭时把为它打开的 GPU-Next / Vulkan 一并关掉，并用 toast 告知（用户不会
///   记得回来关，留着会白占渲染路径，且 gpu-next 下超分不可用）。
library;

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/frame_gen_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/player_option_chip.dart';

class PlayerFrameGenPanel extends StatefulWidget {
  /// 把当前值写进正在播放的 mpv（`options/motion-interpolation`）；
  /// 为空时只保存设置（下次 open 生效）。
  final Future<void> Function(String value)? onApply;

  const PlayerFrameGenPanel({super.key, this.onApply});

  @override
  State<PlayerFrameGenPanel> createState() => _PlayerFrameGenPanelState();
}

class _PlayerFrameGenPanelState extends State<PlayerFrameGenPanel> {
  final FrameGenSettings _settings = FrameGenSettings.instance;
  final DecodeSettings _decode = DecodeSettings.instance;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_handleChanged);
    _decode.addListener(_handleChanged);
    // 面板可能先于全局加载打开（冷启动直进播放页），保证读到持久化值
    _settings.ensureLoaded();
    _decode.ensureLoaded();
  }

  void _handleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_handleChanged);
    _decode.removeListener(_handleChanged);
    super.dispose();
  }

  /// 写设置 + 立刻下发 mpv
  Future<void> _apply() async {
    await widget.onApply?.call(_settings.mpvValue);
  }

  /// 前置条件：gpu-next 渲染 + Vulkan 后端（缺一个内核都不会出合成帧）
  bool get _supported => _decode.gpuNext && _decode.useVulkan;

  Future<void> _setEnabled(bool v) async {
    if (v) {
      // 前置条件不满足时开关已置灰，这里再兜一层，防止程序化误开
      if (!_supported) return;
      // 极度实验性：真机效果不完美（纹理合成导致帧间隔不均）+ 高帧率发热，
      // 开启前必须让用户明确确认，避免开了才发现掉帧/发烫
      final ok = await showAppDialog<bool>(
        context: context,
        builder: (ctx) {
          final dlgL10n = AppLocalizations.of(ctx);
          return AlertDialog(
            title: Text(dlgL10n.playerFrameGenExperimentalTitle),
            content: Text(
              dlgL10n.playerFrameGenExperimentalBody,
              style: const TextStyle(fontSize: 13, height: 1.6),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(dlgL10n.commonCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(dlgL10n.playerFrameGenExperimentalConfirm),
              ),
            ],
          );
        },
      );
      if (ok != true) return;
      await _settings.setEnabled(true);
      await _apply();
      return;
    }
    // 关闭补帧后，把为它打开的 GPU-Next / Vulkan 一并关掉：用户不会记得回来关，
    // 留着会白占一条渲染路径（gpu-next 还会让超分不可用）。关完用 toast 说明。
    await _settings.setEnabled(false);
    await _apply();
    final needReset = _decode.gpuNext || _decode.useVulkan;
    if (!needReset) return;
    if (_decode.useVulkan) await _decode.setVulkan(false);
    if (_decode.gpuNext) await _decode.setGpuNext(false);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).playerFrameGenAutoDisabled),
          duration: const Duration(milliseconds: 2500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _setTargetFps(int v) async {
    await _settings.setTargetFps(v);
    await _apply();
  }

  /// 记忆开关只影响「下次进入是否恢复」，不改本次生效状态，无需下发 mpv
  Future<void> _setRemember(bool v) => _settings.setRemember(v);

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildFpsGrid() {
    final options = FrameGenSettings.targetFpsOptions;
    return Column(
      children: [
        for (var i = 0; i < options.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var j = 0; j < 2 && i + j < options.length; j++) ...[
                if (j > 0) const SizedBox(width: 8),
                Expanded(
                  child: PlayerOptionChip(
                    label: '${options[i + j]} fps',
                    selected: _settings.targetFps == options[i + j],
                    onTap: () => _setTargetFps(options[i + j]),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 前置条件：gpu-next + Vulkan（缺一个内核都不会出合成帧）
    final supported = _supported;
    final warnHighFps = _settings.targetFps >= FrameGenSettings.highFpsWarnFrom;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.playerFrameGenEnable,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // 前置条件不满足 → 置灰不可开；已开启的仍可关闭（否则用户被锁死）
              Switch(
                value: _settings.enabled,
                onChanged: supported || _settings.enabled ? _setEnabled : null,
              ),
            ],
          ),
          if (!supported) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: Colors.orange.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.playerFrameGenUnsupported,
                    style: TextStyle(
                      color: Colors.orange.withValues(alpha: 0.9),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 24, color: Colors.white12),
          _sectionLabel(l10n.playerFrameGenTargetFps),
          const SizedBox(height: 8),
          _buildFpsGrid(),
          if (warnHighFps) ...[
            const SizedBox(height: 8),
            Text(
              l10n.playerFrameGenHighFpsWarn,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.orange.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 16),
          // ── 记忆帧生成开关（同超分面板的「记忆超分模式」）──
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: Icon(Icons.history, color: Colors.white70, size: 22),
              title: Text(
                l10n.playerRememberFrameGen,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              subtitle: Text(
                l10n.playerRememberFrameGenDesc,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: Switch(
                value: _settings.remember,
                activeThumbColor: Theme.of(context).colorScheme.primary,
                onChanged: _setRemember,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.playerFrameGenApplyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
