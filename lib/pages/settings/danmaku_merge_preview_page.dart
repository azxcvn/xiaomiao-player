import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/danmaku_entry.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/services/background_task_queue.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

/// 弹幕文件预览页：展示单个文件的条数与最早/最晚时间，并按时间排序浏览。
///
/// 只展示文件里的真实数据，不做时间差判断或偏移建议，由用户自行判断。
class DanmakuMergePreviewPage extends StatefulWidget {
  final DanmakuMergeFileRef file;

  const DanmakuMergePreviewPage({super.key, required this.file});

  @override
  State<DanmakuMergePreviewPage> createState() =>
      _DanmakuMergePreviewPageState();
}

class _DanmakuMergePreviewPageState extends State<DanmakuMergePreviewPage> {
  bool _loading = true;
  List<DanmakuEntry> _sorted = const [];
  List<DanmakuEntry> _visible = const [];
  bool _descending = false;
  String _query = '';
  double? _minTime;
  bool _showBackToTop = false;
  Timer? _startTimer;
  BackgroundTaskHandle<List<DanmakuEntry>>? _loadHandle;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // 短暂停留才真正发起解析；点了就立刻返回时连任务都不启动。
    _startTimer = Timer(const Duration(milliseconds: 150), _startLoad);
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _loadHandle?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final show = _scrollController.offset > 320;
    if (show == _showBackToTop) return;
    setState(() => _showBackToTop = show);
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _startLoad() {
    _startTimer = null;
    // 返回动画期间页面还没 dispose，但路由已经不是当前页，直接放弃启动。
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final handle = DanmakuMergeService.readFileEntries(widget.file.path);
    _loadHandle = handle;
    _load(handle);
  }

  Future<void> _load(BackgroundTaskHandle<List<DanmakuEntry>> handle) async {
    List<DanmakuEntry> entries;
    try {
      entries = await handle.future;
    } on BackgroundTaskCancelled {
      return;
    } catch (_) {
      entries = const [];
    }
    if (!mounted || _loadHandle != handle) return;
    final sorted = [...entries]..sort((a, b) => a.time.compareTo(b.time));
    setState(() {
      _sorted = sorted;
      _loading = false;
      _applyFilter();
    });
  }

