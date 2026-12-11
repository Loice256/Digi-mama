# DigiMama — Native Flutter Offline-First Maternal Health Platform

DigiMama is a native Flutter (Dart) maternal health, pregnancy care, baby growth tracking, and early childhood empowerment platform built for Uganda and East Africa, powered by **Asha** — an empathetic, context-aware maternal health companion.

> *"We don't just remind mothers. We help them reach care."*

## Highlights

- **100% Native Flutter UI** — Migrated faithfully from the Figma Make React design (`../code`) with zero WebView wrappers, preserving the airy canvas (`#F3F4F6`), mint-green rounded bottom sheet (`#6ED3AC → #63C89F`), 3D translucent baby-in-womb centerpiece with tilted frosted-glass stat cards, coral/butter-yellow bento grid, floating pill navigation, and Asha 3D mascot (`assets/images/mimi.png`).
- **Offline-First SQLite Storage (`sqflite`)** — Onboarding, maternal profile, pregnancy calculator, CareLoop appointments, baby growth records, meal/hydration logs, Asha conversation history, guided learning progress, and an honest offline sync queue all persist locally without internet.
- **Premium Resumable Onboarding** — Welcome, Language Selection (English, Luganda, Swahili), Maternal Stage Selection, Personalization with live due-date/week calculation, Voice & Accessibility setup, and Completion.
- **Asha Contextual Companion** — Present across screens via contextual check-in banners and the dedicated "Meet Asha" screen, with safety-first urgent symptom routing (bleeding, severe headache, blurred vision, fever, fits, reduced movement) that never diagnoses and prioritizes immediate facility care.
- **Duolingo-Inspired Guided Maternal Learning** — Bite-sized offline sessions with Asha intros, audio read-aloud, interactive quizzes, and positive reinforcement (no guilt or streak-loss penalties).
- **Multilingual Localization** — Live English, Luganda (`Oluganda`), and Swahili (`Kiswahili`) UI switching.
- **Modular Offline Voice Architecture** — Abstract `VoiceEngineAdapter` with device TTS/STT, transparent `VoiceLanguagePack` catalog (source, license, size, runtime, limitations), and honest text fallback for Luganda/offline devices.
- **WCAG 2.2 AA-Oriented Accessibility** — Semantic labels, live regions, ≥48dp touch targets, reduced-motion awareness, high-contrast option, and large text scaling support.

---

## Architecture

```text
lib/
  main.dart
  app.dart
  core/
    theme/            # DigiMamaColors, DigiMamaTypography (Plus Jakarta Sans), DigiMamaTheme
    design_system/    # Custom vector icons, FrostedStatCard, FloatingBottomNav, SheetModal, UrgentBanner
    database/         # DigiMamaDatabase (sqflite offline SQLite + in-memory test fallback)
    localization/     # AppLanguage & AppStrings (English, Luganda, Swahili)
    notifications/    # LocalReminderService (flutter_local_notifications + timezone)
    offline/          # OfflineSyncService & SyncBackendClient boundary
    security/         # SecureVaultService (flutter_secure_storage)
    voice/            # VoiceEngineAdapter, LocalVoiceEngine, VoiceLanguagePack catalog
  features/
    onboarding/       # 6-step resumable onboarding flow
    dashboard/        # HomeScreen (Phone 1 exact layout + live pregnancy metrics)
    asha/             # AshaScreen (Phone 2 exact layout) + AshaCompanionEngine + AshaContextBanner
    insights/         # InsightsScreen (Phone 3 exact layout) + article sheets
    maternal_journey/ # CareJourneyScreen (CareLoop milestones, add appointment, midwife questions)
    baby_growth/      # BabyGrowthScreen (fl_chart weight trend + measurement history)
    nutrition/        # NutritionScreen (hydration counter, meal logs, Ugandan food ideas)
    learning/         # LearningScreen (Duolingo-inspired offline maternal learning map & quiz player)
    care_navigation/  # CareScreen (offline verified provider directory, search/filters, call & request)
    profile/          # ProfileSupportScreen (language, voice packs, private support, privacy export/delete)
    settings/         # VoicePacksScreen (transparent offline language & voice pack manager)
  shared/
    models/           # UserProfile, PregnancyCalculator, BabyAgeCalculator, records
    data/             # Offline articles, provider directory, nutrition ideas, curriculum
    providers/        # Riverpod state notifiers & providers
```

---

## Getting Started

### Prerequisites
- Flutter SDK `3.32+` (Dart `3.8+`)
- Android Studio / Android SDK (for Android APK / App Bundle builds)

### Install Dependencies
```bash
cd digimama_app
flutter pub get
```
*(If working fully offline with a pre-populated pub cache: `flutter pub get --offline`)*

### Run the App
```bash
flutter run
```

### Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```

### Build Android APK & App Bundle
```bash
# Debug APK
flutter build apk --debug

# Release APK (split per ABI for smaller 25–40 MB download size)
flutter build apk --release --split-per-abi

# Google Play Android App Bundle (AAB)
flutter build appbundle --release
```

---

## Configuring & Upgrading Offline Voice Models

DigiMama isolates speech recognition and synthesis behind `VoiceEngineAdapter` (`lib/core/voice/voice_engine.dart`).

1. **Current Implementation**: Uses on-device `speech_to_text` and `flutter_tts` for English and Swahili where platform voices exist, with explicit text fallback when Luganda TTS or microphone recognition is unavailable.
2. **Adding Sherpa-ONNX / Sunbird AI Models**:
   - Implement `VoiceEngineAdapter` (e.g., `SherpaOnnxVoiceEngine`) backed by `sherpa_onnx` FFI bindings.
   - Host verified, checksum-signed ONNX int8 model archives (e.g., Sunbird AI Luganda STT, Piper/VITS Swahili & English TTS, and studio-recorded Luganda maternal guidance Opus clips) over HTTPS.
   - Update `VoicePacksNotifier` (`lib/shared/providers/app_providers.dart`) to download, verify SHA-256 checksums, and extract packs into `getApplicationSupportDirectory()/voice_packs/`.

---

## Configuring an Optional Backend

The app works 100% offline out of the box. To enable cloud sync:
1. Implement `SyncBackendClient` (`lib/core/offline/sync_service.dart`) using HTTPS with authenticated tokens stored in `SecureVaultService`.
2. Override `syncServiceProvider` in `lib/shared/providers/app_providers.dart` with your configured `SyncBackendClient`.
3. `OfflineSyncService` will automatically flush queued mutations with retry tracking and only mark records `synced` upon HTTP confirmation.

---

## Remaining Integrations Requiring External Services / Validation

Before clinical production deployment in Uganda, the following external work is required:
1. **Clinical & Medical Content Review**: Formal sign-off on all English, Luganda, and Swahili educational cards, danger-sign phrasing, and weekly guidance by Uganda Ministry of Health / registered obstetricians and midwives.
2. **Verified Provider & Facility API**: Live clinic directory, real-time midwife availability, and confirmed referral/transport dispatch backend.
3. **Custom Luganda Voice Pack**: Studio-recorded Luganda maternal audio clips for critical guidance + benchmarked Sunbird AI / Whisper-small Luganda ONNX STT model evaluation on low-RAM Android devices.
4. **End-to-End Security & Field Usability Testing**: Independent security audit, Android TalkBack field testing with mothers in rural/peri-urban Uganda, and profiling on entry-level Android Go hardware.
