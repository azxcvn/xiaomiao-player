import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/l10n/app_localizations_zh.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/models/bili_bangumi.dart';
import 'package:moumou/models/bili_dash.dart';
import 'package:moumou/models/bili_playlist.dart';

/// B 站播放列表模型测试：
/// - 由季详情/剧集数组/UGC 多分 P/合集构造（集号 1 起、顺序保持）；
/// - 按 cid 定位当前项（未找到 -1）；
/// - hasNextAt / itemAt 边界；
/// - 展示名回落（long_title → title → 「第 N 集」）与角标透传。
void main() {
  // 展示名回落已搬到 UI 层（label_maps）：测试用中文夹具取文案
  final l10n = AppLocalizationsZh();

  BiliEpisode ep(
    int epId, {
    String title = '',
    String longTitle = '',
    String badge = '',
    int cid = 0,
  }) =>
      BiliEpisode(
        epId: epId,
        aid: epId * 10,
        cid: cid == 0 ? epId * 100 : cid,
        bvid: 'BV$epId',
        title: title.isEmpty ? '第$epId话' : title,
        longTitle: longTitle,
        cover: '',
        badge: badge,
      );

  BiliSeasonDetail detail(List<BiliEpisode> episodes, {String title = '测试番剧'}) =>
      BiliSeasonDetail(
        seasonId: 12345,
        mediaId: 1,
        title: title,
        cover: '',
        evaluate: '',
        areas: const [],
        ratingScore: 0,
        publishTime: '',
        views: 0,
        danmaku: 0,
        favorite: 0,
        likes: 0,
        coins: 0,
        newEpTitle: '',
        newEpDesc: '',
        episodes: episodes,
        seasons: const [],
      );

  group('构造', () {
    test('fromSeasonDetail：季名 + 集号从 1 起 + 顺序保持', () {
      final playlist = BiliPlaylist.fromSeasonDetail(detail([
        ep(1),
        ep(2),
        ep(3),
      ]));
      expect(playlist.seasonId, 12345);
      expect(playlist.seasonTitle, '测试番剧');
      expect(playlist.length, 3);
      expect(playlist.items.map((e) => e.index).toList(), [1, 2, 3]);
      expect(playlist.items.map((e) => e.epId).toList(), [1, 2, 3]);
      expect(playlist.isNotEmpty, isTrue);
      expect(playlist.isEmpty, isFalse);
    });

    test('fromEpisodes：无季信息时季名/id 为空', () {
      final playlist = BiliPlaylist.fromEpisodes([ep(7), ep(8)]);
      expect(playlist.seasonId, 0);
      expect(playlist.seasonTitle, '');
      expect(playlist.length, 2);
      expect(playlist.items.first.epId, 7);
    });

    test('空剧集列表', () {
      final playlist = BiliPlaylist.fromSeasonDetail(detail(const []));
      expect(playlist.isEmpty, isTrue);
      expect(playlist.length, 0);
      expect(playlist.indexOfCid(100), -1);
      expect(playlist.hasNextAt(0), isFalse);
    });
  });

  group('indexOfCid / hasNextAt / itemAt', () {
    late BiliPlaylist playlist;

    setUp(() {
      playlist = BiliPlaylist.fromSeasonDetail(
        detail([ep(11), ep(22), ep(33)]),
      );
    });

    test('按 cid 定位', () {
      expect(playlist.indexOfCid(1100), 0);
      expect(playlist.indexOfCid(2200), 1);
      expect(playlist.indexOfCid(3300), 2);
    });

    test('未找到/空值/非法值返回 -1', () {
      expect(playlist.indexOfCid(9900), -1);
      expect(playlist.indexOfCid(null), -1);
      expect(playlist.indexOfCid(0), -1);
      expect(playlist.indexOfCid(-5), -1);
    });

    test('hasNextAt 边界：最后一集/越界为 false', () {
      expect(playlist.hasNextAt(0), isTrue);
      expect(playlist.hasNextAt(1), isTrue);
      expect(playlist.hasNextAt(2), isFalse); // 最后一集
      expect(playlist.hasNextAt(-1), isFalse); // 未定位
      expect(playlist.hasNextAt(3), isFalse); // 越界
    });

    test('itemAt 越界返回 null', () {
      expect(playlist.itemAt(0)?.epId, 11);
      expect(playlist.itemAt(2)?.epId, 33);
      expect(playlist.itemAt(3), isNull);
      expect(playlist.itemAt(-1), isNull);
    });
  });

  group('条目展示', () {
    test('标题优先 long_title，其次 title，最后「第 N 集」', () {
      final playlist = BiliPlaylist.fromEpisodes([
        ep(1, title: '第1话', longTitle: '第1话 你即将死去'),
        ep(2, title: '第2话', longTitle: ''),
        // 标题全空：回落「第 N 集」
        const BiliEpisode(
          epId: 3,
          aid: 30,
          cid: 300,
          bvid: '',
          title: '',
          longTitle: '',
          cover: '',
        ),
      ]);
      expect(biliPlaylistItemTitle(l10n, playlist.items[0]), '第1话 你即将死去');
      expect(biliPlaylistItemTitle(l10n, playlist.items[1]), '第2话');
      expect(biliPlaylistItemTitle(l10n, playlist.items[2]), '第 3 集');
    });

    test('角标与 cid/aid 透传', () {
      final playlist = BiliPlaylist.fromEpisodes([
        ep(5, badge: '会员', cid: 555),
      ]);
      final item = playlist.items.single;
      expect(item.badge, '会员');
      expect(item.cid, 555);
      expect(item.aid, 50);
      expect(item.episode.epId, 5);
    });
  });

  group('UGC 多分 P / 合集', () {
    test('fromUgcVideo：全部分 P 按顺序展开，无分 P 标题回落 PN', () {
      const v = BiliUgcVideo(
        aid: 42,
        bvid: 'BV1xx411c7mD',
        cid: 101,
        title: '普通视频',
        pages: [
          BiliUgcPage(cid: 101, page: 1, part: '开头'),
          BiliUgcPage(cid: 102, page: 2, part: '正片'),
          BiliUgcPage(cid: 103, page: 3, part: ''),
        ],
      );
      final playlist = BiliPlaylist.fromUgcVideo(v);
      expect(playlist.seasonTitle, '普通视频');
      expect(playlist.items.map((e) => e.index).toList(), [1, 2, 3]);
      expect(playlist.items.map((e) => e.cid).toList(), [101, 102, 103]);
      expect(playlist.items.every((e) => e.isUgc), isTrue);
      expect(playlist.items.every((e) => e.epId == 0), isTrue);
      expect(playlist.items.map((e) => e.title).toList(),
          ['开头', '正片', 'P3']);
      expect(playlist.indexOfCid(102), 1);
    });

    test('fromUgcSeason：跨章节/集/分 P 扁平展开，标题带 P 序号', () {
      const season = BiliUgcSeason(
        seasonId: 9,
        title: '测试合集',
        sections: [
          BiliUgcSeasonSection(
            sectionId: 1,
            title: '正片',
            episodes: [
              BiliUgcSeasonEpisode(
                aid: 1,
                bvid: 'BV1',
                cid: 11,
                title: '第一集',
                pages: [
                  BiliUgcPage(cid: 11, page: 1, part: '上'),
                  BiliUgcPage(cid: 12, page: 2, part: '下'),
                ],
              ),
              BiliUgcSeasonEpisode(
                aid: 2,
                bvid: 'BV2',
                cid: 21,
                title: '第二集',
              ),
            ],
          ),
          BiliUgcSeasonSection(
            sectionId: 2,
            title: '番外',
            episodes: [
              BiliUgcSeasonEpisode(
                aid: 3,
                bvid: 'BV3',
                cid: 31,
                title: '番外一',
              ),
            ],
          ),
        ],
      );
      final playlist = BiliPlaylist.fromUgcSeason(season);
      expect(playlist.seasonId, 9);
      expect(playlist.seasonTitle, '测试合集');
      expect(playlist.items.map((e) => e.cid).toList(), [11, 12, 21, 31]);
      expect(playlist.items.map((e) => e.index).toList(), [1, 2, 3, 4]);
      expect(playlist.items[0].title, '[正片] 第一集 P1 上');
      expect(playlist.items[1].title, '[正片] 第一集 P2 下');
      expect(playlist.items[2].title, '[正片] 第二集');
      expect(playlist.items[3].title, '[番外] 番外一');
      expect(playlist.items[3].episode.bvid, 'BV3');
      expect(playlist.items.every((e) => e.isUgc), isTrue);
    });

    test('UGC 条目标题为空时展示名回落 PN', () {
      final item = BiliPlaylistItem(
        episode: const BiliEpisode(
          epId: 0,
          aid: 1,
          cid: 2,
          bvid: 'BV1',
          title: '',
          longTitle: '',
          cover: '',
        ),
        index: 3,
        isUgc: true,
      );
      expect(biliPlaylistItemTitle(l10n, item), 'P3');
    });
  });

  group('sortBiliPlaylistItems（面板排序 → 实际播放顺序）', () {
    /// 手工构造乱序的剧集（index = 集号），验证排序而不是依赖构造顺序
    BiliPlaylistItem item(int epId, int index) => BiliPlaylistItem(
          episode: ep(epId),
          index: index,
        );

    List<int> indices(List<BiliPlaylistItem> items) =>
        items.map((e) => e.index).toList();

    test('番剧顺序：原样返回（新列表）', () {
      final items = [item(1, 3), item(2, 1), item(3, 2)];
      expect(
        indices(sortBiliPlaylistItems(items, BiliPlaylistSort.season)),
        [3, 1, 2],
      );
      // 纯函数：入参不被改动
      expect(indices(items), [3, 1, 2]);
    });

    test('名称（集号）升序：按 index 从小到大', () {
      final items = [item(1, 3), item(2, 1), item(3, 2)];
      expect(
        indices(sortBiliPlaylistItems(items, BiliPlaylistSort.nameAsc)),
        [1, 2, 3],
      );
    });

    test('名称（集号）降序：按 index 从大到小', () {
      final items = [item(1, 3), item(2, 1), item(3, 2)];
      expect(
        indices(sortBiliPlaylistItems(items, BiliPlaylistSort.nameDesc)),
        [3, 2, 1],
      );
    });
  });
}
