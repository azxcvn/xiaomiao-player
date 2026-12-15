/// 弹幕文件合并的文件引用模型（来源只用于展示，合并流程不区分来源）。
library;

/// 弹幕文件的来源。
enum DanmakuMergeSource {
  /// 用户从本地目录选择的文件。
  local,

  /// 弹弹Play 网络弹幕缓存（自动匹配 / 网络搜索 / 自建服务器）。
  networkCache,

  /// B 站在线原声弹幕缓存。
  bilibiliCache,
}

/// 一个待合并的弹幕文件（真实磁盘路径 + 展示名 + 来源）。
class DanmakuMergeFileRef {
  final String path;
  final String name;
  final DanmakuMergeSource source;

  const DanmakuMergeFileRef({
    required this.path,
    required this.name,
    required this.source,
  });

  /// 同一路径视为同一个文件（本地 / 缓存来源只用于界面标记）。
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DanmakuMergeFileRef && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

/// 单个弹幕文件的统计信息（用于合并页展示与预览页顶部摘要）。
class DanmakuMergeFileStats {
  final int count;
  final double firstTime;
  final double lastTime;

  const DanmakuMergeFileStats({
    required this.count,
    required this.firstTime,
    required this.lastTime,
  });
}
