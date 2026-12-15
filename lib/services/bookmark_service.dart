import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:moumou/models/bookmark_entry.dart';
import 'package:moumou/utils/async_serial_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 书签服务：按媒体标识保存用户书签（与播放进度同样的懒加载 + 串行落盘）。
///
/// 媒体标识由播放页按来源计算（本地路径 / 远端路径 / 在线剧集 cid），
/// 章节仍由 mpv 实时读取，不进入这里。
class BookmarkService extends ChangeNotifier {
  static const _key = 'video_bookmarks';
  static final BookmarkService instance = BookmarkService._();

  BookmarkService._();

  /// 媒体标识 → 书签列表（内部已按时间排序）
  Map<String, List<BookmarkEntry>> _bookmarks = {};
  bool _loaded = false;
  Future<void>? _loadFuture;
  AsyncSerialQueue _writeQueue = AsyncSerialQueue();
  int _nextId = 0;

  /// 确保已从磁盘加载；加载失败回落空表，不缓存 rejected Future
  Future<void> ensureLoaded() => _loadFuture ??= load();

  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _bookmarks = _decode(prefs.getString(_key));
    } catch (_) {
      _bookmarks = {};
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  /// 某媒体的书签（按时间升序，创建时间破同秒）
  List<BookmarkEntry> bookmarksFor(String mediaKey) {
    final list = _bookmarks[mediaKey];
    if (list == null || list.isEmpty) return const [];
    return List.unmodifiable(list);
  }

  /// 添加书签；返回新条目（标题默认留空，展示时现取默认文案）
  Future<BookmarkEntry> add(
    String mediaKey,
    Duration position, {
    String title = '',
  }) async {
    await ensureLoaded();
    final ms = position.inMilliseconds;
    final now = DateTime.now();
    final entry = BookmarkEntry(
      id: '${now.microsecondsSinceEpoch}-${_nextId++}',
      timeMs: ms < 0 ? 0 : ms,
      title: title.trim(),
      createdAtMs: now.millisecondsSinceEpoch,
    );
    final list = _bookmarks.putIfAbsent(mediaKey, () => []);
    list.add(entry);
    _sort(list);
    notifyListeners();
    await _persist();
    return entry;
  }

  /// 重命名（传空串 = 恢复默认名称）；找不到条目时忽略
  Future<void> rename(
    String mediaKey,
    String id,
    String title,
  ) async {
    await ensureLoaded();
    final list = _bookmarks[mediaKey];
    if (list == null) return;
    final index = list.indexWhere((b) => b.id == id);
    if (index < 0) return;
    final next = title.trim();
    if (list[index].title == next) return;
    list[index] = list[index].copyWith(title: next);
    notifyListeners();
    await _persist();
  }

  /// 删除单个书签；删空后移除该媒体键
  Future<void> remove(String mediaKey, String id) async {
    await ensureLoaded();
    final list = _bookmarks[mediaKey];
    if (list == null) return;
    final before = list.length;
    list.removeWhere((b) => b.id == id);
    if (list.length == before) return;
    if (list.isEmpty) _bookmarks.remove(mediaKey);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final snapshot = jsonEncode(_encode(_bookmarks));
    unawaited(
      _writeQueue
          .add(() async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_key, snapshot);
          })
          .catchError((Object error, StackTrace stack) {
            debugPrint('BookmarkService: 书签写盘失败：$error');
          }),
    );
    await _writeQueue.idle;
  }

  Future<void> flushPendingWrites() => _writeQueue.idle;

  Map<String, Object?> _encode(Map<String, List<BookmarkEntry>> data) {
    final out = <String, Object?>{};
    for (final entry in data.entries) {
      if (entry.value.isEmpty) continue;
      out[entry.key] = [
        for (final b in entry.value)
          {
            'id': b.id,
            'timeMs': b.timeMs,
            'title': b.title,
            'createdAtMs': b.createdAtMs,
          },
      ];
    }
    return out;
  }

  Map<String, List<BookmarkEntry>> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, List<BookmarkEntry>>{};
      decoded.forEach((key, value) {
        if (key is! String || key.isEmpty || value is! List) return;
        final list = <BookmarkEntry>[];
        final ids = <String>{};
        for (final item in value) {
          if (item is! Map) continue;
          final id = item['id'];
          final time = item['timeMs'];
          final title = item['title'];
          final createdAt = item['createdAtMs'];
          final timeMs = switch (time) {
            final int v => v,
            final num v => v.toInt(),
            _ => null,
          };
          if (id is! String || id.isEmpty || timeMs == null || timeMs < 0) {
            continue;
          }
          if (!ids.add(id)) continue;
          final createdAtMs = switch (createdAt) {
            final int v => v,
            final num v => v.toInt(),
            _ => 0,
          };
          list.add(
            BookmarkEntry(
              id: id,
              timeMs: timeMs,
              title: title is String ? title.trim() : '',
              createdAtMs: createdAtMs,
            ),
          );
        }
        if (list.isEmpty) return;
        _sort(list);
        out[key] = list;
      });
      return out;
    } catch (_) {
      return {};
    }
  }

  void _sort(List<BookmarkEntry> list) {
    list.sort((a, b) {
      final byTime = a.timeMs.compareTo(b.timeMs);
      if (byTime != 0) return byTime;
      final byCreated = a.createdAtMs.compareTo(b.createdAtMs);
      if (byCreated != 0) return byCreated;
      return a.id.compareTo(b.id);
    });
  }

  /// 测试用：恢复未加载状态
  @visibleForTesting
  void resetForTest() {
    _bookmarks = {};
    _loaded = false;
    _loadFuture = null;
    _nextId = 0;
    _writeQueue = AsyncSerialQueue();
  }
}
