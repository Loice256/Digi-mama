<div align="center">
  <img src="assets/images/Mother-and-Baby-Embrace-Logo.png" alt="DigiMama Mother and Baby Embrace Logo" width="180" />

  <h1>DigiMama</h1>

  <p><strong>Offline-First Maternal Health, Pregnancy Care &amp; Motherhood Companion for Uganda and East Africa</strong></p>

  <p>
    <em>"We don't just remind mothers. We help them reach care."</em>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.32%2B-087E8B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.32+" />
    <img src="https://img.shields.io/badge/Dart-3.8%2B-123047?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.8+" />
    <img src="https://img.shields.io/badge/Architecture-Offline--First-6ED3AC?style=flat-square" alt="Offline-First" />
    <img src="https://img.shields.io/badge/Languages-EN%20%7C%20Luganda%20%7C%20Swahili-FFE6A7?style=flat-square" alt="English, Luganda, Swahili" />
    <img src="https://img.shields.io/badge/Accessibility-WCAG%202.2%20AA-087E8B?style=flat-square" alt="WCAG 2.2 AA" />
  </p>
</div>

---

## Overview

**DigiMama** is a native Flutter mobile application designed to support pregnant women, postpartum mothers, and caregivers in Uganda and East Africa — especially in low-connectivity communities.

At the heart of the platform is **Asha**, an expressive, interactive digital maternal companion who welcomes mothers, guides them through weekly milestones, turns overwhelming thoughts into one calm next step, remembers their preferences transparently, and safely routes urgent warning signs straight to qualified healthcare professionals.

---

## Key Features

| Module | What It Delivers |
| :--- | :--- |
| **Asha Living World & Companion** | Full-screen animated green meadow world with **15 custom 3D Asha poses**, autonomous waving/jumping/asking animations, voice & text chat, **Live Video Chat** mode, and strict safety-first urgent care routing. |
| **Conversational Onboarding** | Warm, one-question-at-a-time onboarding with Asha, live language switching, stage personalization, a **Maternal Reading & 98% Match** reveal, and a gentle check-in notification preview. |
| **Tell Asha Everything (Mind Dump)** | Offline triage that turns maternal overwhelm into **one calm "Do Now" step** plus **"What can wait"**, paired with a **Sitting With Asha** guided focus timer and celebration. |
| **Asha's Editable Notebook** | Transparent, SQLite-backed memory notebook (*"What I remember about you"*) where mothers can view, add, edit, or delete saved notes anytime. |
| **CareLoop Maternal Journey** | Gamified antenatal and postnatal milestone tracker with appointment scheduling, midwife question checklists, and local reminders. |
| **Baby Growth Tracker** | Interactive `fl_chart` weight trend visualization, growth history logging, baby age calculation, and developmental milestone guidance. |
| **Guided Maternal Learning** | Bite-sized, guilt-free offline learning sessions with Asha introductions, audio read-aloud, and interactive quizzes (no streak-loss penalties). |
| **Nutrition & MamaGrow** | Ugandan and East African nutrition guidance (*dodo, nakati, beans, mukene, groundnuts*), daily hydration counter, meal logging, and women's financial/livelihood empowerment tools. |
| **Care Navigation Directory** | Offline-accessible directory of verified doctors, midwives, clinics, hospitals, and Community Health Workers with private practical support requests. |
| **Multilingual & Offline-First** | Live **English**, **Luganda (`Oluganda`)**, and **Swahili (`Kiswahili`)** UI switching, Poppins typography, floating rounded pill navigation, and local SQLite persistence. |

---

