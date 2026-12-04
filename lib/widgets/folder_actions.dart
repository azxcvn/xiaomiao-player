import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/error_texts.dart';
import 'package:moumou/pages/vault/vault_gate_page.dart';
import 'package:moumou/services/file_operations_service.dart';
import 'package:moumou/services/pinned_folders_settings.dart';
import 'package:moumou/services/vault/vault_service.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/services/video_info_service.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/error_codes.dart';
import 'package:moumou/utils/file_ops.dart';
import 'package:moumou/utils/file_selection.dart';
import 'package:moumou/widgets/directory_picker_dialog.dart';
import 'package:moumou/widgets/file_operations_ui.dart';

/// 文件管理动作编排：把「长按菜单 → 弹窗 → 服务 → 刷新」串成一个入口。
///
/// 首页列表视图、树状视图一级界面、树状目录页、列表模式文件夹详情页
/// **共用本函数**，保证菜单项（固定/媒体信息/复制/移动/重命名/删除/多选）
/// 在各页面行为一致。
///
/// [onMutated] 由调用方提供**本地刷新**逻辑（重扫目录树、重建当前页数据）；
/// 返回 true 表示「当前页展示的对象已被重命名或删除，调用方需要自行退出该页」。
///
/// [onMultiSelect] 在用户选了「多选」时回调（调用方据此进入多选态并选中长按项）。
///
/// [onShowInfo] 提供时视频菜单多一项「媒体信息」；文件夹不显示该项。
Future<bool> showFileManagementFlow(
  BuildContext context, {
  required String title,
  required bool isDirectory,
  required String sourcePath,
  required Future<void> Function() onMutated,
  VoidCallback? onMultiSelect,
  VoidCallback? onShowInfo,
}) async {
  final pinned = PinnedFoldersSettings.instance;
  final action = await showFileActionMenu(
    context,
    isDirectory: isDirectory,
    isPinned: isDirectory && pinned.isPinned(sourcePath),
    showInfo: onShowInfo != null,
    showVault: true,
  );
  if (action == null || !context.mounted) return false;

  switch (action) {
    // 媒体信息只读：不碰磁盘、不需要刷新
    case FileAction.info:
      onShowInfo?.call();
      return false;
    // 固定只影响展示顺序（列表稳定前置），不动磁盘、不需要刷新目录
    case FileAction.pin:
      await pinned.toggle(sourcePath);
      return false;
    case FileAction.vault:
      return _moveToVault(
        context,
        [(path: sourcePath, name: title, isDirectory: isDirectory)],
        onMutated,
      );
    case FileAction.copy:
      return _transfer(context, title, isDirectory, sourcePath, onMutated,
          move: false);
    case FileAction.move:
      return _transfer(context, title, isDirectory, sourcePath, onMutated,
          move: true);
    case FileAction.rename:
      return _rename(context, title, isDirectory, sourcePath, onMutated);
    case FileAction.delete:
      return _delete(context, title, isDirectory, sourcePath, onMutated);
    case FileAction.multiSelect:
      onMultiSelect?.call();
      return false;
  }
}

/// 多选批量入口：对**已选中的 N 项**弹出与长按同一个菜单，再串行执行。
///
/// [items] 由调用方按当前选中顺序给出（`utils/file_selection.dart` 负责索引与取值）。
///
/// 返回 true 表示**真的执行了批量操作**（调用方应退出多选态）；
/// 用户只是关掉菜单 / 取消了目标目录 / 取消了删除确认 → 返回 false（留在多选态）。
///
/// 与单选入口的差异（用户定稿）：
/// - 菜单撤掉「重命名」（一次只能改一个名字）；
/// - 「固定」仅在**选中项全是文件夹**时出现（`isDirectory` 传全集判定结果）；
/// - 删除沿用同一个确认弹窗：默认只删文件夹内的视频，勾「删除所有文件」对全部
///   选中文件夹一次性生效；
/// - 批量传输逐项**预校验**，任一项目标非法就整体中止（不会「搬了一半才发现」）；
/// - 单项失败**不中断整批**，最后汇总提示（一把文件里有一个被占用不该连累其它）。
Future<bool> showBatchFileManagementFlow(
  BuildContext context, {
  required List<FileSelectionItem> items,
  required Future<void> Function() onMutated,
}) async {
  if (items.isEmpty) return false;

  final pinned = PinnedFoldersSettings.instance;
  final allFolders = items.every((e) => e.isDirectory);
  final allPinned = allFolders && items.every((e) => pinned.isPinned(e.path));

  final action = await showFileActionMenu(
    context,
    isDirectory: allFolders,
    isPinned: allPinned,
    selectionCount: items.length,
    showVault: true,
  );
  if (action == null || !context.mounted) return false;

  switch (action) {
    case FileAction.pin:
      await pinned.setPinnedAll(items.map((e) => e.path), pinned: !allPinned);
      // 固定只改展示顺序：**不退出多选**，方便连续固定多个文件夹
      return false;
    case FileAction.vault:
      return _moveToVault(context, items, onMutated);
    case FileAction.copy:
      return _batchTransfer(context, items, onMutated, move: false);
    case FileAction.move:
      return _batchTransfer(context, items, onMutated, move: true);
    case FileAction.delete:
      return _batchDelete(context, items, onMutated);
    case FileAction.rename:
    case FileAction.info:
    case FileAction.multiSelect:
      // 多选菜单不会给出这三项（见 showFileActionMenu），兜底忽略
      return false;
  }
}

