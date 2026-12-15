import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/danmaku_merge_file.dart';
import 'package:moumou/pages/settings/danmaku_merge_cache_picker_page.dart';
import 'package:moumou/pages/settings/danmaku_merge_page.dart';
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
  });

  tearDown(() {
    DanmakuMergeService.debugMergeOverride = null;
    DanmakuMergeService.debugCachedFilesOverride = null;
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

  Future<void> addTwoLocalFiles(WidgetTester tester) async {
    await tester.tap(find.text('从本地选择'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ep1.xml'));
    await tester.pump();
    await tester.tap(find.text('ep2.xml'));
    await tester.pump();
    await tester.tap(find.text('添加（2）'));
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

    await tester.tap(find.text('从本地选择'));
    await tester.pumpAndSettle();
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
    expect(find.text('网络弹幕缓存'), findsOneWidget);
    expect(find.text('B 站弹幕缓存'), findsOneWidget);
    expect(find.text('a.xml'), findsOneWidget);
    expect(find.text('2.xml'), findsOneWidget);

    await tester.tap(find.text('a.xml'));
    await tester.pump();
    expect(find.text('添加（1）'), findsOneWidget);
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

  testWidgets('我的 → 弹幕组包含弹幕文件合并入口', (tester) async {
    await pumpApp(tester, SettingsPage(controller: ThemeController()));
    await tester.scrollUntilVisible(find.text('弹幕文件合并'), 300);
    await tester.ensureVisible(find.text('弹幕文件合并'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('弹幕文件合并'));
    await tester.pumpAndSettle();
    expect(find.text('从本地选择'), findsOneWidget);
    expect(find.text('从已缓存选择'), findsOneWidget);
  });
}
