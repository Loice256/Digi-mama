import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/design_system/digimama_widgets.dart';
import '../../core/theme/digimama_colors.dart';
import '../../core/theme/digimama_theme.dart';
import '../../core/theme/digimama_typography.dart';
import '../../shared/data/digimama_content.dart';
import '../../shared/models/maternal_models.dart';
import '../../shared/providers/app_providers.dart';

/// Faithfully migrated Doctors / Care Navigation directory with offline search,
/// filters, verified provider profiles, and honest local appointment request queueing.
class CareScreen extends ConsumerStatefulWidget {
  const CareScreen({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<DigiMamaNavTab> onSelectTab;

  @override
  ConsumerState<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends ConsumerState<CareScreen> {
  String _query = '';
  String _activeFilter = 'All';
  static const _filters = ['All', 'Doctor', 'Midwife', 'Clinic', 'Hospital'];

  Future<void> _callProvider(String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Facility phone copied: $phone')),
    );
  }

  void _openProviderSheet(CareProviderProfile provider) {
    showDigiMamaSheet(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  provider.imageAsset,
                  width: 74,
                  height: 74,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: DigiMamaColors.lightMint,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'Verified directory entry',
                        style: DigiMamaTypography.caption(
                          color: DigiMamaColors.primaryTeal,
                        ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(provider.name, style: DigiMamaTypography.cardTitle()),
                    Text(
                      provider.specialty,
                      style: DigiMamaTypography.caption(
                        color: DigiMamaColors.primaryTeal,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(provider.bio, style: DigiMamaTypography.body()),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DigiMamaColors.canvas,
              borderRadius: BorderRadius.circular(DigiMamaRadii.innerCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.facility,
                  style: DigiMamaTypography.bodyMedium()
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                Text(provider.location, style: DigiMamaTypography.caption()),
                const SizedBox(height: 4),
                Text(
                  provider.consultationModes.join(' · '),
                  style: DigiMamaTypography.caption(
                    color: DigiMamaColors.primaryTeal,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Contact: ${provider.phone}',
                  style: DigiMamaTypography.caption(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _openBookingSheet(provider);
                  },
                  child: const Text('Request Visit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _callProvider(provider.phone),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DigiMamaColors.lightMint,
                    foregroundColor: DigiMamaColors.primaryTeal,
                  ),
                  child: const Text('Call Facility'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openBookingSheet(CareProviderProfile provider) {
    var selectedSlot = 'Tomorrow · 10:30 AM';
    var savedLocally = false;

    showDigiMamaSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          if (savedLocally) {
            return Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: DigiMamaColors.lightMint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: DigiMamaColors.primaryTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Saved to your CareLoop',
                  style: DigiMamaTypography.cardTitle(),
                ),
                const SizedBox(height: 6),
                Text(
                  '${provider.name} ($selectedSlot) is saved locally and queued for clinic confirmation when online. For urgent care, call ${provider.phone} directly.',
                  textAlign: TextAlign.center,
                  style: DigiMamaTypography.caption(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      widget.onSelectTab(DigiMamaNavTab.journey);
                    },
                    child: const Text('View Care Journey'),
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('REQUEST CONSULTATION', style: DigiMamaTypography.overline()),
              const SizedBox(height: 4),
              Text(provider.name, style: DigiMamaTypography.cardTitle()),
              Text(provider.facility, style: DigiMamaTypography.caption()),
              const SizedBox(height: 14),
              Row(
                children: [
                  'Tomorrow · 10:30 AM',
                  'Tomorrow · 2:30 PM',
                ].map((slot) {
                  final active = selectedSlot == slot;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => setModalState(() => selectedSlot = slot),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: active
                                ? DigiMamaColors.lightMint
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: active
                                  ? DigiMamaColors.primaryTeal
                                  : DigiMamaColors.divider,
                            ),
                          ),
                          child: Text(
                            slot,
                            style: DigiMamaTypography.caption(
                              color: DigiMamaColors.textPrimary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  await ref.read(appointmentsProvider.notifier).addAppointment(
                        title: 'Consultation with ${provider.name}',
                        facility: provider.facility,
                        timingLabel: 'Requested · $selectedSlot',
                        detail:
                            'Saved locally in CareLoop. Live clinic confirmation requires online sync or calling ${provider.phone}.',
                      );
                  setModalState(() => savedLocally = true);
                },
                child: const Text('Save Request & Set Reminder'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final filtered = DigiMamaContent.providers.where((p) {
      final matchesFilter = _activeFilter == 'All' || p.type == _activeFilter;
      final hay =
          '${p.name} ${p.specialty} ${p.facility} ${p.location}'.toLowerCase();
      return matchesFilter && hay.contains(_query.toLowerCase());
    }).toList();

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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(strings.verifiedCare, style: DigiMamaTypography.overline()),
                  const SizedBox(height: 2),
                  Text(
                    strings.findCareYouCanTrust,
                    style: DigiMamaTypography.pageTitle(),
                  ),
                  const SizedBox(height: 14),

                  // Search Pill
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(DigiMamaRadii.pill),
                      boxShadow: DigiMamaShadows.softCard,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: DigiMamaColors.textSubtle,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (val) => setState(() => _query = val),
                            decoration: InputDecoration(
                              hintText: strings.searchProvidersHint,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter Pills
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final f = _filters[idx];
                        final active = _activeFilter == f;
                        return ChoiceChip(
                          label: Text(f),
                          selected: active,
                          onSelected: (_) => setState(() => _activeFilter = f),
                          selectedColor: DigiMamaColors.charcoal,
                          backgroundColor: Colors.white,
                          labelStyle: DigiMamaTypography.caption(
                            color: active
                                ? Colors.white
                                : DigiMamaColors.textMuted,
                          ).copyWith(fontWeight: FontWeight.w600),
                          shape: const StadiumBorder(),
                          side: BorderSide.none,
                          showCheckmark: false,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Provider Cards
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(DigiMamaRadii.milestoneCard),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'No matching providers',
                            style: DigiMamaTypography.bodyMedium()
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another filter or request a callback from Mama Support.',
                            textAlign: TextAlign.center,
                            style: DigiMamaTypography.caption(),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map(
                      (provider) => Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(DigiMamaRadii.bentoCard),
                          boxShadow: DigiMamaShadows.softCard,
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => _openProviderSheet(provider),
                                  borderRadius: BorderRadius.circular(20),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.asset(
                                      provider.imageAsset,
                                      width: 82,
                                      height: 94,
                                      fit: BoxFit.cover,
                                      semanticLabel: provider.name,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: DigiMamaColors.lightMint,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: Text(
                                          'Verified offline directory',
                                          style: DigiMamaTypography.caption(
                                            color: DigiMamaColors.primaryTeal,
                                          ).copyWith(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        provider.name,
                                        style: DigiMamaTypography.subtitle()
                                            .copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        provider.specialty,
                                        style: DigiMamaTypography.caption(
                                          color: DigiMamaColors.primaryTeal,
                                        ).copyWith(fontWeight: FontWeight.w500),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 14,
                                            color: DigiMamaColors.textSubtle,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              provider.facility,
                                              style: DigiMamaTypography.caption(
                                                color: DigiMamaColors.textSubtle,
                                              ).copyWith(fontSize: 11.5),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: DigiMamaColors.canvas),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    provider.experience,
                                    style: DigiMamaTypography.caption(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    provider.availableLabel,
                                    style: DigiMamaTypography.caption(
                                      color: DigiMamaColors.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _openBookingSheet(provider),
                                    child: Text(strings.requestVisit),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _openProviderSheet(provider),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: DigiMamaColors.lightMint,
                                      foregroundColor:
                                          DigiMamaColors.primaryTeal,
                                    ),
                                    child: Text(strings.viewProfile),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),
                  DigiMamaUrgentBanner(
                    title: strings.urgentTitle,
                    body: strings.urgentBody,
                  ),
                ],
              ),
            ),
            DigiMamaFloatingBottomNav(
              activeTab: DigiMamaNavTab.care,
              onSelect: widget.onSelectTab,
              labels: navLabels,
            ),
          ],
        ),
      ),
    );
  }
}
