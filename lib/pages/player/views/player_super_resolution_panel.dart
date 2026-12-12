import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/super_resolution_mode.dart';
import 'package:moumou/services/decode_settings.dart';
import 'package:moumou/services/super_resolution_service.dart';
import 'package:moumou/widgets/player_option_chip.dart';

/// 超分辨率设置面板内容（通过 [showPlayerPanel] 弹出，与倍速面板同一套外壳与胶囊）。
///
/// 布局（自上而下）：
/// - 「模式」：三行固定布局，行内三等分等宽 —
///   第一行 A/B/C、第二行 A+/B+/C+、第三行「关闭」独占一行（宽度与上面两行一致）；
/// - 当前模式的说明文字（4K/8K 或 GPU-Next 时追加禁用提示，非「关闭」模式不可点）；
/// - 「超分质量」：一行三个胶囊（流畅 / 均衡 / 高清，默认均衡）；
/// - 「线条处理」：线条加深 / 线条细化 / 去模糊三个开关（全局持久化）；
/// - 「记忆超分模式」开关：默认关闭，开启后自动应用上次的模式与质量到所有视频。
///
/// 直接驱动 [SuperResolutionService] 单例（模式/质量/记忆均持久化）。
class PlayerSuperResolutionPanel extends StatefulWidget {
  /// 播放器实例（切换模式/质量时立即应用；null 时仅改设置）
  final Player? player;

  const PlayerSuperResolutionPanel({super.key, this.player});

  @override
  State<PlayerSuperResolutionPanel> createState() =>
      _PlayerSuperResolutionPanelState();
}

