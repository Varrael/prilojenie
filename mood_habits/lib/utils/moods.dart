/// Настроение хранится числом от 1 до 5.
const moodEmojis = ['😞', '🙁', '😐', '🙂', '😄'];
const moodLabels = ['Плохо', 'Так себе', 'Нормально', 'Хорошо', 'Отлично'];

String moodEmoji(int mood) => moodEmojis[(mood - 1).clamp(0, 4)];
String moodLabel(int mood) => moodLabels[(mood - 1).clamp(0, 4)];
