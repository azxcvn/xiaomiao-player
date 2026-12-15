import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/danmaku_entry.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/pages/settings/danmaku_merge_cache_picker_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_preview_page.dart';
import 'package:moumou/pages/settings/settings_page.dart';
import 'package:moumou/services/danmaku_merge_service.dart';
import 'package:moumou/services/download/download_settings.dart';
import 'package:moumou/theme/theme_controller.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

/// 弹幕文件合并页 UI 测试：
/// - 本地选择页只列当前目录的 XML，多选返回合并页；
/// - 未设置输出目录时点合并会提示并弹出目录选择器，取消则不合并；
/// - 输出目录存在时合并完成后弹成功弹窗；
/// - 缓存选择页先显示查找提示，再按来源分组列表；
/// - 「我的 → 弹幕」组提供合并入口。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('moumou/video_info');
  const root = '/storage/emulated/0';

  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tmp = Directory.systemTemp.createTempSync('moumou_danmaku_merge_ui_');
    await DownloadSettings.instance.setDirectory(tmp.path);
    DanmakuMergeService.debugMergeOverride = null;
    DanmakuMergeService.debugCachedFilesOverride = null;
    DanmakuMergeService.debugFileStatsOverride = (path) async =>
        const DanmakuMergeFileStats(count: 2, firstTime: 1, lastTime: 10);
    DanmakuMergeService.debugFileEntriesOverride = null;
  });

  tearDown(() {
    DanmakuMergeService.debugMergeOverride = null;
    DanmakuMergeService.debugCachedFilesOverride = null;
    DanmakuMergeService.debugFileStatsOverride = null;
    DanmakuMergeService.debugFileEntriesOverride = null;
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  void stubDirectoryChannel(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'listDirectory') {
          final args = (call.arguments as Map?) ?? const {};
          if (args['path'] == root) {
            return <Map<String, Object?>>[
              {
                'name': 'ep1.xml',
                'path': '$root/ep1.xml',
                'isDirectory': false,
                'size': 1,
                'modifiedMs': 0,
              },
              {
                'name': 'ep2.xml',
                'path': '$root/ep2.xml',
                'isDirectory': false,
                'size': 1,
                'modifiedMs': 0,
              },
              {
                'name': 'note.txt',
                'path': '$root/note.txt',
                'isDirectory': false,
                'size': 1,
                'modifiedMs': 0,
              },
              {
                'name': 'folder',
                'path': '$root/folder',
                'isDirectory': true,
                'size': 0,
                'modifiedMs': 0,
              },
            ];
          }
          return <Map<String, Object?>>[];
        }
        if (call.method == 'getStorageRoots') {
          return <Map<String, Object?>>[];
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });
  }

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openPickAction(WidgetTester tester, String label) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> addTwoLocalFiles(WidgetTester tester) async {
    await openPickAction(tester, '本地选取');
    await tester.tap(find.text('ep1.xml'));
    await tester.pump();
    await tester.tap(find.text('ep2.xml'));
    await tester.pump();
    await tester.tap(find.text('添加（2）'));
    await tester.pumpAndSettle();
  }

  Future<void> pumpPreview(
    WidgetTester tester,
    List<DanmakuEntry> entries,
  ) async {
    DanmakuMergeService.debugFileEntriesOverride = (path) async => entries;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: const DanmakuMergePreviewPage(
          file: DanmakuMergeFileRef(
            path: '/tmp/preview.xml',
            name: 'preview.xml',
            source: DanmakuMergeSource.local,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  testWidgets('完整流程：本地选两个 XML → 合并 → 成功弹窗', (tester) async {
    stubDirectoryChannel(tester);
    List<DanmakuMergeFileRef>? capturedFiles;
    String? capturedDir;
    String? capturedName;
    DanmakuMergeService.debugMergeOverride = (files, outputDir, fileName) async {
      capturedFiles = files;
      capturedDir = outputDir;
      capturedName = fileName;
      return DanmakuMergeResult(
        outputPath: p.join(outputDir, 'ep1_合并.xml'),
        count: 7,
      );
    };

    await pumpApp(tester, const DanmakuMergePage());
    expect(find.text('弹幕文件合并'), findsOneWidget);
    expect(find.text('还没有添加弹幕文件'), findsOneWidget);

    await openPickAction(tester, '本地选取');
    expect(find.text('选择本地弹幕'), findsOneWidget);
    expect(find.text('ep1.xml'), findsOneWidget);
    expect(find.text('ep2.xml'), findsOneWidget);
    expect(find.text('note.txt'), findsNothing);
    expect(find.text('folder'), findsOneWidget);

    await tester.tap(find.text('ep1.xml'));
    await tester.pump();
    await tester.tap(find.text('ep2.xml'));
    await tester.pump();
    await tester.tap(find.text('添加（2）'));
    await tester.pumpAndSettle();

    expect(find.text('待合并文件（2）'), findsOneWidget);
    expect(find.text('本地文件'), findsNWidgets(2));

    await tester.tap(find.text('合并并输出'));
    await tester.pumpAndSettle();
    expect(find.text('输出文件名'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'ep1_合并',
    );

    await tester.enterText(find.byType(TextField), 'a/b');
    await tester.tap(find.text('确定'));
    await tester.pump();
    expect(find.text('文件名不能为空，也不能包含路径分隔符'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '我的合并');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(capturedFiles!.map((f) => f.path).toList(), [
      '$root/ep1.xml',
      '$root/ep2.xml',
    ]);
    expect(capturedDir, tmp.path);
    expect(capturedName, '我的合并.xml');
    expect(find.text('合并完成'), findsOneWidget);
    expect(find.text('共合并 7 条弹幕'), findsOneWidget);
    expect(find.text(p.join(tmp.path, 'ep1_合并.xml')), findsOneWidget);
  });

  testWidgets('未设置输出目录：点合并提示并弹目录选择，取消后不合并', (tester) async {
    stubDirectoryChannel(tester);
    await DownloadSettings.instance.setDirectory('');
    var mergeCalled = false;
    DanmakuMergeService.debugMergeOverride = (files, outputDir, fileName) async {
      mergeCalled = true;
      return const DanmakuMergeResult(outputPath: '/x.xml', count: 1);
    };

    await pumpApp(tester, const DanmakuMergePage());
    await addTwoLocalFiles(tester);

    await tester.tap(find.text('合并并输出'));
    await tester.pumpAndSettle();

    expect(find.text('请先设置下载目录'), findsOneWidget);
    expect(find.text('选择下载目录'), findsOneWidget);
    expect(mergeCalled, isFalse);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(mergeCalled, isFalse);
    expect(find.text('合并完成'), findsNothing);
    expect(find.text('选择下载目录'), findsNothing);
  });

  testWidgets('缓存页：先显示正在查找，再按来源分组列出文件', (tester) async {
    final completer = Completer<List<DanmakuMergeFileRef>>();
    DanmakuMergeService.debugCachedFilesOverride = () => completer.future;

    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: const DanmakuMergeCachePickerPage(),
      ),
    );
    await tester.pump();
    expect(find.text('正在查找已缓存的弹幕…'), findsOneWidget);
    expect(find.text('a.xml'), findsNothing);

    completer.complete(const [
      DanmakuMergeFileRef(
        path: '/cache/network/a.xml',
        name: 'a.xml',
        source: DanmakuMergeSource.networkCache,
      ),
      DanmakuMergeFileRef(
        path: '/cache/bilibili/2.xml',
        name: '2.xml',
        source: DanmakuMergeSource.bilibiliCache,
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('正在查找已缓存的弹幕…'), findsNothing);
    expect(find.text('网络缓存'), findsOneWidget);
    expect(find.text('B 站缓存'), findsOneWidget);
    expect(find.text('a.xml'), findsOneWidget);
    expect(find.text('2.xml'), findsOneWidget);

    await tester.tap(find.text('a.xml'));
    await tester.pump();
    expect(find.text('添加（1）'), findsOneWidget);

    await tester.tap(find.text('全选'));
    await tester.pump();
    expect(find.text('添加（2）'), findsOneWidget);

    await tester.tap(find.text('反选'));
    await tester.pump();
    expect(find.text('添加（0）'), findsOneWidget);
  });

  testWidgets('本地选择页支持全选与反选', (tester) async {
    stubDirectoryChannel(tester);
    await pumpApp(tester, const DanmakuMergePage());
    await openPickAction(tester, '本地选取');

    await tester.tap(find.text('全选'));
    await tester.pump();
    expect(find.text('添加（2）'), findsOneWidget);

    await tester.tap(find.text('反选'));
    await tester.pump();
    expect(find.text('添加（0）'), findsOneWidget);

    await tester.tap(find.text('ep1.xml'));
    await tester.pump();
    await tester.tap(find.text('反选'));
    await tester.pump();
    expect(find.text('添加（1）'), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'ep1.xml'),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'ep2.xml'),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('一键清空待合并文件', (tester) async {
    stubDirectoryChannel(tester);
    await pumpApp(tester, const DanmakuMergePage());
    await addTwoLocalFiles(tester);

    expect(find.text('待合并文件（2）'), findsOneWidget);
    await tester.tap(find.text('清空'));
    await tester.pumpAndSettle();

    expect(find.text('待合并文件（0）'), findsOneWidget);
    expect(find.text('还没有添加弹幕文件'), findsOneWidget);
    expect(find.text('清空'), findsNothing);
  });

  testWidgets('合并页显示条数与最晚弹幕时间，点进预览可按时间排序与搜索', (tester) async {
    stubDirectoryChannel(tester);
    DanmakuMergeService.debugFileStatsOverride = (path) async {
      return path.endsWith('ep1.xml')
          ? const DanmakuMergeFileStats(
              count: 3,
              firstTime: 2,
              lastTime: 10,
            )
          : const DanmakuMergeFileStats(
              count: 2,
              firstTime: 1,
              lastTime: 10,
            );
    };
    DanmakuMergeService.debugFileEntriesOverride = (path) async {
      if (!path.endsWith('ep1.xml')) return const [];
      return const [
        DanmakuEntry(time: 10, mode: 1, color: 0xFFFFFF, text: '后面的弹幕'),
        DanmakuEntry(time: 2, mode: 1, color: 0xFFFFFF, text: '开播大吉'),
        DanmakuEntry(time: 5, mode: 1, color: 0xFFFFFF, text: '聊聊剧情'),
      ];
    };

    await pumpApp(tester, const DanmakuMergePage());
    await addTwoLocalFiles(tester);
    expect(find.text('3 条'), findsOneWidget);
    expect(find.text('2 条'), findsOneWidget);
    expect(find.text('最晚弹幕 00:10'), findsNWidgets(2));

    await tester.tap(find.text('ep1.xml'));
    await tester.pumpAndSettle();
    expect(find.text('弹幕预览'), findsOneWidget);
    expect(find.text('总条数'), findsOneWidget);
    expect(find.text('最早'), findsOneWidget);
    expect(find.text('最晚'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    final firstY = tester.getTopLeft(find.text('开播大吉')).dy;
    final middleY = tester.getTopLeft(find.text('聊聊剧情')).dy;
    final lastY = tester.getTopLeft(find.text('后面的弹幕')).dy;
    expect(firstY < middleY && middleY < lastY, isTrue);

    await tester.tap(find.text('时间升序'));
    await tester.pumpAndSettle();
    expect(find.text('时间降序'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('后面的弹幕')).dy <
          tester.getTopLeft(find.text('开播大吉')).dy,
      isTrue,
    );

    await tester.enterText(find.byType(TextField), '剧情');
    await tester.pumpAndSettle();
    expect(find.text('聊聊剧情'), findsOneWidget);
    expect(find.text('开播大吉'), findsNothing);
    expect(find.text('后面的弹幕'), findsNothing);

    await tester.enterText(find.byType(TextField), '不存在的弹幕');
    await tester.pumpAndSettle();
    expect(find.text('没有匹配的弹幕'), findsOneWidget);
  });

  testWidgets('点进预览后立刻返回：停留不足 150ms 不启动解析', (tester) async {
    stubDirectoryChannel(tester);
    var loadCount = 0;
    DanmakuMergeService.debugFileEntriesOverride = (path) async {
      loadCount++;
      return const [];
    };

    await pumpApp(tester, const DanmakuMergePage());
    await addTwoLocalFiles(tester);
    await tester.tap(find.text('ep1.xml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('弹幕预览'), findsOneWidget);

    Navigator.of(tester.element(find.text('弹幕预览'))).pop();
    await tester.pumpAndSettle();
    expect(loadCount, 0);
  });

  testWidgets('预览页按时间跳转：从该时间第一条弹幕开始显示', (tester) async {
    await pumpPreview(tester, const [
      DanmakuEntry(time: 2, mode: 1, color: 0xFFFFFF, text: '二秒'),
      DanmakuEntry(time: 5, mode: 1, color: 0xFFFFFF, text: '五秒'),
      DanmakuEntry(time: 10, mode: 1, color: 0xFFFFFF, text: '十秒'),
      DanmakuEntry(time: 12, mode: 1, color: 0xFFFFFF, text: '十二秒'),
    ]);

    await tester.tap(find.text('时间跳转'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpHour')),
      '0',
    );
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpMinute')),
      '0',
    );
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpSecond')),
      '6',
    );
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect(find.text('从 00:06 开始'), findsOneWidget);
    expect(find.text('十秒'), findsOneWidget);
    expect(find.text('十二秒'), findsOneWidget);
    expect(find.text('二秒'), findsNothing);
    expect(find.text('五秒'), findsNothing);

    await tester.tap(find.byTooltip('清除时间过滤'));
    await tester.pumpAndSettle();
    expect(find.text('从 00:06 开始'), findsNothing);
    expect(find.text('二秒'), findsOneWidget);
  });

  testWidgets('预览页按时间跳转：之后没有弹幕时提醒', (tester) async {
    await pumpPreview(tester, const [
      DanmakuEntry(time: 2, mode: 1, color: 0xFFFFFF, text: '二秒'),
      DanmakuEntry(time: 10, mode: 1, color: 0xFFFFFF, text: '十秒'),
    ]);

    await tester.tap(find.text('时间跳转'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpHour')),
      '0',
    );
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpMinute')),
      '1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('danmakuJumpSecond')),
      '0',
    );
    await tester.tap(find.text('确定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('该时间之后没有弹幕'), findsOneWidget);
    expect(find.text('从 01:00 开始'), findsNothing);
  });

  testWidgets('预览页滚动后显示返回顶部按钮，点击回到顶部', (tester) async {
    await pumpPreview(tester, [
      for (var i = 0; i < 80; i++)
        DanmakuEntry(time: i.toDouble(), mode: 1, color: 0xFFFFFF, text: '弹幕$i'),
    ]);

    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('弹幕0'), findsOneWidget);
  });

  testWidgets('我的 → 弹幕组包含弹幕文件合并入口', (tester) async {
    await pumpApp(tester, SettingsPage(controller: ThemeController()));
    await tester.scrollUntilVisible(find.text('弹幕文件合并'), 300);
    await tester.ensureVisible(find.text('弹幕文件合并'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('弹幕文件合并'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('本地选取'), findsOneWidget);
    expect(find.text('缓存选取'), findsOneWidget);
  });
}
