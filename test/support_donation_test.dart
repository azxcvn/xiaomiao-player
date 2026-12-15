import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/pages/settings/about_page.dart';
import 'package:moumou/widgets/support_donation_dialog.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'l10n_test_helper.dart';

/// 关于页「请我喝咖啡」入口与收款码弹窗测试：
/// - 入口挂在「支持」组；
/// - 弹窗同时展示微信 / 支付宝两张二维码；
/// - 保存按钮走 SaverGallery，把原始资产字节写进相册；
/// - 360dp 窄屏不溢出。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'moumou',
      packageName: 'com.azxcvn.moumou',
      version: '1.3.6',
      buildNumber: '4',
      buildSignature: '',
      installerStore: null,
    );
  });

  Future<void> pumpAbout(
    WidgetTester tester, {
    Size size = const Size(360, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: const AboutPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: const Scaffold(body: SupportDonationDialog()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder assetImage(String path) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path,
  );

  testWidgets('关于页：支持组 + 请我喝咖啡，点开同时出现两张收款码', (tester) async {
    await pumpAbout(tester);

    expect(find.text('支持'), findsOneWidget);
    expect(find.text('如果您喜欢本应用，可以考虑支持其开发。'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('请我喝咖啡'), 200);
    await tester.tap(find.text('请我喝咖啡'));
    await tester.pumpAndSettle();

    expect(
      find.text('捐赠完全自愿，是否捐赠都不影响功能开发与 Bug 修复，捐赠者和普通用户一视同仁。'),
      findsOneWidget,
    );
    expect(find.text('防伪提示'), findsOneWidget);
    expect(
      find.text('支付时请核对头像与二维码中心一致、收款人姓名末位为「黔」；若不符，可能下载到了被二改的版本，请勿付款。'),
      findsOneWidget,
    );
    expect(find.text('保存后可在微信 / 支付宝「扫一扫」里从相册识别'), findsNothing);
    expect(find.text('微信'), findsOneWidget);
    expect(find.text('支付宝'), findsOneWidget);
    expect(assetImage('assets/support/wechat_pay_qr.png'), findsOneWidget);
    expect(assetImage('assets/support/alipay_pay_qr.png'), findsOneWidget);
    expect(find.text('保存'), findsNWidgets(2));
    expect(find.text('关闭'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('360dp 窄屏弹窗不溢出', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpDialog(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点保存：读取资产字节并保存到相册', (tester) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.fluttercandies/saver_gallery'),
      (call) async {
        calls.add(call);
        return <String, dynamic>{
          'isSuccess': true,
          'errorMessage': null,
          'savedUri': 'content://media/1',
        };
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.fluttercandies/saver_gallery'),
        null,
      );
    });

    await pumpDialog(tester);
    await tester.tap(find.text('保存').first);
    await tester.pumpAndSettle();

    expect(calls, hasLength(1));
    expect(calls.single.method, 'saveImageToGallery');
    final args = calls.single.arguments as Map;
    expect(args['albumPath'], '小喵Player');
    expect('${args['fileName']}', startsWith('moumou_wechat_pay_qr_'));
    final bytes = args['image'] as Uint8List;
    expect(bytes.length, greaterThan(0));
    // PNG 文件头：89 50 4E 47 0D 0A 1A 0A
    expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    expect(find.text('收款码已保存到相册'), findsOneWidget);
  });

  testWidgets('保存失败：提示带原因', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.fluttercandies/saver_gallery'),
      (call) async => <String, dynamic>{
        'isSuccess': false,
        'errorMessage': 'no permission',
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.fluttercandies/saver_gallery'),
        null,
      );
    });

    await pumpDialog(tester);
    await tester.tap(find.text('保存').last);
    await tester.pumpAndSettle();

    expect(find.text('保存失败：no permission'), findsOneWidget);
  });
}
