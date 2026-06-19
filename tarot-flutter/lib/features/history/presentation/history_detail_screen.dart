import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/data/tarot_providers.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../result/presentation/reading_view.dart';

class HistoryDetailScreen extends ConsumerWidget {
  final String id;
  const HistoryDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(readingDetailProvider(id));

    return GradientScaffold(
      title: 'รายละเอียด',
      body: detail.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.purple)),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('$e', style: const TextStyle(color: AppColors.danger)),
          ),
        ),
        data: (reading) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
                child: ReadingView(reading: reading, animateReveal: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
