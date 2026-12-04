import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/vault/vault_service.dart';
import 'package:moumou/services/vault/vault_settings.dart';
import 'package:moumou/utils/error_codes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 内存版密钥存储（安全文件夹设置不与文件系统耦合）
class _MemoryStore implements VaultSecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

/// 安全文件夹搬运：移入（含字幕）/ 还原 / 永久删除 / 孤儿清理 / 清单持久化
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late Directory vaultDir;
  late Directory sourceDir;
  late VaultService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temp = await Directory.systemTemp.createTemp('vault_test_');
    vaultDir = Directory('${temp.path}/vault')..createSync(recursive: true);
    sourceDir = Directory('${temp.path}/videos')..createSync(recursive: true);
    service = VaultService(
      settings: VaultSettings(store: _MemoryStore()),
      vaultDirProvider: () async => vaultDir,
    );
    await service.load();
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  File writeFile(String dir, String name, String body) {
    final file = File('$dir/$name')..writeAsStringSync(body);
    return file;
  }

  test('移入单个视频：源被删、清单记录原路径、vault 里有副本', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'video-bytes');

    final result = await service.moveIn([video.path]);

    expect(result.failures, isEmpty);
    expect(result.succeeded, hasLength(1));
    expect(video.existsSync(), isFalse);
    expect(service.entries, hasLength(1));

    final entry = service.entries.single;
    expect(entry.name, 'a.mp4');
    expect(entry.isDirectory, isFalse);
    expect(entry.originalPath.replaceAll('\\', '/'), video.path.replaceAll('\\', '/'));
    expect(entry.size, 11);
    expect(File(entry.vaultPath).existsSync(), isTrue);
    expect(service.isVaultPath(entry.vaultPath), isTrue);
    expect(service.isVaultPath(video.path), isFalse);
  });

  test('同名字幕一起搬进保险箱', () async {
    final video = writeFile(sourceDir.path, 'ep01.mp4', 'v');
    final srt = writeFile(sourceDir.path, 'ep01.srt', 'subtitle');
    writeFile(sourceDir.path, 'ep02.srt', 'other');

    final result = await service.moveIn([video.path]);

    expect(result.failures, isEmpty);
    final entry = service.entries.single;
    expect(entry.files, hasLength(2));
    expect(srt.existsSync(), isFalse);
    // 不同主名的字幕留在原地
    expect(File('${sourceDir.path}/ep02.srt').existsSync(), isTrue);
    for (final pair in entry.files) {
      expect(File(pair.vaultPath).existsSync(), isTrue);
    }
  });

  test('文件夹整棵搬入', () async {
    final folder = Directory('${sourceDir.path}/season1')..createSync();
    writeFile(folder.path, 'ep01.mp4', 'a');
    writeFile(folder.path, 'ep02.mp4', 'b');

    final result = await service.moveIn([folder.path]);

    expect(result.failures, isEmpty);
    expect(folder.existsSync(), isFalse);
    final entry = service.entries.single;
    expect(entry.isDirectory, isTrue);
    expect(entry.name, 'season1');
    expect(
      Directory(entry.vaultPath)
          .listSync()
          .whereType<File>()
          .length,
      2,
    );
  });

  test('还原：文件回到原目录、清单清空、vault 副本删除', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'bytes');
    await service.moveIn([video.path]);
    final entry = service.entries.single;

    final result = await service.restore([entry.id]);

    expect(result.failures, isEmpty);
    expect(service.entries, isEmpty);
    expect(video.existsSync(), isTrue);
    expect(File(entry.vaultPath).existsSync(), isFalse);
  });

  test('还原时原目录还在但同名文件已存在：自动避让不覆盖', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'vault-copy');
    await service.moveIn([video.path]);
    final entry = service.entries.single;
    // 还原前原位置又出现一个同名文件
    writeFile(sourceDir.path, 'a.mp4', 'new-file');

    final result = await service.restore([entry.id]);

    expect(result.failures, isEmpty);
    expect(File('${sourceDir.path}/a.mp4').readAsStringSync(), 'new-file');
    expect(File('${sourceDir.path}/a (1).mp4').existsSync(), isTrue);
  });

  test('永久删除：vault 文件消失、清单清空', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'bytes');
    await service.moveIn([video.path]);
    final entry = service.entries.single;

    final result = await service.deleteForever([entry.id]);

    expect(result.succeeded, hasLength(1));
    expect(service.entries, isEmpty);
    expect(File(entry.vaultPath).existsSync(), isFalse);
  });

  test('移入不存在的文件：报失败、清单不脏', () async {
    final result = await service.moveIn(['${sourceDir.path}/missing.mp4']);

    expect(result.succeeded, isEmpty);
    expect(result.failures, hasLength(1));
    expect(
      result.failures.single,
      contains(FileOpErrorCode.sourceMissing.name),
    );
    expect(service.entries, isEmpty);
  });

  test('孤儿清理：删掉清单外的残留，保留清单内的', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'bytes');
    await service.moveIn([video.path]);
    final kept = File(service.entries.single.vaultPath);
    final orphan = File('${vaultDir.path}/leftover.part')
      ..writeAsStringSync('partial');

    final removed = await service.cleanupOrphans();

    expect(removed, 1);
    expect(orphan.existsSync(), isFalse);
    expect(kept.existsSync(), isTrue);
  });

  test('清单持久化：新实例 load 后仍在', () async {
    final video = writeFile(sourceDir.path, 'a.mp4', 'bytes');
    await service.moveIn([video.path]);

    final reloaded = VaultService(
      settings: VaultSettings(store: _MemoryStore()),
      vaultDirProvider: () async => vaultDir,
    );
    await reloaded.load();

    expect(reloaded.entries, hasLength(1));
    expect(reloaded.entries.single.name, 'a.mp4');
    expect(reloaded.isVaultPath(reloaded.entries.single.vaultPath), isTrue);
  });
}
