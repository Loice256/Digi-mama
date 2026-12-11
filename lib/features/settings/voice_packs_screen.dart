import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/design_system/digimama_widgets.dart';
import '../../core/theme/digimama_colors.dart';
import '../../core/theme/digimama_theme.dart';
import '../../core/theme/digimama_typography.dart';
import '../../core/voice/voice_engine.dart';
import '../../shared/providers/app_providers.dart';

/// Transparent Offline Voice & Language Pack Manager for English, Luganda, Swahili.
class VoicePacksScreen extends ConsumerWidget {
  const VoicePacksScreen({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs = ref.watch(voicePacksProvider);

    return Scaffold(
      backgroundColor: DigiMamaColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DigiMamaCircleIconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 22),
                    onTap: onBack,
                    semanticLabel: 'Back',
                    size: 48,
                  ),
                  Text('Offline Voice Packs', style: DigiMamaTypography.subtitle()),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                children: [
                  Text(
                    'Core English, Luganda, and Swahili UI & health guides are already built in offline. Optional voice packs add speech recognition and audio guidance while keeping the base app small.',
                    style: DigiMamaTypography.body(
                      color: DigiMamaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...packs.map((pack) {
                    final isInstalled =
                        pack.status == VoicePackStatus.bundledCore ||
                            pack.status == VoicePackStatus.installed;
                    final isDownloading =
                        pack.status == VoicePackStatus.downloading;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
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
                                  pack.title,
                                  style: DigiMamaTypography.bodyMedium()
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isInstalled
                                      ? DigiMamaColors.lightMint
                                      : DigiMamaColors.canvas,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${pack.sizeMb.toStringAsFixed(1)} MB',
                                  style: DigiMamaTypography.caption(
                                    color: isInstalled
                                        ? DigiMamaColors.primaryTeal
                                        : DigiMamaColors.textSecondary,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _metaRow('STT', pack.sttStrategy),
                          _metaRow('TTS', pack.ttsStrategy),
                          _metaRow('Source', '${pack.source} (${pack.license})'),
                          _metaRow('Format', '${pack.modelFormat} · v${pack.version}'),
                          _metaRow('Limitations', pack.qualityLimitations),
                          const SizedBox(height: 12),
                          if (isDownloading)
                            const LinearProgressIndicator(
                              color: DigiMamaColors.primaryTeal,
                            )
                          else if (pack.status == VoicePackStatus.bundledCore)
                            Text(
                              'Included in base app · Ready offline',
                              style: DigiMamaTypography.caption(
                                color: DigiMamaColors.primaryTeal,
                              ).copyWith(fontWeight: FontWeight.w600),
                            )
                          else if (pack.status == VoicePackStatus.installed)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pack configured for offline fallback',
                                  style: DigiMamaTypography.caption(
                                    color: DigiMamaColors.primaryTeal,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                                TextButton(
                                  onPressed: () => ref
                                      .read(voicePacksProvider.notifier)
                                      .removePack(pack.id),
                                  child: const Text('Remove'),
                                ),
                              ],
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => ref
                                    .read(voicePacksProvider.notifier)
                                    .startSimulatedPackInstall(pack.id),
                                child: const Text('Prepare Offline Pack'),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: DigiMamaTypography.caption(
                color: DigiMamaColors.textPrimary,
              ).copyWith(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            TextSpan(
              text: value,
              style: DigiMamaTypography.caption(
                color: DigiMamaColors.textSecondary,
              ).copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
