import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/bookmark_entry.dart';
import 'package:moumou/pages/player/views/player_play_pause_button.dart';
import 'package:moumou/pages/player/views/player_pressable.dart';
import 'package:moumou/pages/player/views/player_seek_bar.dart';
import 'package:moumou/services/bookmark_service.dart';
import 'package:moumou/services/chapter_tracker.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/utils/formatters.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/marquee_text.dart';

/// 书签面板内容（横屏右侧滑入 / 竖屏底部弹出，外壳用透明皮肤）。
///
/// - 列表：默认名「书签位于 mm:ss」或自定义标题；⋮ 重命名 / 删除；点击只跳转、不关面板；
/// - 底部：复用 [PlayerSeekBar] 的迷你进度条（章节 + 书签标记）、时间、
///   快退 / 播放 / 快进、步长选择、添加；
/// - 暂停时拖动会把目标位置实时送给播放器看画面；播放时保持播放、松手才落点。
class PlayerBookmarkPanel extends StatefulWidget {
  /// 书签按这个媒体标识存储（与播放进度同一套 key）
  final String mediaKey;

  /// 实际播放位置 / 总时长 / 播放状态（来自播放页）
  final ValueListenable<Duration> positionListenable;
  final ValueListenable<Duration> durationListenable;
  final ValueListenable<bool> playingListenable;

  /// 章节与跳段数据（迷你进度条上展示）
  final ChapterTracker chapterTracker;

  /// 暂停拖动时的目标帧预览（真实 seek）
  final Future<void> Function(Duration position) onSeekPreview;

  /// 松手 / 点书签后的最终跳转
  final Future<void> Function(Duration position) onSeekEnd;

  /// 底部播放/暂停按钮
  final VoidCallback onTogglePlay;

  const PlayerBookmarkPanel({
    super.key,
    required this.mediaKey,
    required this.positionListenable,
    required this.durationListenable,
    required this.playingListenable,
    required this.chapterTracker,
    required this.onSeekPreview,
    required this.onSeekEnd,
    required this.onTogglePlay,
  });

  @override
  State<PlayerBookmarkPanel> createState() => _PlayerBookmarkPanelState();
}

class _PlayerBookmarkPanelState extends State<PlayerBookmarkPanel> {
  final BookmarkService _bookmarks = BookmarkService.instance;

  /// 拖动/点书签时的临时显示位置（松手后短暂保留，避免 seek 落地前闪回旧位置）
  int? _scrubMs;
  Timer? _scrubHoldTimer;

  bool _previewPumping = false;
  Duration? _pendingPreview;
  int _stepSeconds = PlayerControlsSettings.defaultBookmarkStepSeconds;

  late final Listenable _footerListenable = Listenable.merge([
    widget.positionListenable,
    widget.durationListenable,
    widget.playingListenable,
    widget.chapterTracker,
    _bookmarks,
  ]);

  @override
  void initState() {
    super.initState();
    _stepSeconds = PlayerControlsSettings.instance.bookmarkStepSeconds;
    unawaited(_bookmarks.ensureLoaded());
  }

  @override
  void dispose() {
    _scrubHoldTimer?.cancel();
    _pendingPreview = null;
    super.dispose();
  }

  int get _positionMs => widget.positionListenable.value.inMilliseconds;
  int get _durationMs => widget.durationListenable.value.inMilliseconds;
  int get _targetMs => _scrubMs ?? _positionMs;

  /// 暂停拖动时的预览 seek：不并发，只保留最新目标
  void _queuePreview(Duration target) {
    if (widget.playingListenable.value) return;
    _pendingPreview = target;
    if (_previewPumping) return;
    unawaited(_pumpPreview());
  }

  Future<void> _pumpPreview() async {
    _previewPumping = true;
    try {
      while (mounted && _pendingPreview != null) {
        if (widget.playingListenable.value) {
          _pendingPreview = null;
          break;
        }
        final target = _pendingPreview!;
        _pendingPreview = null;
        try {
          await widget.onSeekPreview(target);
        } catch (_) {
          // 播放器切换/销毁时忽略预览失败，最终跳转仍由 onSeekEnd 负责
        }
      }
    } finally {
      _previewPumping = false;
    }
  }

  void _onScrubChanged(double ms) {
    if (_durationMs <= 0) return;
    final value = ms.round();
    _scrubHoldTimer?.cancel();
    setState(() => _scrubMs = value);
    _queuePreview(Duration(milliseconds: value));
  }

  void _onScrubEnd(double ms) {
    if (_durationMs <= 0) return;
    unawaited(_seekTo(Duration(milliseconds: ms.round())));
  }

