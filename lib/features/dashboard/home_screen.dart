import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/design_system/digimama_widgets.dart';
import '../../core/theme/digimama_colors.dart';
import '../../core/theme/digimama_theme.dart';
import '../../core/theme/digimama_typography.dart';
import '../../shared/models/maternal_models.dart';
import '../../shared/providers/app_providers.dart';
import '../asha/asha_controller.dart';

/// Tolan-inspired Home Dashboard centered around Asha, maternal journey progress,
/// guilt-free Today's Care check-ins, and clean quick access to Care, Learning,
/// Growth, Nutrition, and MamaGrow Empowerment.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onSelectTab,
    required this.onOpenAsha,
    required this.onOpenMindDump,
    required this.onOpenNotebook,
    required this.onOpenInsights,
    required this.onOpenBabyGrowth,
    required this.onOpenNutrition,
    required this.onOpenLearning,
    required this.onOpenEmpowerment,
  });

  final ValueChanged<DigiMamaNavTab> onSelectTab;
  final VoidCallback onOpenAsha;
  final VoidCallback onOpenMindDump;
  final VoidCallback onOpenNotebook;
  final VoidCallback onOpenInsights;
  final VoidCallback onOpenBabyGrowth;
  final VoidCallback onOpenNutrition;
  final VoidCallback onOpenLearning;
  final VoidCallback onOpenEmpowerment;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AshaController _ashaController;
  final Set<String> _completedToday = {};

  @override
  void initState() {
    super.initState();
    _ashaController = AshaController(defaultMood: AshaMood.welcome)
      ..waveHello();
  }

  @override
  void dispose() {
    _ashaController.dispose();
    super.dispose();
  }

  void _toggleChecklistItem(String id) {
    setState(() {
      if (_completedToday.contains(id)) {
        _completedToday.remove(id);
      } else {
        _completedToday.add(id);
        if (_completedToday.length >= 3) {
          _ashaController.celebrateMilestone();
        } else {
          _ashaController.happyJump();
        }
      }
    });
  }

  void _showNotificationsSheet() {
    final profile = ref.read(userProfileProvider);
    final metrics = ref.read(pregnancyMetricsProvider);
    final appts = ref.read(appointmentsProvider);
    final nextVisit =
        appts.where((a) => a.status == AppointmentStatus.nextUp).firstOrNull;

    showDigiMamaSheet(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Updates for ${profile.preferredName}',
                style: DigiMamaTypography.cardTitle(),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              Navigator.of(ctx).pop();
              widget.onOpenAsha();
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DigiMamaColors.lightMint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Image.asset(
                    AshaMood.waveHello.assetPath,
                    width: 48,
                    height: 48,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Week ${metrics.completedWeeks} check-in ready with Asha!',
                      style: DigiMamaTypography.bodyMedium(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (nextVisit != null) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                Navigator.of(ctx).pop();
                widget.onSelectTab(DigiMamaNavTab.journey);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DigiMamaColors.butterTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      AshaMood.showingReminder.assetPath,
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${nextVisit.title} · ${nextVisit.timingLabel}',
                        style: DigiMamaTypography.bodyMedium(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final strings = ref.watch(appStringsProvider);
    final metrics = ref.watch(pregnancyMetricsProvider);
    final completedLessons = ref.watch(learningProgressProvider);

    final navLabels = {
      DigiMamaNavTab.home: strings.navHome,
      DigiMamaNavTab.learn: strings.navLearn,
      DigiMamaNavTab.care: strings.navCare,
      DigiMamaNavTab.journey: strings.navJourney,
      DigiMamaNavTab.profile: strings.navProfile,
    };

    return Scaffold(
      backgroundColor: DigiMamaColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  // Top Header: Avatar + Greeting + Notification Bell
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: 'Open profile for ${profile.preferredName}',
                          child: InkWell(
                            onTap: () =>
                                widget.onSelectTab(DigiMamaNavTab.profile),
                            borderRadius:
                                BorderRadius.circular(DigiMamaRadii.pill),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    boxShadow: DigiMamaShadows.softCard,
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/images/avatar-sarah.jpg',
                                      fit: BoxFit.cover,
                                      semanticLabel:
                                          '${profile.preferredName} avatar',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.greeting(profile.preferredName),
                                        style: DigiMamaTypography.subtitle()
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${strings.weekLabel(metrics.completedWeeks)} · ${metrics.trimesterLabel}',
                                        style: DigiMamaTypography.caption(
                                          color: DigiMamaColors.primaryTeal,
                                        ).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DigiMamaCircleIconButton(
                        icon: const Icon(
                          Icons.book_outlined,
                          size: 21,
                        ),
                        onTap: widget.onOpenNotebook,
                        semanticLabel: 'Asha Notebook',
                      ),
                      const SizedBox(width: 8),
                      DigiMamaCircleIconButton(
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          size: 22,
                        ),
                        onTap: _showNotificationsSheet,
                        semanticLabel: 'Notifications',
                        showBadge: true,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Maternal Journey Card (Baby Growth Overview + 3D Womb Thumbnail)
                  Semantics(
                    button: true,
                    label: 'Open Baby Growth Tracker',
                    child: InkWell(
                      onTap: widget.onOpenBabyGrowth,
                      borderRadius:
                          BorderRadius.circular(DigiMamaRadii.bentoCard),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: DigiMamaColors.mintPanelGradient,
                          borderRadius:
                              BorderRadius.circular(DigiMamaRadii.bentoCard),
                          boxShadow: DigiMamaShadows.softCard,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(6),
                              child: RadialFadeMask(
                                child: Image.asset(
                                  'assets/images/fetus-womb.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${strings.weekLabel(metrics.completedWeeks)} · ${metrics.remainingWeeks} ${strings.weeks.toLowerCase()} left',
                                    style: DigiMamaTypography.cardTitle(
                                      color: Colors.white,
                                    ).copyWith(fontSize: 16.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: metrics.progress.clamp(0.08, 1.0),
                                      minHeight: 8,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.3),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        DigiMamaColors.butterCard,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    PregnancyCalculator.sizeComparisonForWeek(
                                      metrics.completedWeeks,
                                    ).split('·').first.trim(),
                                    style: DigiMamaTypography.caption(
                                      color: Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Today's Care Checklist (Guilt-Free Interactive Pills)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(DigiMamaRadii.bentoCard),
                      boxShadow: DigiMamaShadows.softCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Today\'s Care',
                                style: DigiMamaTypography.bodyMedium()
                                    .copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_completedToday.length}/3',
                                  style: DigiMamaTypography.caption(
                                    color: DigiMamaColors.primaryTeal,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: DigiMamaColors.butterHeadingAccent,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _DailyCareChip(
                              icon: Icons.water_drop_outlined,
                              label: 'Clean water',
                              done: _completedToday.contains('water'),
                              onTap: () => _toggleChecklistItem('water'),
                            ),
                            _DailyCareChip(
                              icon: Icons.eco_outlined,
                              label: 'Nutrition',
                              done: _completedToday.contains('food'),
                              onTap: () => _toggleChecklistItem('food'),
                            ),
                            _DailyCareChip(
                              icon: Icons.menu_book_rounded,
                              label: 'Lesson (${completedLessons.length}/5)',
                              done: _completedToday.contains('lesson'),
                              onTap: () => _toggleChecklistItem('lesson'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Quick Action Bento Grid: Ask Asha (waving), Mind Dump, Nutrition, MamaGrow
                  Row(
                    children: [
                      Expanded(
                        child: _QuickBentoTile(
                          color: DigiMamaColors.mintPill,
                          icon: Icons.mic_rounded,
                          mascotAsset: AshaMood.waveHello.assetPath,
                          label: strings.askAsha,
                          onTap: widget.onOpenAsha,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickBentoTile(
                          color: DigiMamaColors.coralCard,
                          icon: Icons.spa_outlined,
                          label: 'Mind Dump',
                          onTap: widget.onOpenMindDump,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickBentoTile(
                          color: DigiMamaColors.skyCard,
                          icon: Icons.restaurant_rounded,
                          label: strings.nutritionTab,
                          onTap: widget.onOpenNutrition,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickBentoTile(
                          color: DigiMamaColors.butterCard,
                          icon: Icons.savings_rounded,
                          label: 'MamaGrow',
                          onTap: widget.onOpenEmpowerment,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            DigiMamaFloatingBottomNav(
              activeTab: DigiMamaNavTab.home,
              onSelect: widget.onSelectTab,
              labels: navLabels,
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyCareChip extends StatelessWidget {
  const _DailyCareChip({
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DigiMamaRadii.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: done ? DigiMamaColors.lightMint : DigiMamaColors.canvas,
          borderRadius: BorderRadius.circular(DigiMamaRadii.pill),
          border: Border.all(
            color: done ? DigiMamaColors.primaryTeal : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              done ? Icons.check_circle_rounded : icon,
              size: 16,
              color: done
                  ? DigiMamaColors.primaryTeal
                  : DigiMamaColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: DigiMamaTypography.caption(
                color: done
                    ? DigiMamaColors.primaryTeal
                    : DigiMamaColors.charcoal,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickBentoTile extends StatelessWidget {
  const _QuickBentoTile({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
    this.mascotAsset,
  });

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? mascotAsset;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DigiMamaRadii.milestoneCard),
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(DigiMamaRadii.milestoneCard),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (mascotAsset != null)
                Image.asset(
                  mascotAsset!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.contain,
                )
              else
                Icon(icon, size: 26, color: DigiMamaColors.charcoal),
              const SizedBox(height: 6),
              Text(
                label,
                style: DigiMamaTypography.caption(
                  color: DigiMamaColors.charcoal,
                ).copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
