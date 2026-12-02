import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mood_habits/data/local/local_storage.dart';
import 'package:mood_habits/data/repositories/diary_repository.dart';
import 'package:mood_habits/data/repositories/habits_repository.dart';
import 'package:mood_habits/models/diary_entry.dart';
import 'package:mood_habits/models/habit.dart';

void main() {
  test('Привычки и дневник изолированы по аккаунтам, включая удаление',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('mood-habits-test-');
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    Hive.init(directory.path);
    for (final name in ['diary_box', 'habits_box', 'settings_box']) {
      await Hive.openBox<String>(name);
    }
    final storage = LocalStorage();
    final day = DateTime(2026, 12, 1);
    final firstDiary = DiaryRepository(storage, 'first');
    final secondDiary = DiaryRepository(storage, 'second');
    await firstDiary.save(DiaryEntry(date: day, mood: 5, note: 'Моя запись'));
    expect(secondDiary.getAll(), isEmpty);
    await secondDiary.save(DiaryEntry(date: day, mood: 1));
    expect(firstDiary.getAll().single.mood, 5);
    await secondDiary.delete(secondDiary.getAll().single.id);
    expect(
        DiaryRepository(storage, 'first').getAll().single.note, 'Моя запись');

    final firstHabits = HabitsRepository(storage, 'first');
    final secondHabits = HabitsRepository(storage, 'second');
    await firstHabits.seedIfNeeded();
    await secondHabits.seedIfNeeded();
    expect(secondHabits.getAll().length, firstHabits.getAll().length);
    final seedId = firstHabits.getAll().first.id;
    await secondHabits.delete(seedId);
    expect(firstHabits.getAll().any((habit) => habit.id == seedId), isTrue);
    await firstHabits
        .save(Habit(id: 'private', title: 'Личное', createdAt: day));
    expect(
        secondHabits.getAll().any((habit) => habit.id == 'private'), isFalse);
  });
}
