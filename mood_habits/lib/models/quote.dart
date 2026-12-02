import 'package:equatable/equatable.dart';

/// Цитата дня.
class Quote extends Equatable {
  const Quote({required this.text, required this.author});

  final String text;
  final String author;

  /// Понимает и ответ ZenQuotes ({"q": ..., "a": ...}),
  /// и наш собственный формат из кэша ({"text": ..., "author": ...}).
  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      text: (json['q'] ?? json['text']) as String,
      author: (json['a'] ?? json['author'] ?? 'Неизвестный автор') as String,
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'author': author};

  @override
  List<Object?> get props => [text, author];
}
