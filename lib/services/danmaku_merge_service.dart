/// 弹幕文件合并服务：列举已缓存弹幕、读取多个 B站 XML、合并并输出新 XML。
///
/// 合并与来源无关：本地文件与两类缓存文件都只落成 [DanmakuMergeFileRef.path]，
/// 后面的读取、解析、排序、序列化共用同一条流水线。
///
/// 第一版范围：按各文件原有时间直接拼接，不做时间偏移、不做文本去重；
/// 输出复用现有 B站 XML 序列化 [danmakuEntriesToBiliXml]。
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:moumou/models/danmaku_entry.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/services/background_task_queue.dart';
import 'package:moumou/services/bilibili/bili_danmaku_service.dart';
import 'package:moumou/services/danmaku_network_service.dart';
import 'package:moumou/utils/danmaku_xml.dart';
import 'package:moumou/utils/file_ops.dart';
import 'package:moumou/utils/natural_compare.dart';
import 'package:path/path.dart' as p;

/// 合并失败时携带的文件名（读取失败或读不出任何有效弹幕）。
class DanmakuMergeException implements Exception {
  final String fileName;

  const DanmakuMergeException(this.fileName);

  @override
  String toString() => 'DanmakuMergeException($fileName)';
}

/// 合并输出结果。
class DanmakuMergeResult {
  final String outputPath;
  final int count;

  const DanmakuMergeResult({required this.outputPath, required this.count});
}

/// 后台 isolate 的合并产物；[failedFile] 非空表示该文件读取/解析失败。
class DanmakuMergeComputation {
  final String? xml;
  final int count;
  final String? failedFile;

  const DanmakuMergeComputation({this.xml, this.count = 0, this.failedFile});
}

/// 读取并合并多个 B站 XML 文件（后台 isolate 入口，也可直接单测）。
///
/// 每个文件都必须至少读出 1 条有效弹幕；只要有文件读不出来或没有有效弹幕，
/// 整体不生成输出，避免悄悄吞掉用户选中的文件。
DanmakuMergeComputation mergeDanmakuXmlFiles(List<String> paths) {
  final entries = <DanmakuEntry>[];
  for (final path in paths) {
    final name = p.basename(path);
    final content = _readText(path);
    if (content == null) {
      return DanmakuMergeComputation(failedFile: name);
    }
    final parsed = parseDanmakuXml(content);
    if (parsed.isEmpty) {
      return DanmakuMergeComputation(failedFile: name);
    }
    entries.addAll(parsed);
  }
  entries.sort((a, b) {
    final byTime = a.time.compareTo(b.time);
    if (byTime != 0) return byTime;
    return a.text.compareTo(b.text);
  });
  return DanmakuMergeComputation(
    xml: danmakuEntriesToBiliXml(entries),
    count: entries.length,
  );
}

String? _readText(String path) {
  try {
    return File(path).readAsStringSync();
  } catch (_) {
    return null;
  }
}

/// 后台 isolate 入口：读取单个弹幕文件并返回统计（不可读或无有效弹幕返回 null）。
DanmakuMergeFileStats? readDanmakuMergeFileStats(String path) {
  final content = _readText(path);
  if (content == null) return null;
  final stats = scanDanmakuXmlStats(content);
  if (stats == null) return null;
  return DanmakuMergeFileStats(
    count: stats.count,
    firstTime: stats.minTime,
    lastTime: stats.maxTime,
  );
}

/// 后台 isolate 入口：读取单个弹幕文件并按时间升序返回全部条目。
List<DanmakuEntry> readDanmakuMergeEntries(String path) {
  final content = _readText(path);
  if (content == null) return const [];
  return parseDanmakuXml(content);
}

const _taskStats = 'stats';
const _taskEntries = 'entries';
const _taskMerge = 'merge';

/// 优先级：合并最高，预览其次，后台统计最低（会被前台任务抢占并重新排队）。
const _priorityStats = 0;
const _priorityEntries = 10;
const _priorityMerge = 20;

/// 合并功能共用的单通道任务队列（同一时间只跑一个解析 isolate）。
final BackgroundTaskQueue _mergeTaskQueue = BackgroundTaskQueue(
  workerMain: _danmakuMergeWorkerMain,
);

/// isolate 入口：按操作类型分发到具体的解析/合并函数。
void _danmakuMergeWorkerMain(BackgroundTaskRequest request) {
  final replyPort = request.replyPort;
  try {
    final Object? result = switch (request.operation) {
      _taskStats => readDanmakuMergeFileStats(request.argument! as String),
      _taskEntries => readDanmakuMergeEntries(request.argument! as String),
      _taskMerge => mergeDanmakuXmlFiles(
          List<String>.from(request.argument! as List),
        ),
      _ => throw ArgumentError.value(request.operation, 'operation'),
    };
    replyPort.send([0, result]);
  } catch (e) {
    replyPort.send([1, '$e']);
  }
}

class DanmakuMergeService {
  DanmakuMergeService._();

  /// 测试注入：覆盖缓存列表读取（避免测试依赖应用私有目录）。
  @visibleForTesting
  static Future<List<DanmakuMergeFileRef>> Function()? debugCachedFilesOverride;

