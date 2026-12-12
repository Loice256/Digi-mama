import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../localization/app_localizations.dart';
import 'sunbird_tts.dart';

enum VoiceInteractionState {
  idle,
  listening,
  processing,
  speaking,
  completed,
  error,
  micUnavailable,
}

enum VoicePackStatus {
  bundledCore,
  notDownloaded,
  downloading,
  installed,
  failed,
}

/// Transparent metadata for each offline language & voice pack.
/// Clearly documents actual model format, license, size, and limitations.
class VoiceLanguagePack {
  const VoiceLanguagePack({
    required this.id,
    required this.language,
    required this.title,
    required this.sttStrategy,
    required this.ttsStrategy,
    required this.source,
    required this.license,
    required this.modelFormat,
    required this.sizeMb,
    required this.runtimeRequirements,
    required this.qualityLimitations,
    required this.version,
    required this.status,
    this.downloadProgress = 0.0,
  });

  final String id;
  final AppLanguage language;
  final String title;
  final String sttStrategy;
  final String ttsStrategy;
  final String source;
  final String license;
  final String modelFormat;
  final double sizeMb;
  final String runtimeRequirements;
  final String qualityLimitations;
  final String version;
  final VoicePackStatus status;
  final double downloadProgress;

  VoiceLanguagePack copyWith({
    VoicePackStatus? status,
    double? downloadProgress,
  }) {
    return VoiceLanguagePack(
      id: id,
      language: language,
      title: title,
      sttStrategy: sttStrategy,
      ttsStrategy: ttsStrategy,
      source: source,
      license: license,
      modelFormat: modelFormat,
      sizeMb: sizeMb,
      runtimeRequirements: runtimeRequirements,
      qualityLimitations: qualityLimitations,
      version: version,
      status: status ?? this.status,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }

  static List<VoiceLanguagePack> catalog() => const [
    VoiceLanguagePack(
      id: 'pack-en-core',
      language: AppLanguage.en,
      title: 'English (Core + Device TTS/STT)',
      sttStrategy:
          'On-device Android SpeechRecognizer + optional Sherpa-ONNX Zipformer EN',
      ttsStrategy: 'On-device Android TTS (en-US/en-GB) + Piper ONNX ready',
      source: 'Android Platform Speech / k2-fsa Sherpa-ONNX',
      license: 'Apache-2.0 (Sherpa-ONNX) / MIT (Piper)',
      modelFormat: 'ONNX int8 (optional) / Platform Engine',
      sizeMb: 28.5,
      runtimeRequirements: 'Android 8.0+, ~120 MB RAM',
      qualityLimitations:
          'East African accent recognition improves when Sherpa-ONNX custom pack is installed.',
      version: '1.0.0',
      status: VoicePackStatus.bundledCore,
      downloadProgress: 1.0,
    ),
    VoiceLanguagePack(
      id: 'pack-lg-maternal',
      language: AppLanguage.lg,
      title: 'Luganda (Oluganda Maternal Pack)',
      sttStrategy:
          'Sunbird AI / Whisper-small Luganda ONNX adapter (verified download required) + text fallback',
      ttsStrategy:
          'Verified recorded maternal audio clips for core guidance + clear Luganda text fallback for dynamic answers',
      source: 'Sunbird AI Uganda (open weights) & DigiMama Maternal Studio',
      license: 'CC-BY-4.0 / Apache-2.0',
      modelFormat: 'ONNX int8 + Opus audio clips',
      sizeMb: 44.0,
      runtimeRequirements: 'Android 8.0+, ~180 MB RAM for ONNX STT',
      qualityLimitations:
          'Natural free-form Luganda TTS is not bundled in base APK; critical maternal alerts use curated recorded audio and dynamic replies display clear Luganda text.',
      version: '0.9.0-pilot',
      status: VoicePackStatus.notDownloaded,
    ),
    VoiceLanguagePack(
      id: 'pack-sw-east-africa',
      language: AppLanguage.sw,
      title: 'Swahili (Kiswahili East Africa Pack)',
      sttStrategy:
          'On-device Swahili STT (sw-KE/sw-TZ) + optional Whisper/Sherpa-ONNX Swahili',
      ttsStrategy:
          'On-device Swahili TTS where installed + Piper/VITS Swahili ONNX ready + text fallback',
      source: 'Android Speech / Mozilla Common Voice + Sherpa-ONNX',
      license: 'CC0 / Apache-2.0',
      modelFormat: 'ONNX int8',
      sizeMb: 36.0,
      runtimeRequirements: 'Android 8.0+, ~150 MB RAM',
      qualityLimitations:
          'On devices without Android Swahili TTS voice data, Asha speaks fallback English or displays Swahili text clearly.',
      version: '1.0.0',
      status: VoicePackStatus.notDownloaded,
    ),
  ];
}

/// Abstract STT/TTS boundary so Sherpa-ONNX or Sunbird AI models can be swapped
/// in without touching UI widgets.
abstract class VoiceEngineAdapter {
  Future<bool> initialize();

