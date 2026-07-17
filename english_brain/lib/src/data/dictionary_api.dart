import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/models.dart';

class DictionaryApi {
  DictionaryApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<String>> suggestions(String query) async {
    final clean = query.trim();
    if (clean.length < 2) return const [];
    final uri = Uri.https('api.datamuse.com', '/sug', {'s': clean, 'max': '6'});
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw const DictionaryApiException();
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map((item) => item['word']?.toString() ?? '')
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
  }

  Future<Word?> lookup(String query) async {
    final clean = query.trim().toLowerCase();
    if (clean.length < 2) return null;
    final uri = Uri.parse(
      'https://freedictionaryapi.com/api/v1/entries/en/'
      '${Uri.encodeComponent(clean)}',
    ).replace(queryParameters: {'translations': 'true'});
    final response = await _client.get(uri);
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw const DictionaryApiException();
    }
    return parseWord(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Word? parseWord(Map<String, dynamic> data) {
    final wordText = data['word']?.toString().trim() ?? '';
    final entries = (data['entries'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    if (wordText.isEmpty || entries.isEmpty) return null;

    final entry = entries.firstWhere(
      (item) => (item['senses'] as List<dynamic>? ?? const []).isNotEmpty,
      orElse: () => entries.first,
    );
    final senses = (entry['senses'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    if (senses.isEmpty) return null;
    final sense = senses.first;
    final definition = sense['definition']?.toString().trim() ?? '';
    final translations = (sense['translations'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>();
    final russian = translations
        .where((item) {
          final language = item['language'];
          return language is Map<String, dynamic> && language['code'] == 'ru';
        })
        .map((item) => item['word']?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .firstOrNull;
    final examples = (sense['examples'] as List<dynamic>? ?? const [])
        .map((item) => item.toString().trim())
        .where((value) => value.isNotEmpty);
    final pronunciations =
        (entry['pronunciations'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>();
    final ipa = pronunciations
        .where((item) => item['type'] == 'ipa')
        .map((item) => item['text']?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .firstOrNull;
    final partOfSpeech = entry['partOfSpeech']?.toString().trim() ?? 'Word';

    return Word(
      id: 'dictionary_${_safeId(wordText)}',
      word: wordText,
      translation: russian ?? definition,
      pronunciation: ipa ?? wordText,
      transcription: ipa ?? '',
      level: 'Dictionary',
      topic: _capitalize(partOfSpeech),
      example: examples.firstOrNull ?? definition,
      exampleTranslation: definition,
    );
  }

  String _safeId(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  String _capitalize(String value) {
    if (value.isEmpty) return 'Word';
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

class DictionaryApiException implements Exception {
  const DictionaryApiException();
}
