import 'dart:convert';

import '../../models/habit.dart';
import '../local/local_storage.dart';

class HabitsRepository {
  HabitsRepository(this._storage, String uid)
      : _records = UserRecords(_storage.habits, uid),
        _seededKey = 'habits_seeded/$uid';

  final UserRecords _records;

  final LocalStorage _storage;
  final String _seededKey;

  List<Habit> getAll() {
    final habits = _records.values
        .map((raw) => Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return habits;
  }

  Future<void> save(Habit habit) =>
      _records.put(habit.id, jsonEncode(habit.toJson()));

  Future<void> delete(String id) => _records.delete(id);

  /// При первом запуске добавляем пару привычек-примеров.
  Future<void> seedIfNeeded() async {
    if (_storage.settings.get(_seededKey) != null) return;
    final now = DateTime.now();
    final examples = [
      Habit(
          id: 'h1', title: 'Выпить 2 литра воды', emoji: '💧', createdAt: now),
      Habit(
          id: 'h2',
          title: 'Прогулка 30 минут',
          emoji: '🚶',
          createdAt: now.add(const Duration(seconds: 1))),
      Habit(
          id: 'h3',
          title: 'Почитать 10 страниц',
          emoji: '📚',
          createdAt: now.add(const Duration(seconds: 2))),
    ];
    for (final h in examples) {
      await save(h);
    }
    await _storage.settings.put(_seededKey, 'true');
  }
}
