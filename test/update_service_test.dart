import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moumou/models/update_info.dart';
import 'package:moumou/services/update/update_service.dart';

/// 更新服务测试（工作.md：更新功能）：更新源/下载链接常量 + 真实检查更新逻辑。
void main() {
  test('更新源与下载链接常量已填入真实地址', () {
    expect(
      UpdateService.repoUrl,
      'https://github.com/azxcvn/xiaomiao-player',
    );
    expect(
      UpdateService.releasePageUrl,
      'https://github.com/azxcvn/xiaomiao-player/releases',
    );
    expect(
      UpdateService.githubLatestUrl,
      'https://api.github.com/repos/azxcvn/xiaomiao-player/releases/latest',
    );
    expect(
      UpdateService.primaryDownloadUrl,
      startsWith('https://acnmwaofo249.feishu.cn/'),
    );
    expect(
      UpdateService.backupDownloadUrl,
      startsWith('https://www.bilibili.com/'),
    );
    // version.json 兜底通道尚未配置
    expect(UpdateService.mirrorVersionUrl, isEmpty);
  });

  test('devUpdate 携带真实主 / 备用下载链接', () {
    expect(
      UpdateService.devUpdate.primaryDownloadUrl,
      UpdateService.primaryDownloadUrl,
    );
    expect(
      UpdateService.devUpdate.backupDownloadUrl,
      UpdateService.backupDownloadUrl,
    );
  });

  group('checkForUpdate', () {
    test('远端版本更高 → 返回 UpdateInfo（解析版本/正文 + 真实下载链接）', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), UpdateService.githubLatestUrl);
        return http.Response(
          jsonEncode({
            'tag_name': 'v1.4.0',
            'body': '## 更新内容\n- 新增 xxx',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final UpdateInfo? info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(info, isNotNull);
      expect(info!.version, '1.4.0'); // v 前缀被去掉
      expect(info.body, '## 更新内容\n- 新增 xxx');
      expect(info.primaryDownloadUrl, UpdateService.primaryDownloadUrl);
      expect(info.backupDownloadUrl, UpdateService.backupDownloadUrl);
    });

    test('远端版本更低或相等 → 返回 null（已是最新）', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'tag_name': '1.3.3'}), 200),
      );

      final info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(info, isNull);
    });

    test('body 为空 → 返回空正文（占位文案在 UI 层）', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'tag_name': '1.4.0'}), 200),
      );

      final info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(info!.body, isEmpty);
    });

    test('解析 assets：直链与体积进 UpdateInfo，非法项丢弃', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'tag_name': 'v1.4.0',
            'assets': [
              {
                'name': '1.4.0-app-arm64-v8a-release.apk',
                'browser_download_url':
                    'https://github.com/x/y/releases/download/v1.4.0/'
                    '1.4.0-app-arm64-v8a-release.apk',
                'size': 28036785,
              },
              // 没有直链的项（state != uploaded 之类）直接丢
              {'name': 'broken.apk', 'browser_download_url': ''},
              // 非对象元素也得忽略
              'not-an-asset',
            ],
          }),
          200,
        ),
      );

      final info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(info!.assets, hasLength(1));
      expect(info.assets.first.name, '1.4.0-app-arm64-v8a-release.apk');
      expect(info.assets.first.size, 28036785);
      expect(info.assets.first.url, contains('/v1.4.0/'));
    });

    test('没有 assets 字段 → assets 为空（UI 回落「其他下载方式」）', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({'tag_name': '1.4.0'}), 200),
      );

      final info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(info!.assets, isEmpty);
    });

    test('网络失败 → 抛 UpdateCheckException', () async {
      final client = MockClient((_) async => throw Exception('network down'));

      await expectLater(
        UpdateService.checkForUpdate(client: client, localVersion: '1.3.3'),
        throwsA(isA<UpdateCheckException>()),
      );
    });

    test('响应非 200 → 抛 UpdateCheckException', () async {
      final client = MockClient(
        (_) async => http.Response('rate limited', 403),
      );

      await expectLater(
        UpdateService.checkForUpdate(client: client, localVersion: '1.3.3'),
        throwsA(isA<UpdateCheckException>()),
      );
    });

    test('连接类失败会重试（接入统一重试，P2-37）', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        if (attempts == 1) {
          throw const SocketException('network unreachable');
        }
        return http.Response(jsonEncode({'tag_name': 'v1.9.0'}), 200);
      });

      final info = await UpdateService.checkForUpdate(
        client: client,
        localVersion: '1.3.3',
      );

      expect(attempts, 2, reason: '连接类失败应退避重试一次以上');
      expect(info?.version, '1.9.0');
    });
  });
}
