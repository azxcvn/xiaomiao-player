import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/l10n/app_localizations_zh.dart';
import 'package:moumou/models/settings_search.dart';
import 'package:moumou/pages/settings/settings_page.dart';
import 'package:moumou/pages/settings/settings_search_catalog.dart';
import 'package:moumou/pages/settings/settings_search_page.dart';
import 'package:moumou/services/settings_search_history.dart';
import 'package:moumou/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

void main() {
  group('searchSettings（纯匹配）', () {
    const entries = [
      SettingsSearchEntry(
        id: 'gpu',
        title: '启用 GPU-next',
        keywords: '解码 渲染 gpu-next libplacebo',
        subtitle: '使用新渲染器',
        category: '播放',
      ),
      SettingsSearchEntry(
        id: 'volume',
        title: '音量增强',
        keywords: '音量 增强 boost',
        category: '播放',
      ),
      SettingsSearchEntry(
        id: 'wallpaper',
        title: '自定义壁纸',
        keywords: '背景 图片 wallpaper',
        category: '外观',
      ),
    ];

    test('空查询返回空', () {
      expect(searchSettings(entries, ''), isEmpty);
      expect(searchSettings(entries, '   '), isEmpty);
    });

    test('标题命中优先于关键词命中', () {
      final results = searchSettings(entries, 'gpu');
      expect(results, isNotEmpty);
      expect(results.first.entry.id, 'gpu');
    });

    test('大小写不敏感，关键词/分类也能命中', () {
      expect(searchSettings(entries, 'WALLPAPER').single.entry.id, 'wallpaper');
      expect(searchSettings(entries, 'boost').single.entry.id, 'volume');
      expect(searchSettings(entries, '外观').single.entry.id, 'wallpaper');
    });

    test('多个关键词必须全部命中', () {
      final results = searchSettings(entries, '解码 渲染');
      expect(results.map((r) => r.entry.id), ['gpu']);
      expect(searchSettings(entries, '解码 音量'), isEmpty);
    });

    test('字段里多个词用空格分隔也能被连写查询命中', () {
      final results = searchSettings(entries, '解码渲染');
      expect(results.map((r) => r.entry.id), ['gpu']);
    });
  });

  test('设置目录能搜到 GPU-next 与深色模式', () {
    final l10n = AppLocalizationsZh();
    final items = buildSettingsSearchItems(l10n);
    final entries = [for (final item in items) item.entry];
    expect(
      searchSettings(entries, 'GPU-next').map((r) => r.entry.title),
      contains('启用 GPU-next'),
    );
    expect(
      searchSettings(entries, '深色').map((r) => r.entry.title),
      contains('外观模式'),
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SettingsSearchHistory.instance.resetForTest();
  });

  test('搜索历史：去重置顶、上限淘汰、跨重启保留、可清空', () async {
    final history = SettingsSearchHistory.instance;
    await history.add('  深色  ');
    await history.add('字幕');
    expect(history.entries, ['字幕', '深色']);
    await history.add('深色');
    expect(history.entries, ['深色', '字幕']);

    for (var i = 0; i < SettingsSearchHistory.maxEntries + 3; i++) {
      await history.add('词$i');
    }
    expect(history.entries.length, SettingsSearchHistory.maxEntries);
    expect(history.entries.first, '词${SettingsSearchHistory.maxEntries + 2}');

    history.resetForTest();
    await history.ensureLoaded();
    expect(history.entries.length, SettingsSearchHistory.maxEntries);
    expect(history.entries.first, '词${SettingsSearchHistory.maxEntries + 2}');

    await history.clear();
    expect(history.entries, isEmpty);
  });

  testWidgets('「我的」页顶部有搜索入口，点开进入设置搜索页', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: SettingsPage(controller: ThemeController()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('搜索设置…'), findsOneWidget);
    await tester.tap(find.text('搜索设置…'));
    await tester.pumpAndSettle();
    expect(find.text('搜索设置'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('搜索页输入关键词展示结果并可进入对应设置页', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: SettingsSearchPage(controller: ThemeController()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'GPU-next');
    await tester.pumpAndSettle();
    expect(find.textContaining('启用 GPU-next'), findsWidgets);

    await tester.tap(find.textContaining('启用 GPU-next').first);
    await tester.pumpAndSettle();
    expect(find.text('播放设置'), findsOneWidget);

    // 让锚点高亮定时器结束，避免测试结束时留下 pending timer。
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('搜索后出现历史记录，可点击回填、可清空', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: SettingsSearchPage(controller: ThemeController()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('最近搜索'), findsNothing);

    await tester.enterText(find.byType(TextField), '深色');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    expect(find.text('最近搜索'), findsOneWidget);
    expect(find.text('深色'), findsWidgets);

    await tester.tap(find.text('清空'));
    await tester.pumpAndSettle();
    expect(find.text('最近搜索'), findsNothing);
    expect(SettingsSearchHistory.instance.entries, isEmpty);
  });
}
