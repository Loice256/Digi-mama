import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/digimama_colors.dart';
import 'asha_controller.dart';

/// Expressive 15-pose animated Asha mascot driven by `AshaController`.
///
/// Renders the exact 15 transparent 3D Asha poses with smooth spring-scale
/// transitions and continuous pose-aware living motion (breathing, waving sway,
/// happy jump bounce, listening groove, thinking float, celebration pop,
/// gentle reassuring pulse), plus interactive tap reactions.
class AshaMascot extends StatefulWidget {
  const AshaMascot({
    super.key,
    required this.controller,
    this.size = 190,
    this.interactive = true,
    this.onTap,
  });

  final AshaController controller;
  final double size;
  final bool interactive;
  final VoidCallback? onTap;

  @override
  State<AshaMascot> createState() => _AshaMascotState();
}

class _AshaMascotState extends State<AshaMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motionCtrl;
  int _tapCycle = 0;

  @override
  void initState() {
    super.initState();
    _motionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
    widget.controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant AshaMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _motionCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.interactive) return;
    _tapCycle = (_tapCycle + 1) % 3;
    switch (_tapCycle) {
      case 0:
        widget.controller.waveHello();
      case 1:
        widget.controller.happyJump();
      default:
        widget.controller.encourage();
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final mood = widget.controller.currentMood;
    final size = widget.size;

    return Semantics(
      label: 'Asha companion, ${mood.name}',
      button: widget.interactive,
      child: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.translucent,
        child: SizedBox(
          width: size,
          height: size,
          child: AnimatedBuilder(
            animation: _motionCtrl,
            builder: (context, child) {
              final t = reduceMotion ? 0.0 : _motionCtrl.value;
              final twoPi = math.pi * 2;
              final wave = math.sin(t * twoPi);

              double dy = -2.2 * wave;
              double angle = 0.018 * wave;
              double scaleX = 1.0 - 0.012 * wave;
              double scaleY = 1.0 + 0.022 * wave;

              switch (mood) {
                case AshaMood.idle:
                  break;
                case AshaMood.waveHello:
                case AshaMood.goodbye:
                  angle = 0.055 * math.sin(t * twoPi * 2);
                  dy = -3.5 * math.sin(t * twoPi * 2).abs();
                  break;
                case AshaMood.happyJump:
                  dy = -10.0 * math.sin(t * twoPi * 2).abs();
                  scaleY = 1.0 + 0.045 * math.sin(t * twoPi * 2);
                  scaleX = 1.0 - 0.025 * math.sin(t * twoPi * 2);
                  break;
                case AshaMood.celebrating:
                case AshaMood.milestoneCelebration:
                  dy = -8.5 * math.sin(t * twoPi * 3).abs();
                  angle = 0.045 * math.sin(t * twoPi * 3);
                  scaleY = 1.0 + 0.04 * math.sin(t * twoPi * 3);
                  break;
                case AshaMood.listening:
                  angle = 0.04 * math.sin(t * twoPi * 2);
                  dy = -2.5 * math.sin(t * twoPi * 2).abs();
                  break;
                case AshaMood.thinking:
                case AshaMood.askingQuestion:
                  dy = -3.5 * wave;
                  angle = 0.03 * math.sin(t * twoPi);
                  break;
                case AshaMood.speaking:
                case AshaMood.welcome:
                  dy = -3.2 * math.sin(t * twoPi * 3).abs();
                  angle = 0.035 * math.sin(t * twoPi * 3);
                  scaleY = 1.0 + 0.03 * math.sin(t * twoPi * 3);
                  break;
                case AshaMood.encouraging:
                case AshaMood.pointToProgress:
                case AshaMood.showingReminder:
                  dy = -4.0 * math.sin(t * twoPi * 2).abs();
                  angle = 0.03 * math.sin(t * twoPi * 2);
                  break;
                case AshaMood.reassuring:
                case AshaMood.sadConcerned:
                  dy = -1.5 * wave;
                  angle = 0.022 * wave;
                  scaleY = 1.0 + 0.015 * wave;
                  break;
              }

              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  if (mood == AshaMood.listening && !reduceMotion)
                    _ListeningRing(progress: t, size: size * 0.92),
                  Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.rotate(
                      angle: angle,
                      alignment: Alignment.bottomCenter,
                      child: Transform(
                        alignment: Alignment.bottomCenter,
                        transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                        child: child,
                      ),
                    ),
                  ),
                ],
              );
            },
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: Image.asset(
                mood.assetPath,
                key: ValueKey(mood.assetPath),
                width: size,
                height: size,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListeningRing extends StatelessWidget {
  const _ListeningRing({required this.progress, required this.size});
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = 0.84 + 0.24 * progress;
    final opacity = (1.0 - progress).clamp(0.0, 0.4);
    return Transform.scale(
      scale: scale,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: DigiMamaColors.mintTop.withValues(alpha: opacity),
            width: 3,
          ),
          color: DigiMamaColors.mintTop.withValues(alpha: opacity * 0.16),
        ),
      ),
    );
  }
}
