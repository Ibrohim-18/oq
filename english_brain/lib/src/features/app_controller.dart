import 'package:flutter/foundation.dart';

import '../data/progress_store.dart';
import '../data/seed_data.dart';
import '../domain/models.dart';

enum PackState { completed, inProgress, available, locked }

class EnglishBrainController extends ChangeNotifier {
  static const int estimatedEnglishVocabulary = 350000;

  EnglishBrainController({required this.store, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      wordById = {for (final word in words) word.id: word};

  final ProgressStore store;
  final DateTime Function() _clock;
  final Map<String, Word> wordById;
  UserProgress progress = UserProgress.initial();

  DateTime get now => _clock();

  Future<void> load() async {
    progress = await store.load();
    wordById.addAll(progress.dictionaryWords);
    await _ensureTodayWords();
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String nativeLanguage,
    required String level,
    required String goal,
    required LearningMode mode,
  }) async {
    progress = progress.copyWith(
      isOnboarded: true,
      nativeLanguage: nativeLanguage,
      level: level,
      goal: goal,
      learningMode: mode,
    );
    await _ensureTodayWords();
    await _save();
  }

  DailyPlan get todayPlan {
    final assignedIds = progress.dailyWordIdsByDate[todayKey] ?? const [];
    final assignedWords = assignedIds
        .map((id) => wordById[id])
        .whereType<Word>()
        .where((word) => statusFor(word.id) == WordStatus.newWord)
        .toList(growable: false);
    final reviewWords = words
        .where((word) {
          final status = statusFor(word.id);
          return status == WordStatus.review ||
              status == WordStatus.weak ||
              status == WordStatus.learning;
        })
        .take(20)
        .toList(growable: false);

    return DailyPlan(
      newWords: assignedWords,
      reviewWords: reviewWords,
      quickTests: 1,
      isComplete: progress.completedLessonDates.contains(todayKey),
    );
  }

  List<Word> get dictionaryWords => [
    ...words,
    ...progress.dictionaryWords.values,
  ];

  List<Word> get savedForLaterWords {
    return wordById.values
        .where((word) => progress.savedForLaterWordIds.contains(word.id))
        .toList(growable: false);
  }

  List<Word> searchDictionary(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) {
      return dictionaryWords;
    }
    return dictionaryWords
        .where(
          (word) =>
              word.word.toLowerCase().contains(clean) ||
              word.translation.toLowerCase().contains(clean) ||
              word.topic.toLowerCase().contains(clean),
        )
        .toList(growable: false);
  }

  int get completedLessons => progress.completedLessonDates.length;

  int get learnedCount => progress.wordStatuses.values
      .where((status) => status != WordStatus.newWord)
      .length;

  List<Word> get learnedWords {
    return wordById.values
        .where((word) => statusFor(word.id) != WordStatus.newWord)
        .toList(growable: false);
  }

  int get strongCount => progress.wordStatuses.values
      .where(
        (status) =>
            status == WordStatus.strong || status == WordStatus.mastered,
      )
      .length;

  int get weakCount => progress.wordStatuses.values
      .where((status) => status == WordStatus.weak)
      .length;

  int get reviewCount => todayPlan.reviewWords.length;

  double get brainPercent {
    return (learnedCount / estimatedEnglishVocabulary * 100).clamp(0, 100);
  }

  String get brainPercentLabel {
    if (brainPercent == 0) return '0%';
    if (brainPercent < 0.01) return '${brainPercent.toStringAsFixed(3)}%';
    if (brainPercent < 1) return '${brainPercent.toStringAsFixed(2)}%';
    if (brainPercent < 10) return '${brainPercent.toStringAsFixed(1)}%';
    return '${brainPercent.round()}%';
  }

  WordStatus statusFor(String wordId) {
    return progress.wordStatuses[wordId] ?? WordStatus.newWord;
  }

  PackState stateForPack(WordPack pack) {
    if (!isPackUnlocked(pack)) {
      return PackState.locked;
    }
    final statuses = pack.wordIds.map(statusFor).toList();
    if (statuses.every((status) => status != WordStatus.newWord)) {
      return PackState.completed;
    }
    if (statuses.any((status) => status != WordStatus.newWord)) {
      return PackState.inProgress;
    }
    return PackState.available;
  }

  bool isPackUnlocked(WordPack pack) {
    if (completedLessons >= pack.unlockAfterLessons) {
      return true;
    }
    if (pack.unlockAfterLessons != completedLessons + 1) {
      return false;
    }
    final lastStudyDay = DateTime.tryParse(progress.lastStudyDate ?? '');
    if (lastStudyDay == null) {
      return false;
    }
    final automaticUnlock = DateTime(
      lastStudyDay.year,
      lastStudyDay.month,
      lastStudyDay.day + 1,
    );
    return !now.isBefore(automaticUnlock);
  }

