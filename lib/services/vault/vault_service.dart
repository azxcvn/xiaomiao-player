import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:moumou/models/vault_entry.dart';
import 'package:moumou/services/file_operations_service.dart';
import 'package:moumou/services/playback_history_service.dart';
import 'package:moumou/services/playback_progress_service.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/services/video_cover_fallback.dart';
import 'package:moumou/services/video_scanner.dart';
import 'package:moumou/utils/error_codes.dart';
import 'package:moumou/utils/file_ops.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 安全文件夹的搬运与清单（工作.md：安全文件夹）。
///
/// 核心语义：**真搬家**。文件被复制进 App 私有目录（`filesDir/vault`），校验长度、
/// 把「原路径 ↔ 新路径」记进清单之后才删源文件——顺序不能反，否则中途崩掉会出现
/// 「源没了、清单也没记」的孤儿文件。
///
/// 为什么要搬走而不是「列表里隐藏路径」：相册 / 文件管理器 / 其他播放器直接读
/// 共享存储，路径黑名单只骗得过我们自己。搬进 `/data/user/0/<包名>/files/` 后，
/// 不 root 的话别的 App 与系统相册都读不到，我们的扫描器（只覆盖共享存储卷）
/// 也自然扫不到。
///
/// 注意这不是加密：root / adb / 应用数据导出仍能看到文件内容。
class VaultService extends ChangeNotifier {
  VaultService({
    VaultSettings? settings,
    Future<Directory> Function()? vaultDirProvider,
  })  : _settings = settings ?? VaultSettings.instance,
        _vaultDirProvider = vaultDirProvider ?? _defaultVaultDir;

  VaultService._()
      : _settings = VaultSettings.instance,
        _vaultDirProvider = _defaultVaultDir;

  static final VaultService instance = VaultService._();

  static const String _prefEntries = 'vault_entries';
  static const String _vaultDirName = 'vault';

  /// 跟着视频一起搬的字幕扩展名（同目录、同主名）
  static const Set<String> sidecarExtensions = {
    'srt',
    'ass',
    'ssa',
    'vtt',
    'sub',
  };

  final VaultSettings _settings;
  final Future<Directory> Function() _vaultDirProvider;

  final List<VaultEntry> _entries = [];
  String? _rootPath;
  Future<void>? _loadFuture;
  int _seq = 0;

  /// 保险箱清单（新的在前）
  List<VaultEntry> get entries => List.unmodifiable(_entries);

  /// 保险箱根目录的绝对路径（加载后才有值）
  String? get rootPath => _rootPath;

  /// 某个路径是否落在保险箱里（供播放历史等「痕迹」判断用，同步）
  bool isVaultPath(String path) {
    final root = _rootPath;
    if (root == null || path.isEmpty) return false;
    final normalized = _norm(path);
    return normalized == root || normalized.startsWith('$root/');
  }

  /// 统一分隔符：`FileOps` 的路径工具按 `/` 切分（Android 天然如此，
  /// 桌面端跑测试时原生路径是 `\`，不归一化会把整条路径当成文件名）。
  static String _norm(String path) => path.replaceAll('\\', '/');

  /// 加载去重（同其他设置服务模式）
  Future<void> ensureLoaded() => _loadFuture ??= load();

