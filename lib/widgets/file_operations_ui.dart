import 'dart:async';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/error_texts.dart';
import 'package:moumou/services/file_operations_service.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/error_codes.dart';
import 'package:moumou/utils/file_ops.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

/// 文件管理统一 UI：长按动作菜单（固定/媒体信息/复制/移动/重命名/删除）+ 重命名弹窗 +
/// 删除确认弹窗（默认只删视频，「删除所有文件」为可选勾选）+ 传输进度弹窗。
///
/// 工作.md 定稿：**固定（置顶）与四个文件动作放在同一个长按菜单里**——
/// 文件夹长按出五项（固定/取消固定 + 复制/移动/重命名/删除），
/// 视频长按出五项（复制/移动/重命名/媒体信息/删除）；菜单最底部再用分隔线
/// 隔出一项「多选」（进入多选态，见 `file_selection_ui.dart` / `folder_actions.dart`）。
///
/// 视频的**媒体信息入口在长按菜单里**（卡片右侧不再有「i」图标），按行给标题
/// 留出横向空间。
///
/// 删除文件夹的默认语义是**只删文件夹内的视频文件**，弹窗只给一句话说明 +
/// 一个默认不勾的「删除所有文件」；勾上才递归删除整个文件夹。

/// 统一的文件管理动作
enum FileAction { info, pin, copy, move, rename, delete, multiSelect, vault }

/// 弹出长按动作菜单；返回用户选择（点空白关闭返回 null）。
///
/// 文件夹入口与视频入口**共用本函数**：菜单项顺序一致，仅文件夹多一项
/// [FileAction.pin]（文案随 [isPinned] 在「固定」/「取消固定」间切换）；
/// 视频在 [showInfo] 为 true 时多一项 [FileAction.info]（媒体信息），
/// 排在「重命名」之后、「删除」之前。
///
/// **多选态共用同一个菜单**（用户定稿：菜单只有一个真源）：
/// [selectionCount] > 0 时表示「对已选中的 N 项操作」，
/// 此时**撤掉「重命名」**（一次只能改一个名字）、撤掉「媒体信息」并撤掉「多选」本身；
/// [isDirectory] 由调用方传「选中项是否全是文件夹」——决定要不要出「固定」。
///
/// 不显示标题行（长按的卡片就在用户眼前，标题属冗余，且会挤掉菜单高度）；
/// 内容用 `ListView` 承载 + `isScrollControlled`：矮屏（可用高度 < 五项自然高度）
/// 或大字号时不会 RenderFlex 溢出，超出部分可滚动。
Future<FileAction?> showFileActionMenu(
  BuildContext context, {
  required bool isDirectory,
  bool isPinned = false,
  int selectionCount = 0,
  bool showInfo = false,
  bool showVault = false,
}) {
  final scheme = Theme.of(context).colorScheme;
  final l10n = AppLocalizations.of(context);
  final multi = selectionCount > 0;
  return showModalBottomSheet<FileAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            if (isDirectory)
              _tile(context, scheme, isPinned ? MaterialSymbol.keepOff : MaterialSymbol.pushPin,
                  isPinned ? l10n.fileOpUnpin : l10n.fileOpPin, FileAction.pin),
            _tile(context, scheme, MaterialSymbol.contentCopy, l10n.commonCopy,
                FileAction.copy),
            _tile(context, scheme, MaterialSymbol.driveFileMove, l10n.commonMove,
                FileAction.move),
            // 多选下重命名无意义（一次只能改一个名字）→ 整项撤掉，不留灰项
            if (!multi)
              _tile(context, scheme, MaterialSymbol.edit,
                  l10n.commonRename, FileAction.rename),
            // 媒体信息是「只看不改」的入口，排在重命名之后（视频专属，多选时无意义）
            if (showInfo && !isDirectory && !multi)
              _tile(context, scheme, MaterialSymbol.info, l10n.mediaInfoItem,
                  FileAction.info),
            // 移入安全文件夹：会把文件从原位置搬进 App 私有目录（不加密，但别的
            // App / 相册看不到）。文案较长，跟在重命名（视频则在媒体信息）之后
            if (showVault)
              _tile(context, scheme, MaterialSymbol.lock,
                  l10n.fileOpMoveToVault, FileAction.vault),
            _tile(context, scheme, MaterialSymbol.delete, l10n.commonDelete,
                FileAction.delete, destructive: true),
            // 「多选」是模式切换而不是对本条目的操作，用分隔线单列在最底部
            if (!multi) ...[
              const Divider(height: 1),
              _tile(context, scheme, MaterialSymbol.checklist, l10n.fileOpMultiSelect,
                  FileAction.multiSelect),
            ],
          ],
        ),
      );
    },
  );
}

Widget _tile(
  BuildContext context,
  ColorScheme scheme,
  MaterialSymbol icon,
  String label,
  FileAction action, {
  bool destructive = false,
}) {
  final color = destructive ? scheme.error : null;
  return ListTile(
    leading: MaterialSymbolIcon(icon, color: color),
    title: Text(label, style: TextStyle(color: color)),
    onTap: () => Navigator.of(context).pop(action),
  );
}

