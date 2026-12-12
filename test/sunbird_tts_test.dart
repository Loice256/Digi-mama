import 'dart:convert';

import 'package:digimama_app/core/localization/app_localizations.dart';
import 'package:digimama_app/core/voice/sunbird_tts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('language codes match Sunbird (ISO 639-3)', () {
    expect(SunbirdTtsClient.languageCode(AppLanguage.en), 'eng');
    expect(SunbirdTtsClient.languageCode(AppLanguage.sw), 'swa');
    expect(SunbirdTtsClient.languageCode(AppLanguage.lg), 'lug');
  });

  test('without a token it makes no requests', () async {
    var calls = 0;
    final client = SunbirdTtsClient(
      token: '',
      client: MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }),
    );
    expect(client.isConfigured, isFalse);
    expect(await client.synthesizeUrl('Hello', AppLanguage.en), isNull);
    expect(calls, 0);
  });

  test('requests speech with token, language and female voice', () async {
    final requests = <http.Request>[];
    final client = SunbirdTtsClient(
      token: 'test-token',
      client: MockClient((req) async {
        requests.add(req);
        if (req.url.path == '/tasks/voice/speakers') {
          return http.Response(
            jsonEncode({
              'language': 'lug',
              'voices': [
                {'name': 'Kato', 'gender': 'male'},
                {'name': 'Namuli', 'gender': 'female'},
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'audio_url': 'https://storage.example/asha.wav',
            'model': 'orpheus-3b-tts',
            'platform': 'sunbird',
            'voice': 'Namuli',
          }),
          200,
        );
      }),
    );

    final url = await client.synthesizeUrl('Oli otya?', AppLanguage.lg);
    expect(url, 'https://storage.example/asha.wav');

    final speech = requests.last;
    expect(speech.method, 'POST');
    expect(speech.url.toString(), 'https://api.sunbird.ai/tasks/audio/speech');
    expect(speech.headers['Authorization'], 'Bearer test-token');
    final body = jsonDecode(speech.body) as Map<String, dynamic>;
    expect(body['text'], 'Oli otya?');
    expect(body['language'], 'lug');
    expect(body['voice'], 'Namuli');
    expect(body['response_mode'], 'url');

    // The voice list is fetched once per language.
    await client.synthesizeUrl('Weebale', AppLanguage.lg);
    expect(
      requests.where((r) => r.url.path == '/tasks/voice/speakers').length,
      1,
    );
  });

  test('errors fall back (null) instead of throwing', () async {
    final client = SunbirdTtsClient(
      token: 'test-token',
      client: MockClient((_) async => http.Response('nope', 401)),
    );
    expect(await client.synthesizeUrl('Hello', AppLanguage.en), isNull);
  });

  test('pickFemaleVoice handles loosely-shaped lists', () {
    expect(SunbirdTtsClient.pickFemaleVoice(null), isNull);
    expect(
      SunbirdTtsClient.pickFemaleVoice({
        'swa': [
          {'speaker': 'Juma', 'gender': 'Male'},
          {'speaker': 'Amani', 'gender': 'Female'},
        ],
      }),
      'Amani',
    );
  });
}
