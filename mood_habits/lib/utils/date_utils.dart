// Помощники для работы с датами (без сторонних пакетов).

const _months = [
  'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
  'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
];

const _weekdays = [
  'понедельник', 'вторник', 'среда', 'четверг', 'пятница', 'суббота', 'воскресенье',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// Сегодняшняя дата без времени.
DateTime today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Ключ дня в формате yyyy-MM-dd — используется для хранения.
String dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// 01.12.2026
String formatDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

/// 1 декабря, вторник
String formatDateLong(DateTime d) =>
    '${d.day} ${_months[d.month - 1]}, ${_weekdays[d.weekday - 1]}';

/// Предыдущий день.
DateTime previousDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);

