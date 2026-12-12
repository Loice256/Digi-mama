import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calling/call_launcher.dart';
import '../../core/design_system/digimama_widgets.dart';
import '../../core/theme/digimama_colors.dart';
import '../../core/theme/digimama_typography.dart';
import '../../shared/data/digimama_content.dart';
import '../../shared/providers/app_providers.dart';

const _whatsAppGreen = Color(0xFF25D366);

/// Opens Asha's "Video call" sheet: the mother's care team and the loved
/// ones she saved for SOS, each with a phone video call and a WhatsApp
/// video option. Calls go through the same native bridge as SOS.
Future<void> showAshaVideoCallSheet(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  return showDigiMamaSheet<void>(
    context: context,
    builder: (sheetContext) => _VideoCallSheet(messenger: messenger),
  );
}

class _VideoCallSheet extends ConsumerWidget {
  const _VideoCallSheet({required this.messenger});

  final ScaffoldMessengerState messenger;

  Future<void> _call(
    BuildContext context,
    String name,
    String phone,
    VideoCallVia via,
  ) async {
    final outcome = await CallLauncher.videoCall(phone, via);
    if (outcome == CallLaunchResult.invalid) return;
    if (context.mounted) Navigator.of(context).pop();
    final how = via == VideoCallVia.whatsapp ? 'WhatsApp' : 'video call';
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F2429),
        content: Text(
          outcome == CallLaunchResult.opened
              ? 'Opening $how with $name ($phone)'
              : 'Video calling is not available here. $name\'s number '
                    'is copied: $phone',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(emergencyContactsProvider);
    final careTeam = DigiMamaContent.providers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: DigiMamaColors.lightMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.videocam_rounded,
                color: DigiMamaColors.primaryTeal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Video call', style: DigiMamaTypography.cardTitle()),
                  Text(
                    'See your care team or a loved one face to face.',
                    style: DigiMamaTypography.caption(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text('YOUR CARE TEAM', style: DigiMamaTypography.overline()),
        const SizedBox(height: 8),
        for (final p in careTeam)
          _ContactRow(
            name: p.name,
            subtitle: '${p.type} · ${p.facility}',
            imageAsset: p.imageAsset,
            onVideo: () => _call(context, p.name, p.phone, VideoCallVia.phone),
            onWhatsApp: () =>
                _call(context, p.name, p.phone, VideoCallVia.whatsapp),
          ),
        const SizedBox(height: 14),
        Text('YOUR LOVED ONES', style: DigiMamaTypography.overline()),
        const SizedBox(height: 8),
        if (contacts.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DigiMamaColors.canvas,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Loved ones you save on the SOS page appear here, ready for '
              'a video call.',
              style: DigiMamaTypography.caption(),
            ),
          )
        else
          for (final c in contacts)
            _ContactRow(
              name: c.name,
              subtitle: '${c.relationship} · ${c.phone}',
              onVideo: () =>
                  _call(context, c.name, c.phone, VideoCallVia.phone),
              onWhatsApp: () =>
                  _call(context, c.name, c.phone, VideoCallVia.whatsapp),
            ),
        const SizedBox(height: 12),
        Text(
          'Phone video calls need a network and phone that support them. '
          'WhatsApp opens the chat; tap the camera icon there to start video.',
          style: DigiMamaTypography.caption(
            color: DigiMamaColors.textSubtle,
          ).copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.name,
    required this.subtitle,
    required this.onVideo,
    required this.onWhatsApp,
    this.imageAsset,
  });

  final String name;
  final String subtitle;
  final String? imageAsset;
  final VoidCallback onVideo;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
        decoration: BoxDecoration(
          color: DigiMamaColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: DigiMamaColors.borderSubtle),
        ),
        child: Row(
          children: [
            ClipOval(
              child: imageAsset != null
                  ? Image.asset(
                      imageAsset!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 44,
                      height: 44,
                      color: DigiMamaColors.lightMint,
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: DigiMamaTypography.bodyMedium(
                          color: DigiMamaColors.primaryTeal,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: DigiMamaTypography.bodyMedium(
                      color: DigiMamaColors.textHeading,
                    ).copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: DigiMamaTypography.caption(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            _RoundAction(
              label: 'Video call $name',
              icon: Icons.videocam_rounded,
              color: DigiMamaColors.primaryTeal,
              onTap: onVideo,
            ),
            const SizedBox(width: 8),
            _RoundAction(
              label: 'WhatsApp video call $name',
              icon: Icons.chat_rounded,
              color: _whatsAppGreen,
              onTap: onWhatsApp,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: Colors.white, size: 21),
          ),
        ),
      ),
    );
  }
}
