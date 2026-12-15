import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/models/subtitle_dir.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/storage_root_selector.dart';

/// 弹幕文件合并 — 本地文件选择页。
///
/// 新开整页目录浏览器：存储卷 / 当前路径 / 上级 + 目录与当前目录的 `.xml`
/// 文件（可多选）。确认后把选中的文件引用返回给合并页；不复用播放器的
/// 本地弹幕单选选择器。
class DanmakuMergeLocalPickerPage extends StatefulWidget {
  const DanmakuMergeLocalPickerPage({super.key});

  @override
  State<DanmakuMergeLocalPickerPage> createState() =>
      _DanmakuMergeLocalPickerPageState();
}

class _DanmakuMergeLocalPickerPageState
    extends State<DanmakuMergeLocalPickerPage> {
  static const _defaultRoot = '/storage/emulated/0';

  String _currentPath = _defaultRoot;
  List<SubtitleDirEntry> _entries = const [];
  final Set<String> _selected = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _openFolder(_defaultRoot, initial: true);
  }

  static bool _isXml(String name) => name.toLowerCase().endsWith('.xml');

  Future<void> _openFolder(String path, {bool initial = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final entries = await DeviceServices.listDirectory(path);
    if (!mounted) return;
    if (entries == null) {
      final l10n = AppLocalizations.of(context);
      if (initial || _entries.isEmpty) {
        setState(() {
          _loading = false;
          _error = l10n.directoryPickerUnreadable;
        });
      } else {
        // 读不了新目录就保留当前列表，避免把界面落到不可读路径上。
        setState(() => _loading = false);
        _toast(l10n.directoryPickerUnreadable);
      }
      return;
    }
    final filtered = entries
        .where((e) => e.isDirectory || _isXml(e.name))
        .toList(growable: false);
    setState(() {
      _currentPath = path;
      _entries = sortSubtitleDirEntries(filtered, SubtitleDirSort.name);
      _selected.clear();
      _loading = false;
    });
  }

  String? get _parent {
    final norm = _currentPath.endsWith('/')
        ? _currentPath.substring(0, _currentPath.length - 1)
        : _currentPath;
    final idx = norm.lastIndexOf('/');
    if (idx <= 0) return null;
    return norm.substring(0, idx);
  }

  void _toggle(DanmakuMergeFileRef file) {
    setState(() {
      if (_selected.contains(file.path)) {
        _selected.remove(file.path);
      } else {
        _selected.add(file.path);
      }
    });
  }

  List<SubtitleDirEntry> get _selectableFiles =>
      _entries.where((entry) => !entry.isDirectory).toList(growable: false);

  void _selectAll() {
    setState(() {
      _selected.addAll(_selectableFiles.map((entry) => entry.path));
    });
  }

  void _invertSelection() {
    setState(() {
      for (final entry in _selectableFiles) {
        if (!_selected.remove(entry.path)) {
          _selected.add(entry.path);
        }
      }
    });
  }

  void _confirm() {
    final files = <DanmakuMergeFileRef>[
      for (final entry in _entries)
        if (!entry.isDirectory && _selected.contains(entry.path))
          DanmakuMergeFileRef(
            path: entry.path,
            name: entry.name,
            source: DanmakuMergeSource.local,
          ),
    ];
    Navigator.of(context).pop(files);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.danmakuMergeLocalTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StorageRootSelector(
                  currentPath: _currentPath,
                  onRootSelected: (path) => _openFolder(path),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _parent == null
                          ? null
                          : () => _openFolder(_parent!),
                      tooltip: l10n.commonGoUp,
                      icon: const MaterialSymbolIcon(MaterialSymbol.arrowUpward),
                    ),
                    Expanded(
                      child: Text(
                        _currentPath,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!_loading &&
                    _error == null &&
                    _selectableFiles.isNotEmpty)
                  Row(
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
              ],
            ),
          ),
          const Divider(height: 1),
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
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.danmakuMergeLocalEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: _entries.length,
      itemBuilder: (context, index) {
        final entry = _entries[index];
        if (entry.isDirectory) {
          return ListTile(
            dense: true,
            leading: MaterialSymbolIcon(
              MaterialSymbol.folder,
              size: 22,
              color: scheme.onSurfaceVariant,
            ),
            title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: MaterialSymbolIcon(
              MaterialSymbol.chevronRight,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            onTap: () => _openFolder(entry.path),
          );
        }
        final file = DanmakuMergeFileRef(
          path: entry.path,
          name: entry.name,
          source: DanmakuMergeSource.local,
        );
        return CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          value: _selected.contains(entry.path),
          onChanged: (_) => _toggle(file),
          title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}
