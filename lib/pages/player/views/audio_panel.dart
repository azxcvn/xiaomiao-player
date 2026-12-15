import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/audio_track.dart';
import 'package:moumou/pages/player/views/subtitle_file_picker.dart';
import 'package:moumou/services/audio_service.dart';
import 'package:moumou/services/audio_settings.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/player_option_chip.dart';
import 'package:moumou/widgets/player_panel.dart';

/// 音频面板：播放器内「音频」右侧滑入 / 竖屏底部弹出。
///
/// 一级面板直接集成五个板块：
/// - **音轨**：当前可用音频轨道列表（单选：点击选中/再点关闭；外挂轨道带「移除」按钮）；
/// - **导入外部音轨**：外部音轨临时生效（退出播放后不保留）；
/// - **音频声道**：自动 / 安全自动 / 单声道 / 立体声 / 反向立体声（胶囊单选）；
/// - **音频处理**：音量标准化 / 动态范围压缩（胶囊开关）；
/// - **音频延迟**：0.1 秒步进 / 直接输入秒数 / 重置 / 设为默认（音画不同步时用）。
///
/// 面板共用 [AudioController]（横竖屏共享同一实例）。声道/音频处理为
/// **跨会话持久化**状态（[AudioSettings]，选一次即记住）；音频延迟的默认值
/// 也存 [AudioSettings]（「设为默认」写入），本次播放的即时值在控制器里。
///
/// [onPushSubPage]：面板内二级页就地切换回调——横屏页传 [PlayerPanelNavigator]、
/// 竖屏页传 [PlayerBottomPanelNavigator] 的 push（§4.5 约定，页面侧注入）。
class PlayerAudioPanel extends StatelessWidget {
  final AudioController controller;

  /// 面板内二级页推页回调（页面注入，避免面板依赖具体外壳导航器）
  final void Function(String title, Widget body)? onPushSubPage;

  /// 面板内二级页 pop 回调（文件选择器选完/关闭后返回上一级用）
  final VoidCallback? onPopSubPage;

