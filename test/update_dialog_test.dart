import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/update_info.dart';
import 'package:moumou/services/update/update_service.dart';
import 'package:moumou/services/update/update_settings.dart';
import 'package:moumou/widgets/update_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

/// 更新弹窗测试（工作.md：更新功能）：
/// 三按钮齐全、Markdown 无原生符号、忽略本版本落盘、立即更新弹子菜单与 Toast。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UpdateSettings.instance.resetForTest();
  });

  /// 空下载链接的 UpdateInfo（测试「待接入」Toast 回退分支）
  const emptyUpdate = UpdateInfo(version: '1.1.0', body: 'test');

  /// 打开更新弹窗（模拟从某个入口调用；info 默认用开发写死的新版本）
  ///
  /// [deviceAbi] / [onOpenUrl] 透传注入，避免真实平台通道（原生 ABI / url_launcher）。
  Future<void> pumpDialog(
    WidgetTester tester, {
    UpdateInfo? info,
    String? deviceAbi,
    Future<void> Function(Uri uri)? onOpenUrl,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showUpdateDialog(
                context,
                info: info ?? UpdateService.devUpdate,
                settings: UpdateSettings.instance,
                deviceAbi: deviceAbi,
                onOpenUrl: onOpenUrl,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250)); // 弹窗转场完成
  }

  /// 点「立即更新」并等分包弹窗完成转场
  Future<void> tapUpdate(WidgetTester tester) async {
    await tester.tap(find.byKey(UpdateDialog.updateButtonKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  /// 等一次弹窗转场
  Future<void> settleDialog(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('弹窗：标题 + 三按钮 + Markdown 无原生符号', (tester) async {
    await pumpDialog(tester);

    expect(find.text('发现新版本 1.1.0'), findsOneWidget);
    expect(find.byKey(UpdateDialog.ignoreButtonKey), findsOneWidget);
    expect(find.byKey(UpdateDialog.remindButtonKey), findsOneWidget);
    expect(find.byKey(UpdateDialog.updateButtonKey), findsOneWidget);
    expect(find.text('忽略'), findsOneWidget);
    expect(find.text('稍后提醒'), findsOneWidget);
    expect(find.text('立即更新'), findsOneWidget);

    // Markdown 已渲染：不应残留 ## / ** 等原生符号
    expect(find.textContaining('##', findRichText: true), findsNothing);
    expect(find.textContaining('**', findRichText: true), findsNothing);
  });

  testWidgets('忽略本版本：写入 ignoredVersion', (tester) async {
    await pumpDialog(tester);

    await tester.tap(find.byKey(UpdateDialog.ignoreButtonKey));
    await tester.pumpAndSettle();

    expect(UpdateSettings.instance.ignoredVersion, '1.1.0');
  });

  testWidgets('稍后提醒：不写入忽略版本', (tester) async {
    await pumpDialog(tester);

    await tester.tap(find.byKey(UpdateDialog.remindButtonKey));
    await tester.pumpAndSettle();

    expect(UpdateSettings.instance.ignoredVersion, '');
  });

  testWidgets('立即更新：弹下载方式子菜单，点主下载站 Toast 待接入', (tester) async {
    await pumpDialog(tester, info: emptyUpdate);

    await tester.tap(find.byKey(UpdateDialog.updateButtonKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // 子菜单出现，含主 / 备用下载站
    expect(find.text('选择下载方式'), findsOneWidget);
    expect(find.text('主下载站'), findsOneWidget);
    expect(find.text('备用下载站'), findsOneWidget);

    // 点主下载站（链接为空）→ Toast 待接入
    await tester.tap(find.text('主下载站'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('主下载站链接待接入'), findsOneWidget);
  });

  testWidgets('立即更新：点备用下载站 Toast 待接入', (tester) async {
    await pumpDialog(tester, info: emptyUpdate);

    await tester.tap(find.byKey(UpdateDialog.updateButtonKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('备用下载站'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('备用下载站链接待接入'), findsOneWidget);
  });

  // ── 分包直连下载（有 assets 时的新流程）──────────────────

  testWidgets('立即更新：有分包资产时弹三分包，本机 ABI 标推荐', (tester) async {
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
    );

    await tapUpdate(tester);

    expect(find.text('选择安装包'), findsOneWidget);
    expect(find.byKey(UpdateDialog.assetArm64Key), findsOneWidget);
    expect(find.byKey(UpdateDialog.assetArmv7Key), findsOneWidget);
    expect(find.byKey(UpdateDialog.assetX86Key), findsOneWidget);
    expect(find.text('推荐'), findsOneWidget);
    expect(find.textContaining('26.7 MB'), findsOneWidget);
  });

  testWidgets('选分包 → 默认镜像通道 → 打开浏览器（拼加速前缀）', (tester) async {
    final opened = <Uri>[];
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
      onOpenUrl: (uri) async => opened.add(uri),
    );

    await tapUpdate(tester);
    await tester.tap(find.byKey(UpdateDialog.assetArm64Key));
    await settleDialog(tester);

    // 通道弹窗默认选中镜像
    expect(find.byKey(UpdateDialog.channelMirrorKey), findsOneWidget);
    await tester.tap(find.byKey(UpdateDialog.channelConfirmKey));
    await settleDialog(tester);

    expect(opened, hasLength(1));
    expect(
      opened.single.toString(),
      '${UpdateSettings.defaultMirrorPrefix}'
      'https://github.com/azxcvn/xiaomiao-player/releases/download/'
      'v1.3.9/1.3.9-app-arm64-v8a-release.apk',
    );
  });

  testWidgets('选直连通道 → 原样打开 GitHub 直链', (tester) async {
    final opened = <Uri>[];
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
      onOpenUrl: (uri) async => opened.add(uri),
    );

    await tapUpdate(tester);
    await tester.tap(find.byKey(UpdateDialog.assetArm64Key));
    await settleDialog(tester);

    await tester.tap(find.byKey(UpdateDialog.channelDirectKey));
    await tester.pump();
    await tester.tap(find.byKey(UpdateDialog.channelConfirmKey));
    await settleDialog(tester);

    expect(
      opened.single.toString(),
      'https://github.com/azxcvn/xiaomiao-player/releases/download/'
      'v1.3.9/1.3.9-app-arm64-v8a-release.apk',
    );
  });

  testWidgets('自定义加速网址：{url} 模板 + 记住选择落盘', (tester) async {
    final opened = <Uri>[];
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
      onOpenUrl: (uri) async => opened.add(uri),
    );

    await tapUpdate(tester);
    await tester.tap(find.byKey(UpdateDialog.assetArm64Key));
    await settleDialog(tester);

    await tester.tap(find.byKey(UpdateDialog.channelCustomKey));
    await tester.pump();
    await tester.enterText(
      find.byType(TextField),
      'https://my.proxy/?q={url}',
    );
    await tester.pump();
    await tester.tap(find.byKey(UpdateDialog.channelRememberKey));
    await tester.pump();
    await tester.tap(find.byKey(UpdateDialog.channelConfirmKey));
    await settleDialog(tester);

    expect(
      opened.single.toString(),
      'https://my.proxy/?q=https://github.com/azxcvn/xiaomiao-player/'
      'releases/download/v1.3.9/1.3.9-app-arm64-v8a-release.apk',
    );
    expect(UpdateSettings.instance.mirrorPrefix, 'https://my.proxy/?q={url}');
    expect(UpdateSettings.instance.preferredChannel, 'custom');
  });

  testWidgets('记住通道后：点分包不再询问，直接开浏览器', (tester) async {
    await UpdateSettings.instance.setPreferredChannel(
      UpdateSettings.channelDirect,
    );
    final opened = <Uri>[];
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
      onOpenUrl: (uri) async => opened.add(uri),
    );

    await tapUpdate(tester);
    // 已记住通道：分包弹窗底部多出「下载方式设置」
    expect(find.byKey(UpdateDialog.channelSettingsKey), findsOneWidget);
    await tester.tap(find.byKey(UpdateDialog.assetArm64Key));
    await settleDialog(tester);

    expect(find.byKey(UpdateDialog.channelConfirmKey), findsNothing);
    expect(
      opened.single.toString(),
      'https://github.com/azxcvn/xiaomiao-player/releases/download/'
      'v1.3.9/1.3.9-app-arm64-v8a-release.apk',
    );
  });

  testWidgets('缺少某个分包：置灰显示「本版本未提供」，点了没反应', (tester) async {
    const onlyArm64 = UpdateInfo(
      version: '1.4.0',
      body: 'x',
      assets: [
        UpdateAsset(
          name: '1.4.0-app-arm64-v8a-release.apk',
          url: 'https://example.com/a.apk',
          size: 1024,
        ),
      ],
    );
    await pumpDialog(tester, info: onlyArm64, deviceAbi: 'arm64-v8a');
    await tapUpdate(tester);

    expect(find.text('本版本未提供'), findsNWidgets(2));
    await tester.tap(find.byKey(UpdateDialog.assetArmv7Key));
    await settleDialog(tester);

    // 仍是分包弹窗，没进通道弹窗
    expect(find.text('选择安装包'), findsOneWidget);
    expect(find.byKey(UpdateDialog.channelConfirmKey), findsNothing);
  });

  testWidgets('分包弹窗「其他下载方式」→ 回到主 / 备用下载站', (tester) async {
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
    );
    await tapUpdate(tester);

    await tester.tap(find.byKey(UpdateDialog.otherWaysKey));
    await settleDialog(tester);

    expect(find.text('主下载站'), findsOneWidget);
    expect(find.text('备用下载站'), findsOneWidget);
  });

  testWidgets('「下载方式设置」改完回到分包列表，不重新点立即更新', (tester) async {
    await UpdateSettings.instance.setPreferredChannel(
      UpdateSettings.channelDirect,
    );
    await pumpDialog(
      tester,
      info: UpdateService.devUpdate,
      deviceAbi: 'arm64-v8a',
      onOpenUrl: (uri) async {},
    );
    await tapUpdate(tester);

    await tester.tap(find.byKey(UpdateDialog.channelSettingsKey));
    await settleDialog(tester);
    expect(find.byKey(UpdateDialog.channelConfirmKey), findsOneWidget);

    // 改完确认 → 回到分包列表
    await tester.tap(find.byKey(UpdateDialog.channelConfirmKey));
    await settleDialog(tester);

    expect(find.text('选择安装包'), findsOneWidget);
    expect(find.text('推荐'), findsOneWidget);
  });

  // P3：不传 onTapLink 时 flutter_markdown_plus 只把链接渲染成高亮文本，点了没反应
  testWidgets('Markdown 正文里的链接可点：回调拿到解析后的 URI', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: UpdateDialog(
            info: const UpdateInfo(
              version: '1.1.0',
              // 整段只有链接一个 span：RichText 的中心必落在链接上
              body: '[release 说明](https://example.com/releases/1.1.0)',
            ),
            onOpenLink: (uri) async => opened.add(uri),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('release 说明', findRichText: true));
    await tester.pump();

    expect(opened, [Uri.parse('https://example.com/releases/1.1.0')]);
  });
}
