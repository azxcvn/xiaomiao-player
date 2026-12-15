import 'dart:io';

import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/theme/app_theme.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

void main() {
  test('每个 MaterialSymbol 都有对应的 SVG 资源', () {
    for (final symbol in MaterialSymbol.values) {
      expect(
        File(symbol.assetPath).existsSync(),
        isTrue,
        reason: symbol.assetPath,
      );
    }
  });

  testWidgets('紧约束容器里图标仍按指定尺寸绘制（不被撑满父容器）', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: MaterialSymbolIcon(MaterialSymbol.palette, size: 22),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.getSize(find.byType(SvgPicture)), const Size(22, 22));
  });

  testWidgets('主题接管 AppBar 返回按钮：使用 Material Symbols arrow_back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(Colors.blue, FlexSchemeVariant.tonalSpot),
        home: const Scaffold(body: Text('root')),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('sub')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is MaterialSymbolIcon &&
            widget.symbol == MaterialSymbol.arrowBack,
      ),
      findsOneWidget,
    );
  });
}
