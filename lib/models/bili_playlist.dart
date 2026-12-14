/// B 站播放列表：番剧（PGC）整季剧集 / UGC 多分 P / UP 主合集
/// + 当前项定位（纯数据 + 纯函数）。
///
/// 参考 PiliPlus `PgcIntroController.nextPlay/prevPlay`：播放页持有**完整剧集
/// 列表**，按 `cid` 定位当前项再前后移动——这样「下一集」「列表循环」
/// 「播放列表面板」三处都能用同一份数据（本项目此前 B 站在线播放只传单集，
/// 导致下一集不可用、列表面板显示「当前文件夹没有视频」）。
///
/// UGC 分 P / 合集同样用 [BiliEpisode] 承载（`epId = 0`、`bvid` 为所属 BV），
/// 由 [BiliPlaylistItem.isUgc] 区分；番剧与 UGC 都以 `cid` 定位当前项。
library;

import 'package:moumou/models/bili_bangumi.dart';
import 'package:moumou/models/bili_dash.dart';

/// 播放列表条目：原始剧集 / UGC 分 P + 集号（1 起）。
class BiliPlaylistItem {
  /// 原始剧集（epId/cid/aid/title/longTitle/badge 等唯一数据来源）。
  /// UGC 分 P 的 epId 恒为 0、bvid 为所属 BV 号。
  final BiliEpisode episode;

  /// 集号（1 起；用于列表展示「第 N 集」与序号）
  final int index;

  /// 是否为 UGC（普通视频）分 P / 合集条目。
  final bool isUgc;

  const BiliPlaylistItem({
    required this.episode,
    required this.index,
    this.isUgc = false,
  });

  int get epId => episode.epId;
  int get cid => episode.cid;
  int get aid => episode.aid;

  /// 展示名（长标题优先，缺失回落短标题；两者都缺失时返回空串，
  /// 由 UI 侧回落「第 N 集」，见 `label_maps.biliPlaylistItemTitle`）
  String get title {
    if (episode.longTitle.isNotEmpty) return episode.longTitle;
    if (episode.title.isNotEmpty) return episode.title;
    return '';
  }

  /// 角标（会员 / 限免 / 预告…）
  String get badge => episode.badge;
}

/// 番剧播放列表的排序方式（播放列表面板顶部三枚胶囊，本次播放内有效）。
///
/// 「名称」= 集号（[BiliPlaylistItem.index]，列表左侧显示的那个）：
/// 升序就是集号从小到大，降序就是从大到小。
enum BiliPlaylistSort {
  /// 番剧原本的集数顺序（不重排）
  season,

  /// 名称（集号）升序
  nameAsc,

  /// 名称（集号）降序
  nameDesc,
}

/// 按 [sort] 返回剧集列表的新顺序（纯函数，不改动入参）。
///
/// - [BiliPlaylistSort.season]：原样返回（番剧顺序）；
/// - 名称升/降序：按 [BiliPlaylistItem.index]（集号）比较。
///
/// 下一集 / 自动连播 / 列表循环都读同一份顺序，保证与面板显示一致。
List<BiliPlaylistItem> sortBiliPlaylistItems(
  List<BiliPlaylistItem> items,
  BiliPlaylistSort sort,
) {
  if (sort == BiliPlaylistSort.season) return [...items];
  final list = [...items];
  switch (sort) {
    case BiliPlaylistSort.nameAsc:
      list.sort((a, b) => a.index.compareTo(b.index));
    case BiliPlaylistSort.nameDesc:
      list.sort((a, b) => b.index.compareTo(a.index));
    case BiliPlaylistSort.season:
      break; // 上面已提前返回
  }
  return list;
}

/// B 站播放列表（番剧整季 / UGC 分 P / 合集）。
class BiliPlaylist {
  /// 季 id（0 = 未知）
  final int seasonId;

  /// 番剧名（面板标题用，可空）
  final String seasonTitle;

  final List<BiliPlaylistItem> items;

  const BiliPlaylist({
    this.seasonId = 0,
    this.seasonTitle = '',
    required this.items,
  });

  /// 由季详情构造（剧集顺序即季内播出顺序）。
  factory BiliPlaylist.fromSeasonDetail(BiliSeasonDetail detail) =>
      BiliPlaylist(
        seasonId: detail.seasonId,
        seasonTitle: detail.title,
        items: _wrap(detail.episodes),
      );

  /// 由剧集数组构造（选集页等只有 episodes 的场景）。
  factory BiliPlaylist.fromEpisodes(
    List<BiliEpisode> episodes, {
    int seasonId = 0,
    String seasonTitle = '',
  }) =>
      BiliPlaylist(
        seasonId: seasonId,
        seasonTitle: seasonTitle,
        items: _wrap(episodes),
      );

