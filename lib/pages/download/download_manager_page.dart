import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/error_texts.dart';
import 'package:moumou/services/download/download_manager.dart';
import 'package:moumou/services/download/download_task.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 下载管理页：任务列表（缩略图/标题/进度条/速度）+ 暂停/恢复/重试/删除。
///
/// 监听 [DownloadManager]（ChangeNotifier），视频与弹幕任务统一在此展示。
class DownloadManagerPage extends StatefulWidget {
  const DownloadManagerPage({super.key});

  @override
  State<DownloadManagerPage> createState() => _DownloadManagerPageState();
}

class _DownloadManagerPageState extends State<DownloadManagerPage> {
  DownloadManager get _manager => DownloadManager.instance;

  Future<void> _confirmClearFinished() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.downloadClearFinished),
        content: Text(l10n.downloadClearFinishedDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonClear),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _manager.clearFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.downloadManagerTitle),
        actions: [
          IconButton(
            onPressed: _confirmClearFinished,
            icon: const MaterialSymbolIcon(MaterialSymbol.deleteSweep),
            tooltip: l10n.downloadClearFinished,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _manager,
        builder: (context, _) {
          final tasks = _manager.tasks;
          if (tasks.isEmpty) {
            final scheme = Theme.of(context).colorScheme;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MaterialSymbolIcon(
                    MaterialSymbol.download,
                    size: 64,
                    color: scheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.downloadNoTasks,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            children: [
              SettingsTileGroup(
                children: [
                  for (final task in tasks) _TaskTile(task: task),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final DownloadTask task;
  const _TaskTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final subtitle = task.subtitle.trim();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: MaterialSymbolIcon(
                    task.isVideo
                        ? MaterialSymbol.videocam
                        : MaterialSymbol.subtitles,
                    size: 22,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle.isNotEmpty && subtitle != task.title.trim())
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _statusChip(scheme, l10n),
              _actions(scheme, l10n),
            ],
          ),
          if (task.status != DownloadStatus.completed) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 52),
              child: task.status == DownloadStatus.failed
                  ? Text(
                      task.error == null
                          ? l10n.downloadFailed
                          : serviceErrorText(l10n, task.error!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: scheme.error),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            // 等待中任务进度为 0：用静态空条而非 value=null，
                            // 避免每张等待卡片的进度条都跑循环动画、闪眼睛（工作.md 第 1 点）。
                            value: task.status == DownloadStatus.pending
                                ? 0
                                : (task.progress > 0 ? task.progress : null),
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(task.progress * 100).round()}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (task.status == DownloadStatus.downloading &&
                            task.speedBps > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            formatNetworkSpeed(task.speedBps),
                            style: TextStyle(
                              fontSize: 10,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(ColorScheme scheme, AppLocalizations l10n) {
    final (text, background, foreground) = switch (task.status) {
      DownloadStatus.completed => (
          l10n.downloadStatusCompleted,
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      DownloadStatus.failed => (
          l10n.downloadStatusFailed,
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
      DownloadStatus.paused => (
          l10n.commonPause,
          scheme.surfaceContainerHigh,
          scheme.onSurfaceVariant,
        ),
      DownloadStatus.merging => (
          l10n.downloadStatusMerging,
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
        ),
      DownloadStatus.downloading => (
          l10n.downloadStatusDownloading,
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
      DownloadStatus.pending => (
          l10n.downloadStatusPending,
          scheme.surfaceContainerHigh,
          scheme.onSurfaceVariant,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }

  /// 紧凑操作按钮（32×32，避免默认 48×48 把卡片撑高）；[onTap] 为 null 即置灰不可点。
  Widget _iconBtn(
    MaterialSymbol symbol,
    Color color,
    String tooltip,
    VoidCallback? onTap,
  ) {
    return IconButton(
      onPressed: onTap,
      icon: MaterialSymbolIcon(symbol, size: 20),
      color: onTap == null ? color.withValues(alpha: 0.4) : color,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }

  Widget _actions(ColorScheme scheme, AppLocalizations l10n) {
    final muted = scheme.onSurfaceVariant;
    switch (task.status) {
      case DownloadStatus.downloading:
        return _iconBtn(
          MaterialSymbol.pauseCircle,
          muted,
          l10n.commonPause,
          () => DownloadManager.instance.pause(task.id),
        );
      case DownloadStatus.merging:
        // 合并是一次原生调用、中途停不了：按钮置灰并说明原因，
        // 不给「按了没反应、随后自己变完成」的错觉（P2-33）
        return _iconBtn(
          MaterialSymbol.pauseCircle,
          muted,
          l10n.downloadMergingCannotPause,
          null,
        );
      case DownloadStatus.paused:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconBtn(
              MaterialSymbol.playCircle,
              scheme.primary,
              l10n.commonResume,
              () => DownloadManager.instance.resume(task.id),
            ),
            _iconBtn(
              MaterialSymbol.delete,
              muted,
              l10n.commonDelete,
              () => DownloadManager.instance.remove(task.id),
            ),
          ],
        );
      case DownloadStatus.failed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconBtn(
              MaterialSymbol.refresh,
              scheme.primary,
              l10n.commonRetry,
              () => DownloadManager.instance.retry(task.id),
            ),
            _iconBtn(
              MaterialSymbol.delete,
              muted,
              l10n.commonDelete,
              () => DownloadManager.instance.remove(task.id),
            ),
          ],
        );
      case DownloadStatus.completed:
      case DownloadStatus.pending:
        return _iconBtn(
          MaterialSymbol.delete,
          muted,
          l10n.commonDelete,
          () => DownloadManager.instance.remove(task.id),
        );
    }
  }
}
