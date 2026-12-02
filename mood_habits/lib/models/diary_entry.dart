import 'package:equatable/equatable.dart';

import '../utils/date_utils.dart';

/// Запись в дневнике: одна на день.
class DiaryEntry extends Equatable {
  const DiaryEntry({
    required this.date,
    required this.mood,
    this.note = '',
    this.photoPath,
  });

  final DateTime date;
  final int mood; // 1..5
  final String note;
  final String? photoPath; // путь к фото в папке приложения

  String get id => dateKey(date);

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      date: DateTime.parse(json['date'] as String),
      mood: json['mood'] as int,
      note: json['note'] as String? ?? '',
      photoPath: json['photoPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': dateKey(date),
        'mood': mood,
        'note': note,
        'photoPath': photoPath,
      };

  @override
  List<Object?> get props => [date, mood, note, photoPath];
}