  const PlayerAudioPanel({
    super.key,
    required this.controller,
    this.onPushSubPage,
    this.onPopSubPage,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final tracks = controller.tracks;
        final primary = controller.primary;
        // 音频声道两行布局：第一行 3 个短文本、第二行 2 个长文本（等宽均分，
        // 文本不换行，两行总宽度一致、胶囊高度一致）
        const row1 = [
          AudioChannels.auto,
          AudioChannels.mono,
          AudioChannels.stereo,
        ];
        const row2 = [
          AudioChannels.autoSafe,
          AudioChannels.reverseStereo,
        ];
        return ListView(
          key: const PageStorageKey('audio_main'),
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [
            // ── 音轨（单选）──────────────────────────────
            _SectionLabel(l10n.playerAudioTrack),
            if (tracks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(
                  l10n.playerNoAudioTrackHint,
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
              )
            else
              for (final t in tracks)
                _TrackTile(
                  track: t,
                  selected: primary?.id == t.id,
                  onTap: () => controller.cycleSelection(t),
                  onRemove: t.external
                      ? () => controller.removeExternalAudio(t)
                      : null,
                ),
            // ── 外部音轨 ────────────────────────────────
            const Divider(height: 1, color: Colors.white12),
            _SectionLabel(l10n.playerExternalAudioTrack),
            ListTile(
              dense: true,
              leading: const MaterialSymbolIcon(MaterialSymbol.upload,
                  color: Colors.white, size: 22),
              title: Text(
                l10n.playerImportExternalAudioTrack,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              subtitle: Text(
                l10n.playerTempEffectHint,
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
              onTap: () => _importExternalAudio(context),
            ),
            // ── 音频声道 ────────────────────────────────
            const Divider(height: 1, color: Colors.white12),
            _SectionLabel(l10n.playerAudioChannel),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                children: [
                  // 第一行：自动 / 单声道 / 立体声（等宽均分）
                  Row(
                    children: [
                      for (var i = 0; i < row1.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: PlayerOptionChip(
                            label: audioChannelsLabel(
                              AppLocalizations.of(context),
                              row1[i],
                            ),
                            selected: controller.channels == row1[i],
                            onTap: () => controller.setChannels(row1[i]),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // 第二行：安全自动 / 反向立体声（等宽均分，两行总宽度一致）
                  Row(
                    children: [
                      for (var i = 0; i < row2.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: PlayerOptionChip(
                            label: audioChannelsLabel(
                              AppLocalizations.of(context),
                              row2[i],
                            ),
                            selected: controller.channels == row2[i],
                            onTap: () => controller.setChannels(row2[i]),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // ── 音频处理 ────────────────────────────────
            const Divider(height: 1, color: Colors.white12),
            _SectionLabel(l10n.playerAudioProcessing),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PlayerOptionChip(
                        label: l10n.playerVolumeNormalize,
                        selected: controller.volumeNormalization,
                        onTap: () => controller.setVolumeNormalization(
                          !controller.volumeNormalization,
                        ),
                      ),
                      PlayerOptionChip(
                        label: l10n.playerDynamicRangeCompress,
                        selected: controller.drc,
                        onTap: () => controller.setDrc(!controller.drc),
                      ),
                    ],
                  ),
                  // ── 音频延迟 ──────────────────────────
                  const SizedBox(height: 18),
                  Text(
                    l10n.playerAudioDelay,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AudioDelaySection(controller: controller),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// 面板内二级页就地切换（§4.5：复用面板导航器，禁止叠加第二个面板）。
  void _pushSubPage(BuildContext context, String title, Widget body) {
    final push = onPushSubPage;
    if (push != null) {
      push(title, body);
      return;
    }
    // 兑底：无注入时尝试右侧面板导航器（横屏外壳）
    PlayerPanelNavigator.of(context)
        .push(PlayerPanelPage(title: title, body: body));
  }

  /// 导入外部音轨：按 Android 版本走系统/自建文件选择器。
  /// - Android 10 及以下（SDK ≤ 29）：系统选择器（原生 ACTION_OPEN_DOCUMENT）；
  /// - Android 11 及以上（SDK ≥ 30）：自建选择器（[SubtitleFilePickerPanel] 复用，
  ///   右侧面板二级页）。分派规则与理由见 [DeviceServices.shouldUseSystemPicker]。
  Future<void> _importExternalAudio(BuildContext context) async {
    final sdk = await DeviceServices.getSdkInt();
    if (!context.mounted || sdk <= 0) return;
    if (DeviceServices.shouldUseSystemPicker(sdk)) {
      final path = await AudioFileService.pickWithSystemPicker();
      if (path == null || !context.mounted) return;
      await _importPath(context, path);
      return;
    }
    // 自建选择器：作为右侧面板二级页就地切换（复用字幕文件选择器外壳，
    // 只换文件过滤器/图标/记忆键，对齐 §4.5「不得另写一套面板外壳」）
    _pushSubPage(
      context,
      AppLocalizations.of(context).playerPickAudioFile,
      SubtitleFilePickerPanel(
        fileFilter: isSupportedAudioFile,
        folderKey: AudioFileService.lastFolderKey,
        fileIcon: Icons.music_note_outlined,
        onPicked: (path) async {
          await controller.addExternalAudio(path);
        },
        onClose: () => onPopSubPage?.call(),
      ),
    );
  }

  /// 导入并给出轻提示（系统选择器路径用；自建选择器返回后由轨道列表刷新体现）
  Future<void> _importPath(BuildContext context, String path) async {
    final ok = await controller.addExternalAudio(path);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? l10n.playerExternalAudioImported
                : l10n.playerImportFailedCheckFormat,
          ),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// 外部音轨文件选择服务（对齐 [SubtitleFileService] 的思路）。
///
/// - SDK ≤ 29：系统选择器（content:// 由原生侧拷贝为真实路径）；
/// - SDK ≥ 30：复用自建选择器（[SubtitleFilePickerPanel]，独立记忆文件夹）。
class AudioFileService {
  AudioFileService._();

  static const lastFolderKey = 'audio_picker_last_folder';

  /// 系统文件选择器（Android 10 及以下）：content:// 拷贝为应用内真实路径后返回。
  static Future<String?> pickWithSystemPicker() async {
    final uri = await DeviceServices.openAudioPicker();
    if (uri == null) return null;
    final name = uri.split('/').where((s) => s.isNotEmpty).last;
    final fileName = name.isEmpty ? 'audio.mp3' : name;
    return DeviceServices.copyAudioFromUri(uri, fileName);
  }
}

/// 音轨行（单选）：统一音量图标，选中态以主题色高亮；
/// 标题只显示干净的轨道名（外挂音轨去掉文件扩展名），外挂/格式/语言用胶囊标签；
/// 移除按钮（垃圾桶）单独放最右。
class _TrackTile extends StatelessWidget {
  final AudioTrack track;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const _TrackTile({
    required this.track,
    required this.selected,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF4FC3F7);
    final l10n = AppLocalizations.of(context);
    final title = _trackTitle(l10n, track);
    return ListTile(
      dense: true,
      leading: Icon(
        selected
            ? Icons.volume_up_rounded
            : Icons.volume_up_outlined,
        color: selected ? accent : Colors.white54,
        size: 22,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? accent : Colors.white,
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (track.external) _TrackTag(l10n.commonExternalTag),
          if (track.codec != null && track.codec!.trim().isNotEmpty)
            _TrackTag(track.codec!.trim().toUpperCase()),
          if (track.channels != null && track.channels!.trim().isNotEmpty)
            _TrackTag(track.channels!.trim()),
          if (track.language != null &&
              track.language!.trim().isNotEmpty &&
              track.language!.trim() != title)
            _TrackTag(track.language!.trim()),
        ],
      ),
      trailing: onRemove != null
          ? IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.white38, size: 20),
              tooltip: l10n.playerRemoveAudioTrack,
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
            )
          : null,
      onTap: onTap,
    );
  }
}

/// 轨道标题：外挂音轨的 title 通常是文件名，去掉扩展名（如 `xxx.m4a` → `xxx`）。
///
/// 名称取本地化展示名（标题 → 语言 → 「音轨 N」兜底），模型层只给纯数据。
String _trackTitle(AppLocalizations l10n, AudioTrack track) {
  final t = audioTrackDisplayName(l10n, track);
  if (track.external && isSupportedAudioFile(t)) {
    return t.substring(0, t.lastIndexOf('.'));
  }
  return t;
}

/// 轨道信息胶囊标签（外挂 / 格式 / 声道 / 语言）。
class _TrackTag extends StatelessWidget {
  final String text;

  const _TrackTag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 音频延迟
// ────────────────────────────────────────────────────────────

/// 音频延迟：中间秒数既是读数、也是输入框（点一下全选，回车生效），
/// 左右两个圆形键各调 0.1 秒（长按连调），下方是重置与「设为默认」。
///
/// 与字幕延迟面板同一套交互手法。这里调一次即时下发 mpv `audio-delay`
/// （正数声音延后、负数声音提前）；只有「设为默认」才写进 [AudioSettings]，
/// 下次进播放器按它生效。
class _AudioDelaySection extends StatefulWidget {
  final AudioController controller;

  const _AudioDelaySection({required this.controller});

  @override
  State<_AudioDelaySection> createState() => _AudioDelaySectionState();
}

class _AudioDelaySectionState extends State<_AudioDelaySection> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// 正在输入（点读数进入，回车/点外面退出）
  bool _editing = false;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// 读数（带正负号与「秒」单位）
  String _readout(AppLocalizations l10n) {
    final ms = widget.controller.audioDelayMs;
    final sign = ms > 0 ? '+' : '';
    return l10n.playerDelaySeconds('$sign${audioDelaySecondsText(ms)}');
  }

  /// 点读数 → 原地变输入框（内容全选，方便直接改写）
  void _startEdit() {
    _input.text = audioDelaySecondsText(widget.controller.audioDelayMs);
    _input.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _input.text.length,
    );
    setState(() => _editing = true);
  }

  void _cancelEdit() {
    if (!_editing) return;
    setState(() => _editing = false);
  }

  /// 手输秒数生效；非法输入按取消处理（值不变，输入框收起）
  Future<void> _commitEdit() async {
    // 只留数字与正负号/小数点（用户可能连着单位一起输："0.3 s" / "0.3秒"）
    final raw = _input.text.replaceAll(RegExp(r'[^0-9.+-]'), '');
    final v = double.tryParse(raw);
    if (v != null) {
      await widget.controller.setAudioDelayMs((v * 1000).round());
    }
    if (!mounted) return;
    setState(() => _editing = false);
  }

  Future<void> _saveAsDefault() async {
    await widget.controller.saveAudioDelayAsDefault();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.playerAudioDelayDefaultSaved),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = widget.controller;
    final ms = c.audioDelayMs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _DelayStepButton(
              icon: Icons.remove_rounded,
              semanticsLabel: l10n.playerDelaySeconds('-0.1'),
              // 触底就不再响应（值本身也会被夹紧，这里只是别让键看起来还能按）
              enabled: ms > -audioDelayLimitMs,
              onStep: () => c.nudgeAudioDelay(-1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _editing
                  ? _buildEditor(l10n)
                  : _buildReadout(l10n),
            ),
            const SizedBox(width: 10),
            _DelayStepButton(
              icon: Icons.add_rounded,
              semanticsLabel: l10n.playerDelaySeconds('+0.1'),
              enabled: ms < audioDelayLimitMs,
              onStep: () => c.nudgeAudioDelay(1),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.playerAudioDelayHint,
          style: const TextStyle(color: Colors.white38, fontSize: 11),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DelayActionButton(
                icon: Icons.restart_alt,
                label: l10n.playerResetToZeroSeconds,
                enabled: ms != 0,
                onTap: c.resetAudioDelay,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _DelayActionButton(
                icon: Icons.bookmark_outline,
                label: l10n.playerAudioDelaySetDefault,
                enabled: !c.audioDelayIsDefault,
                onTap: _saveAsDefault,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 读数胶囊（点按进入输入态）
  Widget _buildReadout(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _startEdit,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          _readout(l10n),
          maxLines: 1,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// 输入胶囊（读数同一形状，避免进出编辑态时跳动）
  Widget _buildEditor(AppLocalizations l10n) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white38),
      ),
      child: Center(
        child: TextField(
          controller: _input,
          focusNode: _focus,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            hintText: '0.0',
            hintStyle: const TextStyle(color: Colors.white38),
            suffixText: l10n.commonSeconds,
            suffixStyle: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          onSubmitted: (_) => _commitEdit(),
          onTapOutside: (_) => _cancelEdit(),
        ),
      ),
    );
  }
}

/// 延迟步进键（圆形）：点一次调一步，长按连调。
class _DelayStepButton extends StatefulWidget {
  final IconData icon;

  /// 无障碍朗读文本（如「-0.1 秒」）
  final String semanticsLabel;
  final bool enabled;
  final VoidCallback onStep;

  const _DelayStepButton({
    required this.icon,
    required this.semanticsLabel,
    required this.onStep,
    this.enabled = true,
  });

  @override
  State<_DelayStepButton> createState() => _DelayStepButtonState();
}

class _DelayStepButtonState extends State<_DelayStepButton> {
  Timer? _repeat;

  void _startRepeat() {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 120), (_) {
      widget.onStep();
    });
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.enabled ? Colors.white : Colors.white24;
    // 用 Semantics 而不是 Tooltip：Tooltip 在手机上正是长按触发，会和
    // 「长按连调」抢同一个手势（弹提示框打断连续调整）。
    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onStep : null,
        onLongPressStart: widget.enabled ? (_) => _startRepeat() : null,
        onLongPressEnd: widget.enabled ? (_) => _stopRepeat() : null,
        onLongPressCancel: _stopRepeat,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: widget.enabled ? 0.10 : 0.04),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.enabled ? Colors.white24 : Colors.white10,
            ),
          ),
          child: Icon(widget.icon, color: color, size: 22),
        ),
      ),
    );
  }
}

/// 延迟操作胶囊（重置 / 设为默认）：置灰时不可点。
class _DelayActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _DelayActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled ? Colors.white : Colors.white24;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: enabled ? 0.10 : 0.04),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: enabled ? Colors.white24 : Colors.white10,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 面板内小节标题
class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
