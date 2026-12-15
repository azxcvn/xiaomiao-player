import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:moumou/models/custom_subtitle_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 下载字幕时用哪个来源：Wyzie 字幕服务 / 自定义字幕地址。
///
/// 两者**互斥**（UI 上是单选，不是两个开关）：单选天然不会出现
/// 「都开」「都关」这种无意义状态。默认 Wyzie（保持原有行为）。
///
/// 名称在 `lib/l10n/label_maps.dart` 的 [subtitleSourceKindLabel]。
enum SubtitleSourceKind {
  wyzie,
  custom;

  static SubtitleSourceKind byName(String? name) {
    for (final k in values) {
      if (k.name == name) return k;
    }
    return SubtitleSourceKind.wyzie;
  }
}

/// 字幕来源设置（ChangeNotifier 单例 + shared_preferences）。
///
/// 与 [WyzieSettings] 分工：本类只管「用哪个来源 + 自定义接口列表」，
/// Wyzie 自己的密钥/来源/语言/格式/编码仍归 [WyzieSettings]。
///
/// 自定义接口可保存多个（名称 + 地址模板，支持 `{name}` 占位；没有占位符时
/// 片名拼到末尾，见 `utils/custom_subtitle_parser.dart`），但同一时间**最多**
/// 启用一个，由 [activeCustomId] 记录（可以全部关闭）。**仓库里不内置任何
/// 第三方地址。**
class SubtitleSourceSettings extends ChangeNotifier {
  SubtitleSourceSettings._();
  static final SubtitleSourceSettings instance = SubtitleSourceSettings._();

  static const String _keyKind = 'subtitle_source_kind';
  static const String _keyCustomSources = 'subtitle_custom_sources';
  static const String _keyActiveCustomId = 'subtitle_custom_active_id';
  static const String _keyCustomUrl = 'subtitle_custom_url';

  Future<void>? _loadFuture;

  SubtitleSourceKind _kind = SubtitleSourceKind.wyzie;
  List<CustomSubtitleSource> _customSources = const [];
  String? _activeCustomId;

  SubtitleSourceKind get kind => _kind;

  /// 全部自定义接口（顺序即添加顺序）
  List<CustomSubtitleSource> get customSources =>
      List.unmodifiable(_customSources);

  /// 当前启用的自定义接口 id（列表为空时为 null）
  String? get activeCustomId => _activeCustomId;

  /// 当前启用的自定义接口
  CustomSubtitleSource? get activeCustomSource {
    final id = _activeCustomId;
    if (id == null) return null;
    for (final source in _customSources) {
      if (source.id == id) return source;
    }
    return null;
  }

  /// 当前启用的自定义接口地址模板（未启用时为空）
  String get customUrlTemplate => activeCustomSource?.urlTemplate ?? '';

  /// 自定义来源是否可用（存在当前启用的接口）
  bool get customConfigured => activeCustomSource != null;

