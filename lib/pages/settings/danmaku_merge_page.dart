import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/pages/settings/danmaku_merge_cache_picker_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_local_picker_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_preview_page.dart';
import 'package:moumou/services/background_task_queue.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/services/download/download_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/directory_picker_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/marquee_text.dart';
import 'package:moumou/widgets/speed_dial_fab.dart';
import 'package:url_launcher/url_launcher.dart';

/// 弹幕文件合并的使用教程地址（作者撰写的飞书文档）。
const String kDanmakuMergeGuideUrl =
    'https://acnmwaofo249.feishu.cn/wiki/HGjgwe8xmij8aEk1OeAczgXNnQc?from=from_copylink';

/// 弹幕文件合并页。
///
/// 第一版流程：从本地或已缓存弹幕中添加多个 XML 文件 → 合并 → 输出到
/// 下载目录。时间轴按各文件原有时间直接拼接（偏移 0）、不做文本去重。
/// 本地选择与缓存选择都进入同一份待合并列表，来源只用于展示。
class DanmakuMergePage extends StatefulWidget {
  const DanmakuMergePage({super.key});

  @override
  State<DanmakuMergePage> createState() => _DanmakuMergePageState();
}

class _DanmakuMergePageState extends State<DanmakuMergePage> {
  final List<DanmakuMergeFileRef> _files = [];
  final Map<String, DanmakuMergeFileStats?> _stats = {};
  final Map<String, BackgroundTaskHandle<DanmakuMergeFileStats?>>
      _statsHandles = {};
  final Set<String> _statsLoading = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    DownloadSettings.instance.ensureLoaded().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _pickDir() async {
    final picked = await showDirectoryPickerDialog(context);
    if (picked != null) {
      await DownloadSettings.instance.setDirectory(picked);
      if (mounted) setState(() {});
    }
  }

  Future<void> _pickLocal() async {
    final files = await Navigator.of(context).push<List<DanmakuMergeFileRef>>(
      MaterialPageRoute(
        builder: (_) => const DanmakuMergeLocalPickerPage(),
      ),
    );
    if (!mounted || files == null) return;
    _addFiles(files);
  }

  Future<void> _pickCache() async {
    final files = await Navigator.of(context).push<List<DanmakuMergeFileRef>>(
      MaterialPageRoute(
        builder: (_) => const DanmakuMergeCachePickerPage(),
      ),
    );
    if (!mounted || files == null) return;
    _addFiles(files);
  }

  void _addFiles(List<DanmakuMergeFileRef> files) {
    if (files.isEmpty) return;
    final existing = {for (final file in _files) file.path};
    final added = <DanmakuMergeFileRef>[];
    for (final file in files) {
      if (existing.add(file.path)) added.add(file);
    }
    if (added.isEmpty) return;
    setState(() {
      _files.addAll(added);
      for (final file in added) {
        _statsLoading.add(file.path);
      }
    });
    for (final file in added) {
      _loadStats(file.path);
    }
  }

  Future<void> _loadStats(String path) async {
    final handle = DanmakuMergeService.readFileStats(path);
    _statsHandles[path] = handle;
    DanmakuMergeFileStats? stats;
    try {
      stats = await handle.future;
    } on BackgroundTaskCancelled {
      return;
    } catch (_) {
      stats = null;
    }
    if (!mounted) return;
    if (_statsHandles[path] != handle) return;
    if (!_files.any((file) => file.path == path)) return;
    _statsHandles.remove(path);
    setState(() {
      _statsLoading.remove(path);
      _stats[path] = stats;
    });
  }

  void _remove(DanmakuMergeFileRef file) {
    final handle = _statsHandles.remove(file.path);
    handle?.cancel();
    setState(() {
      _files.remove(file);
      _stats.remove(file.path);
      _statsLoading.remove(file.path);
    });
  }

  void _clearFiles() {
    for (final handle in _statsHandles.values) {
      handle.cancel();
    }
    _statsHandles.clear();
    setState(() {
      _files.clear();
      _stats.clear();
      _statsLoading.clear();
    });
  }

  @override
  void dispose() {
    for (final handle in _statsHandles.values) {
      handle.cancel();
    }
    _statsHandles.clear();
    super.dispose();
  }

