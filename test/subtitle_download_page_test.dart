import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moumou/models/subtitle_entry.dart';
import 'package:moumou/models/wyzie_models.dart';
import 'package:moumou/pages/subtitle/subtitle_download_page.dart';
import 'package:moumou/pages/subtitle/subtitle_settings_page.dart';
import 'package:moumou/services/download/download_settings.dart';
import 'package:moumou/services/subtitle/custom_subtitle_api.dart';
import 'package:moumou/services/subtitle/subtitle_source_settings.dart';
import 'package:moumou/services/wyzie/wyzie_api.dart';
import 'package:moumou/services/wyzie/wyzie_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

/// 假 Wyzie API：按关键词回结果，可挂起（验证搜索会话号与下载快照）。
class _FakeWyzieApi extends WyzieApi {
  _FakeWyzieApi()
      : super(client: MockClient((_) async => http.Response('[]', 200)));

  final List<String> queries = [];
  final Map<String, List<WyzieSubtitle>> results = {};
  final Map<String, Completer<List<WyzieSubtitle>>> pending = {};

  /// 挂起 `fetchBytes`（下载中途改关键词用）。
  Completer<void>? fetchGate;
  int fetchCalls = 0;

  @override
  Future<List<WyzieSubtitle>> search({
    required String query,
    String apiKey = '',
    String? language,
    String? format,
    String? encoding,
    String source = 'all',
  }) {
    queries.add(query);
    final gate = pending[query];
    if (gate != null) return gate.future;
    return Future.value(results[query] ?? const []);
  }

  @override
  Future<Uint8List> fetchBytes(String url) async {
    fetchCalls++;
    final gate = fetchGate;
    if (gate != null) await gate.future;
    return Uint8List.fromList([1, 2, 3]);
  }
}

/// 假自定义源 API（方案 A）：记录查询词与地址模板，直接回通用条目。
class _FakeCustomApi extends CustomSubtitleApi {
  _FakeCustomApi()
      : super(client: MockClient((_) async => http.Response('[]', 200)));

  final List<String> queries = [];
  final List<String> templates = [];
  int fetchCalls = 0;

  @override
  Future<List<SubtitleEntry>> search({
    required String urlTemplate,
    required String query,
  }) async {
    queries.add(query);
    templates.add(urlTemplate);
    return const [
      SubtitleEntry(
        url: 'https://custom.test/a.srt',
        name: '自定义字幕',
        language: 'zh',
        format: 'srt',
        source: '自定义',
      ),
    ];
  }

  @override
  Future<Uint8List> fetchBytes(String url) async {
    fetchCalls++;
    return Uint8List.fromList([1, 2, 3]);
  }
}

WyzieSubtitle _sub(String fileName, String display) => WyzieSubtitle(
      url: 'https://sub.wyzie.io/f/$fileName',
      fileName: fileName,
      display: display,
      language: 'en',
      source: 'opensubtitles',
      format: 'srt',
    );

