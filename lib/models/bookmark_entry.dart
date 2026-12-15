/// 用户书签（按媒体保存在 [BookmarkService] 中）。
///
/// [timeMs] 是锚定的播放位置；[title] 为空串时由 UI 用
/// 「书签位于 mm:ss」的默认文案展示，不把默认文案写进存档。
class BookmarkEntry {
  /// 同媒体内唯一标识（重命名 / 删除按它定位）
  final String id;

  /// 书签时间点（毫秒）
  final int timeMs;

  /// 自定义标题（空串 = 使用默认名称）
  final String title;

  /// 创建时间（毫秒时间戳；同一时间点的书签按它稳定排序）
  final int createdAtMs;

  const BookmarkEntry({
    required this.id,
    required this.timeMs,
    this.title = '',
    this.createdAtMs = 0,
  });

  BookmarkEntry copyWith({String? title}) => BookmarkEntry(
        id: id,
        timeMs: timeMs,
        title: title ?? this.title,
        createdAtMs: createdAtMs,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookmarkEntry &&
          other.id == id &&
          other.timeMs == timeMs &&
          other.title == title &&
          other.createdAtMs == createdAtMs;

  @override
  int get hashCode => Object.hash(id, timeMs, title, createdAtMs);
}
