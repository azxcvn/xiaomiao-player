import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/player_option_chip.dart';

/// 解码方式面板内容（横屏经 [showPlayerPanel] 右侧滑入，竖屏经
/// [showPlayerBottomPanel] 底部弹出，标题「解码」）。
///
/// 分两组：
/// - **解码方式**：自动 / 硬解 / 硬解+ / 软解 四档 2×2 等宽胶囊
///   （默认「硬解+」；开播前由 `utils/decode_policy.dart` 按渲染后端定链，
///   播放页**不会**读 `hwdec-current` 回写本设置——那只是本次的兜底结果，
///   不能当设备级结论）；
/// - **解码预设**：快速 / 标准 / 高清 / gpu-hq / 低延迟 / 软解快速 六档
///   （默认快速，`vd-lavc-*` 性能开关）。
/// 两者均**重启播放器（重开视频）后生效**，改档后会弹「需重启」确认。
///
/// 切换解码方式/预设后，弹出「需重启」弹窗（工作.md 迁移功能）：
/// 「立即重启」整应用重启、「稍后重启」仅关闭弹窗（改动已持久化，
/// 下次启动生效）。
class PlayerDecodePanel extends StatefulWidget {
  const PlayerDecodePanel({super.key});

  @override
  State<PlayerDecodePanel> createState() => _PlayerDecodePanelState();
}

class _PlayerDecodePanelState extends State<PlayerDecodePanel> {
  final DecodeSettings _settings = DecodeSettings.instance;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_handleChanged);
  }

  void _handleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_handleChanged);
    super.dispose();
  }

  /// 切换解码方式：写入设置后弹「需重启」确认（立即整应用重启 / 稍后）。
  ///
  /// ⚠️ 点「当前已选档位」不算改动：既不重复写设置、也不弹「需重启」
  /// （旧实现照弹，用户会以为点一下就把配置改了 —— P3）。
  Future<void> _setMode(DecodeMode mode) async {
    if (_settings.mode == mode) return;
    await _settings.setMode(mode);
    if (!mounted) return;
    await _promptRestart();
  }

  /// 切换解码预设：写入设置后弹「需重启」确认（立即整应用重启 / 稍后）。
  /// 同 [_setMode]：点当前已选预设不弹「需重启」。
  Future<void> _setPreset(DecodePreset preset) async {
    if (_settings.preset == preset) return;
    await _settings.setPreset(preset);
    if (!mounted) return;
    await _promptRestart();
  }

  /// 弹「需重启」确认框。立即重启 → 调用原生整应用重启；
  /// 稍后重启 → 仅关闭（改动已持久化，退出重开视频/应用后生效）。
  Future<void> _promptRestart() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final restartNow = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.playerRestartRequired),
        content: Text(
          l10n.playerDecodeRestartBody,
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.playerRestartLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.playerRestartNow),
          ),
        ],
      ),
    );
    if (restartNow == true) {
      await DeviceServices.restartApp();
    }
  }

  Widget _buildModeRow(List<DecodeMode> modes) {
    return Row(
      children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: PlayerOptionChip(
              label: decodeModeLabel(AppLocalizations.of(context), modes[i]),
              selected: _settings.mode == modes[i],
              onTap: () => _setMode(modes[i]),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPresetGrid() {
    final presets = DecodePreset.values;
    return Column(
      children: [
        for (var i = 0; i < presets.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var j = 0; j < 2 && i + j < presets.length; j++) ...[
                if (j > 0) const SizedBox(width: 8),
                Expanded(
                  child: PlayerOptionChip(
                    label: decodePresetLabel(
                      AppLocalizations.of(context),
                      presets[i + j],
                    ),
                    selected: _settings.preset == presets[i + j],
                    onTap: () => _setPreset(presets[i + j]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 解码方式：2×2 等宽胶囊
          _buildModeRow(const [DecodeMode.autoSafe, DecodeMode.hwCopy]),
          const SizedBox(height: 8),
          _buildModeRow(const [DecodeMode.hwPlus, DecodeMode.sw]),
          const SizedBox(height: 16),
          // 解码预设
          _sectionLabel(l10n.playerDecodePreset),
          const SizedBox(height: 8),
          _buildPresetGrid(),
          const SizedBox(height: 12),
          Text(
            l10n.playerDecodePresetDesc,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.playerDecodeHwPlusDesc,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
