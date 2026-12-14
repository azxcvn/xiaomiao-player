import 'dart:async';

import 'package:flutter/material.dart';

/// 设置搜索结果定位：搜索结果点按后把目标锚点 id 写入全局 notifier，
/// 目标页里的 [SettingsSearchAnchor] 负责滚动到该项并短暂高亮。
class SettingsSearchNavigation {
  SettingsSearchNavigation._();

  static final ValueNotifier<String?> targetId = ValueNotifier<String?>(null);
  static Timer? _clearTimer;

  /// 请求定位到 [id]；若目标页在 5 秒内没有对应锚点则自动清掉请求。
  static void open(String id) {
    _clearTimer?.cancel();
    targetId.value = id;
    _clearTimer = Timer(const Duration(seconds: 5), () {
      if (targetId.value == id) targetId.value = null;
    });
  }

  /// 清除指定请求（只有仍是自己时才清，避免误清后来的请求）。
  static void clear(String id) {
    if (targetId.value == id) {
      _clearTimer?.cancel();
      _clearTimer = null;
      targetId.value = null;
    }
  }

  /// 清除未消费的请求（例如导航到没有锚点的结果页前）。
  static void reset() {
    _clearTimer?.cancel();
    _clearTimer = null;
    targetId.value = null;
  }
}

/// 设置页行的搜索锚点：锚点挂载后若命中全局搜索目标，滚动到它并短暂高亮。
class SettingsSearchAnchor extends StatefulWidget {
  final String id;
  final Widget child;

  const SettingsSearchAnchor({
    super.key,
    required this.id,
    required this.child,
  });

  @override
  State<SettingsSearchAnchor> createState() => _SettingsSearchAnchorState();
}

class _SettingsSearchAnchorState extends State<SettingsSearchAnchor> {
  bool _highlighted = false;
  Timer? _highlightTimer;

  @override
  void initState() {
    super.initState();
    SettingsSearchNavigation.targetId.addListener(_handleTarget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleTarget());
  }

  @override
  void dispose() {
    SettingsSearchNavigation.targetId.removeListener(_handleTarget);
    _highlightTimer?.cancel();
    super.dispose();
  }

  void _handleTarget() {
    if (!mounted || SettingsSearchNavigation.targetId.value != widget.id) {
      return;
    }
    SettingsSearchNavigation.clear(widget.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _highlighted = true);
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _highlighted = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _highlighted
            ? scheme.primaryContainer.withValues(alpha: 0.55)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: widget.child,
    );
  }
}
