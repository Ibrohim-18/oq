import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';

abstract class ProgressStore {
  Future<UserProgress> load();
  Future<void> save(UserProgress progress);
}

class SharedPreferencesProgressStore implements ProgressStore {
  static const key = 'english_brain_progress_v1';

  @override
  Future<UserProgress> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) {
      return UserProgress.initial();
    }
    return userProgressFromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(userProgressToJson(progress)));
  }
}

class MemoryProgressStore implements ProgressStore {
  UserProgress value;

  MemoryProgressStore([UserProgress? initial])
    : value = initial ?? UserProgress.initial();

  @override
  Future<UserProgress> load() async => value;

  @override
  Future<void> save(UserProgress progress) async {
    value = progress;
  }
}

Map<String, dynamic> userProgressToJson(UserProgress progress) {
  return {
    'isOnboarded': progress.isOnboarded,
    'name': progress.name,
    'nativeLanguage': progress.nativeLanguage,
    'level': progress.level,
    'goal': progress.goal,
    'learningMode': progress.learningMode.id,
    'isDarkMode': progress.isDarkMode,
    'wordStatuses': progress.wordStatuses.map(
      (key, value) => MapEntry(key, value.id),
    ),
    'favoriteWordIds': progress.favoriteWordIds.toList(),
    'savedForLaterWordIds': progress.savedForLaterWordIds.toList(),
    'dictionaryWords': progress.dictionaryWords.map(
      (key, value) => MapEntry(key, wordToJson(value)),
    ),
    'completedLessonDates': progress.completedLessonDates.toList(),
    'dailyWordIdsByDate': progress.dailyWordIdsByDate,
    'lastStudyDate': progress.lastStudyDate,
    'streak': progress.streak,
    'points': progress.points,
  };
}

UserProgress userProgressFromJson(Map<String, dynamic> json) {
  final statuses = <String, WordStatus>{};
  final rawStatuses = json['wordStatuses'] as Map<String, dynamic>? ?? {};
  for (final entry in rawStatuses.entries) {
    statuses[entry.key] = WordStatus.fromId(entry.value.toString());
  }

  Set<String> stringSet(String key) {
    final values = json[key] as List<dynamic>? ?? const [];
    return values.map((value) => value.toString()).toSet();
  }

  return UserProgress.initial().copyWith(
    isOnboarded: json['isOnboarded'] as bool? ?? false,
    name: json['name'] as String? ?? 'Ibrohim',
    nativeLanguage: json['nativeLanguage'] as String? ?? 'Russian',
    level: json['level'] as String? ?? 'A1',
    goal: json['goal'] as String? ?? 'Daily conversation',
    learningMode: LearningMode.fromId(json['learningMode'] as String? ?? ''),
    isDarkMode: json['isDarkMode'] as bool? ?? true,
    wordStatuses: statuses,
    favoriteWordIds: stringSet('favoriteWordIds'),
    savedForLaterWordIds: stringSet('savedForLaterWordIds'),
    dictionaryWords: dictionaryWordsFromJson(json['dictionaryWords']),
    completedLessonDates: stringSet('completedLessonDates'),
    dailyWordIdsByDate: dailyWords(json['dailyWordIdsByDate']),
    lastStudyDate: json['lastStudyDate'] as String?,
    streak: json['streak'] as int? ?? 0,
    points: json['points'] as int? ?? 0,
  );
}

Map<String, dynamic> wordToJson(Word word) {
  return {
    'id': word.id,
    'word': word.word,
    'translation': word.translation,
    'pronunciation': word.pronunciation,
    'transcription': word.transcription,
    'level': word.level,
    'topic': word.topic,
    'example': word.example,
    'examplePronunciation': word.examplePronunciation,
    'exampleTranslation': word.exampleTranslation,
  };
}

Map<String, Word> dictionaryWordsFromJson(Object? raw) {
  if (raw is! Map<String, dynamic>) return {};
  final result = <String, Word>{};
  for (final entry in raw.entries) {
    final value = entry.value;
    if (value is! Map<String, dynamic>) continue;
    final id = value['id']?.toString() ?? entry.key;
    final word = value['word']?.toString() ?? '';
    if (id.isEmpty || word.isEmpty) continue;
    result[id] = Word(
      id: id,
      word: word,
      translation: value['translation']?.toString() ?? '',
      pronunciation: value['pronunciation']?.toString() ?? '',
      transcription: value['transcription']?.toString() ?? '',
      level: value['level']?.toString() ?? 'Dictionary',
      topic: value['topic']?.toString() ?? 'Word',
      example: value['example']?.toString() ?? '',
      examplePronunciation: value['examplePronunciation']?.toString() ?? '',
      exampleTranslation: value['exampleTranslation']?.toString() ?? '',
    );
  }
  return result;
}

Map<String, List<String>> dailyWords(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return {};
  }
  return raw.map((key, value) {
    final list = value is List<dynamic> ? value : const <dynamic>[];
    return MapEntry(key, list.map((item) => item.toString()).toList());
  });
}
