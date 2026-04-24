import 'dart:math';
import 'package:flutter/widgets.dart';
import '../../constants/app_colors.dart';

class BlobPainter extends CustomPainter {
  final double animationValue;
  final Color color;
  final double radius;

  BlobPainter({
    required this.animationValue,
    this.color = AppColors.electricIndigo,
    this.radius = 100,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.4), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5));

    final path = Path();
    const points = 6;

    for (int i = 0; i <= points; i++) {
      final angle = (i / points) * 2 * pi;
      final wobble = sin(animationValue * 2 * pi + angle * 2) * radius * 0.15;
      final r = radius + wobble;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prevAngle = ((i - 1) / points) * 2 * pi;
        final prevWobble =
            sin(animationValue * 2 * pi + prevAngle * 2) * radius * 0.15;
        final prevR = radius + prevWobble;
        final cp1x = center.dx + prevR * 1.1 * cos(prevAngle + pi / points / 2);
        final cp1y = center.dy + prevR * 1.1 * sin(prevAngle + pi / points / 2);
        final cp2x = center.dx + r * 1.1 * cos(angle - pi / points / 2);
        final cp2y = center.dy + r * 1.1 * sin(angle - pi / points / 2);
        path.cubicTo(cp1x, cp1y, cp2x, cp2y, x, y);
      }
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BlobPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}
