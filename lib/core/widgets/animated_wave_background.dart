import 'package:flutter/widgets.dart';
import 'painters/wave_painter.dart';

class AnimatedWaveBackground extends StatefulWidget {
  final double fillPercent;
  final Widget? child;

  const AnimatedWaveBackground({super.key, this.fillPercent = 0.5, this.child});

  @override
  State<AnimatedWaveBackground> createState() => _AnimatedWaveBackgroundState();
}

class _AnimatedWaveBackgroundState extends State<AnimatedWaveBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: WaveBackgroundPainter(
            animationValue: _controller.value,
            fillPercent: widget.fillPercent,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
