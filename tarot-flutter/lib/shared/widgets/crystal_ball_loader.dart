import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A pulsing, glowing crystal-ball loading animation with a Thai caption.
class CrystalBallLoader extends StatefulWidget {
  final String message;
  final double size;

  const CrystalBallLoader({
    super.key,
    this.message = 'กำลังเปิดไพ่...',
    this.size = 140,
  });

  @override
  State<CrystalBallLoader> createState() => _CrystalBallLoaderState();
}

class _CrystalBallLoaderState extends State<CrystalBallLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final pulse = 0.85 + 0.15 * math.sin(_c.value * 2 * math.pi);
            return CustomPaint(
              size: Size.square(widget.size),
              painter: _CrystalBallPainter(_c.value, pulse),
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          widget.message,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      ],
    );
  }
}

class _CrystalBallPainter extends CustomPainter {
  final double t; // 0..1 rotation phase
  final double pulse; // glow scale

  _CrystalBallPainter(this.t, this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2.4;

    // Outer glow.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.purple.withValues(alpha: 0.5 * pulse),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.8 * pulse));
    canvas.drawCircle(center, r * 1.8 * pulse, glow);

    // Orb body.
    final orb = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          AppColors.goldSoft.withValues(alpha: 0.9),
          AppColors.purple.withValues(alpha: 0.8),
          AppColors.purpleDeep,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, orb);

    // Rotating sparkles.
    final sparkle = Paint()..color = AppColors.gold.withValues(alpha: 0.9);
    for (var i = 0; i < 5; i++) {
      final a = t * 2 * math.pi + i * (2 * math.pi / 5);
      final pr = r * 0.6;
      final p = center + Offset(math.cos(a) * pr, math.sin(a) * pr);
      canvas.drawCircle(p, 2.5, sparkle);
    }

    // Base stand.
    final base = Paint()..color = AppColors.surfaceHigh;
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + r + 8),
        width: r * 1.1,
        height: 12,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(baseRect, base);
  }

  @override
  bool shouldRepaint(covariant _CrystalBallPainter old) =>
      old.t != t || old.pulse != pulse;
}
