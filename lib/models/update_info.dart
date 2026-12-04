/// 更新信息值对象（工作.md：更新功能）。
///
/// 纯数据模型：新版本号、Markdown 更新说明、Release 里的安装包资产、
/// 主/备用下载站链接（网盘文档，作为「其他下载方式」兜底）。
class UpdateInfo {
  /// 新版本号（如 `1.1.0`）
  final String version;

  /// 更新说明正文（Markdown 格式，弹窗用 flutter_markdown_plus 渲染）
  final String body;

  /// Release 里的安装包资产（按 ABI 分包；空 = 该 Release 没挂资产）
  final List<UpdateAsset> assets;

  /// 主下载站链接（待接入时为空字符串）
  final String primaryDownloadUrl;

  /// 备用下载站链接（待接入时为空字符串）
  final String backupDownloadUrl;

  const UpdateInfo({
    required this.version,
    required this.body,
    this.assets = const [],
    this.primaryDownloadUrl = '',
    this.backupDownloadUrl = '',
  });
}

/// 单个 Release 资产（一个 ABI 分包）。
class UpdateAsset {
  /// 资产文件名（形如 `1.3.9-app-arm64-v8a-release.apk`）
  final String name;

  /// 直链（GitHub 的 `browser_download_url`）
  final String url;

  /// 文件大小（字节）；0 = 未知
  final int size;

  const UpdateAsset({required this.name, required this.url, this.size = 0});
}
