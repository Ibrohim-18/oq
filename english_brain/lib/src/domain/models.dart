enum WordStatus {
  newWord('new', 'New'),
  learning('learning', 'Learning'),
  weak('weak', 'Weak'),
  review('review', 'Review'),
  strong('strong', 'Strong'),
  mastered('mastered', 'Mastered');

  const WordStatus(this.id, this.label);

  final String id;
  final String label;

  static WordStatus fromId(String id) {
    return WordStatus.values.firstWhere(
      (status) => status.id == id,
      orElse: () => WordStatus.newWord,
    );
  }
}

enum LearningMode {
  light('light', 'Light', 5),
  standard('standard', 'Standard', 10),
  fast('fast', 'Fast', 20),
  intensive('intensive', 'Intensive', 30);

  const LearningMode(this.id, this.label, this.wordsPerDay);

  final String id;
  final String label;
  final int wordsPerDay;

  static LearningMode fromId(String id) {
    return LearningMode.values.firstWhere(
      (mode) => mode.id == id,
      orElse: () => LearningMode.standard,
    );
  }
}

class Word {
  const Word({
    required this.id,
    required this.word,
    required this.translation,
    required this.pronunciation,
    required this.transcription,
    required this.level,
    required this.topic,
    required this.example,
    this.examplePronunciation = '',
    required this.exampleTranslation,
  });

  final String id;
  final String word;
  final String translation;
  final String pronunciation;
  final String transcription;
  final String level;
  final String topic;
  final String example;
  final String examplePronunciation;
  final String exampleTranslation;
}

class WordPack {
  const WordPack({
    required this.id,
    required this.title,
    required this.topic,
    required this.wordIds,
    required this.unlockAfterLessons,
  });

  final String id;
  final String title;
  final String topic;
  final List<String> wordIds;
  final int unlockAfterLessons;
}

class DailyPlan {
  const DailyPlan({
    required this.newWords,
    required this.reviewWords,
    required this.quickTests,
    required this.isComplete,
  });

  final List<Word> newWords;
  final List<Word> reviewWords;
  final int quickTests;
  final bool isComplete;
}

class UserProgress {
  const UserProgress({
    required this.isOnboarded,
    required this.name,
    required this.nativeLanguage,
    required this.level,
    required this.goal,
    required this.learningMode,
    required this.isDarkMode,
    required this.wordStatuses,
    required this.favoriteWordIds,
    required this.savedForLaterWordIds,
    required this.dictionaryWords,
    required this.completedLessonDates,
    required this.dailyWordIdsByDate,
    required this.lastStudyDate,
    required this.streak,
    required this.points,
  });

  factory UserProgress.initial() {
    return const UserProgress(
      isOnboarded: false,
      name: 'Ibrohim',
      nativeLanguage: 'Russian',
      level: 'A1',
      goal: 'Daily conversation',
      learningMode: LearningMode.standard,
      isDarkMode: true,
      wordStatuses: {},
      favoriteWordIds: {},
      savedForLaterWordIds: {},
      dictionaryWords: {},
      completedLessonDates: {},
      dailyWordIdsByDate: {},
      lastStudyDate: null,
      streak: 0,
      points: 0,
    );
  }

  final bool isOnboarded;
  final String name;
  final String nativeLanguage;
  final String level;
  final String goal;
  final LearningMode learningMode;
  final bool isDarkMode;
  final Map<String, WordStatus> wordStatuses;
  final Set<String> favoriteWordIds;
  final Set<String> savedForLaterWordIds;
  final Map<String, Word> dictionaryWords;
  final Set<String> completedLessonDates;
  final Map<String, List<String>> dailyWordIdsByDate;
  final String? lastStudyDate;
  final int streak;
  final int points;

  UserProgress copyWith({
    bool? isOnboarded,
    String? name,
    String? nativeLanguage,
    String? level,
    String? goal,
    LearningMode? learningMode,
    bool? isDarkMode,
    Map<String, WordStatus>? wordStatuses,
    Set<String>? favoriteWordIds,
    Set<String>? savedForLaterWordIds,
    Map<String, Word>? dictionaryWords,
    Set<String>? completedLessonDates,
    Map<String, List<String>>? dailyWordIdsByDate,
    String? lastStudyDate,
    int? streak,
    int? points,
  }) {
    return UserProgress(
      isOnboarded: isOnboarded ?? this.isOnboarded,
      name: name ?? this.name,
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      level: level ?? this.level,
      goal: goal ?? this.goal,
      learningMode: learningMode ?? this.learningMode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      wordStatuses: wordStatuses ?? this.wordStatuses,
      favoriteWordIds: favoriteWordIds ?? this.favoriteWordIds,
      savedForLaterWordIds: savedForLaterWordIds ?? this.savedForLaterWordIds,
      dictionaryWords: dictionaryWords ?? this.dictionaryWords,
      completedLessonDates: completedLessonDates ?? this.completedLessonDates,
      dailyWordIdsByDate: dailyWordIdsByDate ?? this.dailyWordIdsByDate,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      streak: streak ?? this.streak,
      points: points ?? this.points,
    );
  }
}
