

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/diary/diary_bloc.dart';
import '../../data/services/photo_service.dart';
import '../../models/diary_entry.dart';
import '../../utils/date_utils.dart';
import '../../utils/moods.dart';
import '../widgets/dialogs.dart';

/// Доп. экран: запись дня — настроение, заметка, фото.
class DiaryEntryScreen extends StatefulWidget {
  const DiaryEntryScreen({super.key, required this.date, this.initialMood});

  final DateTime date;
  final int? initialMood;

  @override
  State<DiaryEntryScreen> createState() => _DiaryEntryScreenState();
}

class _DiaryEntryScreenState extends State<DiaryEntryScreen> {
  late final DiaryEntry? _existing;
  late int _mood;
  late final TextEditingController _noteController;
  String? _photoPath;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _existing = context.read<DiaryBloc>().state.entryFor(widget.date);
    _mood = widget.initialMood ?? _existing?.mood ?? 3;
    _noteController = TextEditingController(text: _existing?.note ?? '');
    _photoPath = _existing?.photoPath;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final action = await showPhotoSourceSheet(context, canRemove: _photoPath != null);
    if (action == null || !mounted) return;

    if (action == PhotoAction.remove) {
      setState(() => _photoPath = null);
      return;
    }

    setState(() => _pickingPhoto = true);
    try {
      final path = await context.read<PhotoService>().pickAndSave(
            action == PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
            prefix: 'diary',
          );
      if (path != null && mounted) setState(() => _photoPath = path);
    } catch (e) {
      if (mounted) showSnack(context, 'Не удалось получить фото');
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _save() {
    context.read<DiaryBloc>().add(DiaryEntrySaved(DiaryEntry(
          date: widget.date,
          mood: _mood,
          note: _noteController.text.trim(),
          photoPath: _photoPath,
        )));
    showSnack(context, 'Запись сохранена');
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Удалить запись?',
      message: 'Запись за ${formatDate(widget.date)} будет удалена.',
    );
    if (!ok || !mounted) return;
    context.read<DiaryBloc>().add(DiaryEntryDeleted(widget.date));
    showSnack(context, 'Запись удалена');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Запись за ${formatDate(widget.date)}'),
        actions: [
          if (_existing != null)
            IconButton(
              tooltip: 'Удалить запись',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Настроение', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(5, (i) {
              final value = i + 1;
              return ChoiceChip(
                label: Text('${moodEmojis[i]} ${moodLabels[i]}'),
                selected: _mood == value,
                onSelected: (_) => setState(() => _mood = value),
              );
            }),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _noteController,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Заметка',
              hintText: 'Что сегодня случилось? За что ты благодарна?',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text('Фото дня', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_photoPath != null)
            GestureDetector(
              onTap: _pickPhoto,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image(image: savedPhoto(_photoPath!),
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 120,
                    child: Center(child: Text('Фото не найдено')),
                  ),
                ),
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _pickingPhoto ? null : _pickPhoto,
              icon: _pickingPhoto
                  ? const SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_a_photo_outlined),
              label: const Text('Добавить фото'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(80)),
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
    );
  }
}


