import 'dart:math';
import 'package:flutter/widgets.dart';
import '../../constants/app_colors.dart';

class WaveBackgroundPainter extends CustomPainter {
  final double animationValue;
  final double fillPercent;
  final Color? color1;
  final Color? color2;

  WaveBackgroundPainter({
    required this.animationValue,
    this.fillPercent = 0.5,
    this.color1,
    this.color2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c1 = color1 ?? AppColors.electricIndigo;
    final c2 = color2 ?? AppColors.aquaCyan;

    // Background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.deepNavy, Color(0xFF0D1230)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Wave 1 (back)
    _drawWave(
      canvas,
      size,
      amplitude: 20,
      frequency: 1.5,
      phase: animationValue * 2 * pi,
      yOffset: size.height * (1 - fillPercent) + 10,
      paint: Paint()
        ..shader = LinearGradient(
          colors: [c1.withValues(alpha: 0.3), c2.withValues(alpha: 0.3)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Wave 2 (front)
    _drawWave(
      canvas,
      size,
      amplitude: 15,
      frequency: 2.0,
      phase: animationValue * 2 * pi + pi / 3,
      yOffset: size.height * (1 - fillPercent),
      paint: Paint()
        ..shader = LinearGradient(
          colors: [c1.withValues(alpha: 0.5), c2.withValues(alpha: 0.5)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double amplitude,
    required double frequency,
    required double phase,
    required double yOffset,
    required Paint paint,
  }) {
    final path = Path();
    path.moveTo(0, yOffset);

    for (double x = 0; x <= size.width; x++) {
      final y =
          yOffset +
          amplitude * sin(frequency * 2 * pi * x / size.width + phase);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WaveBackgroundPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue ||
      fillPercent != oldDelegate.fillPercent;
}