Future<void> _notify(BuildContext context, String message) async {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// ───────────────────────── 移入安全文件夹 ─────────────────────────

/// 批量移入安全文件夹：还没设密码就先过门禁（设完接着搬），再确认、带进度搬。
Future<bool> _moveToVault(
  BuildContext context,
  List<FileSelectionItem> items,
  Future<void> Function() onMutated,
) async {
  // 撤销长按留下的按压高亮，避免「弹窗已关、卡片仍发灰」
  await Future<void>.delayed(const Duration(milliseconds: 120));
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  final settings = VaultSettings.instance;
  await settings.ensureLoaded();
  if (!context.mounted) return false;

  if (!settings.hasPin) {
    final goSetup = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.vaultNeedPinTitle),
        content: Text(l10n.vaultNeedPinBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.vaultGoSetup),
          ),
        ],
      ),
    );
    if (goSetup != true || !context.mounted) return false;
    final unlocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const VaultGatePage(openVaultOnUnlock: false),
      ),
    );
    if (unlocked != true || !context.mounted) return false;
  }

  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.vaultMoveInConfirmTitle),
      content: Text(l10n.vaultMoveInConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.vaultMoveIn),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final handle = FileOpProgressHandle.show(context, l10n.vaultMoving);
  var done = 0;
  final failures = <String>[];
  try {
    final result = await VaultService.instance.moveIn(
      [for (final item in items) item.path],
      cancelToken: handle.token,
      onProgress: handle.report,
    );
    done = result.succeeded.length;
    for (final failure in result.failures) {
      failures.add(_vaultFailureText(l10n, failure));
    }
  } catch (e) {
    failures.add('$e');
  } finally {
    handle.dismiss();
    handle.dispose();
  }

  final cancelled = handle.token.isCancelled;
  if (done > 0) await onMutated();
  if (!context.mounted) return done > 0;
  if (cancelled) {
    await _notify(context, l10n.folderActionCancelled);
    return done > 0;
  }
  if (failures.isEmpty) {
    await _notify(context, l10n.vaultMoved(done));
  } else {
    final joined = failures.take(3).join(l10n.commonErrorsSeparator);
    await _notify(context, l10n.vaultMovedPartial(done, items.length, joined));
  }
  return true;
}

/// 服务层失败串形如 `文件名: sourceMissing`：把枚举名翻成当前语言的文案
String _vaultFailureText(AppLocalizations l10n, String raw) {
  final index = raw.lastIndexOf(': ');
  if (index <= 0) return raw;
  final code = raw.substring(index + 2);
  for (final value in FileOpErrorCode.values) {
    if (value.name == code) {
      return '${raw.substring(0, index)}: ${fileOpCodeText(l10n, value)}';
    }
  }
  return raw;
}

/// 把单项传输进度映射成批量进度：条目数换成「整批第几项」，字节数仍是当前项。
FileOpProgress _asBatch(
  FileOpProgress p,
  int index,
  int total,
  String name,
) {
  return FileOpProgress(
    currentName: name,
    bytesDone: p.bytesDone,
    bytesTotal: p.bytesTotal,
    itemsDone: index,
    itemsTotal: total,
  );
}

/// 批量操作的动词：决定汇总文案走哪一套（复制 / 移动 / 删除）。
///
/// 英文里三种动词的过去式各不相同（Copied / Moved / Deleted），所以**不能**把
/// 动词当参数拼进一句话——按语种各写整句，这里只用枚举选分支。
enum BatchVerb { copy, move, delete }

