import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/media_scan_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MediaScanSettings.instance.reset();
  });

  test('默认值校验', () {
    final s = MediaScanSettings.instance;
    expect(s.scanNoMedia, isFalse);
    expect(s.scanHiddenFolders, isFalse);
    expect(s.filterMode, FolderFilterMode.none);
    expect(s.blacklistFolders, isEmpty);
    expect(s.whitelistFolders, isEmpty);
    expect(s.minVideoDurationSeconds, 0);
    expect(s.minFileSizeBytes, 0);
  });

  test('切换 scanNoMedia 与 scanHiddenFolders 并持久化', () async {
    final s = MediaScanSettings.instance;
    await s.setScanNoMedia(true);
    await s.setScanHiddenFolders(true);
    expect(s.scanNoMedia, isTrue);
    expect(s.scanHiddenFolders, isTrue);

    // 模拟应用重启
    s.reset();
    await s.load();
    expect(s.scanNoMedia, isTrue);
    expect(s.scanHiddenFolders, isTrue);
  });

  test('切换 filterMode 并持久化', () async {
    final s = MediaScanSettings.instance;
    expect(s.filterMode, FolderFilterMode.none);

    await s.setFilterMode(FolderFilterMode.blacklist);
    expect(s.filterMode, FolderFilterMode.blacklist);

    s.reset();
    await s.load();
    expect(s.filterMode, FolderFilterMode.blacklist);

    await s.setFilterMode(FolderFilterMode.whitelist);
    expect(s.filterMode, FolderFilterMode.whitelist);
  });

  test('短视频 / 小文件过滤阈值默认不限，设置后持久化', () async {
    final s = MediaScanSettings.instance;
    expect(s.minVideoDurationSeconds, 0);
    expect(s.minFileSizeBytes, 0);

    await s.setMinVideoDurationSeconds(15);
    await s.setMinFileSizeBytes(1024 * 1024);
    expect(s.minVideoDurationSeconds, 15);
    expect(s.minFileSizeBytes, 1024 * 1024);

    // 模拟应用重启
    s.reset();
    await s.load();
    expect(s.minVideoDurationSeconds, 15);
    expect(s.minFileSizeBytes, 1024 * 1024);

    // 负值按不限处理
    await s.setMinVideoDurationSeconds(-5);
    await s.setMinFileSizeBytes(-1);
    expect(s.minVideoDurationSeconds, 0);
    expect(s.minFileSizeBytes, 0);
  });

  test('时长 / 大小过滤：阈值以下过滤，未知时长或大小保留', () async {
    final s = MediaScanSettings.instance;
    await s.setMinVideoDurationSeconds(10);
    await s.setMinFileSizeBytes(1024 * 1024);

    expect(s.isVideoAllowed(durationMs: 9999, size: 2 * 1024 * 1024), isFalse);
    expect(s.isVideoAllowed(durationMs: 20000, size: 1023 * 1024), isFalse);
    expect(s.isVideoAllowed(durationMs: 10000, size: 1024 * 1024), isTrue);
    expect(s.isVideoAllowed(durationMs: 0, size: 0), isTrue);
    expect(s.isVideoAllowed(durationMs: 0, size: 2 * 1024 * 1024), isTrue);
    expect(s.isVideoAllowed(durationMs: 20000, size: 0), isTrue);
  });

  test('黑名单模式：添加、去重、移除与路径判定', () async {
    final s = MediaScanSettings.instance;
    await s.setFilterMode(FolderFilterMode.blacklist);

    await s.addBlacklistFolder('/storage/emulated/0/Movies/Secret');
    await s.addBlacklistFolder('/storage/emulated/0/Movies/Secret/'); // 去重
    await s.addBlacklistFolder('/storage/emulated/0/Download/Temp');

    expect(s.blacklistFolders, [
      '/storage/emulated/0/Movies/Secret',
      '/storage/emulated/0/Download/Temp',
    ]);

    // 判定黑名单命中与放行
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Secret/video.mp4'),
      isFalse,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Secret/Sub/video.mp4'),
      isFalse,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Download/Temp/1.mp4'),
      isFalse,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Public/video.mp4'),
      isTrue,
    );

    // 移除黑名单项
    await s.removeBlacklistFolder('/storage/emulated/0/Movies/Secret');
    expect(s.blacklistFolders, ['/storage/emulated/0/Download/Temp']);
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Secret/video.mp4'),
      isTrue,
    );
  });

  test('白名单模式：添加、去重、移除与路径判定', () async {
    final s = MediaScanSettings.instance;
    await s.setFilterMode(FolderFilterMode.whitelist);

    // 白名单为空时默认全部允许
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/video.mp4'),
      isTrue,
    );

    await s.addWhitelistFolder('/storage/emulated/0/Anime');
    await s.addWhitelistFolder('/storage/emulated/0/Movies');

    expect(s.whitelistFolders, [
      '/storage/emulated/0/Anime',
      '/storage/emulated/0/Movies',
    ]);

    // 白名单命中与未命中
    expect(
      s.isPathAllowed('/storage/emulated/0/Anime/Ep01.mp4'),
      isTrue,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Anime/Season1/Ep01.mp4'),
      isTrue,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Movie.mkv'),
      isTrue,
    );
    expect(
      s.isPathAllowed('/storage/emulated/0/Download/Other.mp4'),
      isFalse,
    );

    // 移除白名单项
    await s.removeWhitelistFolder('/storage/emulated/0/Anime');
    expect(s.whitelistFolders, ['/storage/emulated/0/Movies']);
    expect(
      s.isPathAllowed('/storage/emulated/0/Anime/Ep01.mp4'),
      isFalse,
    );
  });

  test('全部扫描模式下忽略黑白名单配置', () async {
    final s = MediaScanSettings.instance;
    await s.setFilterMode(FolderFilterMode.none);
    await s.addBlacklistFolder('/storage/emulated/0/Movies/Secret');

    expect(
      s.isPathAllowed('/storage/emulated/0/Movies/Secret/video.mp4'),
      isTrue,
    );
  });

  test('unfiltered 实例绝对不受持久化黑白名单污染（P2-26）', () async {
    // 写入白名单持久化配置
    SharedPreferences.setMockInitialValues({
      'media_scan_filter_mode': 'whitelist',
      'media_scan_whitelist_folders': ['/storage/emulated/0/Anime'],
      'media_scan_no_media': true,
      'media_scan_min_video_duration_seconds': 30,
      'media_scan_min_file_size_bytes': 1024,
    });

    final unf = MediaScanSettings.unfiltered;
    await unf.ensureLoaded();

    // 验证：unfiltered 继承了 no_media 开关，但 filterMode 恒为 none，不受白名单限制
    expect(unf.scanNoMedia, isTrue);
    expect(unf.filterMode, FolderFilterMode.none);
    expect(unf.whitelistFolders, isEmpty);
    expect(unf.blacklistFolders, isEmpty);
    expect(unf.isPathAllowed('/storage/emulated/0/Other/video.mp4'), isTrue);
    expect(unf.minVideoDurationSeconds, 0);
    expect(unf.minFileSizeBytes, 0);
    expect(unf.isVideoAllowed(durationMs: 1000, size: 1), isTrue);
  });
}
