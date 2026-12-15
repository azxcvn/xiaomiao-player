import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/error_texts.dart';
import 'package:moumou/models/custom_subtitle_source.dart';
import 'package:moumou/models/wyzie_models.dart';
import 'package:moumou/services/subtitle/custom_subtitle_api.dart';
import 'package:moumou/services/subtitle/subtitle_source_settings.dart';
import 'package:moumou/services/wyzie/wyzie_api.dart';
import 'package:moumou/services/wyzie/wyzie_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_search_anchor.dart';
import 'package:moumou/widgets/settings_ui.dart';
import 'package:moumou/widgets/speed_dial_fab.dart';
import 'package:url_launcher/url_launcher.dart';

/// 自定义接口地址的教程链接（用户提供的飞书文档）
const String _customUrlHelpUrl =
    'https://acnmwaofo249.feishu.cn/wiki/UnPnwpwwiiQFjNkcFu0cON9kn6e?from=from_copylink';

/// 用外部浏览器打开链接（无浏览器/无处理者时静默，对齐 about_page 的容错）
Future<void> _launchExternalUrl(String url) async {
  try {
    await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    // 静默：打不开教程不该影响设置本身
  }
}

/// 自定义接口显示名：旧数据没有名称时用默认名兜底
String _customEndpointDisplayName(
  AppLocalizations l10n,
  CustomSubtitleSource source,
) {
  final name = source.name.trim();
  return name.isEmpty ? l10n.subtitleCustomEndpointDefaultName : name;
}

/// 影视字幕下载页的「字幕设置」区。
///
/// 顶部是**字幕来源（单选，二选一）**：`Wyzie 字幕服务` / `自定义字幕地址`；
/// 下面是**当前来源的参数**：
/// - Wyzie：API 密钥 / 字幕来源 / 字幕语言 / 首选格式 / 首选编码（各弹对话框）；
/// - 自定义：已添加接口卡片列表（开关互斥启用，可增删改名称与地址；没有
///   接口时只显示引导文案）。添加接口 / 测试连接到右下角加号菜单
///   （[SubtitleCustomSourceFab]）。
///
/// 来源选择读写在 [SubtitleSourceSettings]（单选，天然互斥——旧的需求是
/// 「两个开关互斥」，单选不会出现「都开/都关」的无意义状态）；
/// Wyzie 的五项偏好仍归 [WyzieSettings]。区块用 `ListenableBuilder`
/// 同时监听两者以刷新摘要。字幕来源列表经 [WyzieApi.getSources] 动态拉取并
/// 缓存，拉取失败回退静态来源表（对齐 mpvRx）。
class SubtitleSettingsSection extends StatefulWidget {
  const SubtitleSettingsSection({super.key});

  @override
  State<SubtitleSettingsSection> createState() => _SubtitleSettingsSectionState();
}

class _SubtitleSettingsSectionState extends State<SubtitleSettingsSection> {
  /// 密钥获取链接（工作.md：用户提供的飞书文档教程）。
  static const String _getKeyUrl =
      'https://acnmwaofo249.feishu.cn/wiki/UlcDwvf4TiPvQBkprQbcZgDJnse?from=from_copylink';

  final WyzieApi _api = WyzieApi();
  WyzieSourcesResponse? _sourcesResponse;

  WyzieSettings get _settings => WyzieSettings.instance;
  SubtitleSourceSettings get _source => SubtitleSourceSettings.instance;

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<void> _openGetKey() => _launchExternalUrl(_getKeyUrl);

