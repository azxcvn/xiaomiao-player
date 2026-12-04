import 'dart:io';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/vault_entry.dart';
import 'package:moumou/models/video_file.dart';
import 'package:moumou/pages/player/player_page.dart';
import 'package:moumou/pages/vault/vault_folder_page.dart';
import 'package:moumou/services/vault/vault_service.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/app_frame.dart';
import 'package:moumou/widgets/file_operations_ui.dart';

/// 右上角菜单动作
enum _VaultMenu { changePin, changeQuestion, reset }

/// 安全文件夹列表页（工作.md：安全文件夹）。
///
/// 进来时已经过 [VaultGatePage] 的密码校验，这里只负责：看、播、还原、永久删除，
/// 以及右上角菜单里的「改密码 / 改安全问题 / 销毁安全文件夹」。
/// 退出即上锁（没有「解锁状态」缓存，下次进来重新输密码）。
class VaultPage extends StatefulWidget {
  const VaultPage({super.key});

  /// 多选入口（测试定位用）
  static const selectButtonKey = Key('vaultSelectButton');

  /// 还原按钮（测试定位用）
  static const restoreButtonKey = Key('vaultRestoreButton');

  /// 永久删除按钮（测试定位用）
  static const deleteButtonKey = Key('vaultDeleteButton');

