import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/player_action.dart';
import 'package:moumou/pages/player/views/player_center_cluster.dart';
import 'package:moumou/pages/player/views/player_play_pause_button.dart';
import 'package:moumou/widgets/material_symbol_icon.dart';

import 'l10n_test_helper.dart';

/// 中央控制簇：默认快退/快进、可换上一集/下一集、可隐藏左右键，
/// 中间播放/暂停始终固定且居中。
void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      locale: kTestLocaleZh,
      localizationsDelegates: kTestLocalizationDelegates,
      supportedLocales: kTestSupportedLocales,
      home: Scaffold(body: Center(child: child)),
    );
  }

  Finder symbol(MaterialSymbol s) => find.byWidgetPredicate(
        (widget) => widget is MaterialSymbolIcon && widget.symbol == s,
      );

  Widget cluster({
    PlayerCenterLeftAction leftAction = PlayerCenterLeftAction.seekBackward,
    PlayerCenterRightAction rightAction = PlayerCenterRightAction.seekForward,
    bool hasPrevious = false,
    bool hasNext = false,
    VoidCallback? onPreviousEpisode,
    VoidCallback? onNextEpisode,
    VoidCallback? onTogglePlay,
  }) {
    return PlayerCenterCluster(
      seekSeconds: 10,
      playing: false,
      onSeekBackward: () {},
      onSeekForward: () {},
      onTogglePlay: onTogglePlay ?? () {},
      leftAction: leftAction,
      rightAction: rightAction,
      hasPrevious: hasPrevious,
      hasNext: hasNext,
      onPreviousEpisode: onPreviousEpisode,
      onNextEpisode: onNextEpisode,
    );
  }

  testWidgets('默认：快退 / 播放暂停 / 快进', (tester) async {
    await tester.pumpWidget(wrap(cluster()));
    expect(tester.takeException(), isNull);
    expect(symbol(MaterialSymbol.fastRewind), findsOneWidget);
    expect(symbol(MaterialSymbol.fastForward), findsOneWidget);
    expect(find.byType(PlayerPlayPauseButton), findsOneWidget);
    expect(find.byTooltip('快退 10 秒'), findsOneWidget);
    expect(find.byTooltip('快进 10 秒'), findsOneWidget);
  });

  testWidgets('左右可换成上一集/下一集，按是否可用启用', (tester) async {
    var previous = 0;
    var next = 0;
    Widget build({required bool hasPrevious, required bool hasNext}) {
      return wrap(cluster(
        leftAction: PlayerCenterLeftAction.previousEpisode,
        rightAction: PlayerCenterRightAction.nextEpisode,
        hasPrevious: hasPrevious,
        hasNext: hasNext,
        onPreviousEpisode: () => previous++,
        onNextEpisode: () => next++,
      ));
    }

    await tester.pumpWidget(build(hasPrevious: false, hasNext: true));
    expect(tester.takeException(), isNull);
    expect(symbol(MaterialSymbol.skipPrevious), findsOneWidget);
    expect(symbol(MaterialSymbol.skipNext), findsOneWidget);
    expect(symbol(MaterialSymbol.fastRewind), findsNothing);
    expect(symbol(MaterialSymbol.fastForward), findsNothing);
    expect(find.byTooltip('上一集'), findsOneWidget);
    expect(find.byTooltip('下一集'), findsOneWidget);

    // 没有上一集：点了不触发；有下一集：点一下下一集
    await tester.tap(find.byTooltip('上一集'));
    await tester.pump();
    expect(previous, 0);
    await tester.tap(find.byTooltip('下一集'));
    await tester.pump();
    expect(next, 1);

    // 切到有上一集、没有下一集
    await tester.pumpWidget(build(hasPrevious: true, hasNext: false));
    await tester.tap(find.byTooltip('上一集'));
    await tester.pump();
    expect(previous, 1);
    await tester.tap(find.byTooltip('下一集'));
    await tester.pump();
    expect(next, 1);
  });

  testWidgets('隐藏左右键：播放键仍在正中且可点击', (tester) async {
    var toggled = 0;
    await tester.pumpWidget(wrap(cluster(
      leftAction: PlayerCenterLeftAction.hidden,
      rightAction: PlayerCenterRightAction.hidden,
      onTogglePlay: () => toggled++,
    )));
    expect(tester.takeException(), isNull);
    expect(symbol(MaterialSymbol.fastRewind), findsNothing);
    expect(symbol(MaterialSymbol.fastForward), findsNothing);
    expect(find.byTooltip('快退 10 秒'), findsNothing);
    expect(find.byTooltip('快进 10 秒'), findsNothing);

    final clusterCenter = tester.getCenter(find.byType(PlayerCenterCluster));
    final playCenter = tester.getCenter(find.byType(PlayerPlayPauseButton));
    expect((clusterCenter.dx - playCenter.dx).abs(), lessThan(0.01));
    await tester.tap(find.byType(PlayerPlayPauseButton));
    await tester.pump();
    expect(toggled, 1);

    // 只隐藏一侧：另一侧保持原位，播放键不跑偏
    await tester.pumpWidget(wrap(cluster(
      leftAction: PlayerCenterLeftAction.hidden,
      rightAction: PlayerCenterRightAction.seekForward,
    )));
    expect(tester.takeException(), isNull);
    final c2 = tester.getCenter(find.byType(PlayerCenterCluster));
    final p2 = tester.getCenter(find.byType(PlayerPlayPauseButton));
    expect((c2.dx - p2.dx).abs(), lessThan(0.01));
  });
}
