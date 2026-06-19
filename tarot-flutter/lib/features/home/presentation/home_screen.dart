import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/data/tarot_providers.dart';
import '../../../shared/models/tarot_models.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/tarot_card_widget.dart';
import '../../auth/presentation/auth_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daily = ref.watch(dailyProvider);

    return GradientScaffold(
      title: 'Tarot AI',
      actions: [
        IconButton(
          tooltip: 'ประวัติ',
          icon: const Icon(Icons.history),
          onPressed: () => context.push('/history'),
        ),
        IconButton(
          tooltip: 'ออกจากระบบ',
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).logout();
            if (context.mounted) context.go('/login');
          },
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dailyProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
                child: Column(
                  children: [
                    Text(
                      'ค้นพบคำตอบจากไพ่ทาโรต์',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'พยากรณ์ด้วยพลังของ AI',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 28),
                    _DailySection(daily: daily),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      label: 'เริ่มดูดวง',
                      icon: Icons.style,
                      onPressed: () => context.push('/reading'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailySection extends StatelessWidget {
  final AsyncValue<DailyCard> daily;
  const _DailySection({required this.daily});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wb_twilight, color: AppColors.gold, size: 18),
                SizedBox(width: 8),
                Text('ไพ่ประจำวัน',
                    style: TextStyle(color: AppColors.gold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            daily.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.purple),
              ),
              error: (e, _) => Text('โหลดไพ่ประจำวันไม่ได้\n$e',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
              data: (d) => Column(
                children: [
                  TarotCardWidget(
                    drawn: DrawnCard(
                      card: d.card,
                      position: 1,
                      isReversed: d.isReversed,
                    ),
                    revealed: true,
                    width: 120,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    d.card.nameTh,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    children: [
                      _Chip(icon: Icons.palette, label: d.luckyColor),
                      _Chip(icon: Icons.tag, label: d.luckyNumber),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: AppColors.surfaceHigh,
      side: const BorderSide(color: Color(0x33E5C07B)),
      avatar: Icon(icon, size: 16, color: AppColors.gold),
      label: Text(label, style: const TextStyle(color: AppColors.textPrimary)),
    );
  }
}
