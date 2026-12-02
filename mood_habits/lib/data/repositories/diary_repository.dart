import 'dart:convert';

import '../../models/diary_entry.dart';
import '../local/local_storage.dart';

class DiaryRepository {
  DiaryRepository(LocalStorage storage, String uid)
      : _records = UserRecords(storage.diary, uid);

  final UserRecords _records;

  /// Все записи, новые сверху.
  List<DiaryEntry> getAll() {
    return _records.values
        .map((raw) =>
            DiaryEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> save(DiaryEntry entry) =>
      _records.put(entry.id, jsonEncode(entry.toJson()));

  Future<void> delete(String id) => _records.delete(id);
}
