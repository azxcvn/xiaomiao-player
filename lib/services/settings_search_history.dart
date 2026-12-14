import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 设置搜索历史：最近搜索词，最新的排在最前；跨启动持久化。
class SettingsSearchHistory extends ChangeNotifier {
  SettingsSearchHistory._();

  static final SettingsSearchHistory instance = SettingsSearchHistory._();

  static const _key = 'settings_search_history';

  /// 最多保留的历史条数
  static const int maxEntries = 12;

  Future<void>? _loadFuture;
  List<String> _entries = const [];

  List<String> get entries => _entries;

  Future<void> ensureLoaded() => _loadFuture ??= load();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    final seen = <String>{};
    final entries = <String>[];
    for (final item in raw) {
      final query = item.trim();
      if (query.isEmpty || !seen.add(query)) continue;
      entries.add(query);
      if (entries.length >= maxEntries) break;
    }
    _entries = List.unmodifiable(entries);
    notifyListeners();
  }

  /// 记录一次搜索（空白忽略；重复词移到最前）
  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    await ensureLoaded();
    final next = [
      q,
      ..._entries.where((item) => item != q),
    ];
    if (next.length > maxEntries) next.removeRange(maxEntries, next.length);
    _entries = List.unmodifiable(next);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next);
  }

  Future<void> clear() async {
    await ensureLoaded();
    if (_entries.isEmpty) return;
    _entries = const [];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  @visibleForTesting
  void resetForTest() {
    _loadFuture = null;
    _entries = const [];
  }
}
