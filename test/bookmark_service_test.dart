import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/bookmark_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 书签服务：按媒体存取、按时间排序、持久化与脏数据回落。
void main() {
  final s = BookmarkService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    s.resetForTest();
  });

  test('添加：按媒体分开存、按时间排序、标题去空白、写盘后可恢复', () async {
    await s.ensureLoaded();
    await s.add('/v.mp4', const Duration(seconds: 90));
    await s.add('/v.mp4', const Duration(seconds: 30), title: '  场景  ');
    await s.add('/other.mp4', Duration.zero);

    final list = s.bookmarksFor('/v.mp4');
    expect(list.map((b) => b.timeMs), [30000, 90000]);
    expect(list.first.title, '场景');
    expect(list.last.title, isEmpty);
    expect(s.bookmarksFor('/other.mp4'), hasLength(1));
    expect(s.bookmarksFor('/missing.mp4'), isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('video_bookmarks'), contains('/v.mp4'));

    // 模拟重启
    s.resetForTest();
    await s.ensureLoaded();
    expect(s.bookmarksFor('/v.mp4').map((b) => b.timeMs), [30000, 90000]);
    expect(s.bookmarksFor('/v.mp4').first.title, '场景');
  });

  test('重命名：空标题恢复默认；删除：删空后移除媒体键', () async {
    await s.ensureLoaded();
    final entry = await s.add('/v.mp4', const Duration(seconds: 10));
    await s.rename('/v.mp4', entry.id, ' 精彩 ');
    expect(s.bookmarksFor('/v.mp4').single.title, '精彩');

    await s.rename('/v.mp4', entry.id, '');
    expect(s.bookmarksFor('/v.mp4').single.title, isEmpty);

    await s.remove('/v.mp4', entry.id);
    expect(s.bookmarksFor('/v.mp4'), isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('video_bookmarks'), isNot(contains('/v.mp4')));
  });

  test('脏数据：加载不抛错、坏条目丢弃、后续写入仍可用', () async {
    SharedPreferences.setMockInitialValues({
      'video_bookmarks': '{"v.mp4":[{"id":"ok","timeMs":1000,'
          '"title":"a","createdAtMs":1},{"id":"","timeMs":2},'
          '{"id":"bad","timeMs":"x"}],"broken":"oops"}',
    });
    s.resetForTest();
    await s.ensureLoaded();
    expect(s.bookmarksFor('v.mp4'), hasLength(1));
    expect(s.bookmarksFor('v.mp4').single.id, 'ok');
    expect(s.bookmarksFor('broken'), isEmpty);

    await s.add('v.mp4', const Duration(seconds: 20));
    expect(s.bookmarksFor('v.mp4'), hasLength(2));
  });

  test('非法 JSON：回落空表，ensureLoaded 不会持续失败', () async {
    SharedPreferences.setMockInitialValues({
      'video_bookmarks': '{ not json',
    });
    s.resetForTest();
    await s.ensureLoaded();
    expect(s.bookmarksFor('v.mp4'), isEmpty);
    await s.add('v.mp4', const Duration(seconds: 5));
    expect(s.bookmarksFor('v.mp4'), hasLength(1));
  });
}
