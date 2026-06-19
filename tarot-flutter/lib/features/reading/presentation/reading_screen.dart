import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/error/failure.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/data/tarot_providers.dart';
import '../../../shared/widgets/gradient_scaffold.dart';
import '../../../shared/widgets/primary_button.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  final _question = TextEditingController();
  String _category = TarotCategory.all.first.value;
  bool _loading = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _draw() async {
    final q = _question.text.trim();
    if (q.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาพิมพ์คำถามอย่างน้อย 3 ตัวอักษร')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(readingControllerProvider.notifier).submit(q, _category);
      if (mounted) context.push('/result');
    } on Failure catch (f) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(f.message), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'ตั้งคำถาม',
      body: ConstrainedBody(
        child: ListView(
          children: [
            const SizedBox(height: 70),
            Text('ถามสิ่งที่อยู่ในใจ',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            const Text('ตั้งจิตให้นิ่ง แล้วพิมพ์คำถามของคุณ',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            TextField(
              controller: _question,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                hintText: 'เช่น ความรักของฉันในเดือนนี้จะเป็นอย่างไร?',
              ),
            ),
            const SizedBox(height: 12),
            const Text('เลือกหมวดหมู่',
                style: TextStyle(color: AppColors.gold, fontSize: 16)),
            const SizedBox(height: 12),
            _CategoryGrid(
              selected: _category,
              onSelect: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'สับไพ่ & เปิดไพ่',
              icon: Icons.shuffle,
              loading: _loading,
              onPressed: _draw,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _CategoryGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.isMobile(context) ? 2 : 4;
    return GridView.count(
      crossAxisCount: cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: TarotCategory.all.map((c) {
        final isSel = c.value == selected;
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onSelect(c.value),
          child: Container(
            decoration: BoxDecoration(
              gradient: isSel ? AppColors.accentGradient : null,
              color: isSel ? null : AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSel ? AppColors.gold : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(c.icon,
                    size: 20,
                    color: isSel ? Colors.white : AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(c.labelTh,
                    style: TextStyle(
                      color: isSel ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
