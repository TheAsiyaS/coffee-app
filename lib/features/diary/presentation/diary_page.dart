import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/user_data_view.dart';
import '../domain/diary.dart';
import 'diary_bloc.dart';

/// How much caffeine the user had today and in the last week.
class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caffeine diary')),
      body: UserDataView<DiaryBloc, Diary>(
        isEmpty: (diary) => diary.entries.isEmpty,
        emptyIcon: Icons.coffee_outlined,
        emptyMessage:
            'Open a coffee and tap "I drank this" to see how much caffeine you '
            'have had.',
        builder: (_, diary) => _DiaryView(diary),
      ),
    );
  }
}

class _DiaryView extends StatelessWidget {
  const _DiaryView(this.diary);

  final Diary diary;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = diary.on(now);
    final earlier = [
      for (var i = 1; i < Diary.daysKept; i++)
        DateTime(now.year, now.month, now.day - i),
    ].where((day) => diary.on(day).isNotEmpty);

    return ContentWidth(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Today(diary.caffeineOn(now)),
          const SizedBox(height: 16),
          if (today.isEmpty)
            const Text('No coffee yet today.', style: AppText.muted),
          for (final entry in today)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.coffee, color: AppColors.gold),
              title: Text(entry.name),
              subtitle: Text(
                '${formatTime(entry.drunkAt)} · ${entry.caffeineMg} mg',
              ),
              trailing: IconButton(
                tooltip: 'Remove ${entry.name}',
                onPressed: () =>
                    context.read<DiaryBloc>().add(DiaryEntryRemoved(entry)),
                icon: const Icon(Icons.close, color: AppColors.gold),
              ),
            ),
          if (earlier.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Earlier this week', style: AppText.title),
            for (final day in earlier)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(formatDay(day)),
                trailing: Text(
                  '${diary.caffeineOn(day)} mg',
                  style: AppText.button,
                ),
              ),
          ],
          const SizedBox(height: 24),
          const Text(
            'The guideline is from the US FDA and is for most healthy adults. '
            'People react differently to caffeine. Ask your doctor what is '
            'right for you, above all when you are pregnant, breastfeeding or '
            'take medicine. The amounts here are estimates.',
            style: AppText.muted,
          ),
        ],
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today(this.caffeineMg);

  final int caffeineMg;

  @override
  Widget build(BuildContext context) {
    const guideline = Diary.dailyGuidelineMg;
    final left = guideline - caffeineMg;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Today', style: AppText.script),
            Text('$caffeineMg mg', style: AppText.headline),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (caffeineMg / guideline).clamp(0, 1),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              backgroundColor: Colors.black,
              color: left < 0
                  ? Theme.of(context).colorScheme.error
                  : AppColors.goldLight,
              semanticsLabel: 'Caffeine today',
            ),
            const SizedBox(height: 12),
            Text(
              left >= 0
                  ? '$left mg left of the $guideline mg daily guideline.'
                  : '${-left} mg over the $guideline mg daily guideline.',
            ),
          ],
        ),
      ),
    );
  }
}
