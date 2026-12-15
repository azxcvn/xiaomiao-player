import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/chapter_info.dart';
import 'package:moumou/pages/player/views/player_chapter_panel.dart';
import 'package:moumou/services/chapter_tracker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_helper.dart';

class _FakeChapterSource implements ChapterSource {
  _FakeChapterSource(this._chapters, this.duration);

  final List<ChapterInfo> _chapters;
  @override
  final Duration duration;
  final List<Duration> seeks = [];

  @override
  Future<List<ChapterInfo>> loadChapters() async => _chapters;

  @override
  Future<void> seek(Duration target) async => seeks.add(target);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('章节面板：点击章节跳转后保持打开', (tester) async {
    const chapters = [
      ChapterInfo(title: '第一话', startSeconds: 0),
      ChapterInfo(title: '第二话', startSeconds: 300),
    ];
    final source = _FakeChapterSource(chapters, const Duration(minutes: 20));
    final tracker = ChapterTracker(source);
    addTearDown(tracker.dispose);
    tracker.setExternalChapters(chapters, const []);

    await tester.pumpWidget(
      MaterialApp(
        locale: kTestLocaleZh,
        localizationsDelegates: kTestLocalizationDelegates,
        supportedLocales: kTestSupportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        body: PlayerChapterPanel(
                          tracker: tracker,
                          onSelect: (chapter) =>
                              tracker.seekToChapter(chapter),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerChapterPanel), findsOneWidget);

    await tester.tap(find.text('第二话'));
    await tester.pumpAndSettle();
    expect(source.seeks, [const Duration(seconds: 300)]);
    expect(
      find.byType(PlayerChapterPanel),
      findsOneWidget,
      reason: '点击章节只跳转，不关闭面板',
    );
  });
}