  /// 由 UGC 视频详情构造（全部分 P，按 `pages[]` 顺序）。
  factory BiliPlaylist.fromUgcVideo(BiliUgcVideo video) {
    final multi = video.pages.length > 1;
    return BiliPlaylist(
      seasonTitle: video.title,
      items: [
        for (var i = 0; i < video.pages.length; i++)
          _ugcItem(
            bvid: video.bvid,
            aid: video.aid,
            page: video.pages[i],
            index: i + 1,
            title: multi
                ? _ugcPartTitle(video.pages[i])
                : (video.title.isNotEmpty ? video.title : video.bvid),
          ),
      ],
    );
  }

  /// 由 UP 主合集（`ugc_season`）构造：章节 / 集 / 分 P 扁平展开。
  ///
  /// 多章节时标题带 `[章节名] ` 前缀；多分 P 集标题带 `P序号`。
  factory BiliPlaylist.fromUgcSeason(BiliUgcSeason season) {
    final multiSection = season.sections.length > 1;
    final items = <BiliPlaylistItem>[];
    for (final section in season.sections) {
      final sectionTitle = section.title.trim();
      final prefix =
          multiSection && sectionTitle.isNotEmpty ? '[$sectionTitle] ' : '';
      for (final ep in section.episodes) {
        final epTitle =
            ep.title.trim().isNotEmpty ? ep.title.trim() : ep.bvid;
        if (ep.pages.length > 1) {
          for (final pg in ep.pages) {
            items.add(_ugcItem(
              bvid: ep.bvid,
              aid: ep.aid,
              page: pg,
              index: items.length + 1,
              title: '$prefix${_ugcEpisodePageTitle(epTitle, pg)}',
            ));
          }
        } else {
          final pg = ep.pages.isNotEmpty
              ? ep.pages.first
              : BiliUgcPage(cid: ep.cid, page: 1, part: '');
          final title =
              epTitle.isNotEmpty ? epTitle : _ugcPartTitle(pg);
          items.add(_ugcItem(
            bvid: ep.bvid,
            aid: ep.aid,
            page: pg,
            index: items.length + 1,
            title: '$prefix$title',
          ));
        }
      }
    }
    return BiliPlaylist(
      seasonId: season.seasonId,
      seasonTitle: season.title,
      items: items,
    );
  }

  static List<BiliPlaylistItem> _wrap(List<BiliEpisode> episodes) => [
        for (var i = 0; i < episodes.length; i++)
          BiliPlaylistItem(episode: episodes[i], index: i + 1),
      ];

  static String _ugcPartTitle(BiliUgcPage pg) {
    final part = pg.part.trim();
    return part.isNotEmpty ? part : 'P${pg.page}';
  }

  /// 合集里多分 P 集的单行标题：`集名 P2 分P名`（分 P 名即集名时省略）。
  static String _ugcEpisodePageTitle(String episodeTitle, BiliUgcPage pg) {
    final pageLabel = 'P${pg.page}';
    final part = pg.part.trim();
    if (episodeTitle.isEmpty) {
      return part.isEmpty ? pageLabel : '$pageLabel $part';
    }
    if (part.isEmpty || part == episodeTitle) {
      return '$episodeTitle $pageLabel';
    }
    return '$episodeTitle $pageLabel $part';
  }

  static BiliPlaylistItem _ugcItem({
    required String bvid,
    required int aid,
    required BiliUgcPage page,
    required int index,
    required String title,
  }) =>
      BiliPlaylistItem(
        episode: BiliEpisode(
          epId: 0,
          aid: aid,
          cid: page.cid,
          bvid: bvid,
          title: title,
          longTitle: '',
          cover: '',
          duration: page.durationMs,
        ),
        index: index,
        isUgc: true,
      );

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get length => items.length;

  /// 当前项下标（按 cid 定位；未找到返回 -1）。
  ///
  /// 番剧与 UGC 分 P 都以 cid 为身份（UGC 的 epId 恒为 0，不能再用 epId 定位）。
  int indexOfCid(int? cid) {
    if (cid == null || cid <= 0) return -1;
    for (var i = 0; i < items.length; i++) {
      if (items[i].cid == cid) return i;
    }
    return -1;
  }

  /// 下标 [index] 之后是否还有剧集。
  bool hasNextAt(int index) => index >= 0 && index < items.length - 1;

  /// 取下标条目（越界返回 null）。
  BiliPlaylistItem? itemAt(int index) =>
      index >= 0 && index < items.length ? items[index] : null;
}
