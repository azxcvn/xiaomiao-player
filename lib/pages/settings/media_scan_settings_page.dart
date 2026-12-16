import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/subtitle_dir.dart';
import 'package:moumou/models/tree_node.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/media_scan_settings.dart';
import 'package:moumou/services/video_scanner.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_search_anchor.dart';
import 'package:moumou/widgets/settings_ui.dart';
import 'package:moumou/widgets/storage_root_selector.dart';

/// 媒体扫描与过滤设置页（对齐 mpvRx 与小喵 player）：
/// - 扫描规则（.nomedia 目录 / .开头隐藏文件夹 / 短视频与小文件过滤）；
/// - 文件夹黑白名单过滤模式；
/// - 黑白名单文件夹列表管理与目录选择添加。
class MediaScanSettingsPage extends StatefulWidget {
  const MediaScanSettingsPage({super.key});

  @override
  State<MediaScanSettingsPage> createState() => _MediaScanSettingsPageState();
}

class _MediaScanSettingsPageState extends State<MediaScanSettingsPage> {
  static const int _bytesPerMb = 1024 * 1024;
  static const double _maxMinDurationSeconds = 60;
  static const int _minDurationDivisions = 12;
  static const double _maxMinFileSizeMb = 5;
  static const int _minFileSizeDivisions = 10;

  /// 拖动中的草稿值；松手落盘后清空，重新跟随设置里的值
  double? _draftMinDuration;
  double? _draftMinFileSizeMb;

  Future<void> _setMinDuration(double value) async {
    final settings = MediaScanSettings.instance;
    await settings.setMinVideoDurationSeconds(value.round());
    if (mounted) setState(() => _draftMinDuration = null);
    VideoScanner.refilterCached();
  }

  Future<void> _setMinFileSize(double value) async {
    final settings = MediaScanSettings.instance;
    await settings.setMinFileSizeBytes((value * _bytesPerMb).round());
    if (mounted) setState(() => _draftMinFileSizeMb = null);
    VideoScanner.refilterCached();
  }

