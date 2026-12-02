import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits/habits_bloc.dart';
import '../../models/habit.dart';
import '../widgets/dialogs.dart';

/// Доп. экран: создание и редактирование привычки.
class HabitEditScreen extends StatefulWidget {
  const HabitEditScreen({super.key, this.habit});

  final Habit? habit; // null — создаём новую

  @override
  State<HabitEditScreen> createState() => _HabitEditScreenState();
}

class _HabitEditScreenState extends State<HabitEditScreen> {
  static const _emojis = ['✅', '💧', '🚶', '🏃', '📚', '🧘', '🍎', '😴', '💪', '🎨', '🎸', '🧹', '💊', '📵', '✍️', '🌱'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late String _emoji;

  bool get _isNew => widget.habit == null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit?.title ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();

    final habit = widget.habit?.copyWith(title: title, emoji: _emoji) ??
        Habit(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          emoji: _emoji,
          createdAt: DateTime.now(),
        );

    context.read<HabitsBloc>().add(HabitSaved(habit));
    showSnack(context, _isNew ? 'Привычка добавлена' : 'Изменения сохранены');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Новая привычка' : 'Редактирование')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Название',
                hintText: 'Например: зарядка 10 минут',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введи название привычки' : null,
            ),
            const SizedBox(height: 24),
            Text('Иконка', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _emojis)
                  ChoiceChip(
                    label: Text(e, style: const TextStyle(fontSize: 22)),
                    selected: _emoji == e,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = e),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Сохранить'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ],
        ),
      ),
    );
  }
}