/// 批量结果汇总：失败项 ≤ 3 全部列出，超出只列前 3 条并给出剩余数量
String _batchSummary({
  required AppLocalizations l10n,
  required BatchVerb verb,
  required int done,
  required int total,
  required List<String> failures,
}) {
  final many = failures.length > 3;
  final joined =
      (many ? failures.take(3) : failures).join(l10n.commonErrorsSeparator);
  return switch (verb) {
    BatchVerb.move => many
        ? l10n.folderActionMovedProgressFailedMore(done, total, joined, failures.length)
        : l10n.folderActionMovedProgressFailed(done, total, joined),
    BatchVerb.copy => many
        ? l10n.folderActionCopiedProgressFailedMore(done, total, joined, failures.length)
        : l10n.folderActionCopiedProgressFailed(done, total, joined),
    BatchVerb.delete => many
        ? l10n.folderActionDeletedProgressFailedMore(done, total, joined, failures.length)
        : l10n.folderActionDeletedProgressFailed(done, total, joined),
  };
}

// ───────────────────────── 复制 / 移动 ─────────────────────────

Future<bool> _transfer(
  BuildContext context,
  String title,
  bool isDirectory,
  String sourcePath,
  Future<void> Function() onMutated, {
  required bool move,
}) async {
  // 撤销长按留下的按压高亮，避免「弹窗已关、卡片仍发灰」
  await Future<void>.delayed(const Duration(milliseconds: 120));
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);

  final destination = await showDirectoryPickerDialog(context);
  if (destination == null || !context.mounted) return false;

  final invalid = FileOps.validateMoveTarget(
    sourcePath: sourcePath,
    sourceIsDirectory: isDirectory,
    destinationDir: destination,
  );
  if (invalid != null) {
    await _notify(context, fileOpCodeText(l10n, invalid));
    return false;
  }

  final pinned = PinnedFoldersSettings.instance;
  final wasPinned = move && isDirectory && pinned.isPinned(sourcePath);

  final handle = FileOpProgressHandle.show(
    context,
    move ? l10n.folderTransferMoving : l10n.folderTransferCopying,
  );
  String? failure;
  String? target;
  // 取消不靠比字符串：文件操作服务在取消路径上给异常打 cancelled 标记
  var cancelled = false;
  try {
    target = move
        ? await FileOperationsService.move(
            sourcePath,
            destination,
            cancelToken: handle.token,
            onProgress: handle.report,
          )
        : await FileOperationsService.copy(
            sourcePath,
            destination,
            cancelToken: handle.token,
            onProgress: handle.report,
          );
  } on FileOpException catch (e) {
    failure = fileOpErrorText(l10n, e);
    cancelled = e.cancelled;
  } catch (e) {
    failure = '$e';
  } finally {
    handle.dismiss();
    handle.dispose();
  }

  if (cancelled) {
    if (!context.mounted) return false;
    await _notify(context, l10n.folderActionCancelled);
    return false;
  }
  if (failure != null) {
    if (!context.mounted) return false;
    await _notify(context, failure);
    return false;
  }

  if (move && isDirectory) {
    final stale = FileOps.stalePinnedPaths(
      oldPath: sourcePath,
      pinnedPaths: pinned.paths,
      includeDescendants: true,
    );
    await pinned.retainExisting(additionalStale: stale);
    if (wasPinned && target != null) {
      await pinned.setPinned(target, true);
    }
  } else {
    await pinned.retainExisting();
  }

  if (move) {
    VideoInfoService.clearCache(sourcePath);
    if (target != null) VideoInfoService.clearCache(target);
  }

  try {
    await onMutated();
  } catch (e, s) {
    debugPrint('onMutated callback failed: $e\n$s');
  }
  if (!context.mounted) return false;
  final destBase = FileOps.baseName(destination);
  final destPath = target == null
      ? destBase
      : l10n.folderActionDestWithTarget(destBase, FileOps.baseName(target));
  await _notify(
    context,
    move ? l10n.folderMovedTo(title, destPath) : l10n.folderCopiedTo(title, destPath),
  );
  return false;
}

