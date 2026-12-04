import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/update_info.dart';
import 'package:moumou/utils/update_download.dart';

/// 更新包下载链接纯函数测试：分包识别、资产挑选、加速前缀拼接。
void main() {
  const direct =
      'https://github.com/azxcvn/xiaomiao-player/releases/download/'
      'v1.3.9/1.3.9-app-arm64-v8a-release.apk';

  const assets = [
    UpdateAsset(
      name: '1.3.9-app-arm64-v8a-release.apk',
      url: direct,
      size: 28036785,
    ),
    UpdateAsset(
      name: '1.3.9-app-armeabi-v7a-release.apk',
      url: 'https://example.com/v7a.apk',
      size: 26765081,
    ),
    UpdateAsset(
      name: '1.3.9-app-x86_64-release.apk',
      url: 'https://example.com/x86.apk',
      size: 26376423,
    ),
  ];

  group('slotFromAbiString', () {
    test('三个 ABI 各自归位', () {
      expect(slotFromAbiString('arm64-v8a'), UpdateAbiSlot.arm64);
      expect(slotFromAbiString('armeabi-v7a'), UpdateAbiSlot.armv7);
      expect(slotFromAbiString('x86_64'), UpdateAbiSlot.x86);
    });

    test('大小写与空白不影响', () {
      expect(slotFromAbiString(' ARM64-V8A '), UpdateAbiSlot.arm64);
    });

    test('认不出返回 null（不猜）', () {
      expect(slotFromAbiString(''), isNull);
      expect(slotFromAbiString('mips'), isNull);
      expect(slotFromAbiString('x86'), isNull); // 32 位 x86 没有对应分包
    });
  });

  group('pickAsset', () {
    test('三个槽位各挑到自己的资产', () {
      expect(pickAsset(assets, UpdateAbiSlot.arm64)?.name, contains('arm64'));
      expect(pickAsset(assets, UpdateAbiSlot.armv7)?.name, contains('v7a'));
      expect(pickAsset(assets, UpdateAbiSlot.x86)?.name, contains('x86_64'));
    });

    test('缺某个分包 → null', () {
      final onlyArm64 = [assets.first];
      expect(pickAsset(onlyArm64, UpdateAbiSlot.arm64), isNotNull);
      expect(pickAsset(onlyArm64, UpdateAbiSlot.armv7), isNull);
      expect(pickAsset(onlyArm64, UpdateAbiSlot.x86), isNull);
    });

    test('非 apk 资产不认领', () {
      const noApk = [
        UpdateAsset(
          name: '1.3.9-app-arm64-v8a-release.apk.sha1',
          url: 'https://example.com/a.sha1',
        ),
      ];
      expect(pickAsset(noApk, UpdateAbiSlot.arm64), isNull);
    });

    test('空列表 → null', () {
      expect(pickAsset(const [], UpdateAbiSlot.arm64), isNull);
    });
  });

  group('applyMirrorPrefix', () {
    test('空前缀 = 直连原链', () {
      expect(applyMirrorPrefix(direct, ''), direct);
      expect(applyMirrorPrefix(direct, '   '), direct);
    });

    test('前缀带尾斜杠：直接拼', () {
      expect(
        applyMirrorPrefix(direct, 'https://cdn.gh-proxy.org/'),
        'https://cdn.gh-proxy.org/$direct',
      );
    });

    test('前缀不带尾斜杠：自动补一个', () {
      expect(
        applyMirrorPrefix(direct, 'https://gh.example.com'),
        'https://gh.example.com/$direct',
      );
    });

    test('{url} 模板：替换占位符（兼容 ?q= 型加速站）', () {
      expect(
        applyMirrorPrefix(direct, 'https://gh.example.com/?q={url}'),
        'https://gh.example.com/?q=$direct',
      );
    });
  });

  group('isValidMirrorPrefix', () {
    test('空串合法（= 不用加速）', () {
      expect(isValidMirrorPrefix(''), isTrue);
      expect(isValidMirrorPrefix('  '), isTrue);
    });

    test('http/https 前缀合法', () {
      expect(isValidMirrorPrefix('https://cdn.gh-proxy.org/'), isTrue);
      expect(isValidMirrorPrefix('http://127.0.0.1:8080/'), isTrue);
      expect(isValidMirrorPrefix('https://x/?q={url}'), isTrue);
    });

    test('缺协议头 / 其它协议不合法', () {
      expect(isValidMirrorPrefix('cdn.gh-proxy.org/'), isFalse);
      expect(isValidMirrorPrefix('ftp://x/'), isFalse);
    });
  });
}
