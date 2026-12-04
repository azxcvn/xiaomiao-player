import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/widgets/pin_field.dart';

import 'l10n_test_helper.dart';

/// 密码输入框：只收数字、收满 4 位回调一次、输错后换 key 可以重来
void main() {
  Future<void> pumpField(
    WidgetTester tester, {
    required ValueChanged<String> onCompleted,
    String pin = '',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: Center(
            child: PinField(onCompleted: onCompleted),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('收满 4 位才回调一次', (tester) async {
    final fired = <String>[];
    await pumpField(tester, onCompleted: fired.add);

    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();
    expect(fired, isEmpty);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(fired, ['1234']);

    // 继续输入不该重复回调
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(fired, ['1234']);
  });

  testWidgets('非数字被过滤掉', (tester) async {
    final fired = <String>[];
    await pumpField(tester, onCompleted: fired.add);

    await tester.enterText(find.byType(TextField), '1a2b');
    await tester.pump();
    expect(fired, isEmpty);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '12',
    );
  });
}