/// 批量复制 / 移动：目标目录选一次，逐项串行执行，单项失败不中断整批。
Future<bool> _batchTransfer(
  BuildContext context,
  List<FileSelectionItem> items,
  Future<void> Function() onMutated, {
  required bool move,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 120));
  if (!context.mounted) return false;

  final l10n = AppLocalizations.of(context);
  final destination = await showDirectoryPickerDialog(context);
  if (destination == null || !context.mounted) return false;

  // 逐项预校验：任一项不合法就整体中止（避免「搬了一半才发现目标非法」）
  for (final item in items) {
    final invalid = FileOps.validateMoveTarget(
      sourcePath: item.path,
      sourceIsDirectory: item.isDirectory,
      destinationDir: destination,
    );
    if (invalid != null) {
      if (!context.mounted) return false;
      await _notify(
        context,
        l10n.fileOpItemIssue(item.name, fileOpCodeText(l10n, invalid)),
      );
      return false;
    }
  }

  final verb = move ? BatchVerb.move : BatchVerb.copy;
  final pinned = PinnedFoldersSettings.instance;
  final pinnedSources = <String>{};
  if (move) {
    for (final item in items) {
      if (item.isDirectory && pinned.isPinned(item.path)) {
        pinnedSources.add(item.path);
      }
    }
  }

  final handle = FileOpProgressHandle.show(
    context,
    move ? l10n.folderTransferMoving : l10n.folderTransferCopying,
  );
  final failures = <String>[];
  final movedTargets = <String, String>{};
  var done = 0;
  try {
    for (var i = 0; i < items.length; i++) {
      if (handle.token.isCancelled) break;
      final item = items[i];
      handle.report(FileOpProgress(
        currentName: item.name,
        bytesDone: 0,
        bytesTotal: 0,
        itemsDone: i,
        itemsTotal: items.length,
      ));
      try {
        if (move) {
          final target = await FileOperationsService.move(
            item.path,
            destination,
            cancelToken: handle.token,
            onProgress: (p) => handle.report(_asBatch(p, i, items.length, item.name)),
          );
          if (item.isDirectory) {
            movedTargets[item.path] = target;
          }
        } else {
          await FileOperationsService.copy(
            item.path,
            destination,
            cancelToken: handle.token,
            onProgress: (p) => handle.report(_asBatch(p, i, items.length, item.name)),
          );
        }
        done++;
      } on FileOpException catch (e) {
        if (e.cancelled) break;
        failures.add(l10n.fileOpItemFailed(item.name, fileOpErrorText(l10n, e)));
      } catch (e) {
        failures.add(l10n.fileOpItemFailed(item.name, '$e'));
      }
    }
  } finally {
    handle.dismiss();
    handle.dispose();
  }

  final cancelled = handle.token.isCancelled;
  if (done == 0 && failures.isEmpty) {
    // 一项都没做成（用户一开始就取消）
    if (!context.mounted) return false;
    await _notify(context, l10n.folderActionCancelled);
    return false;
  }

  if (move && movedTargets.isNotEmpty) {
    final stale = <String>{};
    final newPinned = <String>[];
    for (final entry in movedTargets.entries) {
      final oldPath = entry.key;
      final newPath = entry.value;
      stale.addAll(FileOps.stalePinnedPaths(
        oldPath: oldPath,
        pinnedPaths: pinned.paths,
        includeDescendants: true,
      ));
      if (pinnedSources.contains(oldPath)) {
        newPinned.add(newPath);
      }
    }
    await pinned.retainExisting(additionalStale: stale);
    if (newPinned.isNotEmpty) {
      await pinned.setPinnedAll(newPinned, pinned: true);
    }
  } else {
    await pinned.retainExisting();
  }

  if (move) {
    for (final entry in movedTargets.entries) {
      VideoInfoService.clearCache(entry.key);
      VideoInfoService.clearCache(entry.value);
    }
  }

  try {
    await onMutated();
  } catch (e, s) {
    debugPrint('onMutated callback failed: $e\n$s');
  }
  if (!context.mounted) return true;

  if (failures.isEmpty) {
    if (cancelled && done < items.length) {
      await _notify(
        context,
        verb == BatchVerb.move
            ? l10n.folderActionCancelledThenMoved(done)
            : l10n.folderActionCancelledThenCopied(done),
      );
    } else {
      final destName = FileOps.baseName(destination);
      await _notify(
        context,
        verb == BatchVerb.move
            ? l10n.folderActionMovedCount(done, destName)
            : l10n.folderActionCopiedCount(done, destName),
      );
    }
    return true;
  }
  await _notify(
    context,
    _batchSummary(
      l10n: l10n,
      verb: verb,
      done: done,
      total: items.length,
      failures: failures,
    ),
  );
  return true;
}

// ───────────────────────── 重命名 ─────────────────────────

