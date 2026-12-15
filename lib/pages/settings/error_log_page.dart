import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/services/crash_log_service.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 错误日志页（设置 → 关于 → 工具 → 错误日志）：
/// 崩溃日志由原生 CrashHandler 自动记录到 `files/crash_logs/`。
///
/// - 日志文件**竖向排列**，显示名称 / 时间 / 大小；
/// - 点击日志进入详情：**实时查看**（进入即读最新内容，可手动刷新）、
///   **一键复制**、**导出**（复制到公共 Download/moumou_logs/）；
/// - 页面顶部展示日志保存路径；
/// - 支持删除单个日志与清空全部（二次确认）。
class ErrorLogPage extends StatefulWidget {
  const ErrorLogPage({super.key});

  @override
  State<ErrorLogPage> createState() => _ErrorLogPageState();
}

class _ErrorLogPageState extends State<ErrorLogPage> {
  List<CrashLogFile> _logs = const [];
  String? _logDir;
  bool _loading = true;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = _logs.isEmpty);
    final dir = await CrashLogService.getLogDir();
    final logs = await CrashLogService.listLogs();
    if (!mounted) return;
    setState(() {
      _logDir = dir;
      _logs = logs;
      _loading = false;
      _refreshing = false;
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1800),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openLog(CrashLogFile log) async {
    final content = await CrashLogService.readLog(log.path);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _LogDetailPage(
          log: log,
          initialContent: content,
        ),
      ),
    );
  }

  Future<void> _copyLog(CrashLogFile log) async {
    final l10n = AppLocalizations.of(context);
    final content = await CrashLogService.readLog(log.path);
    if (!mounted) return;
    await Clipboard.setData(ClipboardData(text: content));
    if (mounted) _toast(l10n.settingsErrorLogCopied);
  }

  Future<void> _exportLog(CrashLogFile log) async {
    final l10n = AppLocalizations.of(context);
    final dst = await CrashLogService.exportLog(log.path);
    if (!mounted) return;
    if (dst == null) {
      _toast(l10n.settingsErrorLogExportFailed);
      return;
    }
    _toast(l10n.settingsErrorLogExportedTo(dst));
  }

  Future<bool> _confirm(String title, String content) async {
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonConfirm),
            ),
          ],
        );
      },
    );
    return ok ?? false;
  }

  Future<void> _deleteLog(CrashLogFile log) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      l10n.settingsErrorLogDeleteTitle,
      l10n.commonDeleteConfirm(log.name),
    );
    if (!confirmed) return;
    final ok = await CrashLogService.deleteLog(log.path);
    if (!mounted) return;
    _toast(
      ok ? l10n.settingsErrorLogDeleted : l10n.settingsErrorLogDeleteFailed,
    );
    _refresh();
  }

  Future<void> _clearAll() async {
    final l10n = AppLocalizations.of(context);
    final first = await _confirm(
      l10n.settingsErrorLogClearAll,
      l10n.settingsErrorLogClearAllConfirm(_logs.length),
    );
    if (!first) return;
    final ok = await CrashLogService.clearLogs();
    if (!mounted) return;
    _toast(
      ok
          ? l10n.settingsErrorLogClearedAll
          : l10n.settingsErrorLogClearFailed,
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsErrorLogTitle),
        actions: [
          IconButton(
            icon: const MaterialSymbolIcon(MaterialSymbol.refresh),
            tooltip: l10n.commonRefresh,
            onPressed: _refreshing
                ? null
                : () {
                    setState(() => _refreshing = true);
                    _refresh();
                  },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        // 保存路径（顶部展示）
        if (_logDir != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MaterialSymbolIcon(
                  MaterialSymbol.folder,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.settingsErrorLogSavePath(_logDir!),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SettingsGroupTitle(
          title: l10n.settingsErrorLogGroupCount(_logs.length),
        ),
        if (_logs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Center(
              child: Column(
                children: [
                  MaterialSymbolIcon(
                    MaterialSymbol.checkCircle,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: 0.3,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.settingsErrorLogEmpty,
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.settingsErrorLogEmptyDesc,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          SettingsCard(
            child: Column(
              children: [
                for (final log in _logs) ...[
                  if (log != _logs.first)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  _LogTile(
                    log: log,
                    onTap: () => _openLog(log),
                    onCopy: () => _copyLog(log),
                    onExport: () => _exportLog(log),
                    onDelete: () => _deleteLog(log),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: _logs.isEmpty ? null : _clearAll,
              icon: const MaterialSymbolIcon(MaterialSymbol.deleteSweep),
              label: Text(
                l10n.settingsErrorLogClearAll,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 日志文件行（竖向排列）：名称 + 时间·大小 + 操作（复制/导出/删除）
class _LogTile extends StatelessWidget {
  final CrashLogFile log;
  final VoidCallback onTap;
  final VoidCallback onCopy;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  const _LogTile({
    required this.log,
    required this.onTap,
    required this.onCopy,
    required this.onExport,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final dt = log.modifiedAt;
    final date =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            MaterialSymbolIcon(
              MaterialSymbol.bugReport,
              size: 22,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$date · ${formatFileSize(log.size)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const MaterialSymbolIcon(
                MaterialSymbol.contentCopy,
                size: 18,
              ),
              tooltip: l10n.settingsErrorLogCopy,
              visualDensity: VisualDensity.compact,
              onPressed: onCopy,
            ),
            IconButton(
              icon: const MaterialSymbolIcon(
                MaterialSymbol.iosShare,
                size: 18,
              ),
              tooltip: l10n.settingsErrorLogExport,
              visualDensity: VisualDensity.compact,
              onPressed: onExport,
            ),
            IconButton(
              icon: const MaterialSymbolIcon(
                MaterialSymbol.delete,
                size: 18,
              ),
              tooltip: l10n.commonDelete,
              visualDensity: VisualDensity.compact,
              color: scheme.error,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// 日志详情页：实时查看（进入即读最新内容 + 手动刷新）、一键复制、导出。
class _LogDetailPage extends StatefulWidget {
  final CrashLogFile log;
  final String initialContent;

  const _LogDetailPage({
    required this.log,
    required this.initialContent,
  });

  @override
  State<_LogDetailPage> createState() => _LogDetailPageState();
}

class _LogDetailPageState extends State<_LogDetailPage> {
  late String _content;

  @override
  void initState() {
    super.initState();
    _content = widget.initialContent;
  }

  Future<void> _reload() async {
    final content = await CrashLogService.readLog(widget.log.path);
    if (mounted) setState(() => _content = content);
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: _content));
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.settingsErrorLogCopied),
            duration: const Duration(milliseconds: 1500),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final dst = await CrashLogService.exportLog(widget.log.path);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            dst == null
                ? l10n.settingsErrorLogExportFailed
                : l10n.settingsErrorLogExportedTo(dst),
          ),
          duration: const Duration(milliseconds: 2000),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.log.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const MaterialSymbolIcon(MaterialSymbol.refresh),
            tooltip: l10n.settingsErrorLogRefreshRealtime,
            onPressed: _reload,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SelectionArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  _content,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.5,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'copy',
            onPressed: _copy,
            icon: const MaterialSymbolIcon(MaterialSymbol.contentCopy),
            label: Text(l10n.settingsErrorLogCopy),
          ),
          const SizedBox(width: 12),
          FloatingActionButton.extended(
            heroTag: 'export',
            onPressed: _export,
            icon: const MaterialSymbolIcon(MaterialSymbol.iosShare),
            label: Text(l10n.settingsErrorLogExport),
          ),
        ],
      ),
    );
  }
}