  /// 最终跳转：列表项、书签旗标、迷你进度条松手共用；不关闭面板
  Future<void> _seekTo(Duration target) async {
    _scrubHoldTimer?.cancel();
    _pendingPreview = null;
    if (mounted) setState(() => _scrubMs = target.inMilliseconds);
    _scrubHoldTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _scrubMs = null);
    });
    try {
      await widget.onSeekEnd(target);
    } catch (_) {
      // 面板关闭/播放器销毁时忽略
    }
  }

  Future<void> _addBookmark() async {
    final duration = _durationMs;
    if (duration <= 0) return;
    final target = _targetMs.clamp(0, duration);
    await _bookmarks.add(
      widget.mediaKey,
      Duration(milliseconds: target),
    );
  }

  /// 当前目标位置前进/后退固定秒数，用于拖动后的精确微调
  Future<void> _stepBy(int deltaSeconds) async {
    final duration = _durationMs;
    if (duration <= 0) return;
    final targetMs =
        (_targetMs + deltaSeconds * 1000).clamp(0, duration).toInt();
    await _seekTo(Duration(milliseconds: targetMs));
  }

  void _setStepSeconds(int seconds) {
    if (!PlayerControlsSettings.bookmarkStepOptions.contains(seconds)) return;
    if (_stepSeconds == seconds) return;
    setState(() => _stepSeconds = seconds);
    unawaited(PlayerControlsSettings.instance.setBookmarkStepSeconds(seconds));
  }

  Future<void> _renameBookmark(BookmarkEntry bookmark) async {
    final title = await showAppDialog<String>(
      context: context,
      builder: (_) => _BookmarkRenameDialog(initialTitle: bookmark.title),
    );
    if (title == null) return;
    await _bookmarks.rename(widget.mediaKey, bookmark.id, title);
  }

  Future<void> _deleteBookmark(BookmarkEntry bookmark) async {
    await _bookmarks.remove(widget.mediaKey, bookmark.id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: _bookmarks,
            builder: (context, _) => _buildList(context),
          ),
        ),
        ListenableBuilder(
          listenable: _footerListenable,
          builder: (context, _) => _buildFooter(context),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookmarks = _bookmarks.bookmarksFor(widget.mediaKey);
    if (bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MaterialSymbolIcon(
                MaterialSymbol.bookmarks,
                size: 40,
                color: Colors.white38,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.playerBookmarkEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  shadows: _textShadows,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.playerBookmarkEmptyHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  shadows: _textShadows,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      itemCount: bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _BookmarkRow(
            bookmark: bookmark,
            onTap: () => unawaited(
              _seekTo(Duration(milliseconds: bookmark.timeMs)),
            ),
            onRename: () => unawaited(_renameBookmark(bookmark)),
            onDelete: () => unawaited(_deleteBookmark(bookmark)),
          ),
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final durationMs = _durationMs;
    final hasDuration = durationMs > 0;
    final shownMs = hasDuration
        ? _targetMs.clamp(0, durationMs)
        : _targetMs.clamp(0, 0);
    final settings = PlayerControlsSettings.instance;
    final playing = widget.playingListenable.value;
    final scheme = Theme.of(context).colorScheme;
    final bookmarks = _bookmarks.bookmarksFor(widget.mediaKey);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerSeekBar(
                valueMs: shownMs.toDouble(),
                maxMs: hasDuration ? durationMs.toDouble() : 1.0,
                onChanged: _onScrubChanged,
                onChangeEnd: _onScrubEnd,
                chapters: settings.showChapterProgress
                    ? widget.chapterTracker.chapters
                    : const [],
                skipSegments: widget.chapterTracker.skipSegments,
                // 面板就是书签编辑器：书签旗标始终显示（不受主进度条显示开关影响）
                bookmarks: bookmarks,
                onBookmarkTap: (bookmark) =>
                    unawaited(_seekTo(Duration(milliseconds: bookmark.timeMs))),
                height: 20,
                trackLeftInset: 0,
                trackRightInset: 0,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _TimeCapsule(
                      text: '${formatDuration(shownMs)} / '
                          '${formatDuration(hasDuration ? durationMs : 0)}',
                      fontSize: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FooterStepButton(
                        icon: MaterialSymbol.fastRewind,
                        tooltip: l10n.playerSeekBackSeconds(_stepSeconds),
                        onTap: hasDuration
                            ? () => unawaited(_stepBy(-_stepSeconds))
                            : null,
                      ),
                      const SizedBox(width: 2),
                      Tooltip(
                        message:
                            playing ? l10n.commonPause : l10n.commonPlay,
                        child: PlayerPressable(
                          onTap: widget.onTogglePlay,
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: PlayerPlayPauseButton(
                              playing: playing,
                              iconSize: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      _FooterStepButton(
                        icon: MaterialSymbol.fastForward,
                        tooltip: l10n.playerSeekForwardSeconds(_stepSeconds),
                        onTap: hasDuration
                            ? () => unawaited(_stepBy(_stepSeconds))
                            : null,
                      ),
                      const SizedBox(width: 4),
                      _BookmarkStepSelector(
                        stepSeconds: _stepSeconds,
                        onSelected: _setStepSeconds,
                      ),
                    ],
                  ),
                  Opacity(
                    opacity: hasDuration ? 1 : 0.4,
                    child: PlayerPressable(
                      onTap: hasDuration
                          ? () => unawaited(_addBookmark())
                          : null,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MaterialSymbolIcon(
                              MaterialSymbol.add,
                              size: 14,
                              color: scheme.onPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.playerBookmarkAdd,
                              style: TextStyle(
                                color: scheme.onPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const List<Shadow> _textShadows = [
  Shadow(color: Colors.black54, blurRadius: 6),
];

class _BookmarkRow extends StatelessWidget {
  final BookmarkEntry bookmark;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const _BookmarkRow({
    required this.bookmark,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.black.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              MaterialSymbolIcon(
                MaterialSymbol.bookmarks,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MarqueeText(
                      text: bookmarkDisplayTitle(l10n, bookmark),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        shadows: _textShadows,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _TimeCapsule(
                      text: formatDuration(bookmark.timeMs),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_BookmarkAction>(
                tooltip: l10n.commonMore,
                padding: EdgeInsets.zero,
                iconSize: 20,
                icon: const MaterialSymbolIcon(
                  MaterialSymbol.moreVert,
                  size: 20,
                  color: Colors.white70,
                ),
                onSelected: (action) {
                  switch (action) {
                    case _BookmarkAction.rename:
                      onRename();
                      break;
                    case _BookmarkAction.delete:
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _BookmarkAction.rename,
                    child: Row(
                      children: [
                        const MaterialSymbolIcon(MaterialSymbol.edit, size: 18),
                        const SizedBox(width: 10),
                        Text(l10n.commonRename),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: _BookmarkAction.delete,
                    child: Row(
                      children: [
                        const MaterialSymbolIcon(MaterialSymbol.delete, size: 18),
                        const SizedBox(width: 10),
                        Text(l10n.commonDelete),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _BookmarkAction { rename, delete }

/// 底部快退/快进按钮（图标 + 提示，宽度紧凑）
class _FooterStepButton extends StatelessWidget {
  final MaterialSymbol icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _FooterStepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: PlayerPressable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: MaterialSymbolIcon(
            icon,
            size: 22,
            color: onTap == null ? Colors.white38 : Colors.white,
          ),
        ),
      ),
    );
  }
}

/// 快进/快退步长选择（1 / 3 / 5 秒）
class _BookmarkStepSelector extends StatelessWidget {
  final int stepSeconds;
  final ValueChanged<int> onSelected;

  const _BookmarkStepSelector({
    required this.stepSeconds,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.playerBookmarkStepSetting,
      child: PopupMenuButton<int>(
        initialValue: stepSeconds,
        padding: EdgeInsets.zero,
        onSelected: onSelected,
        itemBuilder: (context) => [
          for (final seconds in PlayerControlsSettings.bookmarkStepOptions)
            PopupMenuItem<int>(
              value: seconds,
              child: Text(l10n.playerBookmarkStepSeconds(seconds)),
            ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
          ),
          child: Text(
            l10n.playerBookmarkStepSeconds(stepSeconds),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

/// 时间点胶囊：在透明面板/画面上给时间文本一个稳定的深色衬底。
class _TimeCapsule extends StatelessWidget {
  final String text;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const _TimeCapsule({
    required this.text,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          height: 1.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _BookmarkRenameDialog extends StatefulWidget {
  final String initialTitle;

  const _BookmarkRenameDialog({required this.initialTitle});

  @override
  State<_BookmarkRenameDialog> createState() => _BookmarkRenameDialogState();
}

class _BookmarkRenameDialogState extends State<_BookmarkRenameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialTitle);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 弹窗宽度固定，输入再长也只在输入框内滚动，不把弹窗撑开
    final width = math.min(
      280.0,
      math.max(0.0, MediaQuery.sizeOf(context).width - 80),
    );
    return AlertDialog(
      constraints: BoxConstraints.tightFor(width: width),
      title: Text(l10n.commonRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.playerBookmarkNameLabel,
          hintText: l10n.playerBookmarkNameHint,
          border: const OutlineInputBorder(),
        ),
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
