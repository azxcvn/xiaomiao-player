import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moumou/models/material_symbol.dart';

export 'package:moumou/models/material_symbol.dart' show MaterialSymbol;

/// Material Symbols（Rounded、Filled）图标。
///
/// 尺寸与着色对齐 Flutter 的 [Icon]：`size` / `color` 不传时从 [IconTheme] 取。
/// 内部用 [Align] 按自身尺寸居中，避免在 40×40 之类的紧约束容器里被
/// [SvgPicture] 拉伸到容器大小（[Icon] 只放大盒子，字形仍按字号绘制）。
class MaterialSymbolIcon extends StatelessWidget {
  final MaterialSymbol symbol;
  final double? size;
  final Color? color;

  const MaterialSymbolIcon(this.symbol, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? 24;
    final resolvedColor =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: SvgPicture.asset(
        symbol.assetPath,
        width: resolvedSize,
        height: resolvedSize,
        colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      ),
    );
  }
}
