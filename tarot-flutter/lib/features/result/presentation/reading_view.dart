import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/tarot_models.dart';
import '../../../shared/widgets/tarot_card_widget.dart';

/// Renders a full reading: cards row + interpretation sections + lucky info.
///
/// [animateReveal] flips the cards in sequence (used on the Result screen);
/// when false the cards start revealed (used in History detail).
class ReadingView extends StatefulWidget {
  final Reading reading;
  final bool animateReveal;

  const ReadingView({
    super.key,
    required this.reading,
    this.animateReveal = false,
  });

  @override
  State<ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends State<ReadingView> {
  late List<bool> _revealed;

  @override
  void initState() {
    super.initState();
    final n = widget.reading.cards.length;
    _revealed = List.filled(n, !widget.animateReveal);
    if (widget.animateReveal) _runReveal();
  }

  Future<void> _runReveal() async {
    for (var i = 0; i < _revealed.length; i++) {
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _revealed[i] = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Question(category: r.category, question: r.question),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < r.cards.length; i++)
              Flexible(
                child: Column(
                  children: [
                    TarotCardWidget(
                      drawn: r.cards[i],
                      revealed: _revealed[i],
                      width: 92,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.cards[i].isReversed ? 'กลับหัว' : 'ตั้งตรง',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _Section(title: 'ภาพรวม', icon: Icons.auto_stories, body: r.overallReading),
        _Section(title: 'โอกาส', icon: Icons.trending_up, body: r.opportunities),
        _Section(title: 'ความเสี่ยง', icon: Icons.warning_amber, body: r.risks),
        _Section(title: 'คำแนะนำ', icon: Icons.lightbulb_outline, body: r.advice),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _LuckyTile(
                  icon: Icons.palette, label: 'สีมงคล', value: r.luckyColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LuckyTile(
                  icon: Icons.tag, label: 'เลขนำโชค', value: r.luckyNumber),
            ),
          ],
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  final String category, question;
  const _Question({required this.category, required this.question});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33E5C07B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('หมวด: ${TarotCategory.labelFor(category)}',
              style: const TextStyle(color: AppColors.gold, fontSize: 13)),
          const SizedBox(height: 4),
          Text(question,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title, body;
  final IconData icon;
  const _Section({required this.title, required this.body, required this.icon});

  @override
  Widget build(BuildContext context) {
    if (body.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          Text(body,
              style: const TextStyle(
                  color: AppColors.textPrimary, height: 1.5)),
        ],
      ),
    );
  }
}

class _LuckyTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _LuckyTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.goldSoft),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
