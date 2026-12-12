import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/design_system/digimama_widgets.dart';
import 'core/theme/digimama_theme.dart';
import 'features/asha/asha_mind_dump_screen.dart';
import 'features/asha/asha_notebook_screen.dart';
import 'features/asha/asha_screen.dart';
import 'features/baby_growth/baby_growth_screen.dart';
import 'features/care_navigation/care_screen.dart';
import 'features/connect/connect_screen.dart';
import 'features/dashboard/home_screen.dart';
import 'features/empowerment/empowerment_screen.dart';
import 'features/insights/insights_screen.dart';
import 'features/learning/learning_screen.dart';
import 'features/maternal_journey/care_journey_screen.dart';
import 'features/nutrition/nutrition_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_support_screen.dart';
import 'features/settings/voice_packs_screen.dart';
import 'features/splash/splash_screen.dart';
import 'shared/providers/app_providers.dart';

class DigiMamaApp extends ConsumerStatefulWidget {
  const DigiMamaApp({
    super.key,
    this.skipOnboardingForTesting = false,
    this.skipSplashForTesting = false,
  });

  final bool skipOnboardingForTesting;
  final bool skipSplashForTesting;

  @override
  ConsumerState<DigiMamaApp> createState() => _DigiMamaAppState();
}

class _DigiMamaAppState extends ConsumerState<DigiMamaApp> {
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplashForTesting;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final showShell =
        widget.skipOnboardingForTesting || profile.onboardingComplete;

    return MaterialApp(
      title: 'DigiMama',
      debugShowCheckedModeBanner: false,
      theme: DigiMamaTheme.buildTheme(highContrast: profile.highContrast),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('sw'),
      ],
      home: _showSplash
          ? SplashScreen(
              onComplete: () {
                if (mounted) setState(() => _showSplash = false);
              },
            )
          : showShell
              ? const DigiMamaShell()
              : OnboardingScreen(onFinished: () {}),
    );
  }
}

class DigiMamaShell extends StatefulWidget {
  const DigiMamaShell({super.key});

  @override
  State<DigiMamaShell> createState() => _DigiMamaShellState();
}

class _DigiMamaShellState extends State<DigiMamaShell> {
  DigiMamaNavTab _activeTab = DigiMamaNavTab.home;

  void _selectTab(DigiMamaNavTab tab) {
    setState(() => _activeTab = tab);
  }

  void _pushScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _openAsha() {
    _pushScreen(
      AshaScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenCare: () {
          Navigator.of(context).pop();
          _selectTab(DigiMamaNavTab.care);
        },
      ),
    );
  }

  void _openAshaMindDump() {
    _pushScreen(
      AshaMindDumpScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenCare: () {
          Navigator.of(context).pop();
          _selectTab(DigiMamaNavTab.care);
        },
      ),
    );
  }

  void _openAshaNotebook() {
    _pushScreen(
      AshaNotebookScreen(
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openBabyGrowth() {
    _pushScreen(
      BabyGrowthScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenAsha: _openAsha,
      ),
    );
  }

  void _openNutrition() {
    _pushScreen(
      NutritionScreen(
        onBack: () => Navigator.of(context).pop(),
        onOpenAsha: _openAsha,
      ),
    );
  }

  void _openLearning() {
    _pushScreen(
      LearningScreen(
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openEmpowerment() {
    _pushScreen(
      EmpowermentScreen(
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openVoicePacks() {
    _pushScreen(
      VoicePacksScreen(
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _openInsights() {
    _pushScreen(
      InsightsScreen(
        onBack: () => Navigator.of(context).pop(),
        onSelectTab: (tab) {
          Navigator.of(context).pop();
          _selectTab(tab);
        },
        onOpenAsha: _openAsha,
        onOpenBabyGrowth: _openBabyGrowth,
        onOpenNutrition: _openNutrition,
        onOpenLearning: _openLearning,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _activeTab.index,
      children: [
        HomeScreen(
          onSelectTab: _selectTab,
          onOpenAsha: _openAsha,
          onOpenMindDump: _openAshaMindDump,
          onOpenNotebook: _openAshaNotebook,
          onOpenInsights: _openInsights,
          onOpenBabyGrowth: _openBabyGrowth,
          onOpenNutrition: _openNutrition,
          onOpenLearning: _openLearning,
          onOpenEmpowerment: _openEmpowerment,
        ),
        ConnectScreen(
          onSelectTab: _selectTab,
        ),
        CareScreen(
          onSelectTab: _selectTab,
        ),
        CareJourneyScreen(
          onSelectTab: _selectTab,
          onOpenAsha: _openAsha,
        ),
        ProfileSupportScreen(
          onSelectTab: _selectTab,
          onOpenVoicePacks: _openVoicePacks,
          onOpenNotebook: _openAshaNotebook,
        ),
      ],
    );
  }
}
