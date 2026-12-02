import 'package:equatable/equatable.dart';

/// Пост друга в ленте (данные фейковые).
class FriendPost extends Equatable {
  const FriendPost({
    required this.id,
    required this.author,
    required this.mood,
    required this.text,
    required this.date,
    this.imageUrl,
    this.habits = const [],
    this.likes = 0,
    this.likedByMe = false,
  });

  final String id;
  final String author;
  final int mood;
  final String text;
  final DateTime date;
  final String? imageUrl;
  final List<String> habits;
  final int likes;
  final bool likedByMe;

  FriendPost toggleLike() => FriendPost(
        id: id,
        author: author,
        mood: mood,
        text: text,
        date: date,
        imageUrl: imageUrl,
        habits: habits,
        likes: likedByMe ? likes - 1 : likes + 1,
        likedByMe: !likedByMe,
      );

  factory FriendPost.fromJson(Map<String, dynamic> json) {
    return FriendPost(
      id: json['id'] as String,
      author: json['author'] as String,
      mood: json['mood'] as int,
      text: json['text'] as String,
      date: DateTime.parse(json['date'] as String),
      imageUrl: json['imageUrl'] as String?,
      habits: (json['habits'] as List<dynamic>? ?? const []).cast<String>(),
      likes: json['likes'] as int? ?? 0,
      likedByMe: json['likedByMe'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'mood': mood,
        'text': text,
        'date': date.toIso8601String(),
        'imageUrl': imageUrl,
        'habits': habits,
        'likes': likes,
        'likedByMe': likedByMe,
      };

  @override
  List<Object?> get props =>
      [id, author, mood, text, date, imageUrl, habits, likes, likedByMe];
}
