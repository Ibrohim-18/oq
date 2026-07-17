import 'package:english_brain/src/app.dart';
import 'package:english_brain/src/data/progress_store.dart';
import 'package:english_brain/src/data/seed_data.dart';
import 'package:english_brain/src/domain/models.dart';
import 'package:english_brain/src/features/app_controller.dart';
import 'package:english_brain/src/widgets/word_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapNav(WidgetTester tester, String label) async {
  var finder = find.byKey(Key('nav_$label'));
  if (finder.evaluate().isEmpty) {
    await tester.tap(find.byKey(const Key('nav_More')));
    await tester.pumpAndSettle();
    finder = find.byKey(Key('nav_$label'));
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  if (label == 'Dictionary') {
    await tester.pump(const Duration(milliseconds: 900));
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('onboarding saves the selected daily mode', (tester) async {
    final store = MemoryProgressStore();

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('mode_light')));
    await tester.tap(find.byKey(const Key('mode_light')));
    await tester.ensureVisible(find.byKey(const Key('start_onboarding')));
    await tester.tap(find.byKey(const Key('start_onboarding')));
    await tester.pumpAndSettle();

    expect(store.value.isOnboarded, isTrue);
    expect(store.value.learningMode, LearningMode.light);
    expect(find.text("TODAY'S PLAN"), findsOneWidget);
  });

  testWidgets('home shows the generated daily plan', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        learningMode: LearningMode.standard,
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('English Brain'), findsWidgets);
    expect(find.text("TODAY'S PLAN"), findsOneWidget);
    expect(find.text('new words'), findsOneWidget);
    expect(store.value.dailyWordIdsByDate.values.single.length, 10);
  });

  testWidgets('finishing the daily lesson unlocks the next pack', (
    tester,
  ) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        learningMode: LearningMode.light,
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Packs');
    expect(find.text('Food Pack'), findsOneWidget);
    expect(find.text('Finish today'), findsWidgets);

    await tapNav(tester, 'Words');
    for (final wordId in store.value.dailyWordIdsByDate.values.single) {
      await tester.ensureVisible(find.byKey(Key('know_$wordId')));
      await tester.tap(find.byKey(Key('know_$wordId')));
      await tester.pumpAndSettle();
    }

    expect(store.value.completedLessonDates.length, 1);

    await tapNav(tester, 'Packs');
    expect(find.text('10 words ready in Food'), findsOneWidget);
  });

  test('countdown expiry automatically opens the next pack', () async {
    var now = DateTime(2026, 6, 27, 23, 59, 59);
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        completedLessonDates: {'2026-06-25', '2026-06-26', '2026-06-27'},
        lastStudyDate: '2026-06-27',
      ),
    );
    final controller = EnglishBrainController(store: store, clock: () => now);
    await controller.load();
    final workPack = packs.firstWhere((pack) => pack.id == 'work');

    expect(controller.stateForPack(workPack), PackState.locked);

    now = DateTime(2026, 6, 28);
    await controller.refreshForCurrentDay();

    expect(controller.stateForPack(workPack), PackState.available);
  });

  test('new daily words appear after midnight without restarting', () async {
    var now = DateTime(2026, 6, 27, 23, 59);
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        learningMode: LearningMode.light,
      ),
    );
    final controller = EnglishBrainController(store: store, clock: () => now);

    await controller.load();
    expect(store.value.dailyWordIdsByDate.keys, contains('2026-06-27'));

    now = DateTime(2026, 6, 28);
    await controller.refreshForCurrentDay();

    expect(store.value.dailyWordIdsByDate.keys, contains('2026-06-28'));
  });

  test(
    'existing short daily plan is filled to the selected daily mode',
    () async {
      final learnedBeforeWork = <String, WordStatus>{
        for (final id in packs.take(4).expand((pack) => pack.wordIds))
          id: WordStatus.strong,
      };
      final store = MemoryProgressStore(
        UserProgress.initial().copyWith(
          isOnboarded: true,
          learningMode: LearningMode.standard,
          completedLessonDates: {
            '2026-06-25',
            '2026-06-26',
            '2026-06-27',
            '2026-06-28',
          },
          wordStatuses: learnedBeforeWork,
          dailyWordIdsByDate: {
            '2026-06-29': ['work_001', 'work_002'],
          },
        ),
      );
      final controller = EnglishBrainController(
        store: store,
        clock: () => DateTime(2026, 6, 29, 10),
      );

      await controller.load();

      expect(store.value.dailyWordIdsByDate['2026-06-29'], hasLength(10));
      expect(
        store.value.dailyWordIdsByDate['2026-06-29'],
        contains('work_010'),
      );
    },
  );

  testWidgets('available pack opens and its words are actionable', (
    tester,
  ) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        completedLessonDates: {'2026-06-27'},
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();
    await tapNav(tester, 'Packs');

    await tester.ensureVisible(find.byKey(const Key('pack_food')));
    await tester.tap(find.byKey(const Key('pack_food')));
    await tester.pumpAndSettle();

    expect(find.text('0 of 10 words studied'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('compact_learn_food_001')));
    await tester.tap(find.byKey(const Key('compact_learn_food_001')));
    await tester.pumpAndSettle();

    expect(store.value.wordStatuses['food_001'], WordStatus.learning);
  });

  testWidgets('word action buttons update word status', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        learningMode: LearningMode.light,
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Words');

    final wordId = store.value.dailyWordIdsByDate.values.single.first;
    await tester.tap(find.byKey(Key('repeat_$wordId')));
    await tester.pumpAndSettle();

    expect(store.value.wordStatuses[wordId], WordStatus.review);
    expect(find.byKey(Key('repeat_$wordId')), findsNothing);
  });

  testWidgets('known words disappear from today words', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        learningMode: LearningMode.light,
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Words');

    final wordId = store.value.dailyWordIdsByDate.values.single.first;
    final initialCount = find
        .byType(WordCard, skipOffstage: false)
        .evaluate()
        .length;

    await tester.ensureVisible(find.byKey(Key('know_$wordId')));
    await tester.tap(find.byKey(Key('know_$wordId')));
    await tester.pumpAndSettle();

    expect(store.value.wordStatuses[wordId], WordStatus.strong);
    expect(find.byKey(Key('know_$wordId')), findsNothing);
    expect(
      find.byType(WordCard, skipOffstage: false).evaluate().length,
      initialCount - 1,
    );
  });

  testWidgets('dark glass mode is default and can be toggled', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(isOnboarded: true),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    expect(store.value.isDarkMode, isTrue);

    await tapNav(tester, 'Profile');

    final switchFinder = find.byKey(const Key('dark_mode_switch'));
    await tester.ensureVisible(switchFinder);
    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(store.value.isDarkMode, isFalse);
  });

  testWidgets('dictionary compact actions save words', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        wordStatuses: {'basic_001': WordStatus.strong},
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Dictionary');

    await tester.ensureVisible(
      find.byKey(const Key('compact_favorite_basic_001')),
    );
    await tester.tap(find.byKey(const Key('compact_favorite_basic_001')));
    await tester.pump(const Duration(milliseconds: 100));

    expect(store.value.favoriteWordIds, contains('basic_001'));
  });

  testWidgets('dictionary compact actions toggle favorite and later', (
    tester,
  ) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        wordStatuses: {'basic_001': WordStatus.strong},
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Dictionary');

    final favorite = find.byKey(const Key('compact_favorite_basic_001'));
    final later = find.byKey(const Key('compact_later_basic_001'));

    await tester.ensureVisible(favorite);
    await tester.tap(favorite);
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.value.favoriteWordIds, contains('basic_001'));

    await tester.ensureVisible(favorite);
    await tester.tap(favorite);
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.value.favoriteWordIds, isNot(contains('basic_001')));

    await tester.ensureVisible(later);
    await tester.tap(later);
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.value.savedForLaterWordIds, contains('basic_001'));

    await tester.ensureVisible(later);
    await tester.tap(later);
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.value.savedForLaterWordIds, isNot(contains('basic_001')));
  });

  testWidgets('word globe rotates one learned card every minute', (
    tester,
  ) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        wordStatuses: {
          'basic_001': WordStatus.strong,
          'basic_002': WordStatus.strong,
        },
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();
    await tapNav(tester, 'Dictionary');

    expect(find.byType(WordCard), findsOneWidget);
    expect(find.text('I eat an apple every day.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));

    expect(find.text('I eat an apple every day.'), findsOneWidget);
    expect(
      tester.widget<WordCard>(find.byType(WordCard)).progress,
      closeTo(0.5, 0.02),
    );

    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(WordCard), findsOneWidget);
    expect(find.text('This book is new.'), findsOneWidget);
  });

  testWidgets('review compact actions update weak words', (tester) async {
    final store = MemoryProgressStore(
      UserProgress.initial().copyWith(
        isOnboarded: true,
        wordStatuses: {'basic_001': WordStatus.review},
      ),
    );

    await tester.pumpWidget(EnglishBrainApp(store: store));
    await tester.pumpAndSettle();

    await tapNav(tester, 'Review');

    await tester.ensureVisible(find.byKey(const Key('compact_know_basic_001')));
    await tester.tap(find.byKey(const Key('compact_know_basic_001')));
    await tester.pumpAndSettle();

    expect(store.value.wordStatuses['basic_001'], WordStatus.strong);
  });
}
