import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/pages/player/views/player_right_actions.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

import 'l10n_test_helper.dart';

void main() {
  Finder symbolIcon(MaterialSymbol symbol) => find.byWidgetPredicate(
        (widget) => widget is MaterialSymbolIcon && widget.symbol == symbol,
      );

  testWidgets('锁定按钮固定使用上锁图标，点击后不会闪成其它图标', (tester) async {
    var locked = false;
    var lockTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Center(
              child: PlayerRightActions(
                locked: locked,
                onScreenshot: () {},
                onToggleLock: () {
                  lockTaps++;
                  setState(() => locked = !locked);
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(symbolIcon(MaterialSymbol.photoCamera), findsOneWidget);
    expect(symbolIcon(MaterialSymbol.lock), findsOneWidget);
    expect(symbolIcon(MaterialSymbol.lockOpen), findsNothing);
    expect(find.byTooltip('锁定'), findsOneWidget);

    await tester.tap(symbolIcon(MaterialSymbol.lock));
    await tester.pump();

    expect(lockTaps, 1);
    expect(symbolIcon(MaterialSymbol.lock), findsOneWidget);
    expect(symbolIcon(MaterialSymbol.lockOpen), findsNothing);
  });
}
