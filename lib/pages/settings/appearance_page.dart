import 'dart:io';

import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_color_picker_plus/flutter_color_picker_plus.dart';
import 'package:moumou/l10n/app_localizations.dart';
import 'package:moumou/l10n/label_maps.dart';
import 'package:moumou/pages/settings/font_page.dart';
import 'package:moumou/pages/settings/wallpaper_editor_page.dart';
import 'package:moumou/services/device_services.dart';
import 'package:moumou/services/wallpaper_settings.dart';
import 'package:moumou/theme/theme_controller.dart';
import 'package:moumou/utils/app_dialog.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';
import 'package:moumou/widgets/settings_search_anchor.dart';
import 'package:moumou/widgets/settings_ui.dart';

/// 外观设置子页：外观模式 / 主题色 / 调色板风格 / 字体 / 自定义壁纸
///
/// 主题色：纯代表色块 + 名称，固定行列网格；调色板风格：固定网格按钮。
/// 两者均无预览、无布局跳动（选中态用边框 + 角标，格子尺寸恒定）。
class AppearancePage extends StatelessWidget {
  final ThemeController controller;

  const AppearancePage({super.key, required this.controller});

  MaterialSymbol _modeIcon(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return MaterialSymbol.brightnessAuto;
      case AppThemeMode.light:
        return MaterialSymbol.lightMode;
      case AppThemeMode.dark:
        return MaterialSymbol.darkMode;
      case AppThemeMode.amoled:
        return MaterialSymbol.nightsStay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsGroupAppearance)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final l10n = AppLocalizations.of(context);
          // 底部安全区已由全局 SafeArea 处理
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // 外观模式
              SettingsGroupTitle(title: l10n.settingsAppearanceMode),
              SettingsTileGroup(
                children: [
                  for (final mode in AppThemeMode.values)
                    SettingsSearchAnchor(
                      id: 'appearance.mode',
                      child: SettingsRadioTile(
                        symbol: _modeIcon(mode),
                        title: appThemeModeLabel(l10n, mode),
                        selected: controller.mode == mode,
                        onTap: () => controller.setMode(mode),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              // 主题色：纯代表色块 + 名称（固定 4 列网格，卡片包裹）
              SettingsGroupTitle(title: l10n.settingsAppearanceThemeColor),
              SettingsSearchAnchor(
                id: 'appearance.theme_color',
                child: SettingsCard(
                  padding: const EdgeInsets.all(12),
                  child: _buildThemeColorSection(context, controller, l10n),
                ),
              ),
              const SizedBox(height: 20),
              // 调色板风格：标准型独占首行 + 其余 20 个 4×5（卡片包裹）
              SettingsGroupTitle(title: l10n.settingsAppearancePaletteVariant),
              SettingsSearchAnchor(
                id: 'appearance.palette',
                child: SettingsCard(
                  padding: const EdgeInsets.all(12),
                  child: _buildVariantSection(context, controller, l10n),
                ),
              ),
              const SizedBox(height: 20),
              // ── App 字体设置（工作.md 第 3 点：调色板风格下方）────
              SettingsGroupTitle(title: l10n.settingsFontGroupFont),
              SettingsCard(
                child: SettingsTile(
                  symbol: MaterialSymbol.typeSpecimen,
                  title: l10n.settingsFontTitle,
                  subtitle: Text(l10n.settingsAppearanceCustomFontDesc),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FontSettingsPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // ── 自定义壁纸 ──────────────────────────────
              SettingsGroupTitle(title: l10n.settingsAppearanceGroupWallpaper),
              const SettingsSearchAnchor(
                id: 'appearance.wallpaper',
                child: _WallpaperCard(),
              ),
            ],
            ),
          );
        },
      ),
    );
  }

  /// 主题色区：23 预设 + 动态色 = 24 格（4×6 初版方格子）+ 下方通栏「自定义」。
  Widget _buildThemeColorSection(
    BuildContext context,
    ThemeController controller,
    AppLocalizations l10n,
  ) {
    final presets = ThemeController.presetColors; // 23 个
    const totalCells = 24; // 23 预设 + 1 动态色

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            if (index < presets.length) {
              return _colorTile(
                presets[index],
                themeColorLabel(l10n, index),
                controller,
              );
            }
            // 第 24 格：动态色
            return _buildDynamicTile(context, controller, l10n);
          },
        ),
        const SizedBox(height: 12),
        // 自定义（通栏胶囊，唯一保持现状的一行）
        _buildCustomTile(context, controller, l10n),
      ],
    );
  }

  /// 单个预设色块（初版：方形格子、色块填满、圆角矩形、标签下方）
  Widget _colorTile(
    Color color,
    String label,
    ThemeController controller,
  ) {
    final selected = controller.seedColor == color;
    return _SelectionTile(
      label: label,
      selected: selected,
      onTap: () => controller.setSeedColor(color),
      pill: false,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// 「动态色」格子（第 24 格）：点击取壁纸主色；Android 12 以下 toast。
  Widget _buildDynamicTile(
    BuildContext context,
    ThemeController controller,
    AppLocalizations l10n,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return _SelectionTile(
      label: l10n.settingsAppearanceDynamicColor,
      selected: controller.usingDynamicColor,
      onTap: () => _applyDynamicColor(context, controller),
      pill: false,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              scheme.primary,
              scheme.tertiary,
              scheme.secondary,
              scheme.primary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const MaterialSymbolIcon(
          MaterialSymbol.autoAwesome,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  /// 「自定义」通栏块：显示已选自定义色（未设置显示➕），点击弹选色弹窗。
  /// 高度与下方调色板「标准型」通栏一致（aspect 7.2），胶囊样式。
  Widget _buildCustomTile(
    BuildContext context,
    ThemeController controller,
    AppLocalizations l10n,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final custom = controller.customColor;
    final selected =
        custom != null && controller.seedColor == custom && !controller.usingDynamicColor;
    return AspectRatio(
      aspectRatio: 7.2, // 通栏：与调色板标准型行等高
      child: GestureDetector(
        onTap: () => _pickCustomColor(context, controller),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.commonCustom,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  fontFamily:
                      Theme.of(context).textTheme.bodyMedium?.fontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 弹自定义选色弹窗（色相环 + SV 区 + hex 手输 + RGB/HSV/HSL 切换）。
  Future<void> _pickCustomColor(
    BuildContext context,
    ThemeController controller,
  ) async {
    final picked = await showAppDialog<Color>(
      context: context,
      builder: (ctx) => _CustomColorDialog(
        initialColor: controller.customColor ?? const Color(0xFF00A1D6),
      ),
    );
    if (picked != null) {
      await controller.setCustomColor(picked);
    }
  }

  /// 动态色：取系统壁纸主色作为 seed 立即生效。
  Future<void> _applyDynamicColor(
    BuildContext context,
    ThemeController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final sdk = await DeviceServices.getSdkInt();
    if (sdk > 0 && sdk < 31) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.settingsAppearanceSdkTooLow)),
          );
      }
      return;
    }
    final color = await DeviceServices.getWallpaperPrimaryColor();
    if (color == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.settingsAppearanceReadWallpaperFailed)),
          );
      }
      return;
    }
    await controller.setDynamicColor(Color(color));
  }

  /// 调色板风格区：标准型独占首行，其余 20 个 4×5（胶囊化）。
  Widget _buildVariantSection(
    BuildContext context,
    ThemeController controller,
    AppLocalizations l10n,
  ) {
    // 展示顺序来自 ThemeController.variantOrder（与 FlexSchemeVariant.values 不同）
    final entries = ThemeController.variantOrder;
    // 标准型 = tonalSpot 固定在首行；其余按列表顺序排
    final standard =
        entries.firstWhere((v) => v == FlexSchemeVariant.tonalSpot);
    final rest =
        entries.where((v) => v != FlexSchemeVariant.tonalSpot).toList();
    const perRow = 4;

    Widget variantTile(
      FlexSchemeVariant variant, {
      double aspectRatio = 1.8,
    }) {
      final selected = controller.variant == variant;
      final scheme = Theme.of(context).colorScheme;
      return AspectRatio(
        aspectRatio: aspectRatio,
        child: _SelectionTile(
          selected: selected,
          onTap: () => controller.setVariant(variant),
          pill: true,
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                fontFamily:
                    Theme.of(context).textTheme.bodyMedium?.fontFamily,
              ),
              child: Text(
                paletteVariantLabel(l10n, variant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // 首行：标准型独占（通栏，高度与其余行一致 = 4 格宽 ×1.8 反推 7.2）
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: variantTile(standard, aspectRatio: 7.2),
        ),
        // 其余 20 个：4×5
        for (var r = 0; r < 5; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (var c = 0; c < perRow; c++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: variantTile(rest[r * perRow + c]),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 网格中的单个可选项：内容区 + 可选名称 + 选中高亮。
///
/// 选中效果符合当前主题（primaryContainer 背景 + primary 描边 + 角标），
/// 切换选中态时背景/描边/文字颜色平滑过渡，角标弹性弹出，格子尺寸恒定。
class _SelectionTile extends StatelessWidget {
  final Widget child;
  final String? label;
  final bool selected;
  final VoidCallback onTap;

  /// true = 胶囊（pill）圆角；false = 默认 12 圆角矩形
  final bool pill;

  const _SelectionTile({
    required this.child,
    required this.selected,
    required this.onTap,
    this.label,
    this.pill = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(pill ? 999 : 12),
                    border: Border.all(
                      color: selected ? scheme.primary : scheme.outlineVariant,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: EdgeInsets.all(selected ? 3 : 4),
                    child: child,
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      builder: (context, value, _) {
                        return Opacity(
                          opacity: value.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: value,
                            child: Container(
                              padding: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.surfaceContainerLow,
                                  width: 1.5,
                                ),
                              ),
                              child: MaterialSymbolIcon(
                                MaterialSymbol.check,
                                size: 10,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 5),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: 12,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              ),
              child: Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 自定义主题色弹窗：方块 SV 调色板 + 侧面色相条 + 当前预览 + hex 手输框 +
/// RGB/HSV/HSL 值切换胶囊（自绘数值，不用 ColorPickerLabel 避免 Dropdown 坑）。
/// 确定返回所选 [Color]，取消返回 null。
class _CustomColorDialog extends StatefulWidget {
  final Color initialColor;

  const _CustomColorDialog({required this.initialColor});

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late Color _color = widget.initialColor;
  late HSVColor _hsv = HSVColor.fromColor(widget.initialColor);
  _ValueKind _valueKind = _ValueKind.rgb;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsAppearanceCustomColorTitle),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 方块 SV 调色板（纯饱和度/亮度，无色相）+ 下方横向色相滑条
              SizedBox(
                width: 280,
                height: 180,
                child: ColorPickerArea(
                  _hsv,
                  (c) => setState(() {
                    _hsv = c;
                    _color = c.toColor();
                  }),
                  PaletteType.hsv,
                ),
              ),
              const SizedBox(height: 8),
              // 横向色相滑条（需固定高度，ColorPickerSlider 内部是 CustomMultiChildLayout）
              SizedBox(
                height: 48,
                child: ColorPickerSlider(
                  TrackType.hue,
                  _hsv,
                  (c) => setState(() {
                    _hsv = c;
                    _color = c.toColor();
                  }),
                ),
              ),
              const SizedBox(height: 16),
              // 当前颜色预览 + hex 手输
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ColorPickerInput(
                      _color,
                      (c) => setState(() {
                        _color = c;
                        _hsv = HSVColor.fromColor(c);
                      }),
                      enableAlpha: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // RGB / HSV / HSL 值切换胶囊（三个等宽均分）
              Row(
                children: [
                  for (final k in _ValueKind.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SizedBox(
                          width: double.infinity,
                          child: ChoiceChip(
                            label: SizedBox(
                              width: double.infinity,
                              child: Text(
                                k.name.toUpperCase(),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            selected: _valueKind == k,
                            onSelected: (_) =>
                                setState(() => _valueKind = k),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              color: _valueKind == k
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            selectedColor: scheme.primaryContainer,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              // 数值文本：胶囊背景包裹 + 居中，宽度撑满整行（与上方三按钮总长一致）
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _valueText(),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_color),
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }

  /// 按当前选中类型生成可读数值文本（RGB 整数 / HSV 度·百分比 / HSL）
  String _valueText() {
    final c = _color;
    switch (_valueKind) {
      case _ValueKind.rgb:
        final r = (c.r * 255).round();
        final g = (c.g * 255).round();
        final b = (c.b * 255).round();
        return 'R $r  G $g  B $b';
      case _ValueKind.hsv:
        final h = _hsv.hue.round();
        final s = (_hsv.saturation * 100).round();
        final v = (_hsv.value * 100).round();
        return 'H $h°  S $s%  V $v%';
      case _ValueKind.hsl:
        final hsl = HSLColor.fromColor(c);
        final h = hsl.hue.round();
        final s = (hsl.saturation * 100).round();
        final l = (hsl.lightness * 100).round();
        return 'H $h°  S $s%  L $l%';
    }
  }
}

enum _ValueKind { rgb, hsv, hsl }

/// 自定义壁纸卡片：缩略图 + 选择/替换、调整、清除。
///
/// 流程（对齐参考实现 mpvRx）：选图 → **直接进调整页** → 点「保存壁纸」才生效；
/// 无壁纸时只显示「选择壁纸」，有壁纸时显示「替换壁纸 / 调整 / 清除」。
/// 「清除」同时删掉应用目录里的壁纸文件并复位全部参数（原图不受影响）。
class _WallpaperCard extends StatelessWidget {
  const _WallpaperCard();

  Future<void> _pick(BuildContext context) async {
    // 系统选择器（Android 13+ 的 Photo Picker 带缩略图网格；没有该模块的 ROM /
    // 模拟器会依次退到 SAF、ACTION_GET_CONTENT）；原生已把选中的图拷进应用导入
    // 目录并返回真实路径
    String? picked;
    try {
      picked = await DeviceServices.pickWallpaperImage();
    } on PlatformException {
      // 这台设备没有任何可用的系统图片选择器：明确提示，别让用户以为点了没反应
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.settingsAppearanceNoImagePicker),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    if (picked == null || !context.mounted) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WallpaperEditorPage(sourcePath: picked)),
    );
    // 导入目录里那张临时文件已无用（保存时 Dart 侧已把它搬进壁纸目录）：清掉，
    // 免得在应用私有目录里留一份；没保存也要清（用户重新选一次会覆盖）
    try {
      final temp = File(picked);
      if (temp.existsSync()) await temp.delete();
    } catch (_) {
      // 删不掉不影响功能（下次选择前原生也会清空导入目录）
    }
  }

  Future<void> _adjust(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const WallpaperEditorPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = WallpaperSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final l10n = AppLocalizations.of(context);
        final path = settings.path;
        final hasWallpaper = settings.active;
        return SettingsTileGroup(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _thumbnail(scheme, path),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.settingsAppearanceWallpaperTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasWallpaper
                                  ? l10n.settingsAppearanceWallpaperActiveDesc
                                  : l10n.settingsAppearanceWallpaperPickDesc,
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => _pick(context),
                          child: Text(
                            hasWallpaper
                                ? l10n.settingsAppearanceReplaceWallpaper
                                : l10n.settingsAppearanceChooseWallpaper,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (hasWallpaper) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _adjust(context),
                          child: Text(l10n.settingsAppearanceAdjustWallpaper),
                        ),
                        const SizedBox(width: 4),
                        TextButton(
                          onPressed: settings.clear,
                          child: Text(l10n.commonClear),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsAppearanceCardOpacity,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasWallpaper
                        ? l10n.settingsAppearanceCardOpacityDesc(
                            (settings.cardOpacity * 100).round(),
                          )
                        : l10n.settingsAppearanceCardOpacityInactive,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  SliderTheme(
                    data: kazumiSliderTheme(scheme),
                    child: Slider(
                      value: settings.cardOpacity,
                      min: WallpaperSettings.minCardOpacity,
                      max: WallpaperSettings.maxCardOpacity,
                      divisions: WallpaperSettings.cardOpacityDivisions,
                      onChanged: hasWallpaper
                          ? (v) => settings.setCardOpacity(v)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// 缩略预览（图片为空或文件丢失时退回图标，绝不抛异常）
  Widget _thumbnail(ColorScheme scheme, String? path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 56,
        height: 56,
        child: path == null || path.isEmpty
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: MaterialSymbolIcon(
                  MaterialSymbol.wallpaper,
                  color: scheme.onSurfaceVariant,
                ),
              )
            : Image(
                image: ResizeImage(
                  FileImage(File(path)),
                  width: 128,
                  allowUpscaling: false,
                ),
                fit: BoxFit.cover,
                errorBuilder: (context, _, _) => ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: MaterialSymbolIcon(
                    MaterialSymbol.brokenImage,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    );
  }
}
