import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/quote.dart';

class QuoteApiException implements Exception {
  QuoteApiException(this.message);
  final String message;

  @override
  String toString() => 'QuoteApiException: $message';
}

/// HTTP-клиент для бесплатного API цитат ZenQuotes (ключ не нужен).
/// Ответ: [{"q": "текст", "a": "автор", "h": "..."}]
class QuoteApi {
  QuoteApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final _randomUri = Uri.parse('https://zenquotes.io/api/random');

  Future<Quote> fetchRandom() async {
    final response =
        await _client.get(_randomUri).timeout(const Duration(seconds: 6));

    if (response.statusCode != 200) {
      throw QuoteApiException('Сервер вернул код ${response.statusCode}');
    }

    // Десериализация JSON → модель
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is List && data.isNotEmpty) {
      return Quote.fromJson(data.first as Map<String, dynamic>);
    }
    throw QuoteApiException('Неожиданный формат ответа');
  }
}
