/// 设置搜索的数据与纯匹配逻辑（不含页面与文案）。
library;

import 'dart:math' show min;

/// 一个可搜索的设置项。页面层负责把 [id] 映射到目标页/锚点。
class SettingsSearchEntry {
  final String id;
  final String title;
  final String subtitle;
  final String keywords;
  final String category;

  const SettingsSearchEntry({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.keywords = '',
    required this.category,
  });
}

/// 搜索结果：条目 + 得分（用于排序）。
class SettingsSearchResult {
  final SettingsSearchEntry entry;
  final int score;

  const SettingsSearchResult({required this.entry, required this.score});
}

/// 搜索设置条目。
///
/// 规则：查询按空白拆成多个 token，所有 token 都必须命中标题/关键词/副标题/
/// 分类中的任意一个字段（不要求同一字段）；标题权重最高，其次关键词、副标题、
/// 分类。支持忽略大小写、忽略字段内空格后的子串匹配。
List<SettingsSearchResult> searchSettings(
  List<SettingsSearchEntry> entries,
  String query,
) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return const [];
  final tokens = normalized
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();

  final scored = <({int index, SettingsSearchResult result})>[];
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final fields = <(String, int)>[
      (_normalize(e.title), 8),
      (_normalize(e.keywords), 4),
      (_normalize(e.subtitle), 2),
      (_normalize(e.category), 1),
    ];

    var tokenTotal = 0;
    var matched = true;
    for (final token in tokens) {
      var best = 0;
      for (final field in fields) {
        final s = _scoreField(token, field.$1);
        if (s > 0) {
          final weighted = s * field.$2;
          if (weighted > best) best = weighted;
        }
      }
      if (best == 0) {
        matched = false;
        break;
      }
      tokenTotal += best;
    }
    if (!matched) continue;

    var phrase = 0;
    for (final field in fields) {
      final s = _scoreField(normalized, field.$1);
      if (s > 0) {
        final weighted = s * field.$2;
        if (weighted > phrase) phrase = weighted;
      }
    }
    final score = phrase * 10 + tokenTotal * 2 - (i < 500 ? i : 500);
    scored.add(
      (index: i, result: SettingsSearchResult(entry: e, score: score)),
    );
  }

  scored.sort((a, b) {
    final byScore = b.result.score.compareTo(a.result.score);
    return byScore != 0 ? byScore : a.index.compareTo(b.index);
  });
  return [for (final s in scored) s.result];
}

String _normalize(String value) => value.trim().toLowerCase();

int _scoreField(String query, String candidate) {
  if (query.isEmpty || candidate.isEmpty) return 0;
  if (candidate == query) return 1000;
  if (candidate.startsWith(query)) {
    return 900 - min(candidate.length - query.length, 100);
  }
  final words = candidate.split(RegExp(r'\s+'));
  if (words.contains(query)) return 850;
  final wordIndex = words.indexWhere((w) => w.startsWith(query));
  if (wordIndex >= 0) return 800 - min(wordIndex, 50);
  final index = candidate.indexOf(query);
  if (index >= 0) return 700 - min(index, 100);
  // 字段内可能有空格（如关键词用空格分隔），去掉空格后再试一次。
  final compactQuery = query.replaceAll(RegExp(r'\s+'), '');
  final compactCandidate = candidate.replaceAll(RegExp(r'\s+'), '');
  if (compactQuery.isEmpty) return 0;
  final compactIndex = compactCandidate.indexOf(compactQuery);
  if (compactIndex >= 0) return 500 - min(compactIndex, 100);
  return 0;
}