  /// 测试注入：覆盖合并实现（避免 widget 测试里起 isolate）。
  @visibleForTesting
  static Future<DanmakuMergeResult> Function(
    List<DanmakuMergeFileRef> files,
    String outputDir,
    String fileName,
  )? debugMergeOverride;

  /// 测试注入：覆盖单文件统计读取（避免依赖真实磁盘内容）。
  @visibleForTesting
  static Future<DanmakuMergeFileStats?> Function(String path)?
      debugFileStatsOverride;

  /// 测试注入：覆盖单文件条目读取（避免 widget 测试里起 isolate）。
  @visibleForTesting
  static Future<List<DanmakuEntry>> Function(String path)?
      debugFileEntriesOverride;

  /// 读取单文件统计（条数、首条与末条时间），返回可取消任务句柄。
  static BackgroundTaskHandle<DanmakuMergeFileStats?> readFileStats(
    String path,
  ) {
    final override = debugFileStatsOverride;
    if (override != null) {
      return BackgroundTaskHandle<DanmakuMergeFileStats?>(
        future: override(path),
        cancel: () {},
      );
    }
    return _mergeTaskQueue.schedule<DanmakuMergeFileStats?>(
      operation: _taskStats,
      argument: path,
      priority: _priorityStats,
    );
  }

  /// 读取单文件全部弹幕条目（按时间升序），返回可取消任务句柄。
  static BackgroundTaskHandle<List<DanmakuEntry>> readFileEntries(
    String path,
  ) {
    final override = debugFileEntriesOverride;
    if (override != null) {
      return BackgroundTaskHandle<List<DanmakuEntry>>(
        future: override(path),
        cancel: () {},
      );
    }
    return _mergeTaskQueue.schedule<List<DanmakuEntry>>(
      operation: _taskEntries,
      argument: path,
      priority: _priorityEntries,
    );
  }

  /// 默认输出文件基名（不含 `.xml`）：首个文件基名加「_合并」。
  static String defaultOutputBaseName(List<DanmakuMergeFileRef> files) {
    final base = files.isEmpty
        ? ''
        : p.basenameWithoutExtension(files.first.name).trim();
    return '${base.isEmpty ? '合并弹幕' : base}_合并';
  }

  /// 校验并规范化输出文件名：去首尾空白、统一补 `.xml`，禁止路径分隔符。
  static String normalizeOutputFileName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.contains('/') ||
        trimmed.contains('\\')) {
      throw const FormatException('无效的文件名');
    }
    final base = trimmed.toLowerCase().endsWith('.xml')
        ? trimmed.substring(0, trimmed.length - 4).trim()
        : trimmed;
    if (base.isEmpty || base == '.' || base == '..') {
      throw const FormatException('无效的文件名');
    }
    return '$base.xml';
  }

  /// 列出应用私有目录里的两类弹幕缓存（网络弹幕 + B 站原声），只取 `.xml`。
  static Future<List<DanmakuMergeFileRef>> listCachedFiles() async {
    final override = debugCachedFilesOverride;
    if (override != null) return override();
    final network = await _listXmlFiles(
      await DanmakuNetworkService.cacheDirectory(),
      DanmakuMergeSource.networkCache,
    );
    final bilibili = await _listXmlFiles(
      await BiliDanmakuService.cacheDirectory(),
      DanmakuMergeSource.bilibiliCache,
    );
    return [...network, ...bilibili];
  }

  static Future<List<DanmakuMergeFileRef>> _listXmlFiles(
    Directory? dir,
    DanmakuMergeSource source,
  ) async {
    if (dir == null) return const [];
    final files = <DanmakuMergeFileRef>[];
    try {
      if (!await dir.exists()) return const [];
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (!name.toLowerCase().endsWith('.xml')) continue;
        files.add(
          DanmakuMergeFileRef(path: entity.path, name: name, source: source),
        );
      }
    } catch (_) {
      return const [];
    }
    files.sort((a, b) => naturalCompare(a.name, b.name));
    return files;
  }

  /// 合并 [files] 并写入 [outputDir] 下的新 XML 文件，不覆盖已有文件。
  static Future<DanmakuMergeResult> mergeFiles({
    required List<DanmakuMergeFileRef> files,
    required String outputDir,
    required String fileName,
  }) async {
    final outputName = normalizeOutputFileName(fileName);
    final override = debugMergeOverride;
    if (override != null) return override(files, outputDir, outputName);
    if (files.isEmpty) {
      throw ArgumentError.value(files, 'files', '至少需要一个弹幕文件');
    }
    final task = _mergeTaskQueue.schedule<DanmakuMergeComputation>(
      operation: _taskMerge,
      argument: [for (final file in files) file.path],
      priority: _priorityMerge,
    );
    final computation = await task.future;
    final failed = computation.failedFile;
    if (failed != null) throw DanmakuMergeException(failed);

    final name = FileOps.uniqueName(
      outputName,
      (candidate) => File(p.join(outputDir, candidate)).existsSync(),
    );
    final file = File(p.join(outputDir, name));
    await file.writeAsString(computation.xml ?? '', flush: true);
    return DanmakuMergeResult(
      outputPath: file.path,
      count: computation.count,
    );
  }
}