/// 重命名弹窗：返回用户输入的**新名字**（取消返回 null）。
///
/// - [originalName] 传当前名字：视频/文件会**锁死扩展名**——输入框预填主体
///   （`123.mp4` → 只填 `123`）、右侧固定显示 `.mp4`，用户只能改扩展名之前的文本；
/// - [isDirectory] 为 true 时不锁扩展名（文件夹名允许带点），预填完整名字；
/// - 名字合法性实时校验（空 / 路径分隔符 / 非法字符 / 主体为空），不合法时
///   确认按钮置灰并显示原因。
Future<String?> showRenameDialog(
  BuildContext context, {
  required String originalName,
  bool isDirectory = false,
}) {
  return showAppDialog<String>(
    context: context,
    builder: (_) => _RenameDialog(
      originalName: originalName,
      isDirectory: isDirectory,
    ),
  );
}

class _RenameDialog extends StatefulWidget {
  final String originalName;
  final bool isDirectory;

  const _RenameDialog({
    required this.originalName,
    required this.isDirectory,
  });

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  /// 文件：锁死的扩展名（含点，小写；无扩展名为空串）
  late final String _lockedExt = widget.isDirectory
      ? ''
      : FileOps.extensionOf(widget.originalName);

  late final TextEditingController _controller = TextEditingController(
    text: FileOps.renameInitialInput(
      currentName: widget.originalName,
      isDirectory: widget.isDirectory,
    ),
  );
  /// 校验失败的原因码（null = 通过）；文案渲染时现取
  FileOpErrorCode? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final check = FileOps.validateRenameInput(
      value,
      originalExtension: _lockedExt,
    );
    setState(() => _error = check.ok ? null : check.error);
  }

  void _submit() {
    final check = FileOps.validateRenameInput(
      _controller.text,
      originalExtension: _lockedExt,
    );
    if (!check.ok) {
      setState(() => _error = check.error);
      return;
    }
    // 交给调用方拼最终文件名（扩展名由 FileOps.renameTargetName 保证不变）
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.commonRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onChanged: _onChanged,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.fileOpNewName,
          hintText: l10n.fileOpNameHint,
          helperText: _lockedExt.isEmpty ? null : l10n.fileOpLockedExt(_lockedExt),
          helperStyle: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          suffixText: _lockedExt.isEmpty ? null : _lockedExt,
          suffixStyle: const TextStyle(fontWeight: FontWeight.w600),
          errorText: _error == null ? null : fileOpCodeText(l10n, _error!),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _error == null ? _submit : null,
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}

/// 删除确认结果
class DeleteConfirmResult {
  /// 是否确认删除
  final bool confirmed;

  /// 仅文件夹有意义：true = 删除文件夹内**所有文件**（递归整目录）；
  /// false（默认）= 只删除文件夹内的视频文件，保留其它文件与文件夹本身
  final bool deleteAllFiles;

  const DeleteConfirmResult({
    required this.confirmed,
    this.deleteAllFiles = false,
  });
}

/// 删除确认弹窗。
///
/// 文件夹：默认语义是**只删视频文件**，用一句正文说清 + 一个默认不勾的
/// 「删除所有文件」勾选框（勾上 = 整个文件夹连同其它文件一起删）。
/// 视频：只有一句确认，没有勾选框。
///
/// **多选**（[itemCount] > 1）时正文换成「共 N 项」的说法；勾选框只在
/// 选中项里**含文件夹**（[folderCount] > 0）时出现——纯视频多选没有这个语义，
/// 勾选框默认不勾，一次对全部选中文件夹生效。
Future<DeleteConfirmResult?> showDeleteConfirmDialog(
  BuildContext context, {
  required String title,
  required bool isDirectory,
  int itemCount = 1,
  int folderCount = 0,
}) {
  return showAppDialog<DeleteConfirmResult>(
    context: context,
    builder: (_) => _DeleteConfirmDialog(
      title: title,
      isDirectory: isDirectory,
      itemCount: itemCount,
      folderCount: folderCount,
    ),
  );
}

class _DeleteConfirmDialog extends StatefulWidget {
  final String title;
  final bool isDirectory;

  /// 本次删除的条目总数（多选 > 1）
  final int itemCount;

  /// 其中文件夹的个数（> 0 才出现「删除所有文件」勾选框）
  final int folderCount;

  const _DeleteConfirmDialog({
    required this.title,
    required this.isDirectory,
    this.itemCount = 1,
    this.folderCount = 0,
  });