  /// 右上角「更多」菜单（测试定位用）
  static const menuButtonKey = Key('vaultMenuButton');

  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  final VaultService _vault = VaultService.instance;
  final Set<String> _selected = {};
  bool _selecting = false;
  bool _busy = false;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _vault.ensureLoaded();
  }

  void _toggle(String id) {
    setState(() {
      _selecting = true;
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _exitSelection() => setState(() {
        _selecting = false;
        _selected.clear();
      });

  // ───────────────────────── 播放 ─────────────────────────

  Future<void> _open(VaultEntry entry) async {
    // 文件夹进二级浏览页选片，不能默默从第一个视频开始播
    if (entry.isDirectory) {
      if (!Directory(entry.vaultPath).existsSync()) {
        _toast(_l10n.vaultFileMissing);
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VaultFolderPage(
            dirPath: entry.vaultPath,
            title: entry.name,
          ),
        ),
      );
      return;
    }
    if (!File(entry.vaultPath).existsSync()) {
      _toast(_l10n.vaultFileMissing);
      return;
    }
    final video = VideoFile(path: entry.vaultPath, name: entry.name);
    await Navigator.of(context).push(
      playerPageRoute(
        PlayerPage(path: video.path, title: video.name, playlist: [video]),
      ),
    );
  }

  // ───────────────────────── 还原 ─────────────────────────

  Future<void> _restore() async {
    if (_busy || _selected.isEmpty) return;
    final l10n = _l10n;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.vaultRestoreConfirmTitle),
        content: Text(l10n.vaultRestoreConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.vaultRestore),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final handle = FileOpProgressHandle.show(context, l10n.vaultRestoring);
    VaultBatchResult result;
    try {
      result = await _vault.restore(
        _selected.toList(),
        cancelToken: handle.token,
        onProgress: handle.report,
      );
    } catch (e) {
      result = (succeeded: const <String>[], failures: <String>['$e']);
    } finally {
      handle.dismiss();
      handle.dispose();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _selecting = false;
      _selected.clear();
    });
    final cancelled = handle.token.isCancelled;
    if (cancelled && result.succeeded.isEmpty) {
      _toast(l10n.folderActionCancelled);
      return;
    }
    if (result.failures.isEmpty) {
      _toast(l10n.vaultRestored(result.succeeded.length));
    } else {
      _toast(
        l10n.vaultRestoredPartial(
          result.succeeded.length,
          result.failures.length,
        ),
      );
    }
  }

  // ───────────────────────── 永久删除 ─────────────────────────

  Future<void> _delete() async {
    if (_busy || _selected.isEmpty) return;
    final l10n = _l10n;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.vaultDeleteConfirmTitle),
        content: Text(l10n.vaultDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.vaultDeleteForever),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final result = await _vault.deleteForever(_selected.toList());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _selecting = false;
      _selected.clear();
    });
    if (result.failures.isEmpty) {
      _toast(l10n.vaultDeleted(result.succeeded.length));
    } else {
      _toast(l10n.vaultDeleteFailed(result.failures.first));
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ───────────────────────── 门禁设置 ─────────────────────────

  /// 改密码：这里已经在解锁状态下，不再要求输旧密码（知道密码的人才进得来）
  Future<void> _changePin() async {
    final pin = await showAppDialog<String>(
      context: context,
      builder: (_) => const _ChangePinDialog(),
    );
    if (pin == null || !mounted) return;
    await VaultSettings.instance.changePin(pin);
    if (!mounted) return;
    _toast(_l10n.vaultPinChanged);
  }

  Future<void> _changeQuestion() async {
    final result = await showAppDialog<({String question, String answer})>(
      context: context,
      builder: (_) => const _ChangeQuestionDialog(),
    );
    if (result == null || !mounted) return;
    await VaultSettings.instance.changeSecurityQuestion(
      result.question,
      result.answer,
    );
    if (!mounted) return;
    _toast(_l10n.vaultQuestionChanged);
  }

  /// 重置安全文件夹：删光里面的文件 + 清掉密码（文件删干净才会清密码）
  Future<void> _reset() async {
    final l10n = _l10n;
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.vaultResetConfirmTitle),
        content: Text(l10n.vaultResetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.vaultReset),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await _vault.destroyAll();
    if (!mounted) return;
    if (!ok) {
      _toast(l10n.vaultResetFailed);
      return;
    }
    _toast(l10n.vaultResetDone);
    Navigator.of(context).pop();
  }

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    return ListenableBuilder(
      listenable: _vault,
      builder: (context, _) {
        final entries = _vault.entries;
        return Scaffold(
          appBar: _selecting
              ? _selectionAppBar(l10n, entries)
              : AppBar(
                  title: Text(l10n.vaultTitle),
                  actions: [
                    if (entries.isNotEmpty)
                      IconButton(
                        key: VaultPage.selectButtonKey,
                        icon: const Icon(Icons.checklist),
                        tooltip: l10n.fileOpMultiSelect,
                        onPressed: () => setState(() => _selecting = true),
                      ),
                    PopupMenuButton<_VaultMenu>(
                      key: VaultPage.menuButtonKey,
                      tooltip: l10n.vaultMore,
                      onSelected: (value) {
                        switch (value) {
                          case _VaultMenu.changePin:
                            _changePin();
                            break;
                          case _VaultMenu.changeQuestion:
                            _changeQuestion();
                            break;
                          case _VaultMenu.reset:
                            _reset();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _VaultMenu.changePin,
                          child: Text(l10n.vaultChangePin),
                        ),
                        PopupMenuItem(
                          value: _VaultMenu.changeQuestion,
                          child: Text(l10n.vaultChangeQuestion),
                        ),
                        PopupMenuItem(
                          value: _VaultMenu.reset,
                          child: Text(
                            l10n.vaultReset,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
          body: entries.isEmpty
              ? _emptyState(l10n)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) =>
                      _tile(l10n, entries[index], _selecting),
                ),
        );
      },
    );
  }

  PreferredSizeWidget _selectionAppBar(
    AppLocalizations l10n,
    List<VaultEntry> entries,
  ) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: _exitSelection,
      ),
      title: Text(l10n.vaultSelectionCount(_selected.length)),
      actions: [
        IconButton(
          icon: const Icon(Icons.checklist),
          tooltip: l10n.vaultSelectAll,
          onPressed: () => setState(() {
            _selected
              ..clear()
              ..addAll(entries.map((e) => e.id));
          }),
        ),
        IconButton(
          key: VaultPage.restoreButtonKey,
          icon: const Icon(Icons.restore),
          tooltip: l10n.vaultRestore,
          onPressed: _busy || _selected.isEmpty ? null : _restore,
        ),
        IconButton(
          key: VaultPage.deleteButtonKey,
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.vaultDeleteForever,
          onPressed: _busy || _selected.isEmpty ? null : _delete,
        ),
      ],
    );
  }

  Widget _tile(AppLocalizations l10n, VaultEntry entry, bool selecting) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selected.contains(entry.id);
    final subtitle = entry.isDirectory
        ? l10n.vaultFolder
        : formatFileSize(entry.size);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      child: ListTile(
        onTap: () {
          if (selecting) {
            _toggle(entry.id);
          } else {
            _open(entry);
          }
        },
        onLongPress: () => _toggle(entry.id),
        leading: CircleAvatar(
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(
            entry.isDirectory ? Icons.folder_outlined : Icons.movie_outlined,
            color: scheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$subtitle · ${formatDate(DateTime.fromMillisecondsSinceEpoch(entry.movedAtMs))}',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        trailing: selecting
            ? Icon(
                selected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              l10n.vaultEmpty,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.vaultEmptyHint,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// 改密码弹窗：两次输入一致且为 4 位数字才 `pop` 出新密码
class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog();

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final a = _first.text.trim();
    final b = _second.text.trim();
    if (a.length != VaultSettings.pinLength || b.length != VaultSettings.pinLength) {
      setState(() => _error = l10n.vaultPinLengthError);
      return;
    }
    if (a != b) {
      setState(() => _error = l10n.vaultPinMismatch);
      return;
    }
    Navigator.of(context).pop(a);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.vaultChangePin),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _first,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: VaultSettings.pinLength,
            decoration: InputDecoration(
              labelText: l10n.vaultNewPinLabel,
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _second,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: VaultSettings.pinLength,
            decoration: InputDecoration(
              labelText: l10n.vaultConfirmPinLabel,
              counterText: '',
              errorText: _error,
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
          onPressed: _submit,
          child: Text(l10n.vaultSave),
        ),
      ],
    );
  }
}

/// 改安全问题弹窗：问题与答案都填了才 `pop` 出结果
class _ChangeQuestionDialog extends StatefulWidget {
  const _ChangeQuestionDialog();

  @override
  State<_ChangeQuestionDialog> createState() => _ChangeQuestionDialogState();
}

class _ChangeQuestionDialogState extends State<_ChangeQuestionDialog> {
  final _question = TextEditingController();
  final _answer = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final question = _question.text.trim();
    final answer = _answer.text.trim();
    if (question.isEmpty || answer.isEmpty) {
      setState(() => _error = l10n.vaultFillAll);
      return;
    }
    Navigator.of(context).pop((question: question, answer: answer));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.vaultChangeQuestion),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _question,
            maxLength: 60,
            decoration: InputDecoration(
              labelText: l10n.vaultQuestionField,
              hintText: l10n.vaultQuestionHint,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _answer,
            maxLength: 60,
            decoration: InputDecoration(
              labelText: l10n.vaultAnswerField,
              errorText: _error,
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
          onPressed: _submit,
          child: Text(l10n.vaultSave),
        ),
      ],
    );
  }
}
