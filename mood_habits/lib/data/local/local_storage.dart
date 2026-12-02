import 'package:hive_flutter/hive_flutter.dart';

/// Локальное хранилище на Hive.
/// Все объекты хранятся как JSON-строки (сериализация через toJson / fromJson),
/// поэтому генерация адаптеров не нужна.
class LocalStorage {
  static const _habitsBox = 'habits_box';
  static const _diaryBox = 'diary_box';
  static const _profileBox = 'profile_box';
  static const _settingsBox = 'settings_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(_habitsBox),
      Hive.openBox<String>(_diaryBox),
      Hive.openBox<String>(_profileBox),
      Hive.openBox<String>(_settingsBox),
    ]);
  }

  Box<String> get habits => Hive.box<String>(_habitsBox);
  Box<String> get diary => Hive.box<String>(_diaryBox);
  Box<String> get profiles => Hive.box<String>(_profileBox);
  Box<String> get settings => Hive.box<String>(_settingsBox);
}

/// Вид на данные одного пользователя в общей Hive-таблице.
/// Старые записи без владельца остаются в таблице и не выдаются другому аккаунту.
class UserRecords {
  UserRecords(this.box, String uid)
      : prefix = 'user/${Uri.encodeComponent(uid)}/';

  final Box<String> box;
  final String prefix;

  Iterable<String> get values => box.keys
      .whereType<String>()
      .where((key) => key.startsWith(prefix))
      .map((key) => box.get(key)!);

  Future<void> put(String id, String json) => box.put('$prefix$id', json);
  Future<void> delete(String id) => box.delete('$prefix$id');
}
