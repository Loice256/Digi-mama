import 'package:flutter/material.dart';
import '../../features/asha/asha_controller.dart';
import '../theme/digimama_colors.dart';
import '../theme/digimama_typography.dart';

/// WhatsApp Meta-style floating Asha & SOS action buttons rendered across screens.
class FloatingAshaSosCluster extends StatelessWidget {
  const FloatingAshaSosCluster({
    super.key,
    required this.showAsha,
    required this.showSos,
    required this.bottomOffset,
    required this.onTapAsha,
    required this.onTapSos,
  });

  final bool showAsha;
  final bool showSos;
  final double bottomOffset;
  final VoidCallback onTapAsha;
  final VoidCallback onTapSos;

  @override
  Widget build(BuildContext context) {
    if (!showAsha && !showSos) return const SizedBox.shrink();

    return Positioned.fill(
      child: SafeArea(
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: EdgeInsets.only(right: 16, bottom: bottomOffset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showSos)
                  Semantics(
                    button: true,
                    label: 'SOS Emergency',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTapSos,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFEF4444),
                                Color(0xFFB91C1C),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x52DC2626),
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'SOS',
                            style: DigiMamaTypography.caption(
                              color: Colors.white,
                            ).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (showSos && showAsha) const SizedBox(height: 10),
                if (showAsha)
                  Semantics(
                    button: true,
                    label: 'Open Asha companion',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTapAsha,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                DigiMamaColors.mintTop,
                                DigiMamaColors.primaryTeal,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x38087E8B),
                                blurRadius: 18,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(3),
                            child: ClipOval(
                              child: Image.asset(
                                AshaMood.waveHello.assetPath,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
