import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/danmaku_entry.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/services/background_task_queue.dart';
import 'package:moumou/services/bilibili/bili_danmaku_service.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/services/danmaku_network_service.dart';
import 'package:moumou/utils/danmaku_xml.dart';
import 'package:path/path.dart' as p;

/// 弹幕文件合并服务测试：
/// - 两份 XML 合并后按时间排序、条数正确、输出文件不覆盖已有文件；
/// - 单个文件不可读/无有效弹幕时整次失败并带出文件名；
/// - 已缓存列表只列两类私有目录的 `.xml`，并按来源归类。
String _xml(List<(double, String)> items) {
  return danmakuEntriesToBiliXml([
    for (final item in items)
      DanmakuEntry(
        time: item.$1,
        mode: 1,
        color: 0xFFFFFF,
        text: item.$2,
      ),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('moumou_danmaku_merge_');
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    DanmakuNetworkService.debugDirectoryOverride = null;
    BiliDanmakuService.debugDirectoryOverride = null;
  });

  DanmakuMergeFileRef ref(
    File file, {
    DanmakuMergeSource source = DanmakuMergeSource.local,
  }) {
    return DanmakuMergeFileRef(
      path: file.path,
      name: p.basename(file.path),
      source: source,
    );
  }

  test('合并两份 XML：按时间排序并输出新文件', () async {
    final a = File(p.join(tmp.path, 'A.xml'))
      ..writeAsStringSync(_xml([(3.0, 'A2'), (1.0, 'A1')]));
    final b = File(p.join(tmp.path, 'B.xml'))
      ..writeAsStringSync(_xml([(2.0, 'B2'), (0.5, 'B1')]));
    final out = Directory(p.join(tmp.path, 'out'))..createSync();

    final result = await DanmakuMergeService.mergeFiles(
      files: [
        ref(a, source: DanmakuMergeSource.local),
        ref(b, source: DanmakuMergeSource.networkCache),
      ],
      outputDir: out.path,
      fileName: DanmakuMergeService.defaultOutputBaseName([ref(a), ref(b)]),
    );

    expect(result.count, 4);
    expect(p.basename(result.outputPath), 'A_合并.xml');
    final merged = parseDanmakuXml(File(result.outputPath).readAsStringSync());
    expect(merged.map((e) => e.text).toList(), ['B1', 'A1', 'B2', 'A2']);
    expect(merged.map((e) => e.time).toList(), [0.5, 1.0, 2.0, 3.0]);
  });

  test('重名输出自动避让，不覆盖已有文件', () async {
    final a = File(p.join(tmp.path, 'A.xml'))
      ..writeAsStringSync(_xml([(1.0, 'A')]));
    final b = File(p.join(tmp.path, 'B.xml'))
      ..writeAsStringSync(_xml([(2.0, 'B')]));
    final out = Directory(p.join(tmp.path, 'out'))..createSync();
    final existing = File(p.join(out.path, 'A_合并.xml'))
      ..writeAsStringSync('existing');

    final result = await DanmakuMergeService.mergeFiles(
      files: [ref(a), ref(b)],
      outputDir: out.path,
      fileName: 'A_合并',
    );

    expect(p.basename(result.outputPath), 'A_合并 (1).xml');
    expect(existing.readAsStringSync(), 'existing');
  });

  test('选中文件无有效弹幕：整次失败并带出文件名', () async {
    final good = File(p.join(tmp.path, 'good.xml'))
      ..writeAsStringSync(_xml([(1.0, 'good')]));
    final bad = File(p.join(tmp.path, 'bad.xml'))
      ..writeAsStringSync('<i></i>');
    final out = Directory(p.join(tmp.path, 'out'))..createSync();

    await expectLater(
      DanmakuMergeService.mergeFiles(
        files: [ref(good), ref(bad)],
        outputDir: out.path,
        fileName: '合并',
      ),
      throwsA(
        isA<DanmakuMergeException>().having(
          (e) => e.fileName,
          'fileName',
          'bad.xml',
        ),
      ),
    );
    expect(out.listSync(), isEmpty);
  });

  test('自定义输出文件名：自动补 .xml 并拒绝路径分隔符', () async {
    final a = File(p.join(tmp.path, 'A.xml'))
      ..writeAsStringSync(_xml([(1.0, 'A')]));
    final b = File(p.join(tmp.path, 'B.xml'))
      ..writeAsStringSync(_xml([(2.0, 'B')]));
    final out = Directory(p.join(tmp.path, 'out'))..createSync();

    final result = await DanmakuMergeService.mergeFiles(
      files: [ref(a), ref(b)],
      outputDir: out.path,
      fileName: '我的合并.XML',
    );

    expect(p.basename(result.outputPath), '我的合并.xml');
    expect(
      DanmakuMergeService.normalizeOutputFileName('  合集  '),
      '合集.xml',
    );
    expect(
      () => DanmakuMergeService.normalizeOutputFileName('a/b'),
      throwsFormatException,
    );
    expect(
      () => DanmakuMergeService.normalizeOutputFileName('   '),
      throwsFormatException,
    );
  });

  test('读取单文件统计与按时间排序的条目', () {
    final file = File(p.join(tmp.path, 'A.xml'))
      ..writeAsStringSync(_xml([(3.0, 'A2'), (1.0, 'A1')]));
    final empty = File(p.join(tmp.path, 'empty.xml'))
      ..writeAsStringSync('<i></i>');

    final stats = readDanmakuMergeFileStats(file.path);
    expect(stats!.count, 2);
    expect(stats.firstTime, 1.0);
    expect(stats.lastTime, 3.0);
    final entries = readDanmakuMergeEntries(file.path);
    expect(entries.map((entry) => entry.text).toList(), ['A1', 'A2']);
    expect(entries.map((entry) => entry.time).toList(), [1.0, 3.0]);

    expect(readDanmakuMergeFileStats(empty.path), isNull);
    expect(readDanmakuMergeEntries(empty.path), isEmpty);
  });

  test('后台任务队列可读取统计/条目，取消后返回取消异常', () async {
    final file = File(p.join(tmp.path, 'A.xml'))
      ..writeAsStringSync(_xml([(3.0, 'A2'), (1.0, 'A1')]));

    final stats = await DanmakuMergeService.readFileStats(file.path).future;
    expect(stats!.count, 2);
    expect(stats.firstTime, 1.0);
    expect(stats.lastTime, 3.0);

    final entries = await DanmakuMergeService.readFileEntries(file.path).future;
    expect(entries.map((entry) => entry.text).toList(), ['A1', 'A2']);

    final canceled = DanmakuMergeService.readFileEntries(file.path);
    canceled.cancel();
    await expectLater(
      canceled.future,
      throwsA(isA<BackgroundTaskCancelled>()),
    );
  });

  test('已缓存列表只列 XML，并区分网络缓存与 B 站缓存', () async {
    final network = Directory(p.join(tmp.path, 'network'))
      ..createSync(recursive: true);
    final bilibili = Directory(p.join(tmp.path, 'bilibili'))
      ..createSync(recursive: true);
    File(p.join(network.path, 'a.xml')).writeAsStringSync('<i></i>');
    File(p.join(network.path, 'b.XML')).writeAsStringSync('<i></i>');
    File(p.join(network.path, 'note.txt')).writeAsStringSync('');
    Directory(p.join(network.path, 'sub')).createSync();
    File(p.join(network.path, 'sub', 'nested.xml')).writeAsStringSync('<i></i>');
    File(p.join(bilibili.path, '10.xml')).writeAsStringSync('<i></i>');
    File(p.join(bilibili.path, '2.xml')).writeAsStringSync('<i></i>');
    File(p.join(bilibili.path, 'note.md')).writeAsStringSync('');

    DanmakuNetworkService.debugDirectoryOverride = () async => network;
    BiliDanmakuService.debugDirectoryOverride = () async => bilibili;

    final files = await DanmakuMergeService.listCachedFiles();
    final networkNames = files
        .where((f) => f.source == DanmakuMergeSource.networkCache)
        .map((f) => f.name)
        .toList();
    final biliNames = files
        .where((f) => f.source == DanmakuMergeSource.bilibiliCache)
        .map((f) => f.name)
        .toList();

    expect(networkNames, ['a.xml', 'b.XML']);
    expect(biliNames, ['2.xml', '10.xml']);
    expect(files.every((f) => f.name.toLowerCase().endsWith('.xml')), isTrue);
  });
}
