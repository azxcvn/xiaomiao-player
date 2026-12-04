import 'dart:io';

import 'package:flutter/material.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/models/video_file.dart';
import 'package:moumou/pages/player/player_page.dart';
import 'package:moumou/utils/file_ops.dart';
import 'package:moumou/widgets/app_frame.dart';

/// 保险箱内的文件夹浏览页（工作.md：安全文件夹）。
///
/// 整棵移进来的文件夹不会只有一个「播第一个视频」的入口：点进来先看到目录内容，
/// 子文件夹可以继续下钻，视频点了就播（播放列表 = 当前目录的视频，按名字排序）。
class VaultFolderPage extends StatelessWidget {
  const VaultFolderPage({
    super.key,
    required this.dirPath,
    required this.title,
  });

  /// 当前目录的绝对路径（保险箱内）
  final String dirPath;

  /// 顶栏标题（= 目录名）
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final folders = <String>[];
    final videos = <VideoFile>[];
    try {
      for (final entity in Directory(dirPath).listSync(followLinks: false)) {
        if (entity is Directory) {
          folders.add(entity.path);
        } else if (entity is File && FileOps.isVideoFileName(entity.path)) {
          videos.add(
            VideoFile(path: entity.path, name: FileOps.baseName(entity.path)),
          );
        }
      }
    } catch (_) {
      // 目录读不出来：按空目录处理，下面的空态会说明
    }
    folders.sort((a, b) => FileOps.baseName(a).compareTo(FileOps.baseName(b)));
    videos.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: folders.isEmpty && videos.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  l10n.vaultFolderEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                for (final folder in folders)
                  _tile(
                    context,
                    icon: Icons.folder_outlined,
                    name: FileOps.baseName(folder),
                    subtitle: l10n.vaultFolder,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VaultFolderPage(
                          dirPath: folder,
                          title: FileOps.baseName(folder),
                        ),
                      ),
                    ),
                  ),
                for (final video in videos)
                  _tile(
                    context,
                    icon: Icons.movie_outlined,
                    name: video.name,
                    subtitle: null,
                    onTap: () => Navigator.of(context).push(
                      playerPageRoute(
                        PlayerPage(
                          path: video.path,
                          title: video.name,
                          playlist: videos,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String name,
    required String? subtitle,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(icon, color: scheme.onSurfaceVariant),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
