import '../../data/services/photo_service.dart';


import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/diary/diary_bloc.dart';
import '../../bloc/habits/habits_bloc.dart';
import '../../bloc/quote/quote_cubit.dart';
import '../../utils/date_utils.dart';
import '../../utils/moods.dart';
import '../widgets/dialogs.dart';
import '../widgets/quote_card.dart';
import 'diary_entry_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final day = today();
    return Scaffold(
      appBar: AppBar(title: const Text('Сегодня')),
      body: RefreshIndicator(
        onRefresh: () => context.read<QuoteCubit>().load(force: true),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(formatDateLong(day), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            const QuoteCard(),
            const SizedBox(height: 12),
            _MoodCard(day: day),
            const SizedBox(height: 12),
            _TodayHabits(day: day),
          ],
        ),
      ),
    );
  }
}

class _MoodCard extends StatelessWidget {
  const _MoodCard({required this.day});

  final DateTime day;

  Future<void> _open(BuildContext context, bool hasEntry) async {
    int? mood;
    if (!hasEntry) {
      mood = await showMoodPicker(context);
      if (mood == null || !context.mounted) return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DiaryEntryScreen(date: day, initialMood: mood),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiaryBloc, DiaryState>(
      builder: (context, state) {
        final entry = state.entryFor(day);
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Text(entry == null ? '🫥' : moodEmoji(entry.mood),
                style: const TextStyle(fontSize: 36)),
            title: Text(entry == null ? 'Как настроение?' : moodLabel(entry.mood)),
            subtitle: Text(
              entry == null
                  ? 'Нажми, чтобы отметить'
                  : (entry.note.isEmpty ? 'Без заметки' : entry.note),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: entry?.photoPath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image(image: savedPhoto(entry!.photoPath!),
                        width: 48, height: 48, fit: BoxFit.cover),
                  )
                : const Icon(Icons.chevron_right),
            onTap: () => _open(context, entry != null),
          ),
        );
      },
    );
  }
}

class _TodayHabits extends StatelessWidget {
  const _TodayHabits({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitsBloc, HabitsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.habits.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Привычек пока нет. Добавь первую на вкладке «Привычки».'),
            ),
          );
        }

        final done = state.doneOn(day);
        final total = state.habits.length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Привычки: $done из $total',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                for (final habit in state.habits)
                  CheckboxListTile(
                    value: habit.isDoneOn(day),
                    title: Text('${habit.emoji}  ${habit.title}'),
                    subtitle: habit.currentStreak > 0
                        ? Text('🔥 ${habit.currentStreak} дн. подряд')
                        : null,
                    onChanged: (_) {
                      final willBeDone = !habit.isDoneOn(day);
                      context.read<HabitsBloc>().add(HabitToggled(habit.id, day));
                      if (willBeDone && done + 1 == total) {
                        showSnack(context, 'Все привычки на сегодня выполнены! 🎉');
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}


