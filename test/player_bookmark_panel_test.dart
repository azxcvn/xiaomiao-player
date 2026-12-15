import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/chapter_info.dart';
import 'package:moumou/pages/player/views/player_bookmark_panel.dart';
import 'package:moumou/pages/player/views/player_play_pause_button.dart';
import 'package:moumou/pages/player/views/player_seek_bar.dart';
import 'package:moumou/services/bookmark_service.dart';
import 'package:moumou/services/chapter_tracker.dart';
import 'package:moumou/services/player_controls_settings.dart';
import 'package:moumou/widgets/marquee_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

class _FakeChapterSource implements ChapterSource {
  _FakeChapterSource(this.duration);

  @override
  final Duration duration;

  @override
  Future<List<ChapterInfo>> loadChapters() async => const [];

  @override
  Future<void> seek(Duration target) async {}
}

class _PanelEnv {
  _PanelEnv({
    int positionMs = 0,
    int durationMs = 600000,
    bool playing = false,
  }) {
    position.value = Duration(milliseconds: positionMs);
    duration.value = Duration(milliseconds: durationMs);
    this.playing.value = playing;
    tracker.setExternalChapters(const [], const []);
  }

  static const mediaKey = '/v.mp4';

  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> duration = ValueNotifier(Duration.zero);
  final ValueNotifier<bool> playing = ValueNotifier(false);
  late final ChapterTracker tracker =
      ChapterTracker(_FakeChapterSource(const Duration(minutes: 10)));
  final List<Duration> previews = [];
  final List<Duration> seeks = [];
  int toggles = 0;

  Future<void> pump(WidgetTester tester, {double? width}) async {
    final panel = PlayerBookmarkPanel(
      mediaKey: mediaKey,
      positionListenable: position,
      durationListenable: duration,
      playingListenable: playing,
      chapterTracker: tracker,
      onSeekPreview: (target) async => previews.add(target),
      onSeekEnd: (target) async {
        seeks.add(target);
        position.value = target;
      },
      onTogglePlay: () => toggles++,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: width == null
              ? panel
              : Center(
                  child: SizedBox(width: width, height: 600, child: panel),
                ),
        ),
      ),
    );
    await tester.pump();
  }

  void dispose() {
    tracker.dispose();
    position.dispose();
    duration.dispose();
    playing.dispose();
  }
}

void main() {
  final service = BookmarkService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PlayerControlsSettings.instance.reset();
    service.resetForTest();
  });

  testWidgets('空态添加：在当前时间加书签，列表立刻出现', (tester) async {
    final env = _PanelEnv(positionMs: 30000);
    addTearDown(env.dispose);
    await service.ensureLoaded();
    await env.pump(tester);

    expect(find.text('还没有书签'), findsOneWidget);
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    expect(service.bookmarksFor(_PanelEnv.mediaKey).single.timeMs, 30000);
    expect(find.text('书签位于 00:30'), findsOneWidget);
    expect(find.text('还没有书签'), findsNothing);
  });

  testWidgets('点击列表项：跳到书签且面板保持打开', (tester) async {
    final env = _PanelEnv(positionMs: 10000);
    addTearDown(env.dispose);
    await service.ensureLoaded();
    unawaited(service.add(_PanelEnv.mediaKey, const Duration(seconds: 90)));
    await tester.pump();
    await env.pump(tester);

    await tester.tap(find.text('书签位于 01:30'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(env.seeks, [const Duration(seconds: 90)]);
    expect(find.byType(PlayerBookmarkPanel), findsOneWidget);
    expect(env.toggles, 0);
  });

  testWidgets('拖动预览：暂停时实时送预览，播放时保持播放、不自动暂停', (
    tester,
  ) async {
    final env = _PanelEnv(playing: false);
    addTearDown(env.dispose);
    await env.pump(tester);

    await tester.drag(find.byType(PlayerSeekBar), const Offset(30, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(env.previews, isNotEmpty);
    expect(env.seeks, isNotEmpty);
    expect(env.toggles, 0);
    expect(env.playing.value, isFalse);

    env.previews.clear();
    env.seeks.clear();
    env.playing.value = true;
    await tester.pump();

    await tester.drag(find.byType(PlayerSeekBar), const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(env.previews, isEmpty);
    expect(env.seeks, isNotEmpty);
    expect(env.toggles, 0);
    expect(env.playing.value, isTrue);
  });

  testWidgets('底部播放/暂停按钮调用回调', (tester) async {
    final env = _PanelEnv();
    addTearDown(env.dispose);
    await env.pump(tester);

    await tester.tap(find.byType(PlayerPlayPauseButton));
    await tester.pump();
    expect(env.toggles, 1);
  });

  testWidgets('行菜单：重命名与删除', (tester) async {
    final env = _PanelEnv();
    addTearDown(env.dispose);
    await service.ensureLoaded();
    unawaited(service.add(_PanelEnv.mediaKey, const Duration(seconds: 90)));
    await tester.pump();
    await env.pump(tester);

    Finder menuButton() => find.byTooltip('更多');
    await tester.tap(menuButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('重命名'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    final dialogWidth = tester.getSize(find.byType(AlertDialog)).width;
    await tester.enterText(find.byType(TextField), '很长' * 80);
    await tester.pump();
    expect(tester.getSize(find.byType(AlertDialog)).width, dialogWidth);

    await tester.enterText(find.byType(TextField), '开场');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    await tester.pump();
    expect(find.text('开场'), findsOneWidget);
    expect(service.bookmarksFor(_PanelEnv.mediaKey).single.title, '开场');

    await tester.tap(menuButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    await tester.pump();
    expect(service.bookmarksFor(_PanelEnv.mediaKey), isEmpty);
    expect(find.text('还没有书签'), findsOneWidget);
  });

  testWidgets('窄面板 340 / 320dp：底栏不溢出', (tester) async {
    final env = _PanelEnv(positionMs: 123000, durationMs: 1421000);
    addTearDown(env.dispose);
    for (final width in [340.0, 320.0]) {
      await env.pump(tester, width: width);
      expect(tester.takeException(), isNull, reason: 'width=$width');
      expect(find.byTooltip('设置快进快退秒数'), findsOneWidget);
    }
  });

  testWidgets('步进按钮与步长选择：按当前步长前后跳转', (tester) async {
    final env = _PanelEnv(positionMs: 10000, durationMs: 600000);
    addTearDown(env.dispose);
    await env.pump(tester);

    await tester.tap(find.byTooltip('快退 3 秒'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(env.seeks, [const Duration(seconds: 7)]);

    await tester.tap(find.byTooltip('设置快进快退秒数'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 秒'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('快退 5 秒'), findsOneWidget);

    await tester.tap(find.byTooltip('快进 5 秒'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(env.seeks, [
      const Duration(seconds: 7),
      const Duration(seconds: 12),
    ]);
  });

  testWidgets('长书签标题在窄面板里走跑马灯', (tester) async {
    final env = _PanelEnv();
    addTearDown(env.dispose);
    await service.ensureLoaded();
    const longTitle =
        '这是一个非常非常非常非常非常非常非常非常长的书签名称，用来验证长标题不会被省略号截断而是循环滚动显示完整内容';
    unawaited(
      service.add(
        _PanelEnv.mediaKey,
        const Duration(seconds: 90),
        title: longTitle,
      ),
    );
    await tester.pump();
    await env.pump(tester, width: 340);
    await tester.pump();
    expect(find.byType(MarqueeText), findsOneWidget);
    expect(find.text(longTitle), findsNWidgets(2));
    // 停掉无限循环动画再结束用例
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
