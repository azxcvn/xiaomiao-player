import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/subtitle_dir.dart';
import 'package:moumou/models/subtitle_track.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/utils/episode_number.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/marquee_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moumou/widgets/storage_root_selector.dart';

/// 外挂字幕文件选择（工作.md 阶段1 第 3 点）：
///
/// - **Android 10 及以下（SDK ≤ 29）**：调用系统文件选择器
///   （原生 ACTION_OPEN_DOCUMENT，content:// 由原生侧拷贝为真实路径）——
///   分区存储下非媒体文件拿不到真实路径读权限，只有 SAF 授权才读得到
///   （分派规则与理由见 [DeviceServices.shouldUseSystemPicker]）；
/// - **Android 11 及以上（SDK ≥ 30）**：使用自建文件选择器
///   （[SubtitleFilePickerPanel]，作为右侧面板二级页就地切换，不再从底部弹出），
///   支持当前路径显示、名称/大小/日期排序（下拉菜单 + 升降序）、文件夹记忆
///   （成功导入后记住文件夹，下次打开自动定位；记忆文件夹已被删除/不可读时
///   自动向上回退到最近存活祖先，杜绝停在死路径卡死——小喵 player 教训），
///   以及进出文件夹的滑动动画。
///
/// 两者最终都返回「可被 libmpv 直接读取的绝对路径」，失败返回 null。
class SubtitleFileService {
  SubtitleFileService._();

  static const _keyLastFolder = 'subtitle_picker_last_folder';

  /// 记忆的文件夹（成功导入字幕后写入；下次自建选择器打开时定位）。
  /// [key] 可自定义（音频选择器复用同一面板时传入独立记忆键）。
  static Future<String?> getLastFolder({String key = _keyLastFolder}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<void> setLastFolder(
    String path, {
    String key = _keyLastFolder,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, path);
  }

  /// 系统文件选择器（Android 10 及以下）：content:// 拷贝为应用内真实路径后返回。
  static Future<String?> pickWithSystemPicker() async {
    final uri = await DeviceServices.openDocumentPicker();
    if (uri == null) return null;
    final name = uri.split('/').where((s) => s.isNotEmpty).last;
    final fileName = name.isEmpty ? 'subtitle.srt' : name;
    return DeviceServices.copySubtitleFromUri(uri, fileName);
  }
}

/// 自建字幕文件选择器面板（右侧面板二级页，工作.md 阶段1 第 3 点）。
///
/// - [onPicked]：用户选中一个字幕文件后回调（传入绝对路径），由调用方执行导入；
/// - [onClose]：选择完成/点击关闭后回调，由调用方 pop 当前面板二级页。
///
/// 面板自身无状态，不依赖具体外壳导航器（横屏/竖屏面板通用）。
class SubtitleFilePickerPanel extends StatefulWidget {
  final Future<void> Function(String path) onPicked;
  final VoidCallback onClose;

  /// 文件过滤器（只显示目录 + 通过过滤的文件）。默认只显示字幕文件
  final bool Function(String filename) fileFilter;

  /// 记忆文件夹的 SharedPreferences 键（音频选择器复用本面板时传独立键）
  final String folderKey;

  /// 文件行的图标（字幕选择器默认字幕图标，音频选择器传音乐图标）
  final IconData fileIcon;

  const SubtitleFilePickerPanel({
    super.key,
    required this.onPicked,
    required this.onClose,
    this.fileFilter = isSupportedSubtitleFile,
    this.folderKey = 'subtitle_picker_last_folder',
    this.fileIcon = Icons.subtitles_outlined,
  });

  @override
  State<SubtitleFilePickerPanel> createState() =>
      _SubtitleFilePickerPanelState();
}

class _SubtitleFilePickerPanelState extends State<SubtitleFilePickerPanel> {
  late String _currentPath = '/storage/emulated/0';
  List<SubtitleDirEntry> _entries = const [];
  SubtitleDirSort _sort = SubtitleDirSort.name;
  bool _ascending = true;
  bool _loading = true;

  /// 导航方向：1 = 进入文件夹（前进，新内容从右滑入），
  /// -1 = 返回上一级（后退，新内容从左滑入）。
  int _navDirection = 1;

  @override
  void initState() {
    super.initState();
    _initStartPath();
  }

  Future<void> _initStartPath() async {
    final lastFolder =
        await SubtitleFileService.getLastFolder(key: widget.folderKey);
    if (!mounted) return;
    final start = (lastFolder != null && lastFolder.isNotEmpty)
        ? lastFolder
        : '/storage/emulated/0';
    // 记忆文件夹可能已在系统侧被删除/不可读——向上回退到最近存活祖先
    //（小喵 player 教训：停在死路径上列表空白、看似卡死）
    final (path, entries) = await _resolveStartDirectory(start);
    if (!mounted) return;
    setState(() {
      _currentPath = path;
      _entries = _filterAndSort(entries ?? const []);
      _loading = false;
    });
  }

