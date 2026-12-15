import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/pages/settings/danmaku_merge_cache_picker_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_local_picker_page.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/services/download/download_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/directory_picker_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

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
    setState(() => _files.addAll(added));
  }

  void _remove(DanmakuMergeFileRef file) {
    setState(() => _files.remove(file));
  }

  void _clearFiles() {
    setState(() => _files.clear());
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

  MaterialSymbol _sourceIcon(DanmakuMergeSource source) {
    return switch (source) {
      DanmakuMergeSource.local => MaterialSymbol.folder,
      DanmakuMergeSource.networkCache => MaterialSymbol.cloud,
      DanmakuMergeSource.bilibiliCache => MaterialSymbol.videoLibrary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDanmakuMerge)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Row(
                children: [
                  Expanded(
                    child: _buildPickTile(
                      l10n.danmakuMergePickLocal,
                      MaterialSymbol.folder,
                      _pickLocal,
                      scheme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildPickTile(
                      l10n.danmakuMergePickCache,
                      MaterialSymbol.download,
                      _pickCache,
                      scheme,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildOutputDirRow(l10n, scheme),
          const SizedBox(height: 16),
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
                  child: Text(l10n.danmakuMergeClear),
                ),
            ],
          ),
          if (_files.isEmpty)
            _buildEmptyState(l10n, scheme)
          else ...[
            const SizedBox(height: 8),
            for (final file in _files)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: MaterialSymbolIcon(
                    _sourceIcon(file.source),
                    size: 22,
                    color: scheme.onSurfaceVariant,
                  ),
                  title: Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: Text(
                    _sourceLabel(l10n, file.source),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: IconButton(
                    onPressed: _busy ? null : () => _remove(file),
                    tooltip: l10n.danmakuMergeRemove,
                    icon: const MaterialSymbolIcon(MaterialSymbol.close, size: 20),
                  ),
                ),
              ),
            if (_files.length < 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.danmakuMergeNeedTwo,
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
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
        ),
      ),
    );
  }

  Widget _buildPickTile(
    String label,
    MaterialSymbol icon,
    VoidCallback onTap,
    ColorScheme scheme,
  ) {
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _busy ? null : onTap,
        child: SizedBox(
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MaterialSymbolIcon(
                icon,
                size: 24,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOutputDirRow(AppLocalizations l10n, ColorScheme scheme) {
    final dirName = DownloadSettings.instance.directoryName;
    return Row(
      children: [
        MaterialSymbolIcon(
          MaterialSymbol.folder,
          size: 16,
          color: scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          l10n.danmakuMergeOutputDir,
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            dirName.isEmpty ? l10n.downloadNoDir : dirName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ),
        TextButton(
          onPressed: _busy ? null : _pickDir,
          child: Text(l10n.downloadSetDir),
        ),
      ],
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
