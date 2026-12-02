import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mood_habits/models/diary_entry.dart';
import 'package:mood_habits/models/habit.dart';
import 'package:mood_habits/models/quote.dart';
import 'package:mood_habits/utils/date_utils.dart';

void main() {
  test('Habit: сериализация туда и обратно', () {
    final habit = Habit(
      id: '1',
      title: 'Вода',
      emoji: '💧',
      completedDates: const ['2026-12-01'],
      createdAt: DateTime(2026, 12, 1),
    );
    final restored = Habit.fromJson(jsonDecode(jsonEncode(habit.toJson())) as Map<String, dynamic>);
    expect(restored, habit);
  });

  test('Habit: серия дней подряд', () {
    final d0 = today();
    final d1 = previousDay(d0);
    final d2 = previousDay(d1);
    final habit = Habit(
      id: '1',
      title: 'Чтение',
      completedDates: [dateKey(d0), dateKey(d1), dateKey(d2)],
      createdAt: DateTime(2026),
    );
    expect(habit.currentStreak, 3);
  });

  test('DiaryEntry: сериализация', () {
    final entry = DiaryEntry(date: DateTime(2026, 12, 1), mood: 4, note: 'Хороший день');
    final restored = DiaryEntry.fromJson(entry.toJson());
    expect(restored, entry);
  });

  test('Quote: разбор ответа ZenQuotes', () {
    final quote = Quote.fromJson({'q': 'Hello', 'a': 'Author', 'h': '<b>'});
    expect(quote.text, 'Hello');
    expect(quote.author, 'Author');
  });
}