Future<bool> _rename(
  BuildContext context,
  String title,
  bool isDirectory,
  String sourcePath,
  Future<void> Function() onMutated,
) async {
  final input = await showRenameDialog(
    context,
    originalName: title,
    isDirectory: isDirectory,
  );
  if (input == null || !context.mounted) return false;

  // 视频/文件的扩展名锁死：输入框只给主体，这里拼回原扩展名
  final newName = FileOps.renameTargetName(
    input: input,
    originalName: title,
    isDirectory: isDirectory,
  );
  if (newName == title) {
    await _notify(context, AppLocalizations.of(context).folderNameUnchanged);
    return false;
  }

  final pinned = PinnedFoldersSettings.instance;
  // 固定状态必须在清理前读取：retainExisting 会把旧路径从集合里摘掉
  final wasPinned = isDirectory && pinned.isPinned(sourcePath);
  try {
    final newPath = await FileOperationsService.rename(sourcePath, newName);
    if (isDirectory) {
      // 旧路径（及其子孙）的固定记录已失效；新路径沿用「原来是固定的」意图
      final stale = FileOps.stalePinnedPaths(
        oldPath: sourcePath,
        pinnedPaths: pinned.paths,
        includeDescendants: true,
      );
      await pinned.retainExisting(additionalStale: stale);
      if (wasPinned) await pinned.setPinned(newPath, true);
    }
    VideoInfoService.clearCache(sourcePath);
    VideoInfoService.clearCache(newPath);
    try {
      await onMutated();
    } catch (e, s) {
      debugPrint('onMutated callback failed: $e\n$s');
    }
    if (!context.mounted) return true;
    await _notify(context, AppLocalizations.of(context).folderRenamedTo(newName));
    return true;
  } on FileOpException catch (e) {
    if (!context.mounted) return false;
    await _notify(context, fileOpErrorText(AppLocalizations.of(context), e));
    return false;
  }
}

// ───────────────────────── 删除 ─────────────────────────

Future<bool> _delete(
  BuildContext context,
  String title,
  bool isDirectory,
  String sourcePath,
  Future<void> Function() onMutated,
) async {
  final confirm = await showDeleteConfirmDialog(
    context,
    title: title,
    isDirectory: isDirectory,
  );
  if (confirm == null || !confirm.confirmed || !context.mounted) return false;

  try {
    if (isDirectory) {
      await FileOperationsService.deleteFolder(
        sourcePath,
        deleteWholeFolder: confirm.deleteAllFiles,
      );
    } else {
      await FileOperationsService.deleteFile(sourcePath);
    }
    await PinnedFoldersSettings.instance.retainExisting();
    await onMutated();
    if (!context.mounted) return true;
    await _notify(context, AppLocalizations.of(context).folderDeletedOne(title));
    return true;
  } on FileOpException catch (e) {
    if (!context.mounted) return false;
    await _notify(context, fileOpErrorText(AppLocalizations.of(context), e));
    return false;
  }
}

/// 批量删除：确认一次、串行删除，单项失败不中断整批。
Future<bool> _batchDelete(
  BuildContext context,
  List<FileSelectionItem> items,
  Future<void> Function() onMutated,
) async {
  final folderCount = items.where((e) => e.isDirectory).length;
  final onlyOne = items.length == 1;
  final confirm = await showDeleteConfirmDialog(
    context,
    title: onlyOne ? items.first.name : '',
    isDirectory: onlyOne && items.first.isDirectory,
    itemCount: items.length,
    folderCount: folderCount,
  );
  if (confirm == null || !confirm.confirmed || !context.mounted) return false;

  final failures = <String>[];
  final l10n = AppLocalizations.of(context);
  var done = 0;
  for (final item in items) {
    try {
      if (item.isDirectory) {
        await FileOperationsService.deleteFolder(
          item.path,
          deleteWholeFolder: confirm.deleteAllFiles,
        );
      } else {
        await FileOperationsService.deleteFile(item.path);
      }
      VideoInfoService.clearCache(item.path);
      done++;
    } on FileOpException catch (e) {
      failures.add(l10n.fileOpItemFailed(item.name, fileOpErrorText(l10n, e)));
    } catch (e) {
      failures.add(l10n.fileOpItemFailed(item.name, '$e'));
    }
  }

  await PinnedFoldersSettings.instance.retainExisting();
  try {
    await onMutated();
  } catch (e, s) {
    debugPrint('onMutated callback failed: $e\n$s');
  }
  if (!context.mounted) return true;

  if (failures.isEmpty) {
    await _notify(
      context,
      onlyOne
          ? l10n.folderDeletedOne(items.first.name)
          : l10n.folderDeletedCount(done),
    );
  } else {
    await _notify(
      context,
      _batchSummary(
        l10n: l10n,
        verb: BatchVerb.delete,
        done: done,
        total: items.length,
        failures: failures,
      ),
    );
  }
  return true;
}
