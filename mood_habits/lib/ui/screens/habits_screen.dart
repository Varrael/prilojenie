import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits/habits_bloc.dart';
import '../../models/habit.dart';
import '../widgets/dialogs.dart';
import 'habit_edit_screen.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  void _openEditor(BuildContext context, [Habit? habit]) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => HabitEditScreen(habit: habit),
    ));
  }

  Future<void> _delete(BuildContext context, Habit habit) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Удалить привычку?',
      message: '«${habit.title}» и вся её история будут удалены.',
    );
    if (!ok || !context.mounted) return;
    context.read<HabitsBloc>().add(HabitDeleted(habit.id));
    showSnack(context, 'Привычка удалена');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои привычки')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Привычка'),
      ),
      body: BlocBuilder<HabitsBloc, HabitsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.habits.isEmpty) {
            return const Center(child: Text('Нажми «+», чтобы добавить привычку'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: state.habits.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final habit = state.habits[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
                  ),
                  title: Text(habit.title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 6,
                      children: [
                        Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Text('🔥'),
                          label: Text('Серия: ${habit.currentStreak}'),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text('Всего: ${habit.completedDates.length}'),
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Удалить',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, habit),
                  ),
                  onTap: () => _openEditor(context, habit),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