## Project Architecture

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/            # DigiMamaColors, DigiMamaTypography (Poppins), DigiMamaTheme
│   ├── design_system/    # Floating rounded bottom nav, FrostedStatCard, SheetModal, UrgentBanner
│   ├── database/         # DigiMamaDatabase (sqflite v2 SQLite + in-memory test fallback)
│   ├── localization/     # AppLanguage & AppStrings (English, Luganda, Swahili)
│   ├── notifications/    # LocalReminderService (appointment & check-in reminder plans)
│   ├── offline/          # OfflineSyncService & SyncBackendClient boundary
│   ├── security/         # SecureVaultService (local secret storage boundary)
│   └── voice/            # VoiceEngineAdapter, LocalVoiceEngine, VoiceLanguagePack catalog
├── features/
│   ├── splash/           # Unified Mother-and-Baby Embrace splash screen
│   ├── onboarding/       # Conversational onboarding, Maternal Reading & notification preview
│   ├── dashboard/        # HomeScreen (pregnancy progress, Today's Care, Ask Asha, Mind Dump)
│   ├── asha/             # Living World AshaScreen, AshaMindDumpScreen, AshaNotebookScreen, AshaController
│   ├── maternal_journey/ # CareJourneyScreen (CareLoop milestones & midwife prep)
│   ├── baby_growth/      # BabyGrowthScreen (fl_chart growth curve & logs)
│   ├── nutrition/        # NutritionScreen (hydration counter, meal logs, local food tips)
│   ├── learning/         # LearningScreen (guided offline maternal lessons & quizzes)
│   ├── care_navigation/  # CareScreen (offline verified facility & midwife directory)
│   ├── empowerment/      # EmpowermentScreen (MamaGrow livelihood & financial tools)
│   ├── insights/         # InsightsScreen (offline maternal health library)
│   ├── profile/          # ProfileSupportScreen (language, Asha Notebook, voice packs, privacy export/delete)
│   └── settings/         # VoicePacksScreen (offline language & voice pack manager)
└── shared/
    ├── models/           # UserProfile, PregnancyCalculator, BabyAgeCalculator, AshaMemoryItem
    ├── data/             # Offline articles, provider directory, nutrition ideas, learning curriculum
    └── providers/        # Riverpod StateNotifier providers
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** `3.32+` (Dart `3.8+`)
- **Java 21 (JDK 21)** (bundled with Android Studio JBR)
- **Android SDK** (`compileSdk 36`, `minSdk 24`)

### 1. Clone & Install Dependencies

```bash
git clone https://github.com/MfrankUg/Digi-mama.git
cd Digi-mama
flutter pub get
```

> Working offline with a populated pub cache? Run `flutter pub get --offline`.

### 2. Run the App

```bash
flutter run
```

### 3. Static Analysis & Automated Tests

```bash
flutter analyze
flutter test
```

The test suite covers gestational/due-date calculations, baby age metrics, English/Luganda/Swahili localization, urgent warning-sign safety routing, Mind Dump triage, Asha's Notebook SQLite CRUD persistence, onboarding, 5-tab navigation, and `1.5x` accessibility text scaling.

### 4. Build Android APK & App Bundle

```bash
# Debug APK
flutter build apk --debug

# Release APKs (split per ABI for compact 25-40 MB installs)
flutter build apk --release --split-per-abi

# Google Play Android App Bundle (AAB)
flutter build appbundle --release
```

---

## Offline Voice & Optional Backend Integration

### Upgrading Offline Voice Models

Speech recognition and synthesis are isolated behind `VoiceEngineAdapter` (`lib/core/voice/voice_engine.dart`):

1. **Current implementation**: Uses on-device `speech_to_text` and `flutter_tts` for English and Swahili with an explicit, honest text fallback whenever offline speech or Luganda synthesis is unavailable.
2. **Plug-in path for Sherpa-ONNX / Sunbird AI**: Implement `VoiceEngineAdapter` backed by `sherpa_onnx` FFI bindings and host SHA-256 verified ONNX int8 model packs (e.g., Sunbird AI Luganda STT + studio-recorded Luganda maternal audio clips) downloaded via `VoicePacksNotifier`.

### Connecting a Future Cloud Sync Backend

DigiMama works **100% offline** out of the box and never fabricates sync confirmation. To enable optional cloud sync:

1. Implement `SyncBackendClient` in `lib/core/offline/sync_service.dart` over HTTPS.
2. Override `syncServiceProvider` in `lib/shared/providers/app_providers.dart`.
3. `OfflineSyncService` will flush queued local mutations with retry tracking and mark items `synced` only after confirmed server responses.

---

## Production Readiness Checklist

Before clinical deployment in Uganda, the following external validations are required:

- [ ] **Clinical Content Sign-Off**: Formal review of all English, Luganda, and Swahili maternal health guidance and warning-sign copy by Uganda Ministry of Health / registered obstetricians and midwives.
- [ ] **Live Provider & Referral API**: Integration with a verified health facility directory and confirmed transport/referral dispatch backend.
- [ ] **Verified Luganda Voice Pack**: Studio-recorded Luganda maternal guidance clips and on-device benchmarking of Luganda STT models on entry-level Android Go phones.
- [ ] **Field Accessibility & Security Audit**: Independent security review and Android TalkBack usability testing with mothers in rural and peri-urban Uganda.

---

## Maternal Health Safety & Privacy

- **Asha never diagnoses medical conditions** and never replaces a doctor, midwife, or clinical exam.
- Potentially urgent symptoms (bleeding, severe headache, blurred vision, high fever, convulsions, reduced fetal movement) immediately trigger prominent guidance to seek in-person facility care.
- All maternal health records stay **privately on-device** with built-in JSON data export and one-tap local record deletion in **Profile**.