  Future<void> markWord(String wordId, WordAction action) async {
    final current = statusFor(wordId);
    final statuses = Map<String, WordStatus>.from(progress.wordStatuses);
    statuses[wordId] = switch (action) {
      WordAction.know =>
        current == WordStatus.strong ? WordStatus.mastered : WordStatus.strong,
      WordAction.learn => WordStatus.learning,
      WordAction.repeatLater =>
        current == WordStatus.review ? WordStatus.weak : WordStatus.review,
    };

    progress = progress.copyWith(
      wordStatuses: statuses,
      points: progress.points + action.points,
    );
    await _maybeCompleteToday();
    await _save();
  }

  Future<void> toggleFavorite(String wordId) async {
    final ids = Set<String>.from(progress.favoriteWordIds);
    ids.contains(wordId) ? ids.remove(wordId) : ids.add(wordId);
    progress = progress.copyWith(favoriteWordIds: ids);
    await _save();
  }

  Future<void> saveForLater(String wordId) async {
    final ids = Set<String>.from(progress.savedForLaterWordIds);
    ids.contains(wordId) ? ids.remove(wordId) : ids.add(wordId);
    progress = progress.copyWith(savedForLaterWordIds: ids);
    await _save();
  }

  Future<void> cacheDictionaryWord(Word word) async {
    wordById[word.id] = word;
    final cached = Map<String, Word>.from(progress.dictionaryWords)
      ..[word.id] = word;
    progress = progress.copyWith(dictionaryWords: cached);
    await _save();
  }

  Future<void> setDarkMode(bool value) async {
    progress = progress.copyWith(isDarkMode: value);
    await _save();
  }

  String get todayKey => _dateKey(now);

  Future<void> refreshForCurrentDay() async {
    final created = await _ensureTodayWords();
    if (created) {
      notifyListeners();
    }
  }

  Future<bool> _ensureTodayWords() async {
    final existingIds = progress.dailyWordIdsByDate[todayKey] ?? const [];
    final targetCount = progress.learningMode.wordsPerDay;
    if (existingIds.length >= targetCount) {
      return false;
    }
    final existingSet = existingIds.toSet();
    final additionalIds = packs
        .where(isPackUnlocked)
        .expand((pack) => pack.wordIds)
        .where(
          (id) =>
              !existingSet.contains(id) && statusFor(id) == WordStatus.newWord,
        )
        .take(targetCount - existingIds.length)
        .toList(growable: false);

    if (additionalIds.isEmpty &&
        progress.dailyWordIdsByDate.containsKey(todayKey)) {
      return false;
    }

    final assignments = Map<String, List<String>>.from(
      progress.dailyWordIdsByDate,
    );
    assignments[todayKey] = [...existingIds, ...additionalIds];
    progress = progress.copyWith(dailyWordIdsByDate: assignments);
    await store.save(progress);
    return true;
  }

  Future<void> _maybeCompleteToday() async {
    final assignedIds = progress.dailyWordIdsByDate[todayKey] ?? const [];
    if (assignedIds.isEmpty) {
      return;
    }
    final allTouched = assignedIds.every(
      (id) => statusFor(id) != WordStatus.newWord,
    );
    if (!allTouched || progress.completedLessonDates.contains(todayKey)) {
      return;
    }

    final completedDates = Set<String>.from(progress.completedLessonDates)
      ..add(todayKey);
    final streak = _nextStreak(progress.lastStudyDate, now, progress.streak);
    progress = progress.copyWith(
      completedLessonDates: completedDates,
      lastStudyDate: todayKey,
      streak: streak,
      points: progress.points + 25,
    );
  }

  int _nextStreak(String? lastStudyDate, DateTime date, int current) {
    if (lastStudyDate == null) {
      return 1;
    }
    final last = DateTime.tryParse(lastStudyDate);
    if (last == null) {
      return 1;
    }
    final today = DateTime(date.year, date.month, date.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastDay = DateTime(last.year, last.month, last.day);
    if (lastDay == today) {
      return current;
    }
    if (lastDay == yesterday) {
      return current + 1;
    }
    return 1;
  }

  Future<void> _save() async {
    await store.save(progress);
    notifyListeners();
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

enum WordAction {
  know(10),
  learn(6),
  repeatLater(4);

  const WordAction(this.points);

  final int points;
}
