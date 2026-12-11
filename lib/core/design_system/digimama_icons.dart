import 'package:flutter/material.dart';

/// Custom vector icon library matching `code/src/components/Icons.tsx`
/// stroke weight, proportions, and rounded geometry.
class DigiMamaIcon extends StatelessWidget {
  const DigiMamaIcon({
    super.key,
    required this.painter,
    this.size = 22,
  });

  final CustomPainter painter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: painter),
    );
  }
}

Paint _strokePaint(Color color, double strokeWidth, double scale) {
  return Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth * scale
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}

Paint _fillPaint(Color color) {
  return Paint()
    ..color = color
    ..style = PaintingStyle.fill;
}

/// Medical asterisk icon used in the "AI Smart Pregnancy Insights" bar.
class MedicalAsteriskIcon extends StatelessWidget {
  const MedicalAsteriskIcon({
    super.key,
    this.size = 24,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DigiMamaIcon(
      size: size,
      painter: _MedicalAsteriskPainter(color),
    );
  }
}

class _MedicalAsteriskPainter extends CustomPainter {
  const _MedicalAsteriskPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = _strokePaint(color, 2.1, s);
    canvas.drawLine(Offset(12 * s, 4 * s), Offset(12 * s, 20 * s), paint);
    canvas.drawLine(Offset(5.07 * s, 8 * s), Offset(18.93 * s, 16 * s), paint);
    canvas.drawLine(Offset(18.93 * s, 8 * s), Offset(5.07 * s, 16 * s), paint);
  }

  @override
  bool shouldRepaint(covariant _MedicalAsteriskPainter old) => old.color != color;
}

/// Fetus outline icon used in the left tilted frosted glass card.
class FetusOutlineIcon extends StatelessWidget {
  const FetusOutlineIcon({
    super.key,
    this.size = 18,
    this.color = const Color(0xFF14171A),
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DigiMamaIcon(
      size: size,
      painter: _FetusOutlinePainter(color),
    );
  }
}

class _FetusOutlinePainter extends CustomPainter {
  const _FetusOutlinePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = _strokePaint(color, 1.65, s);
    canvas.drawCircle(Offset(12 * s, 12 * s), 9 * s, paint);
    canvas.drawCircle(Offset(10.8 * s, 8.7 * s), 2.1 * s, paint);
    final body = Path()
      ..moveTo(12.8 * s, 10.6 * s)
      ..cubicTo(14.7 * s, 11.3 * s, 15.6 * s, 13.4 * s, 14.7 * s, 15.3 * s)
      ..cubicTo(14.0 * s, 16.8 * s, 12.0 * s, 17.3 * s, 10.5 * s, 16.4 * s)
      ..cubicTo(9.7 * s, 15.9 * s, 9.3 * s, 15.0 * s, 9.6 * s, 14.2 * s);
    canvas.drawPath(body, paint);
    final arm = Path()
      ..moveTo(9.6 * s, 12.2 * s)
      ..quadraticBezierTo(10.6 * s, 12.7 * s, 11.5 * s, 12.3 * s);
    canvas.drawPath(arm, paint);
  }

  @override
  bool shouldRepaint(covariant _FetusOutlinePainter old) => old.color != color;
}

/// Friendly assistant bot icon used in the Coral Pink Bento card.
class AssistantBotIcon extends StatelessWidget {
  const AssistantBotIcon({
    super.key,
    this.size = 23,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DigiMamaIcon(
      size: size,
      painter: _AssistantBotPainter(color),
    );
  }
}

class _AssistantBotPainter extends CustomPainter {
  const _AssistantBotPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final stroke = _strokePaint(color, 1.75, s);
    final fill = _fillPaint(color);
    canvas.drawLine(Offset(12 * s, 4.5 * s), Offset(12 * s, 6.5 * s), stroke);
    canvas.drawCircle(Offset(12 * s, 3.5 * s), 1.0 * s, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5 * s, 7 * s, 14 * s, 11 * s),
        Radius.circular(5 * s),
      ),
      stroke,
    );
    canvas.drawCircle(Offset(9.5 * s, 12.2 * s), 1.15 * s, fill);
    canvas.drawCircle(Offset(14.5 * s, 12.2 * s), 1.15 * s, fill);
    final smile = Path()
      ..moveTo(9.7 * s, 15.1 * s)
      ..quadraticBezierTo(12 * s, 16.5 * s, 14.3 * s, 15.1 * s);
    canvas.drawPath(smile, stroke);
    canvas.drawLine(Offset(3.5 * s, 11.5 * s), Offset(3.5 * s, 13.5 * s), stroke);
    canvas.drawLine(Offset(20.5 * s, 11.5 * s), Offset(20.5 * s, 13.5 * s), stroke);
  }

  @override
  bool shouldRepaint(covariant _AssistantBotPainter old) => old.color != color;
}

/// Baby smile icon used in the Butter Yellow Bento card and Asha prompts.
class BabySmileIcon extends StatelessWidget {
  const BabySmileIcon({
    super.key,
    this.size = 23,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DigiMamaIcon(
      size: size,
      painter: _BabySmilePainter(color),
    );
  }
}

class _BabySmilePainter extends CustomPainter {
  const _BabySmilePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final stroke = _strokePaint(color, 1.75, s);
    final fill = _fillPaint(color);
    canvas.drawCircle(Offset(12 * s, 12.5 * s), 7 * s, stroke);
    final curl = Path()
      ..moveTo(12 * s, 5.5 * s)
      ..cubicTo(11.4 * s, 4.1 * s, 12.4 * s, 3.0 * s, 13.8 * s, 3.2 * s)
      ..cubicTo(14.3 * s, 3.3 * s, 14.6 * s, 3.8 * s, 14.4 * s, 4.3 * s);
    canvas.drawPath(curl, stroke);
    canvas.drawCircle(Offset(9.6 * s, 11.8 * s), 0.9 * s, fill);
    canvas.drawCircle(Offset(14.4 * s, 11.8 * s), 0.9 * s, fill);
    final smile = Path()
      ..moveTo(9.8 * s, 14.8 * s)
      ..quadraticBezierTo(12 * s, 16.3 * s, 14.2 * s, 14.8 * s);
    canvas.drawPath(smile, stroke);
  }

  @override
  bool shouldRepaint(covariant _BabySmilePainter old) => old.color != color;
}
