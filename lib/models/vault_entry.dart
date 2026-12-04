/// 安全文件夹条目（工作.md：安全文件夹）。
///
/// 纯数据：一个被移进保险箱的条目（单个视频或整棵文件夹），以及它搬走的
/// 每一对「原路径 ↔ 保险箱内路径」——视频本体 + 同名字幕都记在这里，
/// 还原时按对搬回去。
class VaultEntry {
  /// 条目 id（时间戳 + 序号，进程内唯一）
  final String id;

  /// 原名字（视频文件名 / 文件夹名）
  final String name;

  /// 是否为整个文件夹
  final bool isDirectory;

  /// 体积（字节；文件夹记 0）
  final int size;

  /// 移入时间（毫秒时间戳）
  final int movedAtMs;

  /// 搬走的文件对（文件夹只有一项：目录本身）
  final List<VaultFilePair> files;

  const VaultEntry({
    required this.id,
    required this.name,
    required this.isDirectory,
    required this.size,
    required this.movedAtMs,
    required this.files,
  });

  /// 保险箱内的主路径（视频文件或文件夹目录）
  String get vaultPath => files.isEmpty ? '' : files.first.vaultPath;

  /// 原始主路径
  String get originalPath => files.isEmpty ? '' : files.first.originalPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dir': isDirectory,
        'size': size,
        'at': movedAtMs,
        'files': [for (final f in files) f.toJson()],
      };

  static VaultEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    if (id is! String || id.isEmpty || name is! String) return null;
    final files = <VaultFilePair>[];
    final rawFiles = raw['files'];
    if (rawFiles is List) {
      for (final item in rawFiles) {
        final pair = VaultFilePair.fromJson(item);
        if (pair != null) files.add(pair);
      }
    }
    if (files.isEmpty) return null;
    return VaultEntry(
      id: id,
      name: name,
      isDirectory: raw['dir'] == true,
      size: (raw['size'] as num?)?.toInt() ?? 0,
      movedAtMs: (raw['at'] as num?)?.toInt() ?? 0,
      files: files,
    );
  }
}

/// 一对「原路径 ↔ 保险箱内路径」
class VaultFilePair {
  final String originalPath;
  final String vaultPath;

  const VaultFilePair({required this.originalPath, required this.vaultPath});

  Map<String, dynamic> toJson() => {'o': originalPath, 'v': vaultPath};

  static VaultFilePair? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final o = raw['o'];
    final v = raw['v'];
    if (o is! String || v is! String || o.isEmpty || v.isEmpty) return null;
    return VaultFilePair(originalPath: o, vaultPath: v);
  }
}