  Future<void> load() async {
    final dir = await _vaultDirProvider();
    _rootPath = _norm(dir.path);
    _entries.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefEntries);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            final entry = VaultEntry.fromJson(item);
            if (entry != null) _entries.add(entry);
          }
        }
      }
    } catch (_) {
      // 清单损坏：当空清单处理，文件留在 vault 目录里由孤儿清理兜底
    }
    // 复制到一半被杀会留下清单外的半成品，加载完顺手清掉
    await _cleanupOrphans(dir);
    notifyListeners();
  }

  static Future<Directory> _defaultVaultDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, _vaultDirName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  // ───────────────────────── 移入 ─────────────────────────

  /// 把 [paths]（视频文件或文件夹）搬进保险箱。
  ///
  /// 逐项处理、单项失败不中断整批；返回每项的结果供 UI 汇总。
  Future<VaultBatchResult> moveIn(
    List<String> paths, {
    FileOpCancelToken? cancelToken,
    ValueChanged<FileOpProgress>? onProgress,
  }) async {
    await ensureLoaded();
    final dir = await _vaultDirProvider();
    final succeeded = <String>[];
    final failures = <String>[];
    final movedSources = <String>[];

    for (var i = 0; i < paths.length; i++) {
      final path = _norm(paths[i]);
      if (cancelToken?.isCancelled ?? false) {
        failures.add('${FileOps.baseName(path)}: ${FileOpErrorCode.cancelled.name}');
        break;
      }
      VaultEntry? entry;
      try {
        entry = await _copyOne(
          path,
          dir,
          index: i + 1,
          total: paths.length,
          cancelToken: cancelToken,
          onProgress: onProgress,
        );
        _entries.insert(0, entry);
        await _persist();
        // 清单落盘之后才删源：崩在中间最多多一份副本，不会丢文件
        await _deletePaths([for (final f in entry.files) f.originalPath]);
        succeeded.add(path);
        movedSources.addAll([for (final f in entry.files) f.originalPath]);
      } catch (e) {
        if (entry != null) {
          _entries.remove(entry);
          await _persist();
          await _deletePaths([
            for (final f in entry.files) f.vaultPath,
          ], missingOk: true);
        }
        failures.add('${FileOps.baseName(path)}: ${_reason(e)}');
      }
    }

    if (movedSources.isNotEmpty) {
      VideoScanner.invalidateFsPaths(movedSources);
      for (final path in movedSources) {
        VideoCoverFallback.clearCache(path);
        PlaybackProgressService.instance.removeProgress(path);
        unawaited(PlaybackHistoryService.instance.remove(path));
      }
      notifyListeners();
    }
    return (succeeded: succeeded, failures: failures);
  }

  /// 复制单个条目进保险箱（视频 + 同名字幕；文件夹整棵），**不删源**。
  Future<VaultEntry> _copyOne(
    String path,
    Directory dir, {
    required int index,
    required int total,
    FileOpCancelToken? cancelToken,
    ValueChanged<FileOpProgress>? onProgress,
  }) async {
    final isDirectory = Directory(path).existsSync();
    final name = FileOps.baseName(path);
    final pairs = <VaultFilePair>[];

    void report(FileOpProgress progress) {
      onProgress?.call(FileOpProgress(
        currentName: progress.currentName.isEmpty ? name : progress.currentName,
        bytesDone: progress.bytesDone,
        bytesTotal: progress.bytesTotal,
        itemsDone: index - 1,
        itemsTotal: total,
      ));
    }

    if (isDirectory) {
      final target = await FileOperationsService.copy(
        path,
        dir.path,
        cancelToken: cancelToken,
        onProgress: report,
      );
      pairs.add(VaultFilePair(originalPath: path, vaultPath: target));
      return VaultEntry(
        id: _nextId(),
        name: name,
        isDirectory: true,
        size: 0,
        movedAtMs: DateTime.now().millisecondsSinceEpoch,
        files: pairs,
      );
    }

    final file = File(path);
    if (!file.existsSync()) {
      throw const FileOpException(FileOpErrorCode.sourceMissing);
    }
    final size = await file.length();
    final target = await FileOperationsService.copy(
      path,
      dir.path,
      cancelToken: cancelToken,
      onProgress: report,
    );
    pairs.add(VaultFilePair(originalPath: path, vaultPath: target));

    // 同名字幕一起搬，否则搬完视频就没有外挂字幕可匹配了
    for (final sidecar in _findSidecars(path)) {
      try {
        final sidecarTarget = await FileOperationsService.copy(
          sidecar,
          dir.path,
          cancelToken: cancelToken,
          onProgress: report,
        );
        pairs.add(
          VaultFilePair(originalPath: sidecar, vaultPath: sidecarTarget),
        );
      } catch (_) {
        // 字幕搬失败不该连累视频：留在原地，播放时还能从原目录找到
      }
    }

    return VaultEntry(
      id: _nextId(),
      name: name,
      isDirectory: false,
      size: size,
      movedAtMs: DateTime.now().millisecondsSinceEpoch,
      files: pairs,
    );
  }

  /// 找同目录、同主名的字幕文件（大小写不敏感）
  List<String> _findSidecars(String videoPath) {
    final parent = FileOps.parentOf(videoPath);
    final stem = FileOps.stemOf(FileOps.baseName(videoPath)).toLowerCase();
    if (stem.isEmpty) return const [];
    final found = <String>[];
    try {
      final dir = Directory(parent);
      if (!dir.existsSync()) return const [];
      for (final entity in dir.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final lower = p.basename(entity.path).toLowerCase();
        for (final ext in sidecarExtensions) {
          if (lower == '$stem.$ext') {
            found.add(_norm(entity.path));
            break;
          }
        }
      }
    } catch (_) {
      return const [];
    }
    return found;
  }

  // ───────────────────────── 还原 ─────────────────────────

  /// 把 [ids] 还原回原路径；原目录不存在时落到「下载」目录。
  Future<VaultBatchResult> restore(
    List<String> ids, {
    FileOpCancelToken? cancelToken,
    ValueChanged<FileOpProgress>? onProgress,
  }) async {
    await ensureLoaded();
    final succeeded = <String>[];
    final failures = <String>[];
    final restored = <String>[];

    for (var i = 0; i < ids.length; i++) {
      final entry = _entryById(ids[i]);
      if (entry == null) continue;
      if (cancelToken?.isCancelled ?? false) break;
      final created = <String>[];
      try {
        String? fallbackDir;
        for (final pair in entry.files) {
          final parent = FileOps.parentOf(_norm(pair.originalPath));
          final targetDir = Directory(parent).existsSync()
              ? parent
              : fallbackDir ??= await _fallbackRestoreDir();
          final actual = await FileOperationsService.copy(
            _norm(pair.vaultPath),
            targetDir,
            cancelToken: cancelToken,
            onProgress: (progress) => onProgress?.call(FileOpProgress(
              currentName: entry.name,
              bytesDone: progress.bytesDone,
              bytesTotal: progress.bytesTotal,
              itemsDone: i,
              itemsTotal: ids.length,
            )),
          );
          created.add(actual);
        }
        // 还原成功才删 vault 副本
        await _deletePaths([for (final f in entry.files) f.vaultPath]);
        _entries.remove(entry);
        await _persist();
        succeeded.add(entry.name);
        restored.addAll(created);
      } catch (e) {
        // 保数据优先：把这次已经还原出去的副本删掉，vault 里的原件保持不动
        await _deletePaths(created, missingOk: true);
        failures.add('${entry.name}: ${_reason(e)}');
      }
    }

    if (restored.isNotEmpty) {
      VideoScanner.invalidateFsPaths(restored);
      notifyListeners();
    }
    return (succeeded: succeeded, failures: failures);
  }

  // ───────────────────────── 永久删除 ─────────────────────────

  /// 永久删除 [ids] 对应的文件（不可恢复）。
  Future<VaultBatchResult> deleteForever(List<String> ids) async {
    await ensureLoaded();
    final succeeded = <String>[];
    final failures = <String>[];
    for (final id in ids) {
      final entry = _entryById(id);
      if (entry == null) continue;
      try {
        await _deletePaths([for (final f in entry.files) f.vaultPath]);
        _entries.remove(entry);
        succeeded.add(entry.name);
      } catch (e) {
        failures.add('${entry.name}: ${_reason(e)}');
      }
    }
    if (succeeded.isNotEmpty) {
      await _persist();
      notifyListeners();
    }
    return (succeeded: succeeded, failures: failures);
  }

  /// 销毁整个安全文件夹：删掉所有文件、清空清单、清掉 PIN 与安全问题。
  ///
  /// 只有全部文件都删干净才清设置（否则 PIN 还在、文件少了一部分，用户还能进去收拾）。
  Future<bool> destroyAll() async {
    await ensureLoaded();
    for (final entry in List<VaultEntry>.from(_entries)) {
      try {
        await _deletePaths([for (final f in entry.files) f.vaultPath]);
        _entries.remove(entry);
      } catch (_) {
        // 留着：下面据此判定失败
      }
    }
    if (_entries.isNotEmpty) return false;
    await _persist();
    await _settings.resetAll();
    notifyListeners();
    return true;
  }

  /// 清理孤儿文件：vault 目录里存在、但清单里没记的东西（复制中途崩掉的残留）。
  Future<int> cleanupOrphans() async {
    await ensureLoaded();
    return _cleanupOrphans(await _vaultDirProvider());
  }

  Future<int> _cleanupOrphans(Directory dir) async {
    final referenced = <String>{
      for (final entry in _entries)
        for (final file in entry.files) _norm(file.vaultPath),
    };
    var removed = 0;
    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (referenced.contains(_norm(entity.path))) continue;
        try {
          if (entity is Directory) {
            await entity.delete(recursive: true);
          } else {
            await entity.delete();
          }
          removed++;
        } catch (_) {
          // 删不掉就留着，下次再清
        }
      }
    } catch (_) {
      return removed;
    }
    return removed;
  }

  // ───────────────────────── 内部 ─────────────────────────

  VaultEntry? _entryById(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  String _nextId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefEntries,
      jsonEncode([for (final entry in _entries) entry.toJson()]),
    );
  }

  /// 删一组路径（文件或目录）；[missingOk] 为 true 时不存在不算错。
  Future<void> _deletePaths(
    List<String> paths, {
    bool missingOk = false,
  }) async {
    for (final raw in paths) {
      final path = _norm(raw);
      if (path.isEmpty) continue;
      try {
        final dir = Directory(path);
        if (dir.existsSync()) {
          await dir.delete(recursive: true);
          continue;
        }
        final file = File(path);
        if (file.existsSync()) {
          await file.delete();
        } else if (!missingOk) {
          throw FileSystemException('not found', path);
        }
      } catch (e) {
        if (!missingOk) rethrow;
      }
    }
  }

  /// 还原目标目录：优先共享存储的「下载」目录，退回 App 文档目录
  Future<String> _fallbackRestoreDir() async {
    const download = '/storage/emulated/0/Download';
    if (await Directory(download).exists()) return download;
    final docs = await getApplicationDocumentsDirectory();
    return docs.path;
  }

  static String _reason(Object error) {
    if (error is FileOpException) return error.code.name;
    if (error is FileSystemException) {
      return error.message.isEmpty ? 'fs' : error.message;
    }
    return '$error';
  }

  /// 测试用：清空内存清单与加载标记
  @visibleForTesting
  void resetForTest() {
    _entries.clear();
    _rootPath = null;
    _loadFuture = null;
    _seq = 0;
  }
}

/// 批量结果：成功项与失败项（失败项形如 `名字: 原因`）
typedef VaultBatchResult = ({
  List<String> succeeded,
  List<String> failures,
});
