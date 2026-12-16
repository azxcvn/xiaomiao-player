import 'package:flutter/material.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/wallpaper_surface.dart';

/// 现代化设置界面的公共组件：分组标题 + 圆角卡片 + 设置项行。
/// 供设置主页面、外观子页及后续新增的设置页复用。

/// Kazumi 风格滑块主题：2024 新式滑杆外观（缺口轨道 + 小柄拇指），
/// 无拖拽气泡（数值由外部读数展示）。设置页档位滑杆与播放器倍速面板共用。
SliderThemeData kazumiSliderTheme(ColorScheme scheme) => SliderThemeData(
      // 显式选择 2024 新式滑杆外观（Kazumi 同款）。year2023 是兼容开关，
      // 默认仍为旧式大圆钮，必须显式关闭才生效。
      // ignore: deprecated_member_use
      year2023: false,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.secondaryContainer,
      thumbColor: scheme.primary,
      showValueIndicator: ShowValueIndicator.never,
    );

/// 播放器**暗色面板**里的 Kazumi 滑杆主题（字幕/弹幕等面板共用）。
///
/// 播放器面板恒为暗色外壳，但强调色必须跟随用户主题（原实现用写死的
/// `Color(0xFF4FC3F7)` 造模块级 ColorScheme，换主题色时滑杆不变）。
/// 这里取当前主题的 [ColorScheme.primary] 作 seed 重新派生**暗色**方案：
/// - 浅色主题下直接用 `scheme.primary` 会在暗底上偏暗、对比不足；
/// - 派生暗色方案后 primary 自动提亮到暗底可读的色阶，同时保留用户色相。
///
/// 非活动轨道另外压暗（暗底面板上 `secondaryContainer` 偏亮抢视觉）。
SliderThemeData playerPanelSliderTheme(BuildContext context) {
  final scheme = playerPanelScheme(context);
  return kazumiSliderTheme(scheme).copyWith(
    inactiveTrackColor: Colors.white24,
  );
}

/// 播放器暗色面板的强调色方案（滑杆/开关/选中态共用同一派生逻辑）。
///
/// 缓存最近一次派生结果：`ColorScheme.fromSeed` 每次调用都会跑一遍
/// HCT 调色板计算，面板滑杆在拖动时每帧 build，无缓存会持续掉帧。
ColorScheme playerPanelScheme(BuildContext context) {
  final seed = Theme.of(context).colorScheme.primary;
  final cached = _panelSchemeCache;
  if (cached != null && cached.seed == seed) return cached.scheme;
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.dark,
  );
  _panelSchemeCache = (seed: seed, scheme: scheme);
  return scheme;
}

/// 播放器面板强调色的派生缓存（seed → 暗色方案）
({Color seed, ColorScheme scheme})? _panelSchemeCache;

/// 播放器暗色面板的强调色（跟随主题；替代各面板写死的 `_accent`）。
Color playerPanelAccent(BuildContext context) =>
    playerPanelScheme(context).primary;

/// 密集档位滑杆（divisions 很大）的刻度点形状。
///
/// Flutter 的 Slider 在刻度过密时（间距 < 3 × 刻度宽）会整条跳过绘制
/// 刻度（见 slider.dart 的密度检查），导致长按倍速这类 50 档滑杆看起来
/// 没有刻度点。此形状对外声明一个极小的占用尺寸以通过密度检查，
/// 实际仍按正常半径绘制小圆点（与 5/15 档滑杆的刻度观感一致）。
class DenseSliderTickMarkShape extends SliderTickMarkShape {
  /// 实际绘制的圆点半径（逻辑像素）
  final double radius;

  const DenseSliderTickMarkShape({this.radius = 1.4});

  @override
  Size getPreferredSize({
    required bool isEnabled,
    required SliderThemeData sliderTheme,
  }) {
    // 故意极小：让「间距 / 声明的刻度宽」通过密度检查（阈值 3.0px）
    return const Size(1.0, 1.0);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    required bool isEnabled,
  }) {
    // 颜色逻辑与 RoundSliderTickMarkShape 一致：拇指右侧用未播放色，
    // 左侧用已播放色（按文本方向区分）
    final double xOffset = center.dx - thumbCenter.dx;
    final (Color? begin, Color? end) = switch (textDirection) {
      TextDirection.ltr when xOffset > 0 => (
        sliderTheme.disabledInactiveTickMarkColor,
        sliderTheme.inactiveTickMarkColor,
      ),
      TextDirection.rtl when xOffset < 0 => (
        sliderTheme.disabledInactiveTickMarkColor,
        sliderTheme.inactiveTickMarkColor,
      ),
      TextDirection.ltr || TextDirection.rtl => (
        sliderTheme.disabledActiveTickMarkColor,
        sliderTheme.activeTickMarkColor,
      ),
    };
    final paint = Paint()
      ..color = ColorTween(begin: begin, end: end).evaluate(enableAnimation)!;
    if (radius > 0) {
      context.canvas.drawCircle(center, radius, paint);
    }
  }
}

/// 分组标题（如「外观」「播放」）
class SettingsGroupTitle extends StatelessWidget {
  final String title;

  const SettingsGroupTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// 圆角设置卡片容器（一组设置项）
class SettingsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final BorderRadius borderRadius;

