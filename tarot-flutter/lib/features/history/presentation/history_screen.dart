import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/data/tarot_providers.dart';
import '../../../shared/models/tarot_models.dart';
import '../../../shared/widgets/gradient_scaffold.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    return GradientScaffold(
      title: 'ประวัติการดูดวง',
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(historyProvider),
        child: history.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: AppColors.purple)),
          error: (e, _) => _Centered('โหลดประวัติไม่ได้\n$e'),
          data: (items) {
            if (items.isEmpty) {
              return _Centered('ยังไม่มีประวัติการดูดวง\nเริ่มดูดวงครั้งแรกกันเลย');
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: Responsive.contentMaxWidth(context)),
                  child: _HistoryTile(reading: items[i]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Reading reading;
  const _HistoryTile({required this.reading});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: AppColors.surfaceHigh,
          child: Icon(Icons.auto_awesome, color: AppColors.gold),
        ),
        title: Text(
          reading.question,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${TarotCategory.labelFor(reading.category)} • ${_date(reading.createdAt)}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.gold),
        onTap: () => context.push('/history/${reading.id}'),
      ),
    );
  }

  String _date(String iso) {
    final d = DateTime.tryParse(iso)?.toLocal();
    if (d == null) return '';
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _Centered extends StatelessWidget {
  final String text;
  const _Centered(this.text);

  @override
  Widget build(BuildContext context) {
    // ListView wrapper keeps RefreshIndicator working when empty.
    return ListView(
      children: [
        const SizedBox(height: 160),
        Center(
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
