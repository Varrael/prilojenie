import '../../data/services/photo_service.dart';


import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/diary/diary_bloc.dart';
import '../../utils/date_utils.dart';
import '../../utils/moods.dart';
import 'diary_entry_screen.dart';

/// Доп. экран: история записей дневника.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История записей')),
      body: BlocBuilder<DiaryBloc, DiaryState>(
        builder: (context, state) {
          if (state.entries.isEmpty) {
            return const Center(child: Text('Записей пока нет'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final entry = state.entries[i];
              return Card(
                child: ListTile(
                  leading: Text(moodEmoji(entry.mood), style: const TextStyle(fontSize: 32)),
                  title: Text(formatDateLong(entry.date)),
                  subtitle: Text(
                    entry.note.isEmpty ? moodLabel(entry.mood) : entry.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: entry.photoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image(image: savedPhoto(entry.photoPath!),
                              width: 48, height: 48, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                        )
                      : null,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => DiaryEntryScreen(date: entry.date),
                  )),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