  static String _formatFileSizeMb(double mb) {
    final rounded = mb.roundToDouble();
    if ((mb - rounded).abs() < 0.001) return '${rounded.toStringAsFixed(0)} MB';
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final settings = MediaScanSettings.instance;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsMediaScan)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final mode = settings.filterMode;
          final isBlacklist = mode == FolderFilterMode.blacklist;
          final isWhitelist = mode == FolderFilterMode.whitelist;
          final currentList = isBlacklist
              ? settings.blacklistFolders
              : (isWhitelist ? settings.whitelistFolders : const <String>[]);
          final minDuration =
              _draftMinDuration ?? settings.minVideoDurationSeconds.toDouble();
          final minFileSizeMb =
              _draftMinFileSizeMb ?? settings.minFileSizeBytes / _bytesPerMb;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // ── 扫描规则 ──────────────────────────────────────────
              SettingsGroupTitle(title: l10n.mediaScanGroupRules),
              SettingsTileGroup(
                children: [
                  SettingsSearchAnchor(
                    id: 'mediascan.nomedia',
                    child: SettingsSwitchTile(
                      symbol: MaterialSymbol.visibilityOff,
                      title: l10n.mediaScanNoMedia,
                      subtitle: Text(l10n.mediaScanNoMediaDesc),
                      value: settings.scanNoMedia,
                      onChanged: (val) async {
                        if (val) {
                          final confirmed =
                              await _showNoMediaWarningDialog(context);
                          if (!confirmed) return;
                        }
                        await settings.setScanNoMedia(val);
                        VideoScanner.clearCache();
                      },
                    ),
                  ),
                  SettingsSearchAnchor(
                    id: 'mediascan.hidden_folders',
                    child: SettingsSwitchTile(
                      symbol: MaterialSymbol.folderSpecial,
                      title: l10n.mediaScanHiddenFolders,
                      subtitle: Text(l10n.mediaScanHiddenFoldersDesc),
                      value: settings.scanHiddenFolders,
                      onChanged: (val) async {
                        await settings.setScanHiddenFolders(val);
                        VideoScanner.clearCache();
                      },
                    ),
                  ),
                  SettingsSearchAnchor(
                    id: 'mediascan.min_duration',
                    child: SettingsSliderRow(
                      label: l10n.mediaScanMinDuration,
                      subtitle: l10n.mediaScanMinDurationDesc,
                      display: minDuration <= 0
                          ? l10n.mediaScanNoLimit
                          : l10n.commonSecondsValue(minDuration.round()),
                      value: minDuration,
                      min: 0,
                      max: _maxMinDurationSeconds,
                      divisions: _minDurationDivisions,
                      onChanged: (v) => setState(() => _draftMinDuration = v),
                      onChangeEnd: _setMinDuration,
                    ),
                  ),
                  SettingsSearchAnchor(
                    id: 'mediascan.min_file_size',
                    child: SettingsSliderRow(
                      label: l10n.mediaScanMinFileSize,
                      subtitle: l10n.mediaScanMinFileSizeDesc,
                      display: minFileSizeMb <= 0
                          ? l10n.mediaScanNoLimit
                          : _formatFileSizeMb(minFileSizeMb),
                      value: minFileSizeMb,
                      min: 0,
                      max: _maxMinFileSizeMb,
                      divisions: _minFileSizeDivisions,
                      onChanged: (v) =>
                          setState(() => _draftMinFileSizeMb = v),
                      onChangeEnd: _setMinFileSize,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── 文件夹过滤模式 ────────────────────────────────────
              SettingsGroupTitle(title: l10n.mediaScanGroupFilterMode),
              SettingsTileGroup(
                children: [
                  SettingsSearchAnchor(
                    id: 'mediascan.filter_mode',
                    child: SettingsRadioTile(
                      symbol: MaterialSymbol.allInclusive,
                      title: l10n.mediaScanAll,
                      subtitle: Text(l10n.mediaScanAllDesc),
                      selected: mode == FolderFilterMode.none,
                      onTap: () async {
                        await settings.setFilterMode(FolderFilterMode.none);
                        VideoScanner.clearCache();
                      },
                    ),
                  ),
                  SettingsSearchAnchor(
                    id: 'mediascan.filter_mode',
                    child: SettingsRadioTile(
                      symbol: MaterialSymbol.block,
                      title: l10n.mediaScanBlacklist,
                      subtitle: Text(l10n.mediaScanBlacklistDesc),
                      selected: mode == FolderFilterMode.blacklist,
                      onTap: () async {
                        await settings
                            .setFilterMode(FolderFilterMode.blacklist);
                        VideoScanner.clearCache();
                      },
                    ),
                  ),
                  SettingsSearchAnchor(
                    id: 'mediascan.filter_mode',
                    child: SettingsRadioTile(
                      symbol: MaterialSymbol.checkBox,
                      title: l10n.mediaScanWhitelist,
                      subtitle: Text(l10n.mediaScanWhitelistDesc),
                      selected: mode == FolderFilterMode.whitelist,
                      onTap: () async {
                        await settings
                            .setFilterMode(FolderFilterMode.whitelist);
                        VideoScanner.clearCache();
                      },
                    ),
                  ),
                ],
              ),

              // ── 黑/白名单文件夹列表管理 ────────────────────────────
              if (isBlacklist || isWhitelist) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SettingsGroupTitle(
                      title: isBlacklist
                          ? l10n.mediaScanBlacklistList
                          : l10n.mediaScanWhitelistList,
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _openFolderPicker(context, isBlacklist),
                      icon: const MaterialSymbolIcon(
                        MaterialSymbol.add,
                        size: 18,
                      ),
                      label: Text(l10n.mediaScanAddFolder),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (currentList.isEmpty)
                  SettingsCard(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        isBlacklist
                            ? l10n.mediaScanBlacklistEmpty
                            : l10n.mediaScanWhitelistEmpty,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  SettingsTileGroup(
                    children: [
                      for (var i = 0; i < currentList.length; i++)
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isBlacklist
                                  ? scheme.errorContainer
                                  : scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: MaterialSymbolIcon(
                              isBlacklist
                                  ? MaterialSymbol.folderOff
                                  : MaterialSymbol.folder,
                              size: 20,
                              color: isBlacklist
                                  ? scheme.onErrorContainer
                                  : scheme.onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            _folderNameOf(currentList[i]),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            currentList[i],
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const MaterialSymbolIcon(
                              MaterialSymbol.delete,
                              size: 20,
                            ),
                            color: scheme.error,
                            onPressed: () async {
                              if (isBlacklist) {
                                await settings.removeBlacklistFolder(currentList[i]);
                              } else {
                                await settings.removeWhitelistFolder(currentList[i]);
                              }
                              VideoScanner.clearCache();
                            },
                          ),
                        ),
                    ],
                  ),
              ],
            ],
            ),
          );
        },
      ),
    );
  }

  /// 提取文件夹路径的最后一段名称
  static String _folderNameOf(String path) {
    final clean = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    final i = clean.lastIndexOf('/');
    return i >= 0 ? clean.substring(i + 1) : clean;
  }

  /// 开启 .nomedia 扫描时的提示弹窗（参考小喵 player）
  static Future<bool> _showNoMediaWarningDialog(BuildContext context) async {
    final result = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).mediaScanNoMediaDialogTitle),
        content: Text(
          AppLocalizations.of(ctx).mediaScanNoMediaDialogBody,
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(ctx).commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppLocalizations.of(ctx).commonTurnOn),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// 打开文件夹选择器并添加路径（优先展示已扫描到的媒体文件夹，对齐 mpvRx）
  Future<void> _openFolderPicker(BuildContext context, bool isBlacklist) async {
    final settings = MediaScanSettings.instance;
    final currentList = isBlacklist
        ? settings.blacklistFolders
        : settings.whitelistFolders;

    final selectedPath = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _CandidateFoldersSheet(
        existingFolders: currentList,
        isBlacklist: isBlacklist,
      ),
    );

    if (selectedPath != null && selectedPath.isNotEmpty) {
      if (isBlacklist) {
        await settings.addBlacklistFolder(selectedPath);
      } else {
        await settings.addWhitelistFolder(selectedPath);
      }
      VideoScanner.clearCache();
    }
  }
}