  Future<void> _openCustomUrlHelp() => _launchExternalUrl(_customUrlHelpUrl);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_settings, _source]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final custom = _source.kind == SubtitleSourceKind.custom;
        final sources = _source.customSources;
        final activeId = _source.activeCustomId;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsGroupTitle(title: l10n.subtitleSourceSection),
            SettingsSearchAnchor(
              id: 'subtitle.source',
              child: SettingsCard(
                child: Column(
                  children: [
                    SettingsRadioTile(
                      icon: Icons.cloud_outlined,
                      title: l10n.subtitleSourceWyzie,
                      subtitle: Text(l10n.subtitleWyzieDesc),
                      selected: !custom,
                      onTap: () => _source.setKind(SubtitleSourceKind.wyzie),
                    ),
                    const Divider(height: 1),
                    SettingsRadioTile(
                      icon: Icons.link,
                      title: l10n.subtitleSourceCustom,
                      subtitle: Text(l10n.subtitleCustomDesc),
                      selected: custom,
                      onTap: () => _source.setKind(SubtitleSourceKind.custom),
                    ),
                  ],
                ),
              ),
            ),
            if (custom) ...[
              if (sources.isEmpty) ...[
                const SizedBox(height: 64),
                SettingsSearchAnchor(
                  id: 'subtitle.custom_endpoint',
                  child: const _CustomEndpointEmptyState(),
                ),
              ] else ...[
                const SizedBox(height: 16),
                SettingsSearchAnchor(
                  id: 'subtitle.custom_endpoint',
                  child: SettingsGroupTitle(
                    title: l10n.subtitleCustomEndpointSection,
                  ),
                ),
                for (var i = 0; i < sources.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                    child: _CustomEndpointCard(
                      name: _customEndpointDisplayName(l10n, sources[i]),
                      url: sources[i].urlTemplate,
                      enabled: sources[i].id == activeId,
                      onToggle: (enabled) => _source.setCustomSourceEnabled(
                        sources[i].id,
                        enabled,
                      ),
                      onEdit: () => _editCustomEndpoint(sources[i]),
                      onDelete: () =>
                          _confirmDeleteCustomEndpoint(sources[i]),
                    ),
                  ),
              ],
            ] else ...[
              const SizedBox(height: 16),
              SettingsGroupTitle(title: l10n.subtitleWyzieParams),
              SettingsCard(
                child: Column(children: _wyzieTiles()),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Wyzie 参数（原有五项，行为不变）
  List<Widget> _wyzieTiles() {
    final l10n = AppLocalizations.of(context);
    return [
        SettingsSearchAnchor(
          id: 'subtitle.wyzie_api_key',
          child: SettingsTile(
            icon: Icons.key_outlined,
            title: l10n.subtitleWyzieApiKey,
            subtitle: Text(
              _settings.apiKey.isEmpty ? l10n.commonNotSet : l10n.commonSaved,
            ),
            onTap: _editApiKey,
          ),
        ),
        const Divider(height: 1),
        SettingsSearchAnchor(
          id: 'subtitle.wyzie_sources',
          child: SettingsTile(
            icon: Icons.dns_outlined,
            title: l10n.subtitleWyzieSources,
            subtitle: Text(_sourcesSummary()),
            onTap: _editSources,
          ),
        ),
        const Divider(height: 1),
        SettingsSearchAnchor(
          id: 'subtitle.language',
          child: SettingsTile(
            icon: Icons.translate,
            title: l10n.subtitleLanguage,
            subtitle: Text(_languagesSummary()),
            onTap: _editLanguages,
          ),
        ),
        const Divider(height: 1),
        SettingsSearchAnchor(
          id: 'subtitle.format',
          child: SettingsTile(
            icon: Icons.description_outlined,
            title: l10n.subtitlePreferredFormat,
            subtitle: Text(_formatsSummary()),
            onTap: _editFormats,
          ),
        ),
        const Divider(height: 1),
        SettingsSearchAnchor(
          id: 'subtitle.encoding',
          child: SettingsTile(
            icon: Icons.text_fields,
            title: l10n.subtitlePreferredEncoding,
            subtitle: Text(_encodingsSummary()),
            onTap: _editEncodings,
          ),
        ),
      ];
  }

  // ── 自定义来源 ────────────────────────────────────────────

  Future<void> _editCustomEndpoint(CustomSubtitleSource source) async {
    final l10n = AppLocalizations.of(context);
    final result = await showAppDialog<({String name, String url})>(
      context: context,
      builder: (_) => _CustomEndpointDialog(
        isEditing: true,
        initialName: _customEndpointDisplayName(l10n, source),
        initialUrl: source.urlTemplate,
        onGetHelp: _openCustomUrlHelp,
      ),
    );
    if (result == null) return;
    await _source.updateCustomSource(
      source.id,
      name: result.name,
      urlTemplate: result.url,
    );
  }

  Future<void> _confirmDeleteCustomEndpoint(
    CustomSubtitleSource source,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = _customEndpointDisplayName(l10n, source);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppLocalizations.of(dialogContext).subtitleCustomEndpointDelete,
        ),
        content: Text(
          AppLocalizations.of(
            dialogContext,
          ).commonDeleteConfirmIrreversible(name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppLocalizations.of(dialogContext).commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppLocalizations.of(dialogContext).commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _source.removeCustomSource(source.id);
    }
  }

  String _sourcesSummary() {
    final s = _settings.sources;
    if (s.isEmpty || s.contains('all')) {
      return AppLocalizations.of(context).subtitleAllSources;
    }
    return s.map(_sourceName).join(AppLocalizations.of(context).commonListSeparator);
  }

  String _languagesSummary() {
    final s = _settings.languages;
    if (s.isEmpty || s.contains('all')) {
      return AppLocalizations.of(context).subtitleAllLanguages;
    }
    return s
        .map((k) => wyzieLanguages[k] ?? k)
        .join(AppLocalizations.of(context).commonListSeparator);
  }

  String _formatsSummary() {
    final s = _settings.formats;
    if (s.isEmpty || s.contains('all')) {
      return AppLocalizations.of(context).subtitleAllFormats;
    }
    return s
        .map((k) => wyzieFormats[k] ?? k)
        .join(AppLocalizations.of(context).commonListSeparator);
  }

  String _encodingsSummary() {
    final s = _settings.encodings;
    if (s.isEmpty || s.contains('all')) {
      return AppLocalizations.of(context).subtitleAllEncodings;
    }
    return s
        .map((k) => wyzieEncodings[k] ?? k)
        .join(AppLocalizations.of(context).commonListSeparator);
  }

  String _sourceName(String key) {
    if (key == 'all') return AppLocalizations.of(context).commonAll;
    final tiered = _sourcesResponse?.tiered;
    if (tiered != null) {
      for (final item in tiered) {
        if (item.key == key) return item.name;
      }
    }
    return wyzieFallbackSources[key] ?? key;
  }

  // ── API 密钥 ──────────────────────────────────────────────

  Future<void> _editApiKey() {
    return showAppDialog<void>(
      context: context,
      builder: (_) => _ApiKeyDialog(
        initialKey: _settings.apiKey,
        onGetKey: _openGetKey,
        onConfirm: (value) => _settings.setApiKey(value),
      ),
    );
  }

  // ── 字幕来源 ──────────────────────────────────────────────

  Future<void> _editSources() async {
    final result = await showAppDialog<Set<String>>(
      context: context,
      builder: (_) => _WyzieSourcesDialog(
        api: _api,
        apiKey: _settings.apiKey,
        selected: _settings.sources,
        cachedResponse: _sourcesResponse,
        onResponse: (resp) => _sourcesResponse = resp,
      ),
    );
    if (result != null) {
      await _settings.setSources(result);
    }
  }

  // ── 字幕语言 / 首选格式 / 首选编码 ────────────────────────

  Future<void> _editLanguages() => _showMultiSelect(
        title: AppLocalizations.of(context).subtitleLanguage,
        options: wyzieLanguagesSorted,
        selected: _settings.languages,
        hasAll: true,
        onConfirm: _settings.setLanguages,
      );

  Future<void> _editFormats() => _showMultiSelect(
        title: AppLocalizations.of(context).subtitlePreferredFormat,
        options: wyzieFormats,
        selected: _settings.formats,
        hasAll: true,
        onConfirm: _settings.setFormats,
      );

  Future<void> _editEncodings() => _showMultiSelect(
        title: AppLocalizations.of(context).subtitlePreferredEncoding,
        options: wyzieEncodings,
        selected: _settings.encodings,
        hasAll: true,
        onConfirm: _settings.setEncodings,
      );

  Future<void> _showMultiSelect({
    required String title,
    required Map<String, String> options,
    required Set<String> selected,
    required bool hasAll,
    required Future<void> Function(Set<String>) onConfirm,
  }) async {
    final l10n = AppLocalizations.of(context);
    var temp = Set<String>.from(selected);
    await showAppDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            void toggle(String key, bool on) {
              setState(() {
                if (on) {
                  temp.remove('all');
                  temp.add(key);
                } else {
                  temp.remove(key);
                }
              });
            }

            return AlertDialog(
              title: Text(title),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: ListView(
                  children: [
                    if (hasAll)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: temp.contains('all'),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            temp = {'all'};
                          } else {
                            temp.remove('all');
                          }
                        }),
                        title: Text(l10n.commonAll,
                            style: const TextStyle(fontSize: 14)),
                      ),
                    for (final e in options.entries)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: temp.contains(e.key),
                        onChanged: (v) => toggle(e.key, v == true),
                        title: Text(e.value, style: const TextStyle(fontSize: 14)),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onConfirm(temp);
                  },
                  child: Text(l10n.commonConfirm),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// 自定义字幕接口卡片：开关（互斥启用）+ 名称/地址 + 编辑 / 删除菜单。
class _CustomEndpointCard extends StatelessWidget {
  final String name;
  final String url;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomEndpointCard({
    required this.name,
    required this.url,
    required this.enabled,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Switch(value: enabled, onChanged: onToggle),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    url,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.commonMoreActions,
              icon: const MaterialSymbolIcon(MaterialSymbol.moreVert),
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.commonEdit),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.commonDelete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 还没有自定义接口时的引导文案（空列表不显示分组标题）。
class _CustomEndpointEmptyState extends StatelessWidget {
  const _CustomEndpointEmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            l10n.subtitleCustomEndpointEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.subtitleCustomEndpointEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 字幕设置页右下角速拨按钮：添加接口 / 测试当前启用的接口。
///
/// 只在自定义字幕来源下由页面挂到 Scaffold；没有启用接口时「测试连接」置灰。
class SubtitleCustomSourceFab extends StatefulWidget {
  const SubtitleCustomSourceFab({super.key, this.customApi});

  /// 测试注入的自定义源客户端（不传则自建，由本组件关闭）
  final CustomSubtitleApi? customApi;

  @override
  State<SubtitleCustomSourceFab> createState() =>
      _SubtitleCustomSourceFabState();
}

class _SubtitleCustomSourceFabState extends State<SubtitleCustomSourceFab> {
  late final bool _ownsCustomApi = widget.customApi == null;
  late final CustomSubtitleApi _customApi =
      widget.customApi ?? CustomSubtitleApi();

  SubtitleSourceSettings get _source => SubtitleSourceSettings.instance;

  @override
  void dispose() {
    if (_ownsCustomApi) _customApi.close();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    final result = await showAppDialog<({String name, String url})>(
      context: context,
      builder: (_) => _CustomEndpointDialog(
        isEditing: false,
        onGetHelp: () => _launchExternalUrl(_customUrlHelpUrl),
      ),
    );
    if (result == null) return;
    await _source.addCustomSource(
      name: result.name,
      urlTemplate: result.url,
    );
  }

  /// 测试当前启用的接口：让用户填一个片名，请求一次并报告结果。
  ///
  /// 不预置片名：不同接口对「测试」这类假片名的返回差别很大，报错会误导用户。
  Future<void> _testActiveSource() async {
    final active = _source.activeCustomSource;
    if (active == null) return;
    final l10n = AppLocalizations.of(context);
    final query = await showAppDialog<String>(
      context: context,
      builder: (_) => _CustomTestDialog(
        endpointName: _customEndpointDisplayName(l10n, active),
      ),
    );
    if (query == null || query.trim().isEmpty) return;
    if (!mounted) return;
    final currentL10n = AppLocalizations.of(context);
    _snack(currentL10n.subtitleTesting);
    try {
      final entries = await _customApi.search(
        urlTemplate: active.urlTemplate,
        query: query.trim(),
      );
      if (!mounted) return;
      _snack(
        entries.isEmpty
            ? currentL10n.subtitleTestNoResult
            : currentL10n.subtitleTestOk(entries.length),
      );
    } on CustomSubtitleApiException catch (e) {
      if (!mounted) return;
      _snack(customSubtitleErrorText(currentL10n, e));
    } catch (e) {
      if (!mounted) return;
      _snack(currentL10n.subtitleTestFailed('$e'));
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 2200),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _source,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final hasActive = _source.activeCustomSource != null;
        return SpeedDialFab(
          heroTag: 'subtitle_custom_source_fab',
          actions: [
            SpeedDialAction(
              icon: MaterialSymbol.add,
              label: l10n.subtitleCustomEndpointAdd,
              onTap: _openAddDialog,
            ),
            SpeedDialAction(
              icon: MaterialSymbol.networkCheck,
              label: l10n.commonTestConnection,
              enabled: hasActive,
              onTap: _testActiveSource,
            ),
          ],
        );
      },
    );
  }
}

/// WYZIE API 密钥编辑弹窗。
///
/// 输入框控制器由弹窗自身持有（initState 建 / dispose 释放），随路由完全卸载
/// 时才 dispose——避免在 `showAppDialog` 返回后立即手动 dispose 控制器，被
/// 退出动画期间的 TextField 继续引用导致「TextEditingController used after
/// being disposed」红屏。
class _ApiKeyDialog extends StatefulWidget {
  final String initialKey;
  final VoidCallback onGetKey;
  final ValueChanged<String> onConfirm;

  const _ApiKeyDialog({
    required this.initialKey,
    required this.onGetKey,
    required this.onConfirm,
  });

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialKey);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.subtitleWyzieApiKey),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.subtitlePasteKeyHint,
              isDense: true,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onGetKey,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.subtitleHowToGetKey),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.onConfirm(_ctrl.text);
          },
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}