  const SettingsCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      // 壁纸生效时半透明（露出壁纸），否则原底色（见 wallpaper_surface.dart）
      color: wallpaperAwareCardColor(context, scheme.surfaceContainerLow),
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// 相连的卡片分组：每个设置项独立成卡片，项间留缝，外侧大圆角、
/// 相接一侧小圆角，整体仍连成一组（替代卡片内的细分割线）。
class SettingsTileGroup extends StatelessWidget {
  final List<Widget> children;

  const SettingsTileGroup({super.key, required this.children});

  /// 外角 / 内角 / 项间缝隙（与 mpvrx 的 connected 分组一致）
  static const double _outerRadius = 28;
  static const double _innerRadius = 6;
  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final last = children.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: _gap),
          SettingsCard(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(i == 0 ? _outerRadius : _innerRadius),
              topRight: Radius.circular(i == 0 ? _outerRadius : _innerRadius),
              bottomLeft: Radius.circular(i == last ? _outerRadius : _innerRadius),
              bottomRight: Radius.circular(i == last ? _outerRadius : _innerRadius),
            ),
            child: children[i],
          ),
        ],
      ],
    );
  }
}

/// 左侧图标：优先 Material Symbols，未指定时回退到 Material Icons。
Widget _settingsIcon({
  required Color color,
  double size = 22,
  IconData? icon,
  MaterialSymbol? symbol,
}) {
  if (symbol != null) {
    return MaterialSymbolIcon(symbol, size: size, color: color);
  }
  return Icon(icon, size: size, color: color);
}

/// 设置项行：图标容器 + 标题 + 可选副标题 + 尾部（默认 chevron）
class SettingsTile extends StatelessWidget {
  final IconData? icon;
  final MaterialSymbol? symbol;
  final String title;
  final Widget? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingsTile({
    super.key,
    this.icon,
    this.symbol,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  }) : assert(icon != null || symbol != null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: _settingsIcon(
          icon: icon,
          symbol: symbol,
          color: scheme.onPrimaryContainer,
        ),
      ),
      title: Text(
        title,
        // 主标题字号大于副标题（ListTile 默认副标题 14），形成清晰视觉层级
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle,
      trailing: trailing ??
          MaterialSymbolIcon(
            MaterialSymbol.chevronRight,
            color: scheme.onSurfaceVariant,
          ),
    );
  }
}

/// 多选设置项行（复选框，可同时勾选多项；工作.md 阶段1 第 1 点顶部信息多选）
class SettingsCheckboxTile extends StatelessWidget {
  final IconData? icon;
  final MaterialSymbol? symbol;
  final String title;
  final Widget? subtitle;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  const SettingsCheckboxTile({
    super.key,
    this.icon,
    this.symbol,
    required this.title,
    required this.checked,
    this.subtitle,
    this.onChanged,
  }) : assert(icon != null || symbol != null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onChanged == null ? null : () => onChanged!(!checked),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: checked ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: _settingsIcon(
          icon: icon,
          symbol: symbol,
          color: checked ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle,
      trailing: Checkbox(
        value: checked,
        onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
      ),
    );
  }
}

/// 单选设置项行（trailing 显示选中勾）
class SettingsRadioTile extends StatelessWidget {
  final IconData? icon;
  final MaterialSymbol? symbol;
  final String title;
  final Widget? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  const SettingsRadioTile({
    super.key,
    this.icon,
    this.symbol,
    required this.title,
    required this.selected,
    this.subtitle,
    this.onTap,
  }) : assert(icon != null || symbol != null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: _settingsIcon(
          icon: icon,
          symbol: symbol,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      subtitle: subtitle,
      trailing: selected
          ? MaterialSymbolIcon(
              MaterialSymbol.checkCircle,
              color: scheme.primary,
            )
          : MaterialSymbolIcon(
              MaterialSymbol.radioButtonUnchecked,
              color: scheme.outlineVariant,
            ),
    );
  }
}

/// 设置页滑杆行（Kazumi 外观 + 右侧实时读数，改动实时生效）。
///
/// 原先只存在于字体设置页（`font_page.dart` 的私有 `_FontSlider`）；壁纸调整页
/// 需要同一套外观的 5 条滑杆，故提升到这里共用，避免同一观感在仓库里存两份。
class SettingsSliderRow extends StatelessWidget {
  final String label;

  /// 标题下的一行说明（可选）
  final String? subtitle;

  /// 右侧读数（如 `1.5x`、`12%`）；调用方负责格式化
  final String display;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  /// 拖动结束的回调（可选）；需要等松手后再持久化时用
  final ValueChanged<double>? onChangeEnd;

  const SettingsSliderRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.display,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                display,
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SliderTheme(
            data: kazumiSliderTheme(scheme),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ],
      ),
    );
  }
}

/// 开关设置项行（trailing 显示 Switch 开关）
class SettingsSwitchTile extends StatelessWidget {
  final IconData? icon;
  final MaterialSymbol? symbol;
  final String title;
  final Widget? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const SettingsSwitchTile({
    super.key,
    this.icon,
    this.symbol,
    required this.title,
    required this.value,
    this.subtitle,
    this.onChanged,
  }) : assert(icon != null || symbol != null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: value ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: _settingsIcon(
          icon: icon,
          symbol: symbol,
          color: value ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