/// 优先展示「全部扫描」发现的媒体文件夹列表（对齐 mpvRx 设计）
class _CandidateFoldersSheet extends StatefulWidget {
  final List<String> existingFolders;
  final bool isBlacklist;

  const _CandidateFoldersSheet({
    required this.existingFolders,
    required this.isBlacklist,
  });

  @override
  State<_CandidateFoldersSheet> createState() => _CandidateFoldersSheetState();
}

class _CandidateFoldersSheetState extends State<_CandidateFoldersSheet> {
  List<TreeNode> _folderList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  Future<void> _loadCandidates() async {
    setState(() => _loading = true);
    try {
      final allVideos = await VideoScanner.scanVideos(
        scanSettings: MediaScanSettings.unfiltered,
      );
      final folders = VideoScanner.buildFolderList(allVideos);
      if (!mounted) return;
      setState(() {
        _folderList = folders;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filteredCandidates = _folderList
        .where((f) => !widget.existingFolders.contains(f.path))
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 顶部标题
          Row(
            children: [
              MaterialSymbolIcon(
                widget.isBlacklist
                    ? MaterialSymbol.folderOff
                    : MaterialSymbol.folder,
                size: 22,
                color: widget.isBlacklist ? scheme.error : scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.isBlacklist
                      ? AppLocalizations.of(
                          context,
                        ).mediaScanAddBlacklistFolder
                      : AppLocalizations.of(
                          context,
                        ).mediaScanAddWhitelistFolder,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const MaterialSymbolIcon(MaterialSymbol.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.isBlacklist
                ? AppLocalizations.of(context).mediaScanPickBlacklistHint
                : AppLocalizations.of(context).mediaScanPickWhitelistHint,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filteredCandidates.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context).mediaScanNoMoreFolders,
                          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredCandidates.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, indent: 56),
                        itemBuilder: (context, i) {
                          final f = filteredCandidates[i];
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: MaterialSymbolIcon(
                                MaterialSymbol.folder,
                                color: scheme.primary,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              f.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              AppLocalizations.of(
                                context,
                              ).mediaScanFolderItemSubtitle(f.path, f.videoCount),
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                            trailing: const MaterialSymbolIcon(
                              MaterialSymbol.addCircle,
                              size: 22,
                            ),
                            onTap: () => Navigator.of(context).pop(f.path),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final customPath = await showModalBottomSheet<String>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (ctx) => const _FolderPickerSheet(),
              );
              if (customPath != null && context.mounted) {
                Navigator.of(context).pop(customPath);
              }
            },
            icon: const MaterialSymbolIcon(
              MaterialSymbol.driveFolderUpload,
              size: 18,
            ),
            label: Text(AppLocalizations.of(context).mediaScanBrowseOther),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// 底部弹出的文件夹导航选择器
class _FolderPickerSheet extends StatefulWidget {
  const _FolderPickerSheet();

  @override
  State<_FolderPickerSheet> createState() => _FolderPickerSheetState();
}

class _FolderPickerSheetState extends State<_FolderPickerSheet> {
  String _currentPath = '/storage/emulated/0';
  List<SubtitleDirEntry> _subFolders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDirectory();
  }

  Future<void> _loadDirectory() async {
    setState(() => _loading = true);
    final entries = await DeviceServices.listDirectory(_currentPath);
    if (!mounted) return;
    setState(() {
      // 目录不可读（null）与本页语义等同为空列表（上级导航始终可用）
      _subFolders = (entries ?? const <SubtitleDirEntry>[])
          .where((e) => e.isDirectory)
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _loading = false;
    });
  }

  void _navigateUp() {
    if (_currentPath == '/storage/emulated/0' || _currentPath == '/storage') return;
    final parent = _currentPath.substring(0, _currentPath.lastIndexOf('/'));
    if (parent.isNotEmpty) {
      _currentPath = parent;
      _loadDirectory();
    }
  }

  void _navigateTo(String subDirName) {
    _currentPath = '$_currentPath/$subDirName'.replaceAll(RegExp(r'/+'), '/');
    _loadDirectory();
  }

  /// 跳到某个存储卷根（卷跳转胶囊点击）：卷根是否存在/可读由 [_loadDirectory]
  /// 统一裁决（不可读时为空列表，不落到死路径）
  void _navigateToRoot(String rootPath) {
    if (rootPath.isEmpty || rootPath == _currentPath) return;
    _currentPath = rootPath;
    _loadDirectory();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRoot = _currentPath == '/storage/emulated/0' || _currentPath == '/storage';

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 顶部标题栏 + 关闭
          Row(
            children: [
              const MaterialSymbolIcon(
                MaterialSymbol.createNewFolder,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).mediaScanPickFolder,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const MaterialSymbolIcon(MaterialSymbol.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),

          // 存储卷跳转（内部存储 / SD 卡 / U 盘）：`/storage` 在 Android 11+ 上
          // 列不出来，外置卡只能靠这行进入（issue #3）
          StorageRootSelector(
            currentPath: _currentPath,
            onRootSelected: _navigateToRoot,
          ),

          // 当前路径与上一级按钮
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const MaterialSymbolIcon(
                    MaterialSymbol.arrowUpward,
                    size: 20,
                  ),
                  onPressed: isRoot ? null : _navigateUp,
                  tooltip: AppLocalizations.of(context).mediaScanGoUp,
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _currentPath,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // 子文件夹列表
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _subFolders.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context).mediaScanNoSubfolders,
                          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _subFolders.length,
                        itemBuilder: (context, index) {
                          final folder = _subFolders[index];
                          return ListTile(
                            dense: true,
                            leading: MaterialSymbolIcon(
                              MaterialSymbol.folder,
                              color: scheme.primary,
                            ),
                            title: Text(folder.name),
                            trailing: const MaterialSymbolIcon(
                              MaterialSymbol.chevronRight,
                              size: 18,
                            ),
                            onTap: () => _navigateTo(folder.name),
                          );
                        },
                      ),
          ),

          const SizedBox(height: 12),

          // 确认选择当前文件夹按钮
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(_currentPath),
            icon: const MaterialSymbolIcon(MaterialSymbol.check),
            label: Text(
              AppLocalizations.of(context).mediaScanPickCurrentFolder(
                _folderNameOf(_currentPath),
              ),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  static String _folderNameOf(String path) {
    final clean = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    final i = clean.lastIndexOf('/');
    return i >= 0 ? clean.substring(i + 1) : clean;
  }
}