  /// [onDone] fires when the recogniser stops on its own (e.g. silence)
  /// without a final result, so hands-free callers can listen again.
  Future<bool> startListening({
    required AppLanguage language,
    required void Function(String partialOrFinal, bool isFinal) onResult,
    required void Function(String error) onError,
    void Function()? onDone,
  });
  Future<void> stopListening();
  Future<bool> speak(String text, AppLanguage language);
  Future<void> stopSpeaking();
}

/// Production-safe local voice service using device TTS & STT with honest
/// fallback when microphone permissions or language voices are unavailable.
/// Asha's voice: Sunbird AI's natural Ugandan voices (English, Swahili,
/// Luganda) when configured and online, otherwise the most natural voice
/// installed on the phone/browser. Listening uses on-device speech-to-text.
class LocalVoiceEngine implements VoiceEngineAdapter {
  LocalVoiceEngine({SunbirdTtsClient? sunbird})
    : _sunbird = sunbird ?? SunbirdTtsClient();

  final SunbirdTtsClient _sunbird;
  AudioPlayer? _player;
  final Map<AppLanguage, bool> _deviceVoiceChosen = {};

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  bool _sttAvailable = false;
  bool _initialized = false;
  bool _ttsReady = false;

  /// Completes when the current utterance finishes or is stopped.
  Completer<void>? _speech;

  /// Called once when the current listening session ends.
  void Function()? _onDone;

  Future<void> _prepareTts() async {
    if (_ttsReady) return;
    _ttsReady = true;
    try {
      // Natural pace: on Android 0.5 is normal speed; browsers use 1.0.
      await _tts.setSpeechRate(kIsWeb ? 0.95 : 0.48);
      await _tts.setPitch(1.05);
      // Make speak() resolve only when Asha has finished talking, so the
      // screen knows she is speaking and can offer Stop.
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  @override
  Future<bool> initialize() async {
    if (_initialized) return _sttAvailable;
    try {
      await _prepareTts();
      _sttAvailable = await _stt.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            final done = _onDone;
            _onDone = null;
            done?.call();
          }
        },
        onError: (error) {
          final done = _onDone;
          _onDone = null;
          done?.call();
        },
      );
    } catch (_) {
      _sttAvailable = false;
    }
    _initialized = true;
    return _sttAvailable;
  }

  String _localeFor(AppLanguage language) => switch (language) {
    AppLanguage.en => 'en-UG',
    AppLanguage.lg => 'lg-UG',
    AppLanguage.sw => 'sw-KE',
  };

