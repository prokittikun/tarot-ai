import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/tarot_models.dart';

/// A tarot card that flips from its back to its face.
///
/// When [revealed] is true it animates a Y-axis flip to the face. If a face
/// asset exists for the card's image_key it is shown; otherwise a stylized
/// frame renders the card number + Thai name (so the app runs without art).
class TarotCardWidget extends StatefulWidget {
  final DrawnCard drawn;
  final bool revealed;
  final double width;
  final VoidCallback? onTap;

  const TarotCardWidget({
    super.key,
    required this.drawn,
    required this.revealed,
    this.width = 110,
    this.onTap,
  });

  @override
  State<TarotCardWidget> createState() => _TarotCardWidgetState();
}

class _TarotCardWidgetState extends State<TarotCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _flip;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      value: widget.revealed ? 1 : 0,
    );
    _flip = CurvedAnimation(parent: _c, curve: Curves.easeInOutBack);
  }

  @override
  void didUpdateWidget(covariant TarotCardWidget old) {
    super.didUpdateWidget(old);
    if (widget.revealed && !old.revealed) {
      _c.forward();
    } else if (!widget.revealed && old.revealed) {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width * 1.6;
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _flip,
        builder: (context, _) {
          final angle = _flip.value * math.pi; // 0..pi
          final showFace = angle > math.pi / 2;
          // Keep the face upright after passing the halfway flip point.
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(angle);
          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: showFace
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _Face(drawn: widget.drawn, width: widget.width, height: height),
                  )
                : _Back(width: widget.width, height: height),
          );
        },
      ),
    );
  }
}

class _Back extends StatelessWidget {
  final double width, height;
  const _Back({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.4),
            blurRadius: 14,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.auto_awesome, color: AppColors.gold, size: 40),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  final DrawnCard drawn;
  final double width, height;
  const _Face({required this.drawn, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final card = drawn.card;
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.25),
            blurRadius: 12,
          ),
        ],
      ),
      // Reversed cards are drawn upside-down.
      child: Transform.rotate(
        angle: drawn.isReversed ? math.pi : 0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${card.id}',
                style: const TextStyle(color: AppColors.gold, fontSize: 12)),
            const Icon(Icons.brightness_5, color: AppColors.gold, size: 30),
            Text(
              card.nameTh,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              card.nameEn,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}