  Future<void> ensureLoaded() => _loadFuture ??= load();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _kind = SubtitleSourceKind.byName(prefs.getString(_keyKind));
    final rawList = prefs.getString(_keyCustomSources);
    if (rawList == null) {
      // 旧版只有一个地址：迁移成列表里的第一条并设为启用
      final legacyUrl = (prefs.getString(_keyCustomUrl) ?? '').trim();
      if (legacyUrl.isNotEmpty) {
        final source = CustomSubtitleSource(
          id: _newCustomId(),
          name: '',
          urlTemplate: legacyUrl,
        );
        _customSources = [source];
        _activeCustomId = source.id;
        await _persistCustomSources(prefs);
        await prefs.remove(_keyCustomUrl);
      } else {
        _customSources = const [];
        _activeCustomId = null;
      }
    } else {
      _customSources = _decodeCustomSources(rawList);
      final storedActive = prefs.getString(_keyActiveCustomId);
      if (storedActive == null) {
        // 兼容没有该键的旧数据：默认启用第一条
        _activeCustomId =
            _customSources.isNotEmpty ? _customSources.first.id : null;
      } else if (storedActive.isEmpty) {
        // 空串是「全部关闭」的显式记录，不能回退成第一条
        _activeCustomId = null;
      } else if (_customSources.any((s) => s.id == storedActive)) {
        _activeCustomId = storedActive;
      } else if (_customSources.isNotEmpty) {
        // 记录已失效：回退到第一条，避免损坏数据导致不可用
        _activeCustomId = _customSources.first.id;
      } else {
        _activeCustomId = null;
      }
    }
    notifyListeners();
  }

  /// 防御性解码：损坏数据回退空列表；重复 id 的后续条目丢弃。
  List<CustomSubtitleSource> _decodeCustomSources(String raw) {
    if (raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <CustomSubtitleSource>[];
      final seenIds = <String>{};
      for (final item in decoded) {
        if (item is! Map) continue;
        final source =
            CustomSubtitleSource.fromJson(item.cast<String, dynamic>());
        if (source == null || !seenIds.add(source.id)) continue;
        result.add(source);
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persistCustomSources([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setString(
      _keyCustomSources,
      jsonEncode([for (final source in _customSources) source.toJson()]),
    );
    final active = _activeCustomId;
    if (active == null) {
      // 写空串而不是删键：下次加载要区分「用户全部关闭」和「旧数据没这个键」
      await p.setString(_keyActiveCustomId, '');
    } else {
      await p.setString(_keyActiveCustomId, active);
    }
  }

  String _newCustomId() {
    final base = 'custom-${DateTime.now().microsecondsSinceEpoch}';
    var id = base;
    var suffix = 1;
    while (_customSources.any((s) => s.id == id)) {
      id = '$base-${suffix++}';
    }
    return id;
  }

  Future<void> setKind(SubtitleSourceKind value) async {
    await ensureLoaded();
    if (_kind == value) return;
    _kind = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyKind, value.name);
  }

  /// 添加自定义接口（名称、地址模板去首尾空白；空值忽略）。
  ///
  /// 新添加的接口会成为当前启用项，同一时间仍只有一个启用。
  Future<void> addCustomSource({
    required String name,
    required String urlTemplate,
  }) async {
    await ensureLoaded();
    final trimmedName = name.trim();
    final trimmedUrl = urlTemplate.trim();
    if (trimmedName.isEmpty || trimmedUrl.isEmpty) return;
    final source = CustomSubtitleSource(
      id: _newCustomId(),
      name: trimmedName,
      urlTemplate: trimmedUrl,
    );
    _customSources = [..._customSources, source];
    _activeCustomId = source.id;
    notifyListeners();
    await _persistCustomSources();
  }

  /// 编辑自定义接口的名称 / 地址模板；空值或未知 id 忽略。
  Future<void> updateCustomSource(
    String id, {
    required String name,
    required String urlTemplate,
  }) async {
    await ensureLoaded();
    final index = _customSources.indexWhere((s) => s.id == id);
    if (index < 0) return;
    final trimmedName = name.trim();
    final trimmedUrl = urlTemplate.trim();
    if (trimmedName.isEmpty || trimmedUrl.isEmpty) return;
    final current = _customSources[index];
    if (current.name == trimmedName && current.urlTemplate == trimmedUrl) {
      return;
    }
    _customSources = [
      for (var i = 0; i < _customSources.length; i++)
        i == index
            ? current.copyWith(
                name: trimmedName,
                urlTemplate: trimmedUrl,
              )
            : _customSources[i],
    ];
    notifyListeners();
    await _persistCustomSources();
  }

  /// 删除自定义接口；删除当前启用项后不自动启用其它接口（可以全部关闭）。
  Future<void> removeCustomSource(String id) async {
    await ensureLoaded();
    final index = _customSources.indexWhere((s) => s.id == id);
    if (index < 0) return;
    final removedId = _customSources[index].id;
    final remaining = [..._customSources]..removeAt(index);
    _customSources = remaining;
    if (_activeCustomId == removedId) {
      _activeCustomId = null;
    }
    notifyListeners();
    await _persistCustomSources();
  }

  /// 开启 / 关闭指定自定义接口；未知 id 忽略。
  ///
  /// 开启一个会自动关闭其它接口（同一时间最多启用一个）；关闭当前启用项
  /// 允许全部关闭。关闭未启用项不影响当前启用项。
  Future<void> setCustomSourceEnabled(String id, bool enabled) async {
    await ensureLoaded();
    if (!_customSources.any((s) => s.id == id)) return;
    final next = enabled ? id : (_activeCustomId == id ? null : _activeCustomId);
    if (next == _activeCustomId) return;
    _activeCustomId = next;
    notifyListeners();
    await _persistCustomSources();
  }

  /// 测试用：重置内存状态与加载标记（单例在测试间共享）
  @visibleForTesting
  void resetForTest() {
    _kind = SubtitleSourceKind.wyzie;
    _customSources = const [];
    _activeCustomId = null;
    _loadFuture = null;
  }
}
