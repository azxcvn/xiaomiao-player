/// 自定义字幕接口配置：名称 + 地址模板。
///
/// 纯数据模型（无逻辑、无依赖），JSON 序列化供
/// `SubtitleSourceSettings` 持久化使用。
library;

class CustomSubtitleSource {
  /// 唯一 id（新增时生成，编辑 / 启用 / 删除都按它定位）
  final String id;

  /// 展示名称（用户可编辑；迁移旧数据时可能为空，由 UI 侧兜底）
  final String name;

  /// 地址模板，支持 `{name}` 占位（规则见 `utils/custom_subtitle_parser.dart`）
  final String urlTemplate;

  const CustomSubtitleSource({
    required this.id,
    required this.name,
    required this.urlTemplate,
  });

  CustomSubtitleSource copyWith({String? name, String? urlTemplate}) =>
      CustomSubtitleSource(
        id: id,
        name: name ?? this.name,
        urlTemplate: urlTemplate ?? this.urlTemplate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'urlTemplate': urlTemplate,
      };

  /// 防御性解码：缺少 id 或地址（或类型不符）的条目直接丢弃。
  static CustomSubtitleSource? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final url = json['urlTemplate'];
    if (id is! String || id.trim().isEmpty) return null;
    if (url is! String || url.trim().isEmpty) return null;
    return CustomSubtitleSource(
      id: id,
      name: name is String ? name.trim() : '',
      urlTemplate: url.trim(),
    );
  }
}
