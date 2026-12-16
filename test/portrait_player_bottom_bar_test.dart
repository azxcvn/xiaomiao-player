import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/player_action.dart';
import 'package:moumou/pages/player/player_metrics.dart';
import 'package:moumou/pages/player/views/player_play_pause_button.dart';
import 'package:moumou/pages/player/views/player_seek_bar.dart';
import 'package:moumou/pages/player/views/player_seek_bar_painter.dart';
import 'package:moumou/pages/player/views/portrait_player_bottom_bar.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

import 'l10n_test_helper.dart';

/// 竖屏播放页底栏布局回归测试（v3 更新 + 弹幕第 5 点 + B4/P1-6 对齐基准）：
/// - 时间文本位于「下一集」按钮右侧、同一行（v3 用户反馈：改回此款式）；
/// - 「下一集」图标左缘、进度条轨道开端、章节名左缘三者同为
///   [kPlayerTrackLeftInset]（B4/P1-6：与横屏底栏同一基准，原先竖屏用
///   组件默认 40/20，两页对齐基准不同）；
/// - PlayerSeekBar 为自定义绘制进度条（无 Material Slider，用户反馈
///   「进度条难拖」修复）：右缘留 rightInset（横竖屏共用同一进度条组件）；
/// - 右侧按钮簇顺序（从左到右）：超分辨率 → 列表 → 倍速 → 选择屏幕
///   （即从右到左：选择屏幕 → 倍速 → 列表 → 超分辨率，工作.md 第 18 点）；
/// - 弹幕开关/设置按钮在**进度条上方**靠右（与章节名同一行，无章节时
///   独占该行），顺序：开关 → 设置（工作.md 弹幕第 5 点）。
void main() {
  Finder symbolIcon(MaterialSymbol symbol) => find.byWidgetPredicate(
        (widget) => widget is MaterialSymbolIcon && widget.symbol == symbol,
      );

  Widget buildBar({
    String? chapterName,
    bool danmakuOn = true,
    PlayerBottomLeftAction bottomLeftAction =
        PlayerBottomLeftAction.nextEpisode,
    bool playing = false,
    VoidCallback? onTogglePlay,
  }) {
    return MaterialApp(
      locale: kTestLocaleZh,
      localizationsDelegates: kTestLocalizationDelegates,
      supportedLocales: kTestSupportedLocales,
      home: Scaffold(
        body: PortraitPlayerBottomBar(
          valueMs: 1000,
          maxMs: 10000,
          onSeekChanged: (_) {},
          onSeekEnd: (_) {},
          hasNext: true,
          onNext: () {},
          timeText: '00:01 / 00:10',
          onTimeTap: () {},
          onSpeedTap: () {},
          showSpeedButtonBackground: false,
          superResolutionLabel: '超分辨率',
          onSuperResolutionTap: () {},
          onScreenSwitchTap: () {},
          showScreenSwitchBackground: false,
          onPlaylistTap: () {},
          currentChapterName: chapterName,
          onChapterTap: chapterName == null ? null : () {},
          danmakuOn: danmakuOn,
          onDanmakuToggle: () {},
          onDanmakuSettingsTap: () {},
          bottomLeftAction: bottomLeftAction,
          playing: playing,
          onTogglePlay: onTogglePlay,
        ),
      ),
    );
  }

  testWidgets('时间在下一集右侧同一行，下一集图标/轨道/章节名对齐同一 x', (tester) async {
    await tester.pumpWidget(buildBar());
    expect(tester.takeException(), isNull);

    // 时间文本在「下一集」右侧、同一行（v3 布局）
    final nextRect = tester.getRect(find.byTooltip('下一集'));
    final timeRect = tester.getRect(find.text('00:01 / 00:10'));
    expect(timeRect.left > nextRect.right, isTrue);
    expect((timeRect.center.dy - nextRect.center.dy).abs() < 1, isTrue);
    // 下一集按钮行内边距 → 图标左缘落在统一轨道基准 x（B4/P1-6）。
    // 图标盒被 SizedBox(38×40) 撑满，图标本体 26 号居中绘制 →
    // 图标左缘 = 盒左缘 + (盒宽 - 图标尺寸) / 2
    expect(nextRect.left, kPlayerNextRowLeftPadding);
    final iconRect = tester.getRect(symbolIcon(MaterialSymbol.skipNext));
    final iconSize =
        tester.widget<MaterialSymbolIcon>(symbolIcon(MaterialSymbol.skipNext)).size!;
    expect(
      iconRect.left + (iconRect.width - iconSize) / 2,
      kPlayerTrackLeftInset,
    );
    // 进度条为自定义绘制（无 Material Slider）：轨道左缘精确落在
    // kPlayerTrackLeftInset、右缘留 rightInset（横竖屏共用同一组件）。
    // 轨道不再是一个 Container，几何在 painter 里，直接断言它的入参。
    final seekRect = tester.getRect(find.byType(PlayerSeekBar));
    final painter = tester
        .widget<CustomPaint>(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is PlayerSeekBarPainter,
          ),
        )
        .painter! as PlayerSeekBarPainter;
    expect(painter.trackLeft, kPlayerTrackLeftInset);
    expect(PlayerSeekBar.rightInset, kPlayerTrackLeftInset);
    expect(
      seekRect.width - painter.trackLeft - painter.trackWidth,
      PlayerSeekBar.rightInset,
    );
  });

  testWidgets('章节名左缘同样对齐轨道基准 x（B4/P1-6 三处同 x）', (tester) async {
    await tester.pumpWidget(buildBar(chapterName: '第 1 章'));
    expect(tester.takeException(), isNull);
    final seekRect = tester.getRect(find.byType(PlayerSeekBar));
    final chapterRect = tester.getRect(find.text('第 1 章'));
    expect(chapterRect.left - seekRect.left, kPlayerTrackLeftInset);
  });

  testWidgets('右侧按钮簇顺序：超分辨率→列表→倍速→选择屏幕（左到右）', (tester) async {
    await tester.pumpWidget(buildBar());
    expect(tester.takeException(), isNull);

    final srDx = tester.getTopLeft(find.text('超分辨率')).dx;
    final listDx = tester.getTopLeft(symbolIcon(MaterialSymbol.playlistPlay)).dx;
    final speedDx = tester.getTopLeft(symbolIcon(MaterialSymbol.speed)).dx;
    final switchDx =
        tester.getTopLeft(symbolIcon(MaterialSymbol.screenRotation)).dx;

    expect(srDx < listDx, isTrue);
    expect(listDx < speedDx, isTrue);
    expect(speedDx < switchDx, isTrue);
    // 全部在同一行（垂直居中于同一 Row，比较中心 y）
    final srCenter = tester.getRect(find.text('超分辨率')).center.dy;
    final switchCenter =
        tester.getRect(symbolIcon(MaterialSymbol.screenRotation)).center.dy;
    expect((srCenter - switchCenter).abs() < 1, isTrue);
  });

  testWidgets('弹幕按钮在进度条上方右下角（顺序：开关 → 设置）', (tester) async {
    await tester.pumpWidget(buildBar());
    expect(tester.takeException(), isNull);

    final toggleRect = tester.getRect(find.byTooltip('关闭弹幕'));
    final settingRect = tester.getRect(find.byTooltip('弹幕设置'));
    final seekRect = tester.getRect(find.byType(PlayerSeekBar));

    // 顺序：开关 → 设置（左到右）
    expect(settingRect.left > toggleRect.right, isTrue);
    // 位于进度条上方
    expect(toggleRect.bottom <= seekRect.top + 1, isTrue);
    expect(settingRect.bottom <= seekRect.top + 1, isTrue);
    // 靠右：两个按钮都在屏幕右半区（右下角）
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(toggleRect.left > screenWidth / 2, isTrue);
    expect(settingRect.right > screenWidth / 2, isTrue);
  });

  testWidgets('有章节名时弹幕按钮与章节名同一行（章节名靠左）', (tester) async {
    await tester.pumpWidget(buildBar(chapterName: '第一章 序幕'));
    expect(tester.takeException(), isNull);

    final chapterRect = tester.getRect(find.text('第一章 序幕'));
    final toggleRect = tester.getRect(find.byTooltip('关闭弹幕'));
    final seekRect = tester.getRect(find.byType(PlayerSeekBar));

    // 章节名在左、弹幕按钮在右，同一行
    expect(chapterRect.right < toggleRect.left, isTrue);
    expect((chapterRect.center.dy - toggleRect.center.dy).abs() < 15, isTrue);
    // 两者都在进度条上方
    expect(toggleRect.bottom <= seekRect.top + 1, isTrue);
    expect(chapterRect.bottom <= seekRect.top + 1, isTrue);
  });

  testWidgets('弹幕开关随 danmakuOn 切换图标与提示', (tester) async {
    await tester.pumpWidget(buildBar(danmakuOn: true));
    expect(find.byTooltip('关闭弹幕'), findsOneWidget);
    expect(find.byTooltip('打开弹幕'), findsNothing);

    await tester.pumpWidget(buildBar(danmakuOn: false));
    expect(find.byTooltip('打开弹幕'), findsOneWidget);
    expect(find.byTooltip('关闭弹幕'), findsNothing);
  });

  testWidgets('窄屏（360dp）下底栏不溢出（v3 RenderFlex 溢出修复）', (tester) async {
    // 模拟窄屏竖屏（如 1080×2400 @3x → 360×800 dp）
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildBar());
    // 若操作行仍溢出，Flutter 测试会通过 FlutterError.reportError 报 overflow，
    // takeException 会捕获（RenderFlex overflow 在测试中按异常上报）
    expect(tester.takeException(), isNull);
    // 时间文本仍在（Flexible + ellipsis 不丢组件）
    expect(find.text('00:01 / 00:10'), findsOneWidget);
  });

  testWidgets('左下角可切换为播放/暂停：图标、提示与点击行为', (tester) async {
    var toggled = 0;
    var next = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: PortraitPlayerBottomBar(
            valueMs: 1000,
            maxMs: 10000,
            onSeekChanged: (_) {},
            onSeekEnd: (_) {},
            hasNext: true,
            onNext: () => next++,
            timeText: '00:01 / 00:10',
            onTimeTap: () {},
            onSpeedTap: () {},
            showSpeedButtonBackground: false,
            superResolutionLabel: '超分辨率',
            onSuperResolutionTap: () {},
            onScreenSwitchTap: () {},
            showScreenSwitchBackground: false,
            onPlaylistTap: () {},
            danmakuOn: true,
            onDanmakuToggle: () {},
            onDanmakuSettingsTap: () {},
            bottomLeftAction: PlayerBottomLeftAction.playPause,
            playing: true,
            onTogglePlay: () => toggled++,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PlayerPlayPauseButton), findsOneWidget);
    expect(find.byTooltip('暂停'), findsOneWidget);
    expect(find.byTooltip('下一集'), findsNothing);
    await tester.tap(find.byType(PlayerPlayPauseButton));
    await tester.pump();
    expect(toggled, 1);
    expect(next, 0);

    await tester.pumpWidget(buildBar(
      bottomLeftAction: PlayerBottomLeftAction.playPause,
      playing: false,
      onTogglePlay: () {},
    ));
    expect(find.byTooltip('播放'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
