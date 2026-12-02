import 'package:equatable/equatable.dart';

import '../utils/date_utils.dart';

/// Привычка. completedDates — список дней (yyyy-MM-dd), когда она выполнена.
class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.title,
    required this.createdAt,
    this.emoji = '✅',
    this.completedDates = const [],
  });

  final String id;
  final String title;
  final String emoji;
  final List<String> completedDates;
  final DateTime createdAt;

  bool isDoneOn(DateTime day) => completedDates.contains(dateKey(day));

  /// Сколько дней подряд привычка выполняется (сегодня можно ещё не отметить).
  int get currentStreak {
    var day = today();
    if (!isDoneOn(day)) day = previousDay(day);
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = previousDay(day);
    }
    return streak;
  }

  /// Отметить / снять отметку за день.
  Habit toggle(DateTime day) {
    final key = dateKey(day);
    final dates = List<String>.from(completedDates);
    dates.contains(key) ? dates.remove(key) : dates.add(key);
    return copyWith(completedDates: dates);
  }

  Habit copyWith({String? title, String? emoji, List<String>? completedDates}) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt,
    );
  }

  // ---------- JSON ----------

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      title: json['title'] as String,
      emoji: json['emoji'] as String? ?? '✅',
      completedDates:
          (json['completedDates'] as List<dynamic>? ?? const []).cast<String>(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'emoji': emoji,
        'completedDates': completedDates,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, title, emoji, completedDates, createdAt];
}
