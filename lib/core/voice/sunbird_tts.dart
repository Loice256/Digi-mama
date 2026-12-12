import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../localization/app_localizations.dart';

/// Client for Sunbird AI's text-to-speech API (https://docs.sunbird.ai),
/// which has natural Ugandan voices for English, Swahili and Luganda.
///
/// The API token is passed at build/run time (testing setup):
///   flutter run --dart-define=SUNBIRD_API_TOKEN=your_token
/// Without a token, [isConfigured] is false and callers use phone voices.
///
/// Note: the text Asha speaks is sent to Sunbird to be voiced.
class SunbirdTtsClient {
  SunbirdTtsClient({
    http.Client? client,
    String? token,
    this.baseUrl = 'https://api.sunbird.ai',
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client(),
       _token = token ?? const String.fromEnvironment('SUNBIRD_API_TOKEN');

  final http.Client _client;
  final String _token;
  final String baseUrl;
  final Duration timeout;

  /// Female speaker chosen per language (null = let Sunbird choose).
  final Map<String, String?> _voiceFor = {};

  bool get isConfigured => _token.trim().isNotEmpty;

  /// ISO 639-3 code Sunbird expects for each app language.
  static String languageCode(AppLanguage language) => switch (language) {
    AppLanguage.en => 'eng',
    AppLanguage.sw => 'swa',
    AppLanguage.lg => 'lug',
  };

  Map<String, String> get _headers => {
    'Authorization': 'Bearer ${_token.trim()}',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Returns a (signed, temporary) URL of Asha saying [text], or null if
  /// Sunbird is not configured or the request fails.
  Future<String?> synthesizeUrl(String text, AppLanguage language) async {
    if (!isConfigured || text.trim().isEmpty) return null;
    final lang = languageCode(language);
    try {
      final voice = await _preferredVoice(lang);
      final body = <String, Object?>{
        'text': text.trim(),
        'language': lang,
        'response_mode': 'url',
        // Slightly warm, steady delivery for a caring companion.
        'temperature': 0.6,
        if (voice != null) 'voice': voice,
      };
      final res = await _client
          .post(
            Uri.parse('$baseUrl/tasks/audio/speech'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        debugPrint('Sunbird TTS HTTP ${res.statusCode}: ${res.body}');
        return null;
      }
      final json = jsonDecode(res.body);
      final url = json is Map ? json['audio_url'] : null;
      return url is String && url.isNotEmpty ? url : null;
    } catch (e) {
      debugPrint('Sunbird TTS failed: $e');
      return null;
    }
  }

  /// Picks a female speaker for [lang] from Sunbird's voice list, once.
  /// The list format is loosely documented, so this is best-effort: any
  /// object with a gender and a name/id counts.
  Future<String?> _preferredVoice(String lang) async {
    if (_voiceFor.containsKey(lang)) return _voiceFor[lang];
    String? chosen;
    try {
      final res = await _client
          .get(
            Uri.parse('$baseUrl/tasks/voice/speakers?language=$lang'),
            headers: _headers,
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        chosen = pickFemaleVoice(jsonDecode(res.body));
      }
    } catch (_) {
      // Fall through: let Sunbird choose its default speaker.
    }
    _voiceFor[lang] = chosen;
    return chosen;
  }

  /// Finds the first female speaker name in an arbitrary JSON structure.
  @visibleForTesting
  static String? pickFemaleVoice(Object? json) {
    String? found;
    void walk(Object? node) {
      if (found != null) return;
      if (node is Map) {
        final gender = node['gender']?.toString().toLowerCase();
        final name = node['name'] ?? node['voice'] ?? node['speaker'];
        if (gender == 'female' && name is String && name.isNotEmpty) {
          found = name;
          return;
        }
        node.values.forEach(walk);
      } else if (node is List) {
        node.forEach(walk);
      }
    }

    walk(json);
    return found;
  }
}