/// 字幕来源选择弹窗：动态拉取 `/sources`（含免费/付费分层与密钥状态），
/// 拉取失败回退静态来源表；支持刷新。
class _WyzieSourcesDialog extends StatefulWidget {
  final WyzieApi api;
  final String apiKey;
  final Set<String> selected;
  final WyzieSourcesResponse? cachedResponse;
  final ValueChanged<WyzieSourcesResponse> onResponse;

  const _WyzieSourcesDialog({
    required this.api,
    required this.apiKey,
    required this.selected,
    required this.cachedResponse,
    required this.onResponse,
  });

  @override
  State<_WyzieSourcesDialog> createState() => _WyzieSourcesDialogState();
}

class _WyzieSourcesDialogState extends State<_WyzieSourcesDialog> {
  bool _loading = false;
  WyzieSourcesResponse? _response;
  late Set<String> _temp;

  @override
  void initState() {
    super.initState();
    _response = widget.cachedResponse;
    _temp = Set<String>.from(widget.selected);
    if (_response == null) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await widget.api.getSources(apiKey: widget.apiKey);
      if (!mounted) return;
      setState(() => _response = resp);
      widget.onResponse(resp);
    } catch (_) {
      // 拉取失败回退静态来源表
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<WyzieSourceItem> get _items {
    final tiered = _response?.tiered;
    if (tiered != null && tiered.isNotEmpty) return tiered;
    return wyzieFallbackSources.entries
        .where((e) => e.key != 'all')
        .map(
          (e) => WyzieSourceItem(
            key: e.key,
            name: e.value,
            tier: wyzieFallbackIsFree(e.key) ? 'free' : 'paid',
          ),
        )
        .toList();
  }

  void _toggle(String key, bool on) {
    setState(() {
      if (on) {
        _temp.remove('all');
        _temp.add(key);
      } else {
        _temp.remove(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final freeItems = _items.where((i) => i.isFree).toList();
    final paidItems = _items.where((i) => !i.isFree).toList();
    final keyInfo = _response?.key;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(l10n.subtitleSourceSection)),
          IconButton(
            onPressed: _loading ? null : _load,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            tooltip: l10n.commonRefresh,
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: ListView(
          children: [
            if (keyInfo != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  keyInfo.valid
                      ? l10n.subtitleKeyType(
                          keyInfo.type.isNotEmpty
                              ? keyInfo.type
                              : l10n.commonUnknown,
                        )
                      : l10n.subtitleKeyInvalid,
                  style: TextStyle(
                    fontSize: 12,
                    color: keyInfo.valid ? scheme.primary : scheme.error,
                  ),
                ),
              ),
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: _temp.contains('all'),
              onChanged: (v) => setState(() {
                if (v == true) {
                  _temp = {'all'};
                } else {
                  _temp.remove('all');
                }
              }),
              title: Text(l10n.commonAll,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            if (freeItems.isNotEmpty) ...[
              _groupLabel(l10n.subtitleFreeSource),
              for (final item in freeItems) _sourceTile(item),
            ],
            if (paidItems.isNotEmpty) ...[
              _groupLabel(l10n.subtitlePaidSource),
              for (final item in paidItems) _sourceTile(item),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_temp),
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }

  Widget _groupLabel(String label) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: TextStyle(fontSize: 13, color: scheme.primary, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sourceTile(WyzieSourceItem item) {
    return CheckboxListTile(
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      value: !_temp.contains('all') && _temp.contains(item.key),
      onChanged: item.available ? (v) => _toggle(item.key, v == true) : null,
      title: Row(
        children: [
          Flexible(
            child: Text(
              item.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          if (!item.available) ...[
            const SizedBox(width: 6),
            Icon(Icons.lock, size: 15, color: Theme.of(context).colorScheme.error),
          ],
        ],
      ),
    );
  }
}

/// 自定义接口添加 / 编辑弹窗（控制器随路由卸载释放，同 [_ApiKeyDialog] 的约定）。
///
/// 底部带「如何自定义接口地址」教程入口（对齐密钥弹窗的「如何获取密钥」），
/// 点了用外部浏览器打开用户提供的飞书文档。
class _CustomEndpointDialog extends StatefulWidget {
  final bool isEditing;
  final String initialName;
  final String initialUrl;
  final VoidCallback onGetHelp;

  const _CustomEndpointDialog({
    required this.isEditing,
    this.initialName = '',
    this.initialUrl = '',
    required this.onGetHelp,
  });

  @override
  State<_CustomEndpointDialog> createState() => _CustomEndpointDialogState();
}

class _CustomEndpointDialogState extends State<_CustomEndpointDialog> {
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _urlCtrl =
      TextEditingController(text: widget.initialUrl);

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(_onChanged);
    _urlCtrl.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  bool get _canSubmit =>
      _nameCtrl.text.trim().isNotEmpty && _urlCtrl.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop((
      name: _nameCtrl.text,
      url: _urlCtrl.text,
    ));
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onChanged);
    _urlCtrl.removeListener(_onChanged);
    _nameCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.isEditing
            ? l10n.subtitleCustomEndpointEdit
            : l10n.subtitleCustomEndpointAdd,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.subtitleCustomEndpointNameLabel,
              hintText: l10n.subtitleCustomEndpointNameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: l10n.subtitleApiEndpoint,
              hintText: 'https://example.com/subtitle?name={name}',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.subtitlePlaceholderHelp('{name}'),
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onGetHelp,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.subtitleHowToCustomEndpoint),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: Text(
            widget.isEditing ? l10n.commonSave : l10n.commonAdd,
          ),
        ),
      ],
    );
  }
}

/// 测试连接弹窗：让用户填一个用于试搜的片名。
class _CustomTestDialog extends StatefulWidget {
  /// 当前启用的接口名（显示在弹窗里，避免测错接口）
  final String endpointName;

  const _CustomTestDialog({required this.endpointName});

  @override
  State<_CustomTestDialog> createState() => _CustomTestDialogState();
}

class _CustomTestDialogState extends State<_CustomTestDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.commonTestConnection),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.subtitleTestActiveEndpoint(widget.endpointName),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.subtitleTestNameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.subtitleTestNameDesc,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text),
          child: Text(l10n.commonTest),
        ),
      ],
    );
  }
}