  @override
  Future<bool> startListening({
    required AppLanguage language,
    required void Function(String partialOrFinal, bool isFinal) onResult,
    required void Function(String error) onError,
    void Function()? onDone,
  }) async {
    if (!_initialized) await initialize();
    if (!_sttAvailable) {
      onError(
        'Offline microphone recognition is unavailable on this device. You can type your question below.',
      );
      return false;
    }
    try {
      _onDone = onDone;
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: _localeFor(language),
          pauseFor: const Duration(seconds: 3),
        ),
        onResult: (res) {
          if (res.finalResult) _onDone = null;
          onResult(res.recognizedWords, res.finalResult);
        },
      );
      return true;
    } catch (e) {
      onError('Could not start voice capture. Please type your message.');
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    _onDone = null;
    try {
      await _stt.stop();
    } catch (_) {}
  }

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    await stopSpeaking();
    final speech = Completer<void>();
    _speech = speech;
    try {
      // 1. Sunbird AI natural voice (all three languages).
      final url = await _sunbird.synthesizeUrl(text, language);
      if (speech.isCompleted) return true; // stopped while fetching
      if (url != null && await _playUrl(url, speech)) return true;
      if (speech.isCompleted) return true;

      // 2. Phone / browser voice.
      return await _speakOnDevice(text, language, speech);
    } catch (_) {
      return false;
    } finally {
      if (!speech.isCompleted) speech.complete();
      if (identical(_speech, speech)) _speech = null;
    }
  }

  Future<bool> _playUrl(String url, Completer<void> speech) async {
    try {
      final player = _player ??= AudioPlayer();
      final done = player.onPlayerComplete.first.then((_) {
        if (!speech.isCompleted) speech.complete();
      });
      unawaited(done);
      await player.play(UrlSource(url));
      // Safety net in case the stream stalls without a completion event.
      await speech.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () {
          player.stop();
        },
      );
      return true;
    } catch (e) {
      debugPrint('Could not play Sunbird audio: $e');
      return false;
    }
  }

  Future<bool> _speakOnDevice(
    String text,
    AppLanguage language,
    Completer<void> speech,
  ) async {
    await _prepareTts();
    final String locale;
    if (language == AppLanguage.lg) {
      // Most devices lack a native Luganda voice: check rather than
      // mispronounce.
      final available = await _tts.isLanguageAvailable('lg-UG');
      if (available != true) return false;
      locale = 'lg-UG';
    } else {
      locale = language == AppLanguage.sw ? 'sw-KE' : 'en-GB';
    }
    await _tts.setLanguage(locale);
    await _chooseNaturalDeviceVoice(language);
    // Resolves when speech ends (Android & web) or when stopped.
    unawaited(
      _tts
          .speak(text)
          .then(
            (_) {
              if (!speech.isCompleted) speech.complete();
            },
            onError: (_) {
              if (!speech.isCompleted) speech.complete();
            },
          ),
    );
    await speech.future;
    return true;
  }

  /// Prefers high-quality (network / neural / Google) voices for the
  /// language, which sound far more natural than default engines.
  Future<void> _chooseNaturalDeviceVoice(AppLanguage language) async {
    if (_deviceVoiceChosen[language] == true) return;
    _deviceVoiceChosen[language] = true;
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      final prefixes = switch (language) {
        AppLanguage.en => ['en-gb', 'en-ke', 'en-ng', 'en-za', 'en-us', 'en'],
        AppLanguage.sw => ['sw-ke', 'sw-tz', 'sw'],
        AppLanguage.lg => ['lg-ug', 'lg'],
      };
      Map<String, String>? best;
      var bestScore = -1;
      for (final v in voices) {
        if (v is! Map) continue;
        final name = '${v['name'] ?? ''}';
        final locale = '${v['locale'] ?? ''}'.toLowerCase().replaceAll(
          '_',
          '-',
        );
        final rank = prefixes.indexWhere(locale.startsWith);
        if (rank < 0) continue;
        final lower = name.toLowerCase();
        var score = (prefixes.length - rank) * 10;
        if (lower.contains('neural') || lower.contains('natural')) score += 40;
        if (lower.contains('network') || lower.contains('google')) score += 30;
        if (lower.contains('female')) score += 5;
        if (lower.contains('espeak')) score -= 50;
        if (score > bestScore) {
          bestScore = score;
          best = {'name': name, 'locale': '${v['locale']}'};
        }
      }
      if (best != null) await _tts.setVoice(best);
    } catch (_) {}
  }

  @override
  Future<void> stopSpeaking() async {
    final speech = _speech;
    _speech = null;
    try {
      await _player?.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
    // flutter_tts on web never resolves a cancelled speak(); finish it here.
    if (speech != null && !speech.isCompleted) speech.complete();
  }
}