  @override
  State<_DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends State<_DeleteConfirmDialog> {
  bool _deleteAll = false;

  /// 是否展示「删除所有文件」勾选框：选中项里有文件夹才有意义。
  ///
  /// 单选文件夹走 [isDirectory]（老入口只传它），多选走 [folderCount]——
  /// 两个都要认，否则单删文件夹时勾选框会消失（默认语义就从「可整目录删」
  /// 退化成「只删视频」，属于静默的功能丢失）。
  bool get _hasFolder => widget.isDirectory || widget.folderCount > 0;

  /// 正文：单选沿用原来的两种说法；多选统一说「共 N 项」
  String get _message {
    final l10n = AppLocalizations.of(context);
    if (widget.itemCount <= 1) {
      return widget.isDirectory
          ? l10n.fileOpDeleteFolderVideosOnly
          : l10n.commonDeleteConfirm(widget.title);
    }
    if (!_hasFolder) return l10n.fileOpDeleteSelectedVideos(widget.itemCount);
    return l10n.fileOpDeleteSelectedMixed(widget.itemCount);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.commonDelete),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_message),
          if (_hasFolder)
            CheckboxListTile(
              value: _deleteAll,
              onChanged: (v) => setState(() => _deleteAll = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.fileOpDeleteAllFiles),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            const DeleteConfirmResult(confirmed: false),
          ),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.of(context).pop(
            DeleteConfirmResult(
              confirmed: true,
              deleteAllFiles: _hasFolder && _deleteAll,
            ),
          ),
          child: Text(l10n.commonDelete),
        ),
      ],
    );
  }
}

/// 传输进度弹窗（复制 / 移动）：阻塞式（点遮罩不关闭），完成后由调用方 pop。
///
/// 用 [ValueNotifier] 局部刷新进度，避免每块数据都重建整个弹窗树。
class FileOpProgressDialog extends StatelessWidget {
  final String title;
  final ValueNotifier<FileOpProgress> progress;
  final VoidCallback onCancel;

  const FileOpProgressDialog({
    super.key,
    required this.title,
    required this.progress,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      content: ValueListenableBuilder<FileOpProgress>(
        valueListenable: progress,
        builder: (context, value, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: value.bytesTotal > 0 ? value.fraction : null,
              ),
              const SizedBox(height: 12),
              Text(
                value.currentName.isEmpty
                    ? l10n.fileOpPreparing
                    : value.currentName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                _describe(l10n, value),
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(onPressed: onCancel, child: Text(l10n.commonCancel)),
      ],
    );
  }

  /// 进度描述。`itemsTotal > 1` 时前缀「第 i/N 项」——多选批量传输时，
  /// 进度条每换一项都会从 0 重来，这条文案负责告诉用户「整批做到哪了」。
  static String _describe(AppLocalizations l10n, FileOpProgress p) {
    final parts = <String>[];
    if (p.itemsTotal > 1) {
      final current = (p.itemsDone + 1).clamp(1, p.itemsTotal);
      parts.add(l10n.fileOpProgressItem(current, p.itemsTotal));
    }
    if (p.bytesTotal > 0) {
      parts.add(
        l10n.fileOpBytesProgress(
          formatFileSize(p.bytesDone),
          formatFileSize(p.bytesTotal),
          (p.fraction * 100).toStringAsFixed(0),
        ),
      );
    } else if (p.itemsTotal == 1) {
      parts.add(l10n.fileOpProgressItems(p.itemsDone, p.itemsTotal));
    }
    return parts.isEmpty ? l10n.fileOpProcessing : parts.join(' · ');
  }
}

/// 进度弹窗的显示 / 汇报 / 关闭 / 释放句柄（复制、移动、移入保险箱等共用）。
///
/// **必须保证只 pop 一次**：曾经在 `onCancel` 里 `dialog.pop()`，传输循环随后
/// 抛「已取消」进入 `finally` 又 pop 一次 —— 第二次 pop 掉的是**页面本身**
/// （详情页 / 目录页被直接退出）。
///
/// [dispose] 与 [dismiss] 分开：取消时弹窗立刻关掉，但传输循环可能还有一次
/// 在途进度回调，此时写已释放的 [ValueNotifier] 会触发调试断言；
/// 因此通知器只在循环彻底结束后由调用方释放。
class FileOpProgressHandle {
  final FileOpCancelToken token = FileOpCancelToken();
  final ValueNotifier<FileOpProgress> progress =
      ValueNotifier<FileOpProgress>(FileOpProgress.idle);

  NavigatorState? _navigator;
  bool _open = false;
  bool _disposed = false;

  /// 弹出进度弹窗并返回句柄
  static FileOpProgressHandle show(BuildContext context, String title) {
    final handle = FileOpProgressHandle();
    final navigator = Navigator.of(context, rootNavigator: true);
    handle._navigator = navigator;
    handle._open = true;
    navigator.push(
      DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => FileOpProgressDialog(
          title: title,
          progress: handle.progress,
          onCancel: () {
            handle.token.cancel();
            handle.dismiss();
          },
        ),
      ),
    );
    return handle;
  }

  /// 汇报进度（释放后静默忽略，兼容「已取消」的竞态）
  void report(FileOpProgress p) {
    if (_disposed) return;
    progress.value = p;
  }

  /// 关闭弹窗（重复调用安全）
  void dismiss() {
    if (!_open) return;
    _open = false;
    _navigator?.pop();
  }

  /// 释放进度通知器（调用方在传输循环结束后调用）
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    progress.dispose();
  }
}
