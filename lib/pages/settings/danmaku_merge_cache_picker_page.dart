import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

/// 弹幕文件合并 — 已缓存弹幕选择页。
///
/// 进入后先显示查找提示，异步扫描网络弹幕缓存与 B 站原声缓存，再按来源
/// 分组列出 `.xml` 文件供多选。确认后把选中的文件引用返回给合并页。
class DanmakuMergeCachePickerPage extends StatefulWidget {
  const DanmakuMergeCachePickerPage({super.key});

  @override
  State<DanmakuMergeCachePickerPage> createState() =>
      _DanmakuMergeCachePickerPageState();
}

class _DanmakuMergeCachePickerPageState
    extends State<DanmakuMergeCachePickerPage> {
  bool _loading = true;
  List<DanmakuMergeFileRef> _files = const [];
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final files = await DanmakuMergeService.listCachedFiles();
    if (!mounted) return;
    setState(() {
      _files = files;
      _loading = false;
    });
  }

  void _confirm() {
    final files = [
      for (final file in _files)
        if (_selected.contains(file.path)) file,
    ];
    Navigator.of(context).pop(files);
  }

  void _selectAll() {
    setState(() {
      _selected.addAll(_files.map((file) => file.path));
    });
  }

  void _invertSelection() {
    setState(() {
      for (final file in _files) {
        if (!_selected.remove(file.path)) {
          _selected.add(file.path);
        }
      }
    });
  }

  String _sourceLabel(AppLocalizations l10n, DanmakuMergeSource source) {
    return switch (source) {
      DanmakuMergeSource.networkCache => l10n.danmakuMergeSourceNetwork,
      DanmakuMergeSource.bilibiliCache => l10n.danmakuMergeSourceBilibili,
      DanmakuMergeSource.local => l10n.danmakuMergeSourceLocal,
    };
  }

  /// 扁平化分组行：来源标题（[DanmakuMergeSource]）与文件（[DanmakuMergeFileRef]）。
  List<Object> get _rows {
    final rows = <Object>[];
    for (final source in const [
      DanmakuMergeSource.networkCache,
      DanmakuMergeSource.bilibiliCache,
    ]) {
      final files = _files.where((f) => f.source == source).toList();
      if (files.isEmpty) continue;
      rows.add(source);
      rows.addAll(files);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.danmakuMergeCacheTitle)),
      body: Column(
        children: [
          if (!_loading && _files.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _selectAll,
                    style: _actionButtonStyle(),
                    child: Text(l10n.commonSelectAll),
                  ),
                  TextButton(
                    onPressed: _invertSelection,
                    style: _actionButtonStyle(),
                    child: Text(l10n.fileSelectionInvert),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildBody(l10n, scheme)),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_loading || _selected.isEmpty) ? null : _confirm,
                  child: Text(l10n.danmakuMergeAddSelected(_selected.length)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _actionButtonStyle() {
    return TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildBody(AppLocalizations l10n, ColorScheme scheme) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.danmakuMergeCacheLoading,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    if (_files.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialSymbolIcon(
                MaterialSymbol.download,
                size: 44,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.danmakuMergeCacheEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.danmakuMergeCacheEmptyHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }
    final rows = _rows;
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is DanmakuMergeSource) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              _sourceLabel(l10n, row),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final file = row as DanmakuMergeFileRef;
        return CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          value: _selected.contains(file.path),
          onChanged: (_) => setState(() {
            if (_selected.contains(file.path)) {
              _selected.remove(file.path);
            } else {
              _selected.add(file.path);
            }
          }),
          title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}
