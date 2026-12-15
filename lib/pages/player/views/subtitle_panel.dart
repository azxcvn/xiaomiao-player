import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/subtitle_track.dart';
import 'package:moumou/pages/player/views/subtitle_file_picker.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/subtitle_service.dart';
import 'package:moumou/services/subtitle_settings.dart';
import 'package:moumou/utils/subtitle_style_properties.dart';
import 'package:moumou/widgets/color_editor_row.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/player_panel.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 字幕面板：播放器内「字幕」右侧滑入。
///
/// **一级面板直接集成两个板块**（不做二级菜单）：
/// - **字幕轨道 + 外挂字幕**：融合板块——当前可用轨道列表（单选：点击选中/再点关闭，
///   选中态高亮 + 对勾清晰可见；外挂轨道带「移除」按钮）+「导入外部字幕」；
/// - **字幕设置**：四个入口（字幕延迟 / 字幕样式 / 字幕杂项 / 字幕字体），
///   各自进入面板内二级页。
///
/// 面板共用 [SubtitleController]（横竖屏共享同一实例）与 [SubtitleSettings]。
///
/// [onPushSubPage]：面板内二级页就地切换回调——横屏页传 [PlayerPanelNavigator]、
/// 竖屏页传 [PlayerBottomPanelNavigator] 的 push（两套外壳导航器不同类，由页面注入；
/// §4.5 约定：必须用面板树内的 context，页面侧用 Builder 包裹）。
class PlayerSubtitlePanel extends StatelessWidget {
  final SubtitleController controller;

  /// 面板内二级页推页回调（页面注入，避免面板依赖具体外壳导航器）
  final void Function(String title, Widget body)? onPushSubPage;

  /// 面板内二级页 pop 回调（文件选择器选完/关闭后返回上一级用）
  final VoidCallback? onPopSubPage;

