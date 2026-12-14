/// B 站在线播放启动器：解析 playurl → 构造 [BiliMedia] → push [PlayerPage]。
///
/// 番剧详情、选集页、BV 链接解析三处入口复用，统一「解析中模态进度 →
/// 解析失败 toast → 成功进入播放页」的交互。
///
/// 番剧另传**整季剧集列表**（[BiliPlaylist]）给播放页：详情页/选集页已有
/// 列表时直接传入（零额外请求）；只有单集信息（链接解析等）时在启动器内
/// 与 playurl 并行补拉一次季详情，失败则退化为「无列表」（不阻断播放）。
/// UGC 多分 P / UP 主合集同样构造列表传给播放页，供切分 P / 切集。
library;

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/error_texts.dart';
import 'package:moumou/models/bili_bangumi.dart';
import 'package:moumou/models/bili_dash.dart';
import 'package:moumou/models/bili_playlist.dart';
import 'package:moumou/pages/player/player_page.dart';
import 'package:moumou/services/bilibili/bili_bangumi_service.dart';
import 'package:moumou/services/bilibili/bili_video_service.dart';
import 'package:moumou/utils/app_dialog.dart';

/// 播放 B 站 PGC 单集（番剧/影视）。
///
/// [playlist] 非空时直接作为播放页的剧集列表（详情页/选集页传入）；
/// 为空时在启动器内补拉季详情构造（拉取失败不阻断播放）。
Future<void> playBiliEpisode(
  BuildContext context,
  BiliEpisode ep, {
  BiliPlaylist? playlist,
}) async {
  final service = BiliVideoService();
  if (!context.mounted) return;
  _showLoading(context);
  try {
    // playurl 与剧集列表并行请求（列表缺失时才拉，避免多一次往返）
    final mediaFuture = service.resolvePgcMedia(ep);
    final playlistFuture = playlist != null
        ? Future<BiliPlaylist?>.value(playlist)
        : _fetchPlaylist(ep);
    final media = await mediaFuture;
    final resolvedPlaylist = await playlistFuture;
    if (!context.mounted) return;
    _dismissLoading(context);
    final l10n = AppLocalizations.of(context);
    if (media.playUrl.defaultVideo == null ||
        media.playUrl.defaultAudio == null) {
      _toast(context, l10n.playerResolveUrlFailed);
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayerPage(
        path: media.videoUrl,
        title: media.title,
        biliMedia: media,
        biliPlaylist: resolvedPlaylist,
      ),
    ));
  } catch (e) {
    if (context.mounted) {
      _dismissLoading(context);
      final l10n = AppLocalizations.of(context);
      _toast(context, l10n.biliPlayFailed(serviceErrorText(l10n, e)));
    }
  }
}

/// 补拉季详情构造剧集列表（失败返回 null，播放不受影响）。
Future<BiliPlaylist?> _fetchPlaylist(BiliEpisode ep) async {
  try {
    final detail = await BiliBangumiService().fetchSeasonDetail(epId: ep.epId);
    final playlist = BiliPlaylist.fromSeasonDetail(detail);
    return playlist.isEmpty ? null : playlist;
  } catch (_) {
    return null;
  }
}

/// 播放 B 站 UGC（BV 号或 av 号）。
///
/// [aid] 用于老链接（`/video/av170001`）与只解出 av 号的短链：view/playurl 都走
/// aid 通道；两者都非空时以 [bvid] 为准（服务端优先 bvid）。链路里任何一环丢掉
/// aid 都会让 av 链接「解析失败」，所以 [BiliUgcVideo.aid] 解析出来后，
/// 后续请求一律优先用它换回的 bvid（§4.16/§7）。
///
/// [page] 是链接里的 `?p=`（1 起；0 / 越界回退第 1 P）。多分 P 视频与所属
/// UP 主合集都会展开成 [BiliPlaylist] 传给播放页，供列表面板切 P / 切集。
Future<void> playBiliUgc(
  BuildContext context, {
  String bvid = '',
  int aid = 0,
  int page = 0,
}) async {
  final service = BiliVideoService();
  if (!context.mounted) return;
  _showLoading(context);
  try {
    final video = await service.resolveUgcVideo(
      bvid,
      aid: aid > 0 ? aid : null,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    // 链接的 ?p=N 有效就播该分 P，否则从第 1 P 开始。
    final targetPage = page >= 1 && page <= video.pages.length ? page : 1;
    final targetCid = video.pages.isNotEmpty
        ? video.pages[targetPage - 1].cid
        : video.cid;
    // 属于 UP 主合集 → 展开整个合集（含各集的多分 P）；
    // 普通多分 P 视频 → 展开全部分 P；单 P 视频不带列表（与原来一致）。
    final season = video.ugcSeason;
    final BiliPlaylist? playlist;
    if (season != null && season.sections.isNotEmpty) {
      playlist = BiliPlaylist.fromUgcSeason(season);
    } else if (video.pages.length > 1) {
      playlist = BiliPlaylist.fromUgcVideo(video);
    } else {
      playlist = null;
    }
    final itemIndex = playlist?.indexOfCid(targetCid) ?? -1;
    final item = itemIndex >= 0 ? playlist!.items[itemIndex] : null;
    final playCid = item?.cid ?? targetCid;
    final title = playlist != null && playlist.seasonTitle.isNotEmpty
        ? playlist.seasonTitle
        : _ugcTitle(video, l10n);
    final media = await service.resolveUgcMedia(
      bvid: _bvidFor(video, fallback: bvid) ?? '',
      aid: video.aid > 0 ? video.aid : aid,
      cid: playCid,
      title: title,
    );
    if (!context.mounted) return;
    _dismissLoading(context);
    if (media.playUrl.defaultVideo == null ||
        media.playUrl.defaultAudio == null) {
      _toast(context, l10n.playerResolveUrlFailed);
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayerPage(
        path: media.videoUrl,
        title: title,
        biliMedia: media,
        biliPlaylist: playlist,
      ),
    ));
  } catch (e) {
    if (context.mounted) {
      _dismissLoading(context);
      final l10n = AppLocalizations.of(context);
      _toast(context, l10n.biliPlayFailed(serviceErrorText(l10n, e)));
    }
  }
}

/// playurl 用的 bvid：优先 view 接口回填的真实 bvid，其次调用方传来的。
String? _bvidFor(BiliUgcVideo video, {required String fallback}) {
  final resolved = video.bvid.isNotEmpty ? video.bvid : fallback;
  return resolved.isEmpty ? null : resolved;
}

/// 播放页标题：真实标题优先，其次 BV 号，最后 av 号。
String _ugcTitle(BiliUgcVideo video, AppLocalizations l10n) {
  if (video.title.isNotEmpty) return video.title;
  if (video.bvid.isNotEmpty) return video.bvid;
  return video.aid > 0 ? 'av${video.aid}' : l10n.biliVideoFallbackTitle;
}

void _showLoading(BuildContext context) {
  // 统一走 showAppDialog（§4.5）：屏障不可点 + 透明，视觉与原来一致、多一层淡入
  showAppDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
}

void _dismissLoading(BuildContext context) {
  Navigator.of(context).pop();
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