  /// 从 [start] 起向上寻找第一个**可列出**的存活目录。
  ///
  /// listDirectory 对「目录不存在/不可读」返回 null（区别于真实空目录）；
  /// 回退链最多向上 12 级，全链失效时回落 [start]（空列表展示，
  /// 上级按钮仍可用，不会卡死）。
  Future<(String, List<SubtitleDirEntry>?)> _resolveStartDirectory(
    String start,
  ) async {
    var path = start;
    for (var i = 0; i < 12; i++) {
      final entries = await DeviceServices.listDirectory(path);
      if (entries != null) return (path, entries);
      final parent = _parentOf(path);
      if (parent == null || parent == path) break;
      path = parent;
    }
    return (start, null);
  }

  /// 目录过滤 + 排序（目录恒显示；文件按 [SubtitleFilePickerPanel.fileFilter] 过滤）
  List<SubtitleDirEntry> _filterAndSort(Iterable<SubtitleDirEntry> entries) {
    return sortSubtitleDirEntries(
      entries.where((e) => e.isDirectory || widget.fileFilter(e.name)),
      _sort,
      ascending: _ascending,
    );
  }

  Future<void> _openFolder(String path, {int direction = 1}) async {
    _navDirection = direction;
    setState(() => _loading = true);
    final entries = await DeviceServices.listDirectory(path);
    if (!mounted) return;
    if (entries == null) {
      // 目录刚被删除/不可读（进入与列出之间被外部删除等竞态）：
      // 维持原状，绝不把界面落到死路径上——上级/关闭始终可用
      setState(() => _loading = false);
      return;
    }
    setState(() {
      // 内容就绪后再更新路径，使 AnimatedSwitcher 在切换时新旧内容都已正确。
      _currentPath = path;
      _entries = _filterAndSort(entries);
      _loading = false;
    });
  }

  Future<void> _goUp() async {
    final parent = _parentOf(_currentPath);
    if (parent == null || parent == _currentPath) return;
    await _openFolder(parent, direction: -1);
  }

  static String? _parentOf(String path) {
    final norm = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    final idx = norm.lastIndexOf('/');
    if (idx <= 0) return null;
    return norm.substring(0, idx);
  }

  /// 路径行跑马灯速度：**故意比默认更慢**（用户明确要求「速度千万不要太快」）。
  ///
  /// 路径是标识性文本、往往很长（默认 30 像素/秒 下几百像素的名字也要滚十几秒，
  /// 这里放到 20 像素/秒 ≈ 中文 1.7 字/秒，慢慢看清就够了）。
  static const double _kPathMarqueeSpeed = 20;