  const PlayerSubtitlePanel({
    super.key,
    required this.controller,
    this.onPushSubPage,
    this.onPopSubPage,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, SubtitleSettings.instance]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final tracks = controller.tracks;
        final primary = controller.primary;
        final hasSelection = primary != null;
        return ListView(
          key: const PageStorageKey('subtitle_main'),
          padding: const EdgeInsets.symmetric(vertical: 4),
          children: [
            // ── 字幕轨道（单选）──────────────────────────
            _SectionLabel(l10n.playerSubtitleTracks),
            if (tracks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Text(
                  l10n.playerNoSubtitleHint,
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
                      ? () => controller.removeExternalSubtitle(t)
                      : null,
                ),
            // 「关闭字幕」行**常驻**（P2-42）：它是无 Key 的条件行，原先
            // `if (hasSelection)` 随选中态插入/移出，会让下方「分隔线 + 外挂字幕 +
            // 导入外部字幕」整体上下跳一格 —— 叠加切轨瞬间的选中态抖动就是真机
            // 看到的「导入外部字幕瞬移/闪烁」。这里改为常驻 + 无选中时置灰不可点，
            // 高度与有选中时完全一致（不产生任何布局位移）；根因（切轨 churn）已由
            // SubtitleController 的「意图钉回」收口，本行只是消除可见位移。
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: GestureDetector(
                onTap: hasSelection ? () => controller.selectTrack(null) : null,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(alpha: hasSelection ? 0.08 : 0.04),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: hasSelection ? Colors.white12 : Colors.white10,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.closed_caption_off_outlined,
                        size: 16,
                        color: hasSelection ? Colors.white70 : Colors.white24,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.playerSubtitleOff,
                        style: TextStyle(
                          color:
                              hasSelection ? Colors.white70 : Colors.white24,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // ── 外挂字幕 ────────────────────────────────
            const Divider(height: 1, color: Colors.white12),
            _SectionLabel(l10n.playerExternalSubtitle),
            ListTile(
              dense: true,
              leading: const MaterialSymbolIcon(MaterialSymbol.upload,
                  color: Colors.white, size: 22),
              title: Text(
                l10n.playerImportExternalSubtitle,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
              onTap: () => _importExternalSubtitle(context),
            ),
            // ── 字幕设置 ────────────────────────────────
            const Divider(height: 1, color: Colors.white12),
            _SectionLabel(l10n.playerSubtitleSettings),
            _SubtitleSettingsEntry(
              icon: MaterialSymbol.timer,
              label: l10n.playerSubtitleDelay,
              onTap: () => _pushSubPage(
                context,
                l10n.playerSubtitleDelay,
                SubtitleDelayPanel(controller: controller),
              ),
            ),
            _SubtitleSettingsEntry(
              icon: MaterialSymbol.formatSize,
              label: l10n.playerSubtitleStyle,
              onTap: () => _pushSubPage(
                context,
                l10n.playerSubtitleStyle,
                SubtitleStylePanel(controller: controller),
              ),
            ),
            _SubtitleSettingsEntry(
              icon: MaterialSymbol.verticalAlignCenter,
              label: l10n.playerSubtitleMisc,
              onTap: () => _pushSubPage(
                context,
                l10n.playerSubtitleMisc,
                SubtitleMiscPanel(controller: controller),
              ),
            ),
            _SubtitleSettingsEntry(
              icon: MaterialSymbol.fontDownload,
              label: l10n.playerSubtitleFont,
              onTap: () => _pushSubPage(
                context,
                l10n.playerSubtitleFont,
                SubtitleFontPanel(controller: controller),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 面板内二级页就地切换（§4.5：复用面板导航器，禁止叠加第二个面板）。
  /// 由页面注入的 [onPushSubPage] 执行具体外壳的 push。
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

  /// 导入外挂字幕：按 Android 版本走系统/自建文件选择器。
  /// - Android 10 及以下（SDK ≤ 29）：系统选择器（原生 ACTION_OPEN_DOCUMENT，
  ///   分区存储下非媒体文件只有 SAF 授权才读得到）；
  /// - Android 11 及以上（SDK ≥ 30）：自建选择器（[SubtitleFilePickerPanel]，
  ///   右侧面板二级页）。分派规则与理由见 [DeviceServices.shouldUseSystemPicker]。
  Future<void> _importExternalSubtitle(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final sdk = await DeviceServices.getSdkInt();
    if (!context.mounted || sdk <= 0) return;
    if (DeviceServices.shouldUseSystemPicker(sdk)) {
      final path = await SubtitleFileService.pickWithSystemPicker();
      if (path == null || !context.mounted) return;
      await _importPath(context, path);
      return;
    }
    // 自建选择器：作为右侧面板二级页就地切换（不再从底部弹出）
    _pushSubPage(
      context,
      l10n.playerPickSubtitleFile,
      SubtitleFilePickerPanel(
        onPicked: (path) async {
          await controller.addExternalSubtitle(path);
        },
        onClose: () => onPopSubPage?.call(),
      ),
    );
  }

  /// 导入并给出轻提示（系统选择器路径用；自建选择器返回后由轨道列表刷新体现）
  Future<void> _importPath(BuildContext context, String path) async {
    final l10n = AppLocalizations.of(context);
    final ok = await controller.addExternalSubtitle(path);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? l10n.playerExternalSubtitleImported
                : l10n.playerImportFailedCheckFormat,
          ),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// 字幕轨道行（单选）：统一 CC 图标，选中态以主题色高亮（不再打勾）；
/// 标题只显示干净的轨道名（外挂字幕去掉文件扩展名），外挂/格式/语言用胶囊标签；
/// 移除按钮（垃圾桶）单独放最右。
class _TrackTile extends StatelessWidget {
  final SubtitleTrack track;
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
    final accent = _accentOf(context);
    final l10n = AppLocalizations.of(context);
    final title = _trackTitle(l10n, track);
    return ListTile(
      dense: true,
      leading: Icon(
        selected
            ? Icons.closed_caption_rounded
            : Icons.closed_caption_outlined,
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
              tooltip: l10n.playerRemoveSubtitle,
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
            )
          : null,
      onTap: onTap,
    );
  }
}

/// 轨道标题：外挂字幕的 title 通常是文件名，去掉扩展名（如 `xxx.ass` → `xxx`）。
///
/// 名称取本地化展示名（标题 → 语言 → 「轨道 N」兜底），模型层只给纯数据。
String _trackTitle(AppLocalizations l10n, SubtitleTrack track) {
  final t = subtitleTrackDisplayName(l10n, track);
  if (track.external && isSupportedSubtitleFile(t)) {
    return t.substring(0, t.lastIndexOf('.'));
  }
  return t;
}

/// 轨道信息胶囊标签（外挂 / 格式 / 语言）。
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
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// 字幕设置入口行
class _SubtitleSettingsEntry extends StatelessWidget {
  final MaterialSymbol icon;
  final String label;
  final VoidCallback onTap;

  const _SubtitleSettingsEntry({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: MaterialSymbolIcon(icon, color: Colors.white, size: 22),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: onTap,
    );
  }
}

// ────────────────────────────────────────────────────────────
// 通用样式（与设置页共用 Kazumi 滑杆外观）
// ────────────────────────────────────────────────────────────

/// 面板内统一强调色（**跟随主题**）：由当前 `ColorScheme.primary` 派生的暗色
/// 方案取 primary，见 [playerPanelAccent]。
///
/// 原实现是写死的 `const Color(0xFF4FC3F7)`，换主题色时面板不跟随。
Color _accentOf(BuildContext context) => playerPanelAccent(context);

/// 与「设置」页面一致的滑杆主题（Kazumi 风格：缺口轨道 + 小柄拇指），
/// 强调色跟随主题（见 [playerPanelSliderTheme]）。
SliderThemeData _panelSliderTheme(BuildContext context) =>
    playerPanelSliderTheme(context);

/// 面板内圆角卡片容器（与设置页 SettingsCard 视觉一致，暗色适配）
class _PanelCard extends StatelessWidget {
  final Widget child;

  const _PanelCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

/// 卡片内行标签
class _CardLabel extends StatelessWidget {
  final String text;

  const _CardLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// 通用设置滑杆（Kazumi 外观）：读数居左 / 滑杆跟随。
///
/// **实时生效**（字幕样式的既定交互）：拖动过程中每个事件都下发一次，拖着就能
/// 看见字幕跟着变。与弹幕面板 `_CommitSliderTile`（松手才提交，那是为「全层弹幕
/// 重绘会卡」专门做的优化）**刻意不同**——字幕只有一条轨道，每个事件只写 1 条 mpv
/// 属性（改前是 16 条），压力远小于弹幕。
///
/// [onChangeEnd] 再精确提交一次：设置 setter 是异步的，实时路径下发的值可能比手指
/// 落后一个拖动事件，松手时用它把最终值钉死。
class _SettingSlider extends StatelessWidget {
  final String label;
  final String Function(double value) display;
  final double value;
  final double min;
  final double max;

  /// 拖动中（每个事件）实时下发
  final ValueChanged<double> onChanged;

  /// 松手时精确提交（await 设置落值后再下发）
  final ValueChanged<double> onChangeEnd;
  final VoidCallback? onReset;
  final bool displayCapsule;

  const _SettingSlider({
    required this.label,
    required this.display,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
    this.onReset,
    this.displayCapsule = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              if (displayCapsule)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    display(value),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                )
              else
                Text(
                  display(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              if (onReset != null) ...[
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onReset,
                  child: Text(
                    l10n.commonReset,
                    style: TextStyle(
                      color: _accentOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          SliderTheme(
            data: _panelSliderTheme(context),
            // 拖动时 Slider 自身跟踪手指位置（内部 `_currentDragValue`），
            // 每个事件都 onChanged → 实时下发；松手 onChangeEnd 精确收尾。
            child: Slider(
              min: min,
              max: max,
              value: value.clamp(min, max),
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ],
      ),
    );
  }
}

/// 数值滑杆**拖动中**：实时下发 mpv（每个拖动事件一次，只写该字段一条属性）。
///
/// 设置 setter 不 await —— 内存更新发生在下一个微任务、落盘在后台，这样实时路径
/// 不会被写盘往返拖慢；代价是下发的值可能比手指落后一个拖动事件（与改前手感一致），
/// 松手时由 [_commitNumber] 用 await 之后的设置值精确收尾。
Future<void> _liveNumber(
  SubtitleController controller,
  double v,
  Future<void> Function(double) setter,
  SubtitleStyleField field,
) async {
  unawaited(setter(v));
  await controller.applyStyleField(field);
}

/// 数值滑杆**松手**：await 设置落值后再下发一次，保证最终值精确落到 mpv。
Future<void> _commitNumber(
  SubtitleController controller,
  double v,
  Future<void> Function(double) setter,
  SubtitleStyleField field,
) async {
  await setter(v);
  await controller.applyStyleField(field);
}

// ────────────────────────────────────────────────────────────
// 字幕延迟（工作.md 阶段1 第 3 点）
// ────────────────────────────────────────────────────────────

/// 字幕延迟二级页：顶部的秒数胶囊「既是显示、也是输入框」
/// （点按直接改数字 → 回车应用），下方保留快捷调整按键与重置。
class SubtitleDelayPanel extends StatefulWidget {
  final SubtitleController controller;

  const SubtitleDelayPanel({super.key, required this.controller});

  @override
  State<SubtitleDelayPanel> createState() => _SubtitleDelayPanelState();
}

class _SubtitleDelayPanelState extends State<SubtitleDelayPanel> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// 输入框初始文本只需写一次（此时才能安全取 l10n：initState 里取会拿不到
  /// 已注册的 Localizations 依赖，故放到 didChangeDependencies）
  bool _inputInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inputInitialized) return;
    _inputInitialized = true;
    _input.text = _delayText(
      AppLocalizations.of(context),
      SubtitleSettings.instance.delay,
    );
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// 快捷调整：改设置 + 应用；输入框文本由 ListenableBuilder 刷新
  Future<void> _adjust(double delta) async {
    await SubtitleSettings.instance.adjustDelay(delta);
    await widget.controller.applyStyleField(SubtitleStyleField.delay);
  }

  /// 手动输入秒数并应用（非法输入忽略）
  Future<void> _applyInput() async {
    final v = double.tryParse(_input.text.trim());
    if (v == null) return;
    await SubtitleSettings.instance.setDelay(v);
    await widget.controller.applyStyleField(SubtitleStyleField.delay);
    if (!mounted) return;
    _focus.unfocus();
  }

  /// 重置为 0（await 保证先改设置再应用，修复“重置后延迟效果仍在”的竞态 bug）
  Future<void> _reset() async {
    await SubtitleSettings.instance.setDelay(0);
    await widget.controller.applyStyleField(SubtitleStyleField.delay);
  }

  @override
  Widget build(BuildContext context) {
    final settings = SubtitleSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        // 外部改动（快捷按键/重置）时同步输入框文本（输入中不打断）
        if (!_focus.hasFocus) {
          final text = _delayText(l10n, settings.delay);
          if (_input.text != text) _input.text = text;
        }
        final delay = settings.delay;
        return ListView(
          key: const PageStorageKey('subtitle_delay'),
          padding: const EdgeInsets.all(16),
          children: [
            // 显示 + 输入合二为一的胶囊
            TextField(
              controller: _input,
              focusNode: _focus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.10),
                hintText: _delayText(l10n, delay),
                hintStyle: const TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: _accentOf(context)),
                ),
              ),
              onTap: () => _input.selection = TextSelection(
                baseOffset: 0,
                extentOffset: _input.text.length,
              ),
              onSubmitted: (_) => _applyInput(),
            ),
            const SizedBox(height: 18),
            _SectionLabel(l10n.playerQuickAdjust),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _DelayButton(label: '-1.0s', onTap: () => _adjust(-1.0)),
                _DelayButton(label: '-0.5s', onTap: () => _adjust(-0.5)),
                _DelayButton(label: '+0.5s', onTap: () => _adjust(0.5)),
                _DelayButton(label: '+1.0s', onTap: () => _adjust(1.0)),
              ],
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: delay == 0 ? null : _reset,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: Text(l10n.playerResetToZeroSeconds),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
            ),
          ],
        );
      },
    );
  }

  static String _delayText(AppLocalizations l10n, double delay) {
    final sign = delay > 0 ? '+' : '';
    final text = delay == delay.roundToDouble()
        ? delay.toInt().toString()
        : delay.toStringAsFixed(1);
    return l10n.playerDelaySeconds('$sign$text');
  }
}

/// 延迟快捷调整键（胶囊）
class _DelayButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DelayButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// 字幕样式（工作.md 阶段1 第 3 点；布局参考 mpvRx/小喵：颜色集中 + 描边模式）
// ────────────────────────────────────────────────────────────

/// 字幕样式二级页：
/// 1. **字幕颜色**卡片：文字/描边/背景颜色集中在一块，预设色点 + 展开 RGBA 滑杆；
/// 2. **描边模式**卡片：无 / 描边 / 背景框 三选一，带当前模式调节指引；
/// 3. **描边粗细**（描边模式时显示）：滑杆 + 重置默认；
/// 4. **文字效果**卡片：粗体 / 斜体 / 字间距 / 模糊；
/// 5. **强制覆盖内嵌样式**开关 + 不生效提示 + **重置所有样式**。
class SubtitleStylePanel extends StatelessWidget {
  final SubtitleController controller;

  const SubtitleStylePanel({super.key, required this.controller});

  /// 颜色：预设色点 / 滑杆松手 —— **先 await 设置落值、再按字段下发 mpv**。
  ///
  /// 旧写法 `setter(c); controller.applyAllSettings();` 不等设置 setter 完成 ——
  /// setter 首行 `await ensureLoaded()` 会挂起，紧随其后的 apply 读到的是**旧值**；
  /// 离散操作（点一下）没有下一个事件来纠正，就会「点了没反应」。
  Future<void> _apply(
    String? color,
    Future<void> Function(String?) setter,
    SubtitleStyleField field,
  ) async {
    await setter(color);
    await controller.applyStyleField(field);
  }

  /// 颜色：RGBA 滑杆**拖动中**实时下发（每事件一次，只写该字段一条属性）。
  ///
  /// 设置 setter 不 await（内存更新在微任务、落盘在后台），与改前的实时手感一致；
  /// 松手时由 [_apply] 精确收尾。
  Future<void> _applyLive(
    String? color,
    Future<void> Function(String?) setter,
    SubtitleStyleField field,
  ) async {
    unawaited(setter(color));
    await controller.applyStyleField(field);
  }

  @override
  Widget build(BuildContext context) {
    final settings = SubtitleSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final hasBorder = settings.borderColor != null;
        // 「背景框大小」滑杆只在真的设了背景色（= mpv 处于 background-box 模式）时才显示，
        // 与「设了描边颜色才显示描边粗细」同一套纪律。
        final hasBackground = settings.backColor != null;
        return ListView(
          key: const PageStorageKey('subtitle_style'),
          padding: const EdgeInsets.all(16),
          children: [
            // ── 字幕颜色（集中一块）────────────────────
            _PanelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ColorEditorRow(
                    label: l10n.playerTextColor,
                    value: settings.color,
                    allowNone: false,
                    presetColors: SubtitlePresetColor.textPresets,
                    onSelect: (c) => _apply(
                      c,
                      (v) => settings.setColor(v ?? '#FFFFFF'),
                      SubtitleStyleField.color,
                    ),
                    onSlide: (c) => _applyLive(
                      c,
                      (v) => settings.setColor(v ?? '#FFFFFF'),
                      SubtitleStyleField.color,
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white12),
                  _ColorEditorRow(
                    label: l10n.playerStrokeColor,
                    value: settings.borderColor,
                    allowNone: true,
                    defaultColor: const (r: 0, g: 0, b: 0, a: 255),
                    presetColors: SubtitlePresetColor.borderPresets,
                    onSelect: (c) => _apply(
                      c,
                      (v) => settings.setBorderColor(v),
                      SubtitleStyleField.borderColor,
                    ),
                    onSlide: (c) => _applyLive(
                      c,
                      (v) => settings.setBorderColor(v),
                      SubtitleStyleField.borderColor,
                    ),
                  ),
                  // 描边粗细：紧跟描边颜色（设置了描边颜色时才显示）
                  if (hasBorder)
                    _SettingSlider(
                      label: l10n.playerStrokeWidth,
                      display: (v) => v.toStringAsFixed(1),
                      value: settings.borderSize,
                      min: 0,
                      max: 10,
                      onChanged: (v) => _liveNumber(
                        controller,
                        v,
                        settings.setBorderSize,
                        SubtitleStyleField.borderSize,
                      ),
                      onChangeEnd: (v) => _commitNumber(
                        controller,
                        v,
                        settings.setBorderSize,
                        SubtitleStyleField.borderSize,
                      ),
                      onReset: () async {
                        await settings.setBorderSize(2.5);
                        await controller
                            .applyStyleField(SubtitleStyleField.borderSize);
                      },
                      displayCapsule: true,
                    ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white12),
                  _ColorEditorRow(
                    label: l10n.playerBackgroundColor,
                    value: settings.backColor,
                    allowNone: true,
                    defaultColor: const (r: 0, g: 0, b: 0, a: 128),
                    presetColors: SubtitlePresetColor.backPresets,
                    onSelect: (c) => _apply(
                      c,
                      (v) => settings.setBackColor(v),
                      SubtitleStyleField.backColor,
                    ),
                    onSlide: (c) => _applyLive(
                      c,
                      (v) => settings.setBackColor(v),
                      SubtitleStyleField.backColor,
                    ),
                  ),
                  // 背景框大小（mpv `sub-shadow-offset`）：只在设了背景颜色（= 背景框模式）
                  // 时显示。⚠️ 盒子总大小 = 文字 + 描边粗细 + 这个值（libass 的几何定义：
                  // 盒子必须包住含描边的文字），所以描边变粗时盒子也会跟着大一点；
                  // 这个滑杆管的是**额外内边距**，文案按用户视角叫「背景框大小」。
                  if (hasBackground)
                    _SettingSlider(
                      label: l10n.playerBackgroundBoxSize,
                      display: (v) => v.toStringAsFixed(1),
                      value: settings.shadowOffset,
                      min: 0,
                      max: SubtitleSettings.maxStyleValue,
                      onChanged: (v) => _liveNumber(
                        controller,
                        v,
                        settings.setShadowOffset,
                        SubtitleStyleField.shadowOffset,
                      ),
                      onChangeEnd: (v) => _commitNumber(
                        controller,
                        v,
                        settings.setShadowOffset,
                        SubtitleStyleField.shadowOffset,
                      ),
                      displayCapsule: true,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ── 文字效果 ─────────────────────────────
            _PanelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardLabel(l10n.playerTextEffects),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: Row(
                      children: [
                        _LabelSwitch(
                          label: l10n.playerBold,
                          value: settings.bold,
                          onChanged: (v) async {
                            await settings.setBold(v);
                            await controller
                                .applyStyleField(SubtitleStyleField.bold);
                          },
                        ),
                        const SizedBox(width: 28),
                        _LabelSwitch(
                          label: l10n.playerItalic,
                          value: settings.italic,
                          onChanged: (v) async {
                            await settings.setItalic(v);
                            await controller
                                .applyStyleField(SubtitleStyleField.italic);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white12),
                  _SettingSlider(
                    label: l10n.playerLetterSpacing,
                    display: (v) => v.toStringAsFixed(1),
                    value: settings.spacing,
                    min: 0,
                    max: 10,
                    onChanged: (v) => _liveNumber(
                      controller,
                      v,
                      settings.setSpacing,
                      SubtitleStyleField.spacing,
                    ),
                    onChangeEnd: (v) => _commitNumber(
                      controller,
                      v,
                      settings.setSpacing,
                      SubtitleStyleField.spacing,
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white12),
                  _SettingSlider(
                    label: l10n.commonBlur,
                    display: (v) => v.toStringAsFixed(1),
                    value: settings.blur,
                    min: 0,
                    max: 20,
                    onChanged: (v) => _liveNumber(
                      controller,
                      v,
                      settings.setBlur,
                      SubtitleStyleField.blur,
                    ),
                    onChangeEnd: (v) => _commitNumber(
                      controller,
                      v,
                      settings.setBlur,
                      SubtitleStyleField.blur,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ── 优先选中文字幕轨 ─────────────────────
            _PanelCard(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                activeThumbColor: _accentOf(context),
                title: Text(
                  l10n.playerPreferChineseSubtitle,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                subtitle: Text(
                  settings.preferChineseSubtitle
                      ? l10n.playerPreferChineseSubtitleDesc
                      : l10n.playerSubtitleTrackAutoDesc,
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
                value: settings.preferChineseSubtitle,
                onChanged: (v) => settings.setPreferChineseSubtitle(v),
              ),
            ),
            const SizedBox(height: 16),
            // ── 强制覆盖内嵌样式 ─────────────────────
            _PanelCard(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                activeThumbColor: _accentOf(context),
                title: Text(
                  l10n.playerForceOverrideStyle,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                // 副标题只描述**当前状态的含义**，不写「已开启/已关闭」（开关本身就是状态，
                // 前缀是废话）；关闭时的表述也不再只说「内嵌字幕」——外挂字幕同理。
                subtitle: Text(
                  settings.overrideEmbeddedStyle
                      ? l10n.playerForceOverrideStyleDesc
                      : l10n.playerStyleFromSubtitleDesc,
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
                value: settings.overrideEmbeddedStyle,
                onChanged: (v) {
                  settings.setOverrideEmbeddedStyle(v);
                  // 只有切换 override 才需要重建轨道（sub-reload），
                  // 避免把重载混进高频的样式拖动路径导致卡顿。
                  // force 显式传目标值：setOverrideEmbeddedStyle 是异步的，
                  // 若不显式传，applyStyleOverride 会读到旧的 override 值。
                  controller.applyStyleOverride(force: v);
                },
              ),
            ),
            const SizedBox(height: 12),
            // ── ASS 内嵌字幕的限制（分点列，别挤成一段）──────
            const _AssLimitNote(),
            const SizedBox(height: 16),
            // ── 重置所有样式 ─────────────────────────
            FilledButton.tonalIcon(
              onPressed: () async {
                await settings.resetStyles();
                await controller.applyAllSettings();
              },
              icon: const Icon(Icons.restart_alt, size: 18),
              label: Text(l10n.playerResetAllStyles),
              style: FilledButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.10),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// ASS 内嵌字幕的样式限制提示。
///
/// 原先是**一整段**文案（三件事挤在一句里、读起来费劲）；这里改成
/// 「小标题 + 三条分点」，每点一行、左对齐带圆点，一眼能扫完：
/// 1. 永远不生效的（粗体/斜体/模糊）；
/// 2. 需要开启「强制覆盖内嵌样式」才生效的；
/// 3. 不受限制的（SRT/VTT 等文本字幕）。
class _AssLimitNote extends StatelessWidget {
  const _AssLimitNote();

  static const Color _title = Color(0xFFFFE082);
  static const Color _desc = Color(0xFFD8C69A);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3A13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6B5618)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 15, color: _title),
              const SizedBox(width: 6),
              Text(
                l10n.playerAssLimitTitle,
                style: const TextStyle(
                  color: _title,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _AssLimitItem(
            l10n.playerAssLimitBoldItalicBlur,
            l10n.playerAssLimitNoEffect,
          ),
          _AssLimitItem(
            l10n.playerAssLimitStyleItems,
            l10n.playerAssLimitTakesEffect,
          ),
          _AssLimitItem(
            l10n.playerAssLimitTextFormats,
            l10n.playerAssLimitAllEffective,
          ),
        ],
      ),
    );
  }
}

/// 限制提示的单条分点：圆点 + 加粗的类别 + 灰色说明。
class _AssLimitItem extends StatelessWidget {
  final String label;
  final String desc;

  const _AssLimitItem(this.label, this.desc);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1, right: 7),
            child: Text(
              '•',
              style: TextStyle(
                color: _AssLimitNote._title,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.commonLabelWithColon(label),
                    style: const TextStyle(
                      color: _AssLimitNote._title,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: desc,
                    style: const TextStyle(color: _AssLimitNote._desc),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 12, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

/// 单个颜色的编辑行：公共组件 [ColorEditorRow] 的薄包装。
///
/// 实现已抽到 `widgets/color_editor_row.dart`（弹幕「指定颜色」共用同一套交互）。
/// 这里保留私有子类，是为了不动本文件里既有的多处调用点（构造参数完全一致）。
class _ColorEditorRow extends ColorEditorRow {
  const _ColorEditorRow({
    required super.label,
    required super.value,
    super.allowNone,
    super.defaultColor,
    super.presetColors,
    required super.onSelect,
    super.onSlide,
  });
}

class _LabelSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _LabelSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        const SizedBox(width: 6),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: _accentOf(context),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────
// 字幕杂项（工作.md 阶段1 第 3 点）
// ────────────────────────────────────────────────────────────

/// 字幕杂项二级页：仅保留 缩放比例 + 垂直位置（对齐/边距按需去掉，
/// 默认居中对齐即可）。
///
/// 说明：`sub-pos`（垂直位置）对 ASS 也生效（margin 机制），
/// `sub-scale`（缩放）对普通文本字幕恒生效；对 ASS 字幕是否生效取决于
/// 内嵌样式模式（对应 mpv `sub-ass-override`），强制覆盖开启时必然生效。
class SubtitleMiscPanel extends StatelessWidget {
  final SubtitleController controller;

  const SubtitleMiscPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final settings = SubtitleSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        return ListView(
          key: const PageStorageKey('subtitle_misc'),
          padding: const EdgeInsets.all(16),
          children: [
            _PanelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardLabel(l10n.playerSubtitleScalePosition),
                  _SettingSlider(
                    label: l10n.playerScaleRatio,
                    display: (v) => '${v.toStringAsFixed(2)}x',
                    value: settings.scale,
                    min: SubtitleSettings.minScale,
                    max: SubtitleSettings.maxScale,
                    onChanged: (v) => _liveNumber(
                      controller,
                      v,
                      settings.setScale,
                      SubtitleStyleField.scale,
                    ),
                    onChangeEnd: (v) => _commitNumber(
                      controller,
                      v,
                      settings.setScale,
                      SubtitleStyleField.scale,
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white12),
                  _SettingSlider(
                    label: l10n.playerVerticalPosition,
                    display: (v) => l10n.playerVerticalPositionValue(v.round()),
                    value: settings.position,
                    min: SubtitleSettings.minPos,
                    max: SubtitleSettings.maxPos,
                    onChanged: (v) => _liveNumber(
                      controller,
                      v,
                      settings.setPosition,
                      SubtitleStyleField.position,
                    ),
                    onChangeEnd: (v) => _commitNumber(
                      controller,
                      v,
                      settings.setPosition,
                      SubtitleStyleField.position,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: TextButton.icon(
                        onPressed: () async {
                          await settings.setScale(1.0);
                          await settings.setPosition(100);
                          await controller.applyAllSettings();
                        },
                        icon: const Icon(Icons.restart_alt, size: 16),
                        label: Text(l10n.playerResetScalePosition),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────
// 字幕字体（工作.md 阶段1 第 3 点）
// ────────────────────────────────────────────────────────────

/// 字幕字体二级页：先强制选择一个「字体目录」（SAF 目录选择器），把目录里
/// 所有 .ttf/.otf/.ttc/.otc 一次性拷贝到应用私有 fonts/，再在字体列表里点击
/// 选择（含「默认字体」）；可刷新重新拷贝、可 ✕ 清除目录重选。
///
/// 不选目录时自定义字体列表为空、无法使用自定义字体（工作.md 第 1 点：
/// 强制性）。自定义字体通过 media_kit 的 `libassAndroidFontsDir` 在 Player
/// 构造时注入（mpv_initialize 前），换字体需退出播放器重新进入生效
/// （libass 机制，与小喵 player 一致）。
class SubtitleFontPanel extends StatefulWidget {
  final SubtitleController controller;

  const SubtitleFontPanel({super.key, required this.controller});

  @override
  State<SubtitleFontPanel> createState() => _SubtitleFontPanelState();
}

class _SubtitleFontPanelState extends State<SubtitleFontPanel> {
  List<SubtitleFontEntry> _entries = const [];
  String _fontsDir = '';
  bool _loading = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _fontsDir = SubtitleSettings.instance.fontsDir;
    _reloadEntries();
  }

  /// 重新扫描私有 fonts/ 目录，刷新字体列表（进入面板/导入/刷新后调用）。
  Future<void> _reloadEntries() async {
    final entries = await DeviceServices.listFontEntries();
    if (!mounted) return;
    setState(() => _entries = entries);
  }

  /// 选择字体目录 → 一次性拷贝全部字体 → 列出可选字体。
  Future<void> _pickDirectory() async {
    final l10n = AppLocalizations.of(context);
    final uri = await DeviceServices.openFontDirectoryPicker();
    if (uri == null || !mounted) return;
    setState(() => _loading = true);
    await SubtitleSettings.instance.setFontSourceDir(uri);
    final dir = await DeviceServices.getFontsDirectory();
    final count = await DeviceServices.copyFontsFromDirectory(uri);
    final entries = await DeviceServices.listFontEntries();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _fontsDir = dir;
      _entries = entries;
    });
    _showMessage(l10n.playerFontsImported(count, entries.length));
  }

  /// 刷新：从已记录的字体目录重新拷贝（目录里新增字体后点此）。
  Future<void> _refresh() async {
    final l10n = AppLocalizations.of(context);
    final uri = SubtitleSettings.instance.fontSourceDir;
    if (uri.isEmpty) return;
    setState(() => _loading = true);
    await DeviceServices.copyFontsFromDirectory(uri);
    final entries = await DeviceServices.listFontEntries();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _entries = entries;
    });
    _showMessage(l10n.playerFontsRefreshed(entries.length));
  }

  /// 清除：清空私有 fonts/ + 忘记源目录 + 回退默认字体。
  Future<void> _clear() async {
    await DeviceServices.clearFontsDirectory();
    await SubtitleSettings.instance.setFontSourceDir('');
    await SubtitleSettings.instance.setFont('auto', '');
    if (!mounted) return;
    setState(() {
      _entries = const [];
      _fontsDir = '';
      _expanded = false;
    });
    _showMessage(AppLocalizations.of(context).playerFontDirCleared);
  }

  Future<void> _selectFont(SubtitleFontEntry entry) async {
    var dir = _fontsDir;
    if (dir.isEmpty) dir = await DeviceServices.getFontsDirectory();
    await SubtitleSettings.instance.setFont(entry.family, dir);
    if (!mounted) return;
    setState(() => _expanded = false);
    _showRestartHint();
  }

  Future<void> _selectDefault() async {
    await SubtitleSettings.instance.setFont('auto', '');
    if (!mounted) return;
    setState(() => _expanded = false);
    _showRestartHint();
  }

  void _showRestartHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).playerFontChangeHint),
          duration: const Duration(milliseconds: 2000),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(milliseconds: 2000),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = SubtitleSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final hasCustom = settings.font != 'auto';
        final hasSource = settings.fontSourceDir.isNotEmpty;
        return ListView(
          key: const PageStorageKey('subtitle_font'),
          padding: const EdgeInsets.all(16),
          children: [
            // ── 字体目录选择 ─────────────────────────
            _PanelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardLabel(l10n.playerFontDir),
                  Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.folder_open,
                          color: Colors.white, size: 22),
                      title: Text(
                        l10n.playerPickFontDir,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                      subtitle: Text(
                        _loading
                            ? l10n.commonLoadingDots
                            : (hasSource
                                ? l10n.playerFontsLoaded(_entries.length)
                                : l10n.playerFontDirPickHint),
                        style: TextStyle(
                          color: _entries.isNotEmpty
                              ? const Color(0xFF81C784)
                              : Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                      trailing: hasSource
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.refresh,
                                      color: Color(0xFF64B5F6), size: 22),
                                  tooltip: l10n.commonRefresh,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: _loading ? null : _refresh,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Color(0xFFEF5350), size: 22),
                                  tooltip: l10n.playerFontDirClear,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: _loading ? null : _clear,
                                ),
                              ],
                            )
                          : const Icon(Icons.chevron_right,
                              color: Colors.white54),
                      onTap: () => _pickDirectory(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ── 当前字体 + 选择列表 ─────────────────
            _PanelCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardLabel(l10n.playerCurrentFont),
                  Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.text_fields,
                          color: Colors.white, size: 22),
                      title: Text(
                        hasCustom ? settings.font : l10n.playerDefaultFont,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15),
                      ),
                      trailing: _entries.isNotEmpty
                          ? Icon(
                              _expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: Colors.white54,
                            )
                          : Text(
                              l10n.playerPickFontDirFirst,
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 11),
                            ),
                      onTap: _entries.isNotEmpty
                          ? () => setState(() => _expanded = !_expanded)
                          : null,
                    ),
                  ),
                  // 展开/收起动画（弹幕字体面板同款 AnimatedSize）
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _expanded
                        ? Column(
                            children: [
                              const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: Colors.white12),
                              _FontOptionTile(
                                label: l10n.playerDefaultFont,
                                subtitle: l10n.playerFollowSystemFonts,
                                selected: !hasCustom,
                                onTap: _selectDefault,
                              ),
                              for (final e in _entries)
                                _FontOptionTile(
                                  label: e.family,
                                  subtitle: e.file,
                                  selected: settings.font == e.family,
                                  onTap: () => _selectFont(e),
                                ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF4A3A13),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6B5618)),
              ),
              child: Text(
                l10n.playerFontChangeHintFull,
                style: const TextStyle(
                    color: Color(0xFFFFE082), fontSize: 12, height: 1.4),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 字体选项行（默认字体 / 自定义字体，单选高亮）。
class _FontOptionTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _FontOptionTile({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        dense: true,
        leading: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: selected ? _accentOf(context) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? _accentOf(context) : Colors.white24,
            ),
          ),
          child: selected
              ? const Icon(Icons.check, size: 13, color: Colors.black87)
              : null,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected ? _accentOf(context) : Colors.white,
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        subtitle: subtitle.isEmpty
            ? null
            : Text(
                subtitle,
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
        onTap: onTap,
      ),
    );
  }
}
