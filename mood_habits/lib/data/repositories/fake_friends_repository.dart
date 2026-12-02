import 'dart:convert';

import '../../models/friend_post.dart';

/// Фейковый "бэкенд" ленты друзей.
/// Имитируем сетевой запрос: ждём, получаем JSON-строку и десериализуем её в модели.
class FakeFriendsRepository {
  Future<List<FriendPost>> fetchPosts() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final data = jsonDecode(_fakeResponse) as List<dynamic>;
    return data
        .map((e) => FriendPost.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

const _fakeResponse = '''
[
  {
    "id": "p1",
    "author": "Аня Смирнова",
    "mood": 5,
    "text": "30 дней без сахара! Не верила, что получится 🎉",
    "date": "2026-11-30T19:20:00",
    "imageUrl": "https://picsum.photos/seed/anya/600/400",
    "habits": ["Без сахара", "Вода"],
    "likes": 24
  },
  {
    "id": "p2",
    "author": "Максим Орлов",
    "mood": 4,
    "text": "Утренняя пробежка в минус пять — бодрит лучше кофе.",
    "date": "2026-11-30T08:05:00",
    "imageUrl": "https://picsum.photos/seed/maxim/600/400",
    "habits": ["Бег", "Ранний подъём"],
    "likes": 11
  },
  {
    "id": "p3",
    "author": "Лиза Ким",
    "mood": 3,
    "text": "День так себе, но 10 страниц всё равно прочитала. Серия не прервана!",
    "date": "2026-11-29T22:40:00",
    "habits": ["Чтение"],
    "likes": 7
  },
  {
    "id": "p4",
    "author": "Дима Петров",
    "mood": 2,
    "text": "Сорвался и пропустил тренировку. Завтра начну заново 💪",
    "date": "2026-11-29T21:10:00",
    "habits": ["Спорт"],
    "likes": 15
  },
  {
    "id": "p5",
    "author": "Катя Белова",
    "mood": 5,
    "text": "Медитация 15 минут и прогулка в парке. Идеальное воскресенье.",
    "date": "2026-11-29T17:30:00",
    "imageUrl": "https://picsum.photos/seed/katya/600/400",
    "habits": ["Медитация", "Прогулка"],
    "likes": 32
  }
]
''';