/// 影视字幕下载页 UI 测试：初始态（字幕设置入口 + 关键词输入 + 目录栏）、
/// 字幕设置子页五入口、语言多选摘要联动、API 密钥弹窗取消/保存回归，
/// 外加 B12 的两条并发纪律（搜索会话号 P2-35 / 下载对选中项快照 P2-36）。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    WyzieSettings.instance.resetForTest();
    SubtitleSourceSettings.instance.resetForTest();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    WyzieApi? api,
    CustomSubtitleApi? custom,
    List<String>? written,
  }) async {
    await tester.pumpWidget(MaterialApp(
      locale: kTestLocaleZh,
      localizationsDelegates: kTestLocalizationDelegates,
      supportedLocales: kTestSupportedLocales,
      home: SubtitleDownloadPage(
        api: api,
        customApi: custom,
        writeBytes: written == null
            ? null
            : (path, bytes) async {
                written.add(path);
              },
      ),
    ));
    await tester.pumpAndSettle();
  }

  /// 搜索/下载类用例的公共准备：设好密钥与一个真实存在的下载目录。
  Future<Directory> prepareForSearch(
    WidgetTester tester,
    WyzieApi api, {
    CustomSubtitleApi? custom,
    List<String>? written,
  }) async {
    final tmp = Directory.systemTemp.createTempSync('b12_sub_');
    addTearDown(() {
      try {
        if (tmp.existsSync()) tmp.deleteSync(recursive: true);
      } catch (_) {
        // 在途写盘可能仍持有句柄：临时目录留给系统清理
      }
    });
    await WyzieSettings.instance.setApiKey('test-key');
    await DownloadSettings.instance.setDirectory(tmp.path);
    await pumpPage(tester, api: api, custom: custom, written: written);
    return tmp;
  }

  /// 输入关键词并回车（触发 onSubmitted → _search）。
  Future<void> submit(WidgetTester tester, String keyword) async {
    await tester.enterText(find.byType(TextField), keyword);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// 点主页「字幕下载设置」入口进入设置子页。
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('字幕下载设置'));
    await tester.pumpAndSettle();
  }

  Finder endpointCard(String name) => find.ancestor(
        of: find.text(name),
        matching: find.byType(Card),
      );

  Finder endpointSwitch(String name) => find.descendant(
        of: endpointCard(name),
        matching: find.byType(Switch),
      );

  Future<void> openFabMenu(WidgetTester tester) async {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  Future<void> openAddDialog(WidgetTester tester) async {
    await openFabMenu(tester);
    await tester.tap(find.text('添加接口'));
    await tester.pumpAndSettle();
  }

  testWidgets('初始态：字幕下载设置入口 + 关键词输入 + 确定按钮 + 目录栏', (tester) async {
    await pumpPage(tester);

    expect(find.text('字幕下载设置'), findsOneWidget);
    expect(find.text('确定'), findsOneWidget);
    expect(find.text('未设置下载目录'), findsOneWidget);
    // 五个设置项已收敛到子页，主页不再平铺
    expect(find.text('WYZIE API 密钥'), findsNothing);
  });

  testWidgets('字幕设置子页：来源单选 + Wyzie 五项齐全', (tester) async {
    await pumpPage(tester);
    await openSettings(tester);

    // 来源单选（二选一）
    expect(find.text('Wyzie 字幕服务'), findsOneWidget);
    expect(find.text('自定义字幕地址'), findsOneWidget);
    // Wyzie 参数（默认来源）：五项照旧
    expect(find.text('WYZIE API 密钥'), findsOneWidget);
    expect(find.text('Wyzie 来源'), findsOneWidget);
    expect(find.text('字幕语言'), findsOneWidget);
    expect(find.text('首选格式'), findsOneWidget);
    expect(find.text('首选编码'), findsOneWidget);
  });

  testWidgets('切到自定义来源：显示空状态提示与速拨加号，Wyzie 参数隐藏', (tester) async {
    await pumpPage(tester);
    await openSettings(tester);

    await tester.tap(find.text('自定义字幕地址'));
    await tester.pumpAndSettle();

    expect(SubtitleSourceSettings.instance.kind, SubtitleSourceKind.custom);
    expect(find.text('WYZIE API 密钥'), findsNothing, reason: '互斥：非当前来源的参数不显示');
    expect(find.text('自定义参数'), findsNothing);
    expect(find.text('添加接口'), findsNothing, reason: '操作收进右下角加号菜单');
    expect(find.text('测试连接'), findsNothing);
    expect(find.text('还没有自定义接口'), findsOneWidget);
    expect(find.text('点击右下角加号添加接口'), findsOneWidget);
    expect(find.text('已添加接口'), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.textContaining('每个接口地址里都可用'), findsNothing);

    // 加号菜单：添加接口始终可用；没有启用接口时测试连接置灰
    await openFabMenu(tester);
    expect(find.text('添加接口'), findsOneWidget);
    expect(find.text('测试连接'), findsOneWidget);
    await tester.tap(find.text('测试连接'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 切回 Wyzie
    await tester.tap(find.text('Wyzie 字幕服务'));
    await tester.pumpAndSettle();
    expect(SubtitleSourceSettings.instance.kind, SubtitleSourceKind.wyzie);
    expect(find.text('WYZIE API 密钥'), findsOneWidget);
    expect(find.text('还没有自定义接口'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('自定义接口：添加弹窗保存后列表显示名称与地址', (tester) async {
    SharedPreferences.setMockInitialValues({});
    SubtitleSourceSettings.instance.resetForTest();
    await SubtitleSourceSettings.instance.setKind(SubtitleSourceKind.custom);
    await pumpPage(tester);
    await openSettings(tester);

    await openAddDialog(tester);
    // 弹窗内带「如何自定义接口地址」教程入口（点了用外部浏览器打开；测试环境
    // 无处理者 → 静默降级，不得崩）
    expect(find.text('如何自定义接口地址'), findsOneWidget);
    await tester.tap(find.text('如何自定义接口地址'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '我的接口');
    await tester.enterText(fields.at(1), 'https://example.com/sub?name={name}');
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('添加'),
      ),
    );
    await tester.pumpAndSettle();

    final added = SubtitleSourceSettings.instance.customSources.single;
    expect(added.name, '我的接口');
    expect(added.urlTemplate, 'https://example.com/sub?name={name}');
    expect(SubtitleSourceSettings.instance.activeCustomId, added.id);
    expect(find.text('我的接口'), findsOneWidget);
    expect(find.text('https://example.com/sub?name={name}'), findsOneWidget);
    expect(find.text('已添加接口'), findsOneWidget);
    expect(find.text('还没有自定义接口'), findsNothing);
    expect(find.text('点击右下角加号添加接口'), findsNothing);
    expect(find.text('添加接口'), findsNothing, reason: '菜单已收起，页面不再有添加按钮行');
    expect(tester.widget<Switch>(endpointSwitch('我的接口')).value, isTrue);
    expect(
      SubtitleSourceSettings.instance.customUrlTemplate,
      'https://example.com/sub?name={name}',
    );
  });

  testWidgets('自定义接口：开关互斥启用（可全关），支持编辑名称地址与删除', (tester) async {
    SharedPreferences.setMockInitialValues({});
    SubtitleSourceSettings.instance.resetForTest();
    final source = SubtitleSourceSettings.instance;
    await source.setKind(SubtitleSourceKind.custom);
    await source.addCustomSource(
      name: '接口 A',
      urlTemplate: 'https://a.test/sub?name={name}',
    );
    final a = source.customSources.single;
    await source.addCustomSource(
      name: '接口 B',
      urlTemplate: 'https://b.test/sub?name={name}',
    );
    final b = source.customSources.last;
    expect(source.activeCustomId, b.id);

    await pumpPage(tester);
    await openSettings(tester);
    expect(find.text('接口 A'), findsOneWidget);
    expect(find.text('接口 B'), findsOneWidget);
    expect(find.text('已添加接口'), findsOneWidget);
    expect(tester.widget<Switch>(endpointSwitch('接口 A')).value, isFalse);
    expect(tester.widget<Switch>(endpointSwitch('接口 B')).value, isTrue);

    // 打开 A → B 自动关闭
    await tester.tap(endpointSwitch('接口 A'));
    await tester.pumpAndSettle();
    expect(source.activeCustomId, a.id);
    expect(tester.widget<Switch>(endpointSwitch('接口 A')).value, isTrue);
    expect(tester.widget<Switch>(endpointSwitch('接口 B')).value, isFalse);

    // 关闭 A → 允许全部关闭
    await tester.tap(endpointSwitch('接口 A'));
    await tester.pumpAndSettle();
    expect(source.activeCustomId, isNull);
    expect(tester.widget<Switch>(endpointSwitch('接口 A')).value, isFalse);
    expect(tester.widget<Switch>(endpointSwitch('接口 B')).value, isFalse);

    // 再打开 A，方便验证编辑启用项 / 删除启用项
    await tester.tap(endpointSwitch('接口 A'));
    await tester.pumpAndSettle();
    expect(source.activeCustomId, a.id);

    // 编辑 A 的名称与地址
    await tester.tap(
      find.descendant(
        of: endpointCard('接口 A'),
        matching: find.byTooltip('更多操作'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('编辑接口'), findsOneWidget);
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '接口 A2');
    await tester.enterText(fields.at(1), 'https://a2.test/sub?name={name}');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('保存'),
      ),
    );
    await tester.pumpAndSettle();

    expect(source.customSources.first.id, a.id);
    expect(source.customSources.first.name, '接口 A2');
    expect(
      source.customSources.first.urlTemplate,
      'https://a2.test/sub?name={name}',
    );
    expect(source.activeCustomId, a.id, reason: '编辑启用项不改变启用状态');
    expect(find.text('接口 A2'), findsOneWidget);

    // 删除启用项 A2 → 不自动启用剩余的 B（允许全部关闭）
    await tester.tap(
      find.descendant(
        of: endpointCard('接口 A2'),
        matching: find.byTooltip('更多操作'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('删除接口'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('删除'),
      ),
    );
    await tester.pumpAndSettle();

    expect(source.customSources.map((e) => e.id), [b.id]);
    expect(source.activeCustomId, isNull);
    expect(find.text('接口 A2'), findsNothing);
    expect(find.text('接口 B'), findsOneWidget);
    expect(tester.widget<Switch>(endpointSwitch('接口 B')).value, isFalse);
  });

  testWidgets('自定义接口：加号菜单测试连接只测当前启用接口，弹窗带接口名', (tester) async {
    SharedPreferences.setMockInitialValues({});
    SubtitleSourceSettings.instance.resetForTest();
    final source = SubtitleSourceSettings.instance;
    await source.setKind(SubtitleSourceKind.custom);
    await source.addCustomSource(
      name: '接口 A',
      urlTemplate: 'https://a.test/sub?name={name}',
    );
    final a = source.customSources.single;
    await source.addCustomSource(
      name: '接口 B',
      urlTemplate: 'https://b.test/sub?name={name}',
    );
    await source.setCustomSourceEnabled(a.id, true);

    final custom = _FakeCustomApi();
    await tester.pumpWidget(MaterialApp(
      locale: kTestLocaleZh,
      localizationsDelegates: kTestLocalizationDelegates,
      supportedLocales: kTestSupportedLocales,
      home: SubtitleSettingsPage(customApi: custom),
    ));
    await tester.pumpAndSettle();

    await openFabMenu(tester);
    await tester.tap(find.text('测试连接'));
    await tester.pumpAndSettle();
    expect(find.text('当前启用的接口：接口 A'), findsOneWidget);

    final dialog = find.byType(AlertDialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      '查询片名',
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('测试')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(custom.queries, ['查询片名']);
    expect(custom.templates, ['https://a.test/sub?name={name}']);
  });

  testWidgets('自定义接口：窄屏下长名称与长地址不溢出', (tester) async {
    tester.view.physicalSize = const Size(340, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    SubtitleSourceSettings.instance.resetForTest();
    await SubtitleSourceSettings.instance.setKind(SubtitleSourceKind.custom);
    await SubtitleSourceSettings.instance.addCustomSource(
      name: '一个特别特别长的自定义字幕接口名称用来测试窄屏布局',
      urlTemplate:
          'https://example.com/a/very/long/subtitle/endpoint/path?title={name}&format=srt',
    );
    await pumpPage(tester);
    await openSettings(tester);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('一个特别特别长的自定义字幕接口名称'), findsOneWidget);
  });

  testWidgets('自定义来源未填地址点确定 → toast 提示填地址（不再提示密钥）', (tester) async {
    SubtitleSourceSettings.instance.resetForTest();
    await SubtitleSourceSettings.instance.setKind(SubtitleSourceKind.custom);
    await pumpPage(tester);

    await tester.enterText(find.byType(TextField), 'Inception');
    await tester.tap(find.text('确定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('请先启用一个自定义字幕接口'), findsOneWidget);
  });

  testWidgets('自定义来源搜索：走自定义 API 并渲染结果', (tester) async {
    SubtitleSourceSettings.instance.resetForTest();
    await SubtitleSourceSettings.instance.setKind(SubtitleSourceKind.custom);
    await SubtitleSourceSettings.instance.addCustomSource(
      name: '接口 A',
      urlTemplate: 'https://example.com/s?name={name}',
    );
    final a = SubtitleSourceSettings.instance.customSources.single;
    await SubtitleSourceSettings.instance.addCustomSource(
      name: '接口 B',
      urlTemplate: 'https://example.com/other?name={name}',
    );
    await SubtitleSourceSettings.instance.setCustomSourceEnabled(a.id, true);
    final custom = _FakeCustomApi();
    final written = <String>[];
    final dir = await prepareForSearch(
      tester,
      _FakeWyzieApi(),
      custom: custom,
      written: written,
    );

    await submit(tester, 'kw');
    expect(custom.queries, ['kw']);
    expect(custom.templates.single, 'https://example.com/s?name={name}');
    expect(find.text('kw · 1 条'), findsOneWidget);
    expect(find.text('自定义字幕'), findsOneWidget);

    await tester.tap(find.text('自定义字幕'));
    await tester.pump();
    await tester.tap(find.text('下载字幕（1）'));
    await tester.pumpAndSettle();

    expect(custom.fetchCalls, 1);
    expect(written.single, startsWith(dir.path));
    expect(written.single, endsWith('自定义字幕.zh.srt'));
  });

  testWidgets('字幕语言弹窗勾选「全部」后摘要更新为全部语言', (tester) async {
    await pumpPage(tester);
    await openSettings(tester);

    // 默认摘要 English、Chinese
    expect(find.text('English、Chinese'), findsOneWidget);

    await tester.tap(find.text('字幕语言'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);

    await tester.tap(
      find.descendant(of: dialog, matching: find.text('全部')),
    );
    await tester.pump();
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('确定')),
    );
    await tester.pumpAndSettle();

    expect(find.text('全部语言'), findsOneWidget);
    expect(WyzieSettings.instance.languages, {'all'});
  });

  testWidgets('API 密钥弹窗：取消关闭不崩溃（回归：控制器不得提前 dispose）', (tester) async {
    await pumpPage(tester);
    await openSettings(tester);

    await tester.tap(find.text('WYZIE API 密钥'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('如何获取密钥'), findsOneWidget);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('未设置 API 密钥点确定 → toast 请先设置密钥', (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextField), 'Inception');
    await tester.tap(find.text('确定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('请先设置 WYZIE API 密钥'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('API 密钥弹窗：输入密钥确定后保存并显示已保存', (tester) async {
    await pumpPage(tester);
    await openSettings(tester);
    expect(find.text('未设置'), findsOneWidget);

    await tester.tap(find.text('WYZIE API 密钥'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '  wyzie-abc  ',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('确定'),
      ),
    );
    await tester.pumpAndSettle();

    expect(WyzieSettings.instance.apiKey, 'wyzie-abc', reason: '去掉首尾空白');
    expect(find.text('已保存'), findsOneWidget);
  });

  testWidgets('连按两次回车：结果属于最后一次关键词（P2-35）', (tester) async {
    final api = _FakeWyzieApi();
    final slow = Completer<List<WyzieSubtitle>>();
    api.pending['aaa'] = slow;
    api.results['bbb'] = [_sub('b.srt', 'B 字幕')];
    await prepareForSearch(tester, api);

    await submit(tester, 'aaa');
    // 第二次回车：不得被 `_busy` 挡住（旧实现 Enter 绕过守卫 + 无会话号 → 旧响应覆盖新结果）
    await submit(tester, 'bbb');
    expect(api.queries, ['aaa', 'bbb']);
    expect(find.text('bbb · 1 条'), findsOneWidget);

    // 旧响应后到 → 不得覆盖新结果
    slow.complete([_sub('a.srt', 'A 字幕')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('bbb · 1 条'), findsOneWidget);
    expect(find.text('B 字幕'), findsOneWidget);
    expect(find.text('A 字幕'), findsNothing);
  });

  testWidgets('字幕下载中改关键词重新搜索 → 不卡死、按钮恢复（P2-36）', (tester) async {
    final api = _FakeWyzieApi();
    api.results['kw'] = [_sub('a.srt', 'A 字幕'), _sub('b.srt', 'B 字幕')];
    api.results['kw2'] = [_sub('c.srt', 'C 字幕')];
    final written = <String>[];
    final dir = await prepareForSearch(tester, api, written: written);

    await submit(tester, 'kw');
    expect(find.text('kw · 2 条'), findsOneWidget);
    // 勾选两条结果（点整行即可切换 CheckboxListTile）
    await tester.tap(find.text('A 字幕'));
    await tester.tap(find.text('B 字幕'));
    await tester.pump();
    expect(find.text('下载字幕（2）'), findsOneWidget);

    // 开始下载：第一次 fetchBytes 挂住，模拟「下载中」
    api.fetchGate = Completer<void>();
    await tester.tap(find.text('下载字幕（2）'));
    await tester.pump();
    expect(find.text('下载中…'), findsOneWidget);

    // 下载中改关键词重新搜索：结果列表被整表替换（旧的 2 条 → 新的 1 条）
    await submit(tester, 'kw2');
    expect(find.text('kw2 · 1 条'), findsOneWidget);

    // 放行下载：选中项是下载开始时的快照，两条都要走完
    // （旧实现按索引取会在第 2 条越界 RangeError，且「下载中」永久卡死）
    api.fetchGate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(api.fetchCalls, 2, reason: '下载对选中项做快照，不受结果列表被替换影响');
    expect(written.length, 2);
    expect(written.every((path) => path.startsWith(dir.path)), isTrue);
    expect(find.text('下载中…'), findsNothing, reason: '按钮必须恢复，不能永久卡死');
  });

  testWidgets('搜索中按钮内转圈用显式前景色（回归：默认色与按钮底色同色看不见）', (tester) async {
    final api = _FakeWyzieApi();
    final slow = Completer<List<WyzieSubtitle>>();
    api.pending['aaa'] = slow;
    await prepareForSearch(tester, api);

    await submit(tester, 'aaa');
    final button = find.byType(FilledButton);
    final spinner = tester.widget<CircularProgressIndicator>(
      find.descendant(of: button, matching: find.byType(CircularProgressIndicator)),
    );
    final scheme = Theme.of(tester.element(button)).colorScheme;
    expect(spinner.color, scheme.onPrimary, reason: '不能用默认色（= primary，与底色同色）');
    expect(spinner.color, isNot(scheme.primary));

    slow.complete(const []);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('旧搜索后到：既不写结果也不提前关掉转圈（P2-35 配套）', (tester) async {
    final api = _FakeWyzieApi();
    final slowA = Completer<List<WyzieSubtitle>>();
    final slowB = Completer<List<WyzieSubtitle>>();
    api.pending['aaa'] = slowA;
    api.pending['bbb'] = slowB;
    await prepareForSearch(tester, api);

    await submit(tester, 'aaa');
    await submit(tester, 'bbb');

    // 旧会话（aaa）先回来：结果不得写回，转圈也不得提前结束（bbb 还在跑）
    slowA.complete([_sub('a.srt', 'A 字幕')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('A 字幕'), findsNothing);
    expect(find.text('确定'), findsNothing, reason: '最新搜索还在跑，按钮应仍是转圈');

    // 最新会话回来：结果与转圈都归它
    slowB.complete([_sub('b.srt', 'B 字幕')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('bbb · 1 条'), findsOneWidget);
    expect(find.text('B 字幕'), findsOneWidget);
    expect(find.text('确定'), findsOneWidget);
  });
}