  /// 路径显示：父路径省略 + 当前文件夹名高亮。
  ///
  /// ⚠️ 当前文件夹名**必须参与 Flex 布局**（`Flexible`）：用户反馈「文件夹名
  /// 特别长时这一行像素溢出」——旧实现这个名字是无约束的裸 [Text]，名字一长就把
  /// Row 撑爆（黄黑溢出条）。
  ///
  /// 名字**不省略而是走跑马灯**（[MarqueeText]）：这一行最该看清的就是「我在哪个
  /// 文件夹」，省略号会把后半截吞掉；装得下时跑马灯等同于普通静态文本，长名才滚动。
  /// 父路径给 1 份、名字给 3 份空间（两边都装不下时优先保证名字可读）。
  Widget _buildPathLabel(String path) {
    final norm = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    final idx = norm.lastIndexOf('/');
    final parent = idx > 0 ? norm.substring(0, idx) : '';
    final name = idx >= 0 ? norm.substring(idx + 1) : norm;
    return Row(
      children: [
        if (parent.isNotEmpty)
          Flexible(
            child: Text(
              '$parent/',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
          ),
        Flexible(
          flex: 3,
          child: MarqueeText(
            text: name,
            pixelsPerSecond: _kPathMarqueeSpeed,
            style: const TextStyle(
              color: Color(0xFF4FC3F7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickFile(SubtitleDirEntry entry) async {
    await SubtitleFileService.setLastFolder(_currentPath, key: widget.folderKey);
    await widget.onPicked(entry.path);
    if (mounted) widget.onClose();
  }

  void _setSort(SubtitleDirSort sort, bool ascending) {
    setState(() {
      _sort = sort;
      _ascending = ascending;
      _entries = sortSubtitleDirEntries(_entries, _sort, ascending: _ascending);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 顶栏：返回上级（文本）+ 当前路径 + 排序菜单 + 升降序
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: _goUp,
                icon: const MaterialSymbolIcon(
                  MaterialSymbol.arrowBack,
                  size: 16,
                ),
                label: Text(l10n.commonGoUp),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(child: _buildPathLabel(_currentPath)),
              const SizedBox(width: 8),
              _SortMenu(
                sort: _sort,
                ascending: _ascending,
                onSelect: _setSort,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.white12),
        // 存储卷跳转（内部存储 / SD 卡 / U 盘）：`/storage` 在 Android 11+ 上
        // 列不出来，外置卡只能靠这行进入（issue #3）
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: StorageRootSelector(
            currentPath: _currentPath,
            onRootSelected: (path) => _openFolder(path),
            onDark: true,
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              // 列表：进出文件夹做方向感知的滑动 + 淡入淡出
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offset = Tween<Offset>(
                    begin: Offset(_navDirection * 0.08, 0),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: offset, child: child),
                  );
                },
                child: ListView.builder(
                  key: ValueKey(_currentPath),
                  itemCount: _entries.length,
                  itemBuilder: (context, i) {
                    final e = _entries[i];
                    // 文件名尾部（集数）正是被省略号吞掉的那一段：
                    // 抠出来钉在行尾，名字再长也能一眼看出是第几集
                    final episode =
                        e.isDirectory ? null : extractEpisodeNumber(e.name);
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        e.isDirectory
                            ? Icons.folder_rounded
                            : widget.fileIcon,
                        size: 22,
                        color: e.isDirectory
                            ? const Color(0xFF64B5F6)
                            : Colors.white70,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (episode != null) _EpisodeBadge(episode),
                        ],
                      ),
                      onTap: () => e.isDirectory
                          ? _openFolder(e.path)
                          : _pickFile(e),
                    );
                  },
                ),
              ),
              // 加载遮罩：覆盖在列表上方，不参与切换动画
              if (_loading)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white24),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 集数胶囊的强调色（与路径标签、排序胶囊同色，跟随面板暗色主题的固定蓝）
const Color _kPickerAccent = Color(0xFF4FC3F7);

/// 行尾的「第 N 集」胶囊。
///
/// 长文件名会被省略号吃掉尾部，而集数恰恰在尾部 —— 把它单独抠出来钉在行尾，
/// 名字再长也能一眼看到是第几集。解析不出来（[extractEpisodeNumber] 为 null）
/// 时调用方直接不创建本组件：**宁可不出，也不出错**（错集数会让人选错文件）。
///
/// 宽度随文案自适应：中文「第1123集」约 78dp，英文「Ep 1123」约 55dp；行内标题
/// 是 `Expanded`，胶囊变宽只会压缩文件名，不会溢出。
class _EpisodeBadge extends StatelessWidget {
  /// 集数（`12.5` 这类小数集原样显示，不四舍五入骗人）
  final double episode;

  const _EpisodeBadge(this.episode);

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: _kPickerAccent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        l10n.playerEpisodeBadge(_format(episode)),
        maxLines: 1,
        style: const TextStyle(
          color: _kPickerAccent,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 排序控件：下拉菜单列出「名称升序 / 名称降序 / 日期升序 / 日期降序」，
/// 当前项以主题色 + 单选标记高亮。
class _SortMenu extends StatelessWidget {
  final SubtitleDirSort sort;
  final bool ascending;
  final void Function(SubtitleDirSort sort, bool ascending) onSelect;

  const _SortMenu({
    required this.sort,
    required this.ascending,
    required this.onSelect,
  });

  String _label(AppLocalizations l10n) =>
      '${subtitleDirSortLabel(l10n, sort)}'
      '${ascending ? l10n.commonAscending : l10n.commonDescending}';

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF4FC3F7);
    final l10n = AppLocalizations.of(context);
    const options = <(SubtitleDirSort, bool)>[
      (SubtitleDirSort.name, true),
      (SubtitleDirSort.name, false),
      (SubtitleDirSort.date, true),
      (SubtitleDirSort.date, false),
    ];
    return PopupMenuButton<(SubtitleDirSort, bool)>(
      onSelected: (v) => onSelect(v.$1, v.$2),
      tooltip: l10n.commonSortBy,
      color: const Color(0xFF242424),
      itemBuilder: (context) => [
        for (final o in options)
          PopupMenuItem<(SubtitleDirSort, bool)>(
            value: o,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  o == (sort, ascending)
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  size: 16,
                  color: o == (sort, ascending) ? accent : Colors.white38,
                ),
                const SizedBox(width: 8),
                Text(
                  '${subtitleDirSortLabel(l10n, o.$1)}'
                  '${o.$2 ? l10n.commonAscending : l10n.commonDescending}',
                  style: TextStyle(
                    color: o == (sort, ascending) ? accent : Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _label(AppLocalizations.of(context)),
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    );
  }
}