  void _onQueryChanged(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
      _applyFilter();
    });
  }

  void _toggleSort() {
    setState(() {
      _descending = !_descending;
      _applyFilter();
    });
  }

  void _applyFilter() {
    final q = _query;
    final minTime = _minTime;
    Iterable<DanmakuEntry> iterable = _sorted;
    if (q.isNotEmpty) {
      iterable = iterable.where((entry) => entry.text.toLowerCase().contains(q));
    }
    if (minTime != null) {
      iterable = iterable.where((entry) => entry.time >= minTime);
    }
    final filtered = iterable.toList();
    _visible = _descending ? filtered.reversed.toList() : filtered;
  }

  String _formatTime(double seconds) {
    return formatDuration((seconds * 1000).round());
  }

  ButtonStyle _compactTextButtonStyle() {
    return TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Future<void> _showTimeJumpDialog() async {
    final target = await showAppDialog<int>(
      context: context,
      builder: (_) => const _TimeJumpDialog(),
    );
    if (!mounted || target == null) return;
    final targetSeconds = target.toDouble();
    final hasMatch = _sorted.any((entry) => entry.time >= targetSeconds);
    if (!hasMatch) {
      _toast(AppLocalizations.of(context).danmakuMergeJumpTimeNone);
      return;
    }
    setState(() {
      _minTime = targetSeconds;
      _descending = false;
      _query = '';
      _searchController.clear();
      _applyFilter();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(0);
    });
  }

  void _clearTimeFloor() {
    if (_minTime == null) return;
    setState(() {
      _minTime = null;
      _applyFilter();
    });
    _scrollToTop();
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
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.danmakuMergePreviewTitle),
            Text(
              widget.file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: _buildBody(l10n, scheme),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              heroTag: null,
              onPressed: _scrollToTop,
              tooltip: l10n.danmakuMergePreviewBackTop,
              child: const MaterialSymbolIcon(
                MaterialSymbol.arrowUpward,
                size: 20,
              ),
            )
          : null,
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
              l10n.danmakuMergePreviewLoading,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    if (_sorted.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialSymbolIcon(
                MaterialSymbol.visibilityOff,
                size: 44,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.danmakuMergePreviewEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: _buildSearchField(l10n, scheme),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: _buildStatPills(l10n, scheme),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 2,
            runSpacing: 2,
            children: [
              if (_minTime != null)
                InputChip(
                  label: Text(
                    l10n.danmakuMergePreviewFromTime(
                      _formatTime(_minTime!),
                    ),
                  ),
                  onDeleted: _clearTimeFloor,
                  deleteButtonTooltipMessage:
                      l10n.danmakuMergePreviewClearTime,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  labelStyle: const TextStyle(fontSize: 12),
                ),
              TextButton.icon(
                onPressed: _showTimeJumpDialog,
                style: _compactTextButtonStyle(),
                icon: const MaterialSymbolIcon(MaterialSymbol.schedule, size: 18),
                label: Text(l10n.danmakuMergePreviewJumpTime),
              ),
              TextButton.icon(
                onPressed: _toggleSort,
                style: _compactTextButtonStyle(),
                icon: const MaterialSymbolIcon(MaterialSymbol.sort, size: 18),
                label: Text(
                  _descending
                      ? l10n.danmakuMergePreviewSortDesc
                      : l10n.danmakuMergePreviewSortAsc,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _visible.isEmpty
              ? Center(
                  child: Text(
                    l10n.danmakuMergePreviewNoMatch,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: _visible.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 76,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  itemBuilder: (context, index) {
                    final entry = _visible[index];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 56,
                            child: Text(
                              _formatTime(entry.time),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              entry.text,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchField(AppLocalizations l10n, ColorScheme scheme) {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onQueryChanged,
      decoration: InputDecoration(
        hintText: l10n.danmakuMergePreviewSearchHint,
        prefixIcon: const MaterialSymbolIcon(MaterialSymbol.search, size: 20),
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildStatPills(AppLocalizations l10n, ColorScheme scheme) {
    return Row(
      children: [
        Expanded(
          child: _buildStatPill(
            l10n.danmakuMergePreviewStatCount,
            '${_sorted.length}',
            scheme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatPill(
            l10n.danmakuMergePreviewStatFirst,
            _formatTime(_sorted.first.time),
            scheme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatPill(
            l10n.danmakuMergePreviewStatLast,
            _formatTime(_sorted.last.time),
            scheme,
          ),
        ),
      ],
    );
  }

  Widget _buildStatPill(String label, String value, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: scheme.onSecondaryContainer.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 按时间跳转弹窗：输入时/分/秒，确定后返回总秒数。
class _TimeJumpDialog extends StatefulWidget {
  const _TimeJumpDialog();

  @override
  State<_TimeJumpDialog> createState() => _TimeJumpDialogState();
}

class _TimeJumpDialogState extends State<_TimeJumpDialog> {
  final TextEditingController _hour = TextEditingController();
  final TextEditingController _minute = TextEditingController();
  final TextEditingController _second = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _hour.dispose();
    _minute.dispose();
    _second.dispose();
    super.dispose();
  }

  int? _parse(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return 0;
    return int.tryParse(text);
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final h = _parse(_hour);
    final m = _parse(_minute);
    final s = _parse(_second);
    if (h == null ||
        m == null ||
        s == null ||
        h < 0 ||
        m < 0 ||
        m > 59 ||
        s < 0 ||
        s > 59) {
      setState(() => _error = l10n.danmakuMergeJumpTimeInvalid);
      return;
    }
    Navigator.of(context).pop(h * 3600 + m * 60 + s);
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    Key? key,
    bool autofocus = false,
    TextInputAction? textInputAction,
  }) {
    return Expanded(
      child: TextField(
        key: key,
        controller: controller,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        textInputAction: textInputAction,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: label,
          hintText: '0',
          isDense: true,
        ),
        onSubmitted: textInputAction == TextInputAction.done
            ? (_) => _submit()
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.danmakuMergeJumpTimeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildField(
                _hour,
                l10n.danmakuMergeJumpTimeHour,
                key: const ValueKey('danmakuJumpHour'),
                autofocus: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(width: 8),
              _buildField(
                _minute,
                l10n.danmakuMergeJumpTimeMinute,
                key: const ValueKey('danmakuJumpMinute'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(width: 8),
              _buildField(
                _second,
                l10n.danmakuMergeJumpTimeSecond,
                key: const ValueKey('danmakuJumpSecond'),
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(fontSize: 12, color: scheme.error),
            ),
          ],
        ],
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
