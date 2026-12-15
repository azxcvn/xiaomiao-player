import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/custom_subtitle_source.dart';
import 'package:moumou/services/subtitle/subtitle_source_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 字幕来源设置测试：来源单选、自定义接口增删改、开关互斥（允许全部关闭）、
/// 持久化与旧版单地址迁移。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SubtitleSourceSettings.instance.resetForTest();
  });

  final s = SubtitleSourceSettings.instance;

  test('默认：Wyzie 来源 + 自定义接口为空', () {
    expect(s.kind, SubtitleSourceKind.wyzie);
    expect(s.customSources, isEmpty);
    expect(s.activeCustomId, isNull);
    expect(s.customUrlTemplate, isEmpty);
    expect(s.customConfigured, isFalse);
  });

  test('来源单选互斥：切到自定义即覆盖 Wyzie，切回来也一样', () async {
    await s.setKind(SubtitleSourceKind.custom);
    expect(s.kind, SubtitleSourceKind.custom);

    await s.setKind(SubtitleSourceKind.wyzie);
    expect(s.kind, SubtitleSourceKind.wyzie);
    expect(SubtitleSourceKind.values.length, 2);
  });

  test('接口增删改：名称与地址去首尾空白，空值忽略', () async {
    await s.addCustomSource(
      name: '  A  ',
      urlTemplate: '  https://a.test/s?name={name}  ',
    );
    expect(s.customSources.single.name, 'A');
    expect(s.customSources.single.urlTemplate, 'https://a.test/s?name={name}');

    final id = s.customSources.single.id;
    await s.updateCustomSource(
      id,
      name: '  B  ',
      urlTemplate: '  https://b.test/s?name={name}  ',
    );
    expect(s.customSources.single.name, 'B');
    expect(s.customSources.single.urlTemplate, 'https://b.test/s?name={name}');

    await s.addCustomSource(name: '  ', urlTemplate: 'https://c.test');
    await s.updateCustomSource(id, name: 'C', urlTemplate: '  ');
    expect(s.customSources.length, 1);
    expect(s.customSources.single.name, 'B');
  });

  test('开关互斥：开启一个自动关闭其他，允许全部关闭', () async {
    await s.addCustomSource(
      name: 'A',
      urlTemplate: 'https://a.test/s?name={name}',
    );
    final a = s.customSources.single;
    expect(s.activeCustomId, a.id, reason: '新增接口自动启用');

    await s.addCustomSource(
      name: 'B',
      urlTemplate: 'https://b.test/s?name={name}',
    );
    final b = s.customSources.last;
    expect(s.activeCustomId, b.id, reason: '新增接口自动启用并关闭上一个');

    await s.setCustomSourceEnabled(a.id, true);
    expect(s.activeCustomId, a.id);
    expect(s.customUrlTemplate, a.urlTemplate);

    await s.setCustomSourceEnabled(a.id, false);
    expect(s.activeCustomId, isNull, reason: '允许全部关闭');
    expect(s.customUrlTemplate, isEmpty);
    expect(s.customConfigured, isFalse);

    // 关闭未启用项不影响当前启用项
    await s.setCustomSourceEnabled(b.id, true);
    await s.setCustomSourceEnabled(a.id, false);
    expect(s.activeCustomId, b.id);
  });

  test('删除接口：删除启用项后不自动接替，删空后回到未配置', () async {
    await s.addCustomSource(name: 'A', urlTemplate: 'https://a.test');
    await s.addCustomSource(name: 'B', urlTemplate: 'https://b.test');
    await s.addCustomSource(name: 'C', urlTemplate: 'https://c.test');
    final a = s.customSources[0];
    final b = s.customSources[1];
    final c = s.customSources[2];
    expect(s.activeCustomId, c.id);

    await s.removeCustomSource(b.id);
    expect(s.activeCustomId, c.id, reason: '删除未启用项不影响当前启用项');

    await s.removeCustomSource(c.id);
    expect(s.activeCustomId, isNull, reason: '删除启用项不自动开启其它接口');

    await s.removeCustomSource(a.id);
    expect(s.customSources, isEmpty);
    expect(s.activeCustomId, isNull);
    expect(s.customConfigured, isFalse);
  });

  test('持久化：模拟重启后接口列表、启用项与全部关闭状态都在', () async {
    await s.addCustomSource(
      name: 'A',
      urlTemplate: 'https://a.test/api?q={name}',
    );
    await s.addCustomSource(
      name: 'B',
      urlTemplate: 'https://b.test/api?q={name}',
    );
    final a = s.customSources.first;
    await s.setCustomSourceEnabled(a.id, true);

    s.resetForTest();
    await s.load();
    expect(s.customSources.map((e) => e.name), ['A', 'B']);
    expect(s.activeCustomId, a.id);
    expect(s.customUrlTemplate, 'https://a.test/api?q={name}');

    await s.setCustomSourceEnabled(a.id, false);
    s.resetForTest();
    await s.load();
    expect(s.customSources.length, 2);
    expect(s.activeCustomId, isNull, reason: '全部关闭要落盘，不能重启后自动打开第一条');
  });

  test('旧版单地址迁移为第一条接口并设为启用', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('subtitle_source_kind', 'custom');
    await prefs.setString(
      'subtitle_custom_url',
      'https://legacy.test/api?name={name}',
    );

    await s.load();
    expect(s.kind, SubtitleSourceKind.custom);
    expect(s.customSources.length, 1);
    final migrated = s.customSources.single;
    expect(migrated.name, isEmpty, reason: '旧数据没有名称，由 UI 侧兜底显示');
    expect(migrated.urlTemplate, 'https://legacy.test/api?name={name}');
    expect(s.activeCustomId, migrated.id);
    expect(s.customConfigured, isTrue);
    expect(prefs.getString('subtitle_custom_url'), isNull);

    // 再次加载不得重复迁移
    s.resetForTest();
    await s.load();
    expect(s.customSources.length, 1);
  });

  test('损坏的接口列表 / 失效启用项：安全回退，不丢有效条目', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'subtitle_custom_sources',
      '['
      '{"id":"a","name":"A","urlTemplate":"https://a.test"},'
      '{"id":"a","name":"重复","urlTemplate":"https://dup.test"},'
      '{"id":"bad","name":"无地址"},'
      '{"id":"b","name":"B","urlTemplate":"https://b.test"}'
      ']',
    );
    await prefs.setString('subtitle_custom_active_id', 'missing');

    s.resetForTest();
    await s.load();
    expect(s.customSources.map((e) => e.id), ['a', 'b']);
    expect(s.activeCustomId, 'a', reason: '失效启用项回退到第一条有效接口');
  });

  test('旧数据里的未知 kind → 回落 Wyzie', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('subtitle_source_kind', 'removed_kind');

    await s.load();
    expect(s.kind, SubtitleSourceKind.wyzie);
  });

  test('reset 恢复默认（测试间不串状态）', () async {
    await s.setKind(SubtitleSourceKind.custom);
    await s.addCustomSource(name: 'A', urlTemplate: 'https://a.test');

    s.resetForTest();
    expect(s.kind, SubtitleSourceKind.wyzie);
    expect(s.customSources, isEmpty);
    expect(s.activeCustomId, isNull);
  });

  test('CustomSubtitleSource 防御性解码', () {
    expect(
      CustomSubtitleSource.fromJson({
        'id': 'a',
        'name': ' A ',
        'urlTemplate': ' https://a.test ',
      })?.name,
      'A',
    );
    expect(
      CustomSubtitleSource.fromJson({
        'id': '',
        'urlTemplate': 'https://a.test',
      }),
      isNull,
    );
    expect(
      CustomSubtitleSource.fromJson({'id': 'a', 'urlTemplate': ' '}),
      isNull,
    );
  });
}
