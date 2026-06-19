import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/data/tarot_providers.dart';
import '../../../shared/models/tarot_models.dart';
import '../../../shared/widgets/crystal_ball_loader.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import 'reading_view.dart';

/// Shows the most recent reading with an animated card reveal + share.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(readingControllerProvider);

    return GradientScaffold(
      title: 'ผลการพยากรณ์',
      leading: IconButton(
        icon: const Icon(Icons.home),
        onPressed: () => context.go('/'),
      ),
      body: async.when(
        loading: () => const Center(
          child: CrystalBallLoader(message: 'AI กำลังตีความไพ่...'),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('$e', style: const TextStyle(color: AppColors.danger)),
          ),
        ),
        data: (reading) {
          if (reading == null) {
            return const Center(
              child: Text('ยังไม่มีผลการพยากรณ์',
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }
          return _ResultBody(reading: reading);
        },
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  final Reading reading;
  const _ResultBody({required this.reading});

  void _share() {
    Share.share(_shareText(reading), subject: 'คำทำนายไพ่ทาโรต์ของฉัน');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 100),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth: Responsive.contentMaxWidth(context)),
                child: ReadingView(reading: reading, animateReveal: true),
              ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Center(
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
              child: FilledButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share),
                label: const Text('แชร์คำทำนาย'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Builds the shareable text card for a reading.
String _shareText(Reading r) {
  final cards = r.cards
      .map((c) => '${c.card.nameTh} (${c.isReversed ? "กลับหัว" : "ตั้งตรง"})')
      .join(', ');
  return '''
🔮 คำทำนายไพ่ทาโรต์ (${TarotCategory.labelFor(r.category)})

❓ ${r.question}
🃏 $cards

📜 ภาพรวม: ${r.overallReading}
✨ โอกาส: ${r.opportunities}
⚠️ ความเสี่ยง: ${r.risks}
💡 คำแนะนำ: ${r.advice}

🎨 สีมงคล: ${r.luckyColor}   🔢 เลขนำโชค: ${r.luckyNumber}

— ทำนายด้วย Tarot AI
''';
}
