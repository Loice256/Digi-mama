import 'dart:async';

import 'package:digimama_app/app.dart';
import 'package:digimama_app/core/calling/call_launcher.dart';
import 'package:digimama_app/core/database/digimama_database.dart';
import 'package:digimama_app/core/localization/app_localizations.dart';
import 'package:digimama_app/core/voice/voice_engine.dart';
import 'package:digimama_app/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Speaks "forever" until stopSpeaking() is called.
class _FakeVoiceEngine implements VoiceEngineAdapter {
  Completer<void>? _speech;
  int speakCalls = 0;
  int stopCalls = 0;

  @override
  Future<bool> initialize() async => false;

  @override
  Future<bool> startListening({
    required AppLanguage language,
    required void Function(String, bool) onResult,
    required void Function(String) onError,
  }) async => false;

  @override
  Future<void> stopListening() async {}

  @override
  Future<bool> speak(String text, AppLanguage language) async {
    speakCalls++;
    _speech = Completer<void>();
    await _speech!.future;
    return true;
  }

  @override
  Future<void> stopSpeaking() async {
    stopCalls++;
    final s = _speech;
    _speech = null;
    if (s != null && !s.isCompleted) s.complete();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    await DigiMamaDatabase.instance.initialize(forceInMemory: true);
  });

  setUp(() async {
    await DigiMamaDatabase.instance.deleteAllUserData();
  });

  group('CallLauncher numbers', () {
    test('sanitize keeps digits and one leading plus', () {
      expect(CallLauncher.sanitize(' +256 (772) 419-200 '), '+256772419200');
      expect(CallLauncher.sanitize('07+72'), '0772');
    });

    test('local Ugandan numbers become international for WhatsApp', () {
      expect(CallLauncher.internationalDigits('0772 419 200'), '256772419200');
      expect(
        CallLauncher.internationalDigits('+256 414 231 800'),
        '256414231800',
      );
    });

    test('calls without a native channel fall back to copying', () async {
      expect(
        await CallLauncher.videoCall('0772 419 200', VideoCallVia.phone),
        CallLaunchResult.copied,
      );
      expect(await CallLauncher.dial('no digits'), CallLaunchResult.invalid);
    });
  });

  testWidgets('Red button becomes Stop while Asha speaks and stops her', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final voice = _FakeVoiceEngine();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [voiceEngineProvider.overrideWithValue(voice)],
        child: const DigiMamaApp(
          skipOnboardingForTesting: true,
          skipSplashForTesting: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.bySemanticsLabel('Open Asha companion'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Open the chat bar and send a message; Asha replies out loud.
    await tester.tap(find.bySemanticsLabel('Type a message'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'Hello Asha');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(voice.speakCalls, 1);
    expect(find.bySemanticsLabel('Stop Asha speaking'), findsOneWidget);
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Stop Asha speaking'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(voice.stopCalls, greaterThanOrEqualTo(1));
    expect(find.bySemanticsLabel('Stop Asha speaking'), findsNothing);
    expect(find.byIcon(Icons.stop_rounded), findsNothing);
  });
}
