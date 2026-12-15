import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/settings_search.dart';
import 'package:moumou/pages/bilibili/bili_danmaku_download_page.dart';
import 'package:moumou/pages/bilibili/bili_login_page.dart';
import 'package:moumou/pages/bilibili/bili_user_page.dart';
import 'package:moumou/pages/bilibili/bili_video_download_page.dart';
import 'package:moumou/pages/download/download_manager_page.dart';
import 'package:moumou/pages/settings/about_page.dart';
import 'package:moumou/pages/settings/appearance_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_page.dart';
import 'package:moumou/pages/settings/danmaku_server_page.dart';
import 'package:moumou/pages/settings/device_info_page.dart';
import 'package:moumou/pages/settings/font_page.dart';
import 'package:moumou/pages/settings/media_scan_settings_page.dart';
import 'package:moumou/pages/settings/playback_history_page.dart';
import 'package:moumou/pages/settings/player_settings_page.dart';
import 'package:moumou/pages/settings/settings_search_catalog.dart';
import 'package:moumou/pages/subtitle/subtitle_download_page.dart';
import 'package:moumou/pages/subtitle/subtitle_settings_page.dart';
import 'package:moumou/pages/vault/vault_gate_page.dart';
import 'package:moumou/services/bilibili/bili_account.dart';
import 'package:moumou/services/settings_search_history.dart';
import 'package:moumou/theme/theme_controller.dart';
import 'package:moumou/widgets/language_picker_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_search_anchor.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 设置搜索页：顶部搜索框 + 结果列表，空查询时给一组建议词。
///
/// 结果点按后通过 [SettingsSearchNavigation] 把锚点 id 带给目标页，对应
/// [SettingsSearchAnchor] 会滚动到该设置项并短暂高亮。
class SettingsSearchPage extends StatefulWidget {
  final ThemeController controller;

  const SettingsSearchPage({super.key, required this.controller});

  @override
  State<SettingsSearchPage> createState() => _SettingsSearchPageState();
}

class _SettingsSearchPageState extends State<SettingsSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    unawaited(SettingsSearchHistory.instance.ensureLoaded());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);
  }

  void _recordSearch(String value) {
    if (value.trim().isEmpty) return;
    unawaited(SettingsSearchHistory.instance.add(value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = buildSettingsSearchItems(l10n);
    final results = searchSettings(
      [for (final item in items) item.entry],
      _query,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSearchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (value) {
                _recordSearch(value);
                FocusScope.of(context).unfocus();
              },
              decoration: InputDecoration(
                hintText: l10n.settingsSearchHint,
                prefixIcon: const MaterialSymbolIcon(MaterialSymbol.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.commonClearSearch,
                        icon: const MaterialSymbolIcon(MaterialSymbol.clear),
                        onPressed: () => _setQuery(''),
                      ),
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _query.trim().isEmpty
                ? ListenableBuilder(
                    listenable: SettingsSearchHistory.instance,
                    builder: (context, _) => _buildHistory(context, l10n),
                  )
                : results.isEmpty
                    ? _buildEmpty(context, l10n)
                    : _buildResults(context, items, results),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context, AppLocalizations l10n) {
    final history = SettingsSearchHistory.instance;
    final entries = history.entries;
    if (entries.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.settingsSearchHistory,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () => history.clear(),
              child: Text(l10n.commonClearAll),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final query in entries)
              ActionChip(
                avatar: const MaterialSymbolIcon(
                  MaterialSymbol.history,
                  size: 16,
                ),
                label: Text(query),
                onPressed: () => _setQuery(query),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MaterialSymbolIcon(
              MaterialSymbol.searchOff,
              size: 56,
              color: scheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.settingsSearchNoResult,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<SettingsSearchItem> items,
    List<SettingsSearchResult> results,
  ) {
    final byId = {for (final item in items) item.entry.id: item};
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        final entry = result.entry;
        final item = byId[entry.id];
        if (item == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SettingsCard(
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: MaterialSymbolIcon(
                  MaterialSymbol.settings,
                  size: 21,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: _buildHighlightedTitle(context, entry.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.category,
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              trailing: MaterialSymbolIcon(
                MaterialSymbol.chevronRight,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => _open(item),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHighlightedTitle(BuildContext context, String title) {
    const baseStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final tokens = _query
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return Text(title, style: baseStyle);
    final pattern = RegExp(
      tokens.map(RegExp.escape).join('|'),
      caseSensitive: false,
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final match in pattern.allMatches(title)) {
      if (match.start > last) {
        spans.add(TextSpan(text: title.substring(last, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      last = match.end;
    }
    if (last < title.length) {
      spans.add(TextSpan(text: title.substring(last)));
    }
    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Future<void> _open(SettingsSearchItem item) async {
    final query = _query.trim();
    if (query.isNotEmpty) {
      await SettingsSearchHistory.instance.add(query);
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (item.requiresBiliLogin && !BiliAccount.instance.isLogin) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.settingsLoginRequired)));
      return;
    }
    FocusScope.of(context).unfocus();
    final anchor = item.anchorId;
    if (anchor != null) {
      SettingsSearchNavigation.open(anchor);
    } else {
      SettingsSearchNavigation.reset();
    }
    if (item.destination == SettingsSearchDestination.language) {
      await showLanguagePickerDialog(context);
      return;
    }
    final page = _pageFor(item.destination);
    if (page == null) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget? _pageFor(SettingsSearchDestination destination) {
    switch (destination) {
      case SettingsSearchDestination.account:
        return BiliAccount.instance.isLogin
            ? const BiliUserPage()
            : const BiliLoginPage();
      case SettingsSearchDestination.appearance:
        return AppearancePage(controller: widget.controller);
      case SettingsSearchDestination.playerSettings:
        return const PlayerSettingsPage();
      case SettingsSearchDestination.playbackHistory:
        return const PlaybackHistoryPage();
      case SettingsSearchDestination.mediaScan:
        return const MediaScanSettingsPage();
      case SettingsSearchDestination.vault:
        return const VaultGatePage();
      case SettingsSearchDestination.danmakuServer:
        return const DanmakuServerPage();
      case SettingsSearchDestination.danmakuMerge:
        return const DanmakuMergePage();
      case SettingsSearchDestination.language:
        return null;
      case SettingsSearchDestination.biliDanmakuDownload:
        return const BiliDanmakuDownloadPage();
      case SettingsSearchDestination.biliVideoDownload:
        return const BiliVideoDownloadPage();
      case SettingsSearchDestination.subtitleDownload:
        return const SubtitleDownloadPage();
      case SettingsSearchDestination.subtitleSettings:
        return const SubtitleSettingsPage();
      case SettingsSearchDestination.downloadManager:
        return const DownloadManagerPage();
      case SettingsSearchDestination.deviceInfo:
        return const DeviceInfoPage();
      case SettingsSearchDestination.about:
        return const AboutPage();
      case SettingsSearchDestination.fontSettings:
        return const FontSettingsPage();
    }
  }
}
