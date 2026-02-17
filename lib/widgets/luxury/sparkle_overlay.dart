import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/luxury_colors.dart';

/// Subtle animated diamond sparkle overlay for luxury backgrounds
class SparkleOverlay extends StatefulWidget {
  final Widget child;
  final int sparkleCount;

  const SparkleOverlay({
    super.key,
    required this.child,
    this.sparkleCount = 12,
  });

  @override
  State<SparkleOverlay> createState() => _SparkleOverlayState();
}

class _SparkleOverlayState extends State<SparkleOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Sparkle> _sparkles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    for (int i = 0; i < widget.sparkleCount; i++) {
      _sparkles.add(_Sparkle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        delay: _random.nextDouble(),
        size: 2 + _random.nextDouble() * 3,
      ));
    }
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _SparklePainter(
                  sparkles: _sparkles,
                  progress: _controller.value,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Sparkle {
  final double x;
  final double y;
  final double delay;
  final double size;

  _Sparkle({
    required this.x,
    required this.y,
    required this.delay,
    required this.size,
  });
}

class _SparklePainter extends CustomPainter {
  final List<_Sparkle> sparkles;
  final double progress;

  _SparklePainter({required this.sparkles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in sparkles) {
      final phase = (progress + s.delay) % 1.0;
      final opacity = (math.sin(phase * math.pi) * 0.6 + 0.2).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = LuxuryColors.metallicGold.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      final x = s.x * size.width;
      final y = s.y * size.height;
      canvas.drawCircle(Offset(x, y), s.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
