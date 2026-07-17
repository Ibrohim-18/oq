import 'dart:convert';

import 'package:english_brain/src/data/dictionary_api.dart';
import 'package:english_brain/src/data/progress_store.dart';
import 'package:english_brain/src/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('online dictionary parses and persists a translated word', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'freedictionaryapi.com');
      expect(request.url.queryParameters['translations'], 'true');
      return http.Response(
        jsonEncode({
          'word': 'beautiful',
          'entries': [
            {
              'partOfSpeech': 'adjective',
              'pronunciations': [
                {'type': 'ipa', 'text': '/beautiful/'},
              ],
              'senses': [
                {
                  'definition': 'Attractive to the eye.',
                  'examples': ['A beautiful place.'],
                  'translations': [
                    {
                      'language': {'code': 'ru'},
                      'word': 'красивый',
                    },
                  ],
                },
              ],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final word = await DictionaryApi(client: client).lookup('beautiful');

    expect(word, isNotNull);
    expect(word!.translation, 'красивый');
    expect(word.transcription, '/beautiful/');
    final progress = UserProgress.initial().copyWith(
      dictionaryWords: {word.id: word},
    );
    final restored = userProgressFromJson(userProgressToJson(progress));
    expect(restored.dictionaryWords[word.id]?.translation, 'красивый');
  });
}