class _PlayerSuperResolutionPanelState
    extends State<PlayerSuperResolutionPanel> {
  /// 前两行：每行三个模式（三等分等宽）
  static const List<List<SuperResolutionMode>> _modeRows = [
    [SuperResolutionMode.a, SuperResolutionMode.b, SuperResolutionMode.c],
    [
      SuperResolutionMode.aPlus,
      SuperResolutionMode.bPlus,
      SuperResolutionMode.cPlus,
    ],
  ];

  final SuperResolutionService _service = SuperResolutionService.instance;
  final DecodeSettings _decode = DecodeSettings.instance;

  @override
  void initState() {
    super.initState();
    // 面板是独立弹窗路由，播放页 setState 不会重建面板；
    // 监听服务变化刷新选中态/开关/说明
    _service.addListener(_handleServiceChanged);
    // GPU-Next 开关变化会让「不可用」状态翻转，同样要监听
    _decode.addListener(_handleServiceChanged);
    _decode.ensureLoaded();
  }

  void _handleServiceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _service.removeListener(_handleServiceChanged);
    _decode.removeListener(_handleServiceChanged);
    super.dispose();
  }

  /// GPU-Next 渲染下超分不可用（设置页开 GPU-Next 时的弹窗即此承诺）
  bool get _blockedByGpuNext => _decode.gpuNext;

  /// 超分当前是否整体不可用（4K/8K 或 GPU-Next）
  bool get _blocked => _blockedByGpuNext || _blockedByResolution;

  /// 当前视频是否 4K/8K（硬性禁用超分，不提供开关）
  bool get _blockedByResolution {
    final player = widget.player;
    if (player == null) return false;
    return isAnime4kResolutionBlocked(
      player.state.width ?? 0,
      player.state.height ?? 0,
    );
  }

  Widget _buildModeRow(List<SuperResolutionMode> row) {
    return Row(
      children: [
        for (var i = 0; i < row.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _buildModeChip(row[i])),
        ],
      ],
    );
  }

  Widget _buildModeChip(SuperResolutionMode mode) {
    final chip = PlayerOptionChip(
      label: superResolutionModeLabel(AppLocalizations.of(context), mode),
      selected: _service.mode == mode,
      onTap: () => _service.setMode(mode, player: widget.player),
      textAlign: TextAlign.center,
    );
    // 4K/8K 或 GPU-Next 下除「关闭」外全部置灰不可点（模式仍保留，条件满足后会恢复应用）
    if (_blocked && mode != SuperResolutionMode.off) {
      return Opacity(opacity: 0.4, child: IgnorePointer(child: chip));
    }
    return chip;
  }

  Widget _buildQualityRow() {
    return Row(
      children: [
        for (var i = 0; i < SuperResolutionQuality.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _buildQualityChip(SuperResolutionQuality.values[i])),
        ],
      ],
    );
  }

  Widget _buildQualityChip(SuperResolutionQuality quality) {
    return PlayerOptionChip(
      label: superResolutionQualityLabel(
        AppLocalizations.of(context),
        quality,
      ),
      selected: _service.quality == quality,
      onTap: () => _service.setQuality(quality, player: widget.player),
      textAlign: TextAlign.center,
    );
  }

  /// 不可用提示（琥珀色，区别于普通说明）：GPU-Next 优先，其次 4K/8K
  Widget _buildResolutionHint(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 16, color: Colors.orangeAccent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.orangeAccent,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 线条滤镜开关行（与「记忆超分模式」同一套暗底卡片样式）
  Widget _buildFilterTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
      trailing: Switch(
        value: value,
        activeThumbColor: scheme.primary,
        onChanged: onChanged,
      ),
    );
  }

  /// 线条处理卡片：加深 / 细化 / 去模糊
  Widget _buildFilterCard(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildFilterTile(
            icon: Icons.brightness_4_outlined,
            title: l10n.playerAnime4kLineDarken,
            subtitle: l10n.playerAnime4kLineDarkenDesc,
            value: _service.darken,
            onChanged: (v) => _service.setDarken(v, player: widget.player),
          ),
          const Divider(height: 1, indent: 14, endIndent: 14, color: Colors.white12),
          _buildFilterTile(
            icon: Icons.line_weight,
            title: l10n.playerAnime4kLineThin,
            subtitle: l10n.playerAnime4kLineThinDesc,
            value: _service.thin,
            onChanged: (v) => _service.setThin(v, player: widget.player),
          ),
          const Divider(height: 1, indent: 14, endIndent: 14, color: Colors.white12),
          _buildFilterTile(
            icon: Icons.blur_on,
            title: l10n.playerAnime4kDeblur,
            subtitle: l10n.playerAnime4kDeblurDesc,
            value: _service.deblur,
            onChanged: (v) => _service.setDeblur(v, player: widget.player),
          ),
        ],
      ),
    );
  }

  /// 「当前生效」区已移除（属调试信息，超分生效已验证）。

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 模式（第一眼）──
          _SectionLabel(l10n.playerMode),
          const SizedBox(height: 8),
          for (final row in _modeRows) ...[
            _buildModeRow(row),
            const SizedBox(height: 8),
          ],
          // ── 第三行：关闭独占一行，等宽（与上面两行每个胶囊同宽）──
          _buildModeRow(const [SuperResolutionMode.off]),
          const SizedBox(height: 16),
          // ── 当前模式说明 ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              superResolutionModeDescription(
                AppLocalizations.of(context),
                _service.mode,
              ),
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          if (_blockedByGpuNext || _blockedByResolution) ...[
            const SizedBox(height: 8),
            _buildResolutionHint(
              _blockedByGpuNext
                  ? l10n.playerAnime4kDisabledAtGpuNext
                  : l10n.playerAnime4kDisabledAt4k,
            ),
          ],
          const SizedBox(height: 16),
          // ── 超分质量（一行三个胶囊）──
          _SectionLabel(l10n.playerSuperResolutionQuality),
          const SizedBox(height: 8),
          _buildQualityRow(),
          const SizedBox(height: 16),
          // ── 线条处理（加深 / 细化 / 去模糊）──
          _SectionLabel(l10n.playerAnime4kLineFilters),
          const SizedBox(height: 8),
          _buildFilterCard(l10n),
          const SizedBox(height: 16),
          // ── 记忆超分模式开关 ──
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: Icon(Icons.history, color: Colors.white70, size: 22),
              title: Text(
                l10n.playerRememberSuperResolution,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              subtitle: Text(
                l10n.playerRememberSuperResolutionDesc,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              trailing: Switch(
                value: _service.remember,
                activeThumbColor: scheme.primary,
                // 带 player：关掉记忆立即清除当前视频着色器，开启立即恢复上次模式
                onChanged: (v) => _service.setRemember(v, player: widget.player),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 小节标题（模式 / 超分质量 / 当前生效）
class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