  Future<void> _openPreview(DanmakuMergeFileRef file) async {
    if (_busy) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DanmakuMergePreviewPage(file: file),
      ),
    );
  }

  Future<void> _openGuide() async {
    final l10n = AppLocalizations.of(context);
    if (kDanmakuMergeGuideUrl.isEmpty) {
      _toast(l10n.danmakuMergeGuidePending);
      return;
    }
    final uri = Uri.parse(kDanmakuMergeGuideUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!mounted) return;
    _toast(l10n.settingsAboutCannotOpenLink);
  }

  Future<void> _merge() async {
    if (_busy || _files.length < 2) return;
    final l10n = AppLocalizations.of(context);
    if (!DownloadSettings.instance.hasDirectory) {
      _toast(l10n.downloadSetDirFirst);
      await _pickDir();
      if (!mounted || !DownloadSettings.instance.directoryExists) return;
    } else if (!DownloadSettings.instance.directoryExists) {
      _toast(l10n.downloadDirGone);
      await _pickDir();
      if (!mounted || !DownloadSettings.instance.directoryExists) return;
    }
    final outputName = await _askOutputName();
    if (!mounted || outputName == null) return;

    final outputDir = DownloadSettings.instance.directory;
    setState(() => _busy = true);
    DanmakuMergeResult? result;
    try {
      result = await DanmakuMergeService.mergeFiles(
        files: _files.toList(),
        outputDir: outputDir,
        fileName: outputName,
      );
    } on DanmakuMergeException catch (e) {
      if (!mounted) return;
      _toast(l10n.danmakuMergeInvalidFile(e.fileName));
    } catch (e) {
      if (!mounted) return;
      _toast(l10n.danmakuMergeFailedWith('$e'));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != null) await _showDone(result);
  }

  Future<String?> _askOutputName() {
    return showAppDialog<String>(
      context: context,
      builder: (_) => _OutputNameDialog(
        initialName: DanmakuMergeService.defaultOutputBaseName(_files),
      ),
    );
  }

  Future<void> _showDone(DanmakuMergeResult result) async {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    await showAppDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.danmakuMergeDoneTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.danmakuMergeDoneCount(result.count)),
            const SizedBox(height: 12),
            Text(
              l10n.commonPath,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            SelectableText(result.outputPath, style: const TextStyle(fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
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

  String _sourceLabel(AppLocalizations l10n, DanmakuMergeSource source) {
    return switch (source) {
      DanmakuMergeSource.local => l10n.danmakuMergeSourceLocal,
      DanmakuMergeSource.networkCache => l10n.danmakuMergeSourceNetwork,
      DanmakuMergeSource.bilibiliCache => l10n.danmakuMergeSourceBilibili,
    };
  }

  List<Widget> _buildFileTags(
    AppLocalizations l10n,
    DanmakuMergeFileRef file,
    ColorScheme scheme,
  ) {
    final tags = <Widget>[
      _buildTag(
        _sourceLabel(l10n, file.source),
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    ];
    if (_statsLoading.contains(file.path) || !_stats.containsKey(file.path)) {
      tags.add(
        _buildTag(
          l10n.danmakuMergeFileStatsLoading,
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        ),
      );
      return tags;
    }
    final stats = _stats[file.path];
    if (stats == null) {
      tags.add(
        _buildTag(
          l10n.danmakuMergeFileUnreadable,
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
      );
      return tags;
    }
    tags.add(
      _buildTag(
        l10n.danmakuMergeFileCount(stats.count),
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    );
    tags.add(
      _buildTag(
        l10n.danmakuMergeFileLast(
          formatDuration((stats.lastTime * 1000).round()),
        ),
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    );
    return tags;
  }

  Widget _buildTag(String text, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, height: 1.2, color: foreground),
      ),
    );
  }

  Widget _buildFileCard(
    AppLocalizations l10n,
    ColorScheme scheme,
    DanmakuMergeFileRef file,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: _busy ? null : () => _openPreview(file),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MaterialSymbolIcon(
                MaterialSymbol.description,
                size: 24,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MarqueeText(
                      text: file.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: _buildFileTags(l10n, file, scheme),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _busy ? null : () => _remove(file),
                tooltip: l10n.danmakuMergeRemove,
                icon: const MaterialSymbolIcon(MaterialSymbol.close, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDanmakuMerge)),
      body: Column(
        children: [
          _buildOutputDirBar(l10n, scheme),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 96),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.danmakuMergeSelectedTitle(_files.length),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (_files.isNotEmpty)
                      TextButton(
                        onPressed: _busy ? null : _clearFiles,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(l10n.danmakuMergeClear),
                      ),
                  ],
                ),
                if (_files.isEmpty)
                  _buildEmptyState(l10n, scheme)
                else ...[
                  const SizedBox(height: 8),
                  for (final file in _files)
                    _buildFileCard(l10n, scheme, file),
                  if (_files.length < 2)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.danmakuMergeNeedTwo,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: SpeedDialFab(
        heroTag: 'danmaku_merge_pick_fab',
        actions: [
          SpeedDialAction(
            icon: MaterialSymbol.folder,
            label: l10n.danmakuMergePickLocal,
            enabled: !_busy,
            onTap: _pickLocal,
          ),
          SpeedDialAction(
            icon: MaterialSymbol.download,
            label: l10n.danmakuMergePickCache,
            enabled: !_busy,
            onTap: _pickCache,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_busy || _files.length < 2) ? null : _merge,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const MaterialSymbolIcon(MaterialSymbol.merge, size: 18),
                  label: Text(
                    _busy
                        ? l10n.danmakuMergeMerging
                        : l10n.danmakuMergeAction,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _openGuide,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                icon: const Icon(Icons.help_outline, size: 16),
                label: Text(l10n.danmakuMergeGuide),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOutputDirBar(AppLocalizations l10n, ColorScheme scheme) {
    final dirName = DownloadSettings.instance.directoryName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            MaterialSymbolIcon(
              MaterialSymbol.folder,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Text(
              l10n.danmakuMergeOutputDir,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                dirName.isEmpty ? l10n.downloadNoDir : dirName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _pickDir,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(l10n.downloadSetDir),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          MaterialSymbolIcon(
            MaterialSymbol.merge,
            size: 44,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.danmakuMergeEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.danmakuMergeNeedTwo,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// 输出文件名弹窗：默认填入首个文件基名加「_合并」，确定后返回规范化的文件名。
class _OutputNameDialog extends StatefulWidget {
  final String initialName;

  const _OutputNameDialog({required this.initialName});

  @override
  State<_OutputNameDialog> createState() => _OutputNameDialogState();
}

class _OutputNameDialogState extends State<_OutputNameDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    try {
      final name = DanmakuMergeService.normalizeOutputFileName(
        _controller.text,
      );
      Navigator.of(context).pop(name);
    } on FormatException {
      setState(() => _error = l10n.danmakuMergeNameInvalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.danmakuMergeNameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n.danmakuMergeNameLabel,
          suffixText: '.xml',
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}
