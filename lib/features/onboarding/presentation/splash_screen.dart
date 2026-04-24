import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/painters/wave_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _waveController, curve: const Interval(0, 0.4)),
    );

    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final hasOnboarded = prefs.getBool('has_onboarded') ?? false;
    if (!mounted) return;
    if (hasOnboarded) {
      context.go('/dashboard');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.deepNavy,
      child: Stack(
        children: [
          // Animated wave background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, child) {
                return CustomPaint(
                  painter: WaveBackgroundPainter(
                    animationValue: _waveController.value,
                    fillPercent: 0.35,
                  ),
                );
              },
            ),
          ),
          // Logo + text
          Center(
            child: FadeTransition(
              opacity: _fadeIn,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // W logo
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CustomPaint(
                      painter: _WLogoPainter(progress: _waveController),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Wavlet',
                    style: AppTypography.h1.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Feel your finances flow',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WLogoPainter extends CustomPainter {
  final Animation<double> progress;

  _WLogoPainter({required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw W shape
    final wPaint = Paint()
      ..color = AppColors.pureWhite
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final wPath = Path()
      ..moveTo(w * 0.1, h * 0.2)
      ..lineTo(w * 0.3, h * 0.8)
      ..lineTo(w * 0.5, h * 0.4)
      ..lineTo(w * 0.7, h * 0.8)
      ..lineTo(w * 0.9, h * 0.2);

    canvas.drawPath(wPath, wPaint);

    // Draw wave through middle
    final wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.electricIndigo, AppColors.aquaCyan],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final wavePath = Path();
    final waveY = h * 0.5;
    final phase = progress.value * 2 * pi;

    for (double x = 0; x <= w; x++) {
      final y = waveY + sin(x / w * 4 * pi + phase) * 8;
      if (x == 0) {
        wavePath.moveTo(x, y);
      } else {
        wavePath.lineTo(x, y);
      }
    }

    canvas.drawPath(wavePath, wavePaint);
  }

  @override
  bool shouldRepaint(_WLogoPainter oldDelegate) => true;
}
