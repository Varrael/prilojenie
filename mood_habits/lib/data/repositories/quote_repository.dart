import 'dart:convert';
import 'dart:math';

import '../../models/quote.dart';
import '../../utils/date_utils.dart';
import '../api/quote_api.dart';
import '../local/local_storage.dart';

/// Цитата дня: берём из сети один раз в день и кэшируем локально.
/// Нет интернета → последняя сохранённая цитата → запасная из списка.
class QuoteRepository {
  QuoteRepository(this._api, this._storage);

  final QuoteApi _api;
  final LocalStorage _storage;
  static const _cacheKey = 'quote_of_the_day';

  static const _fallback = [
    Quote(text: 'Мы — то, что мы делаем постоянно.', author: 'Аристотель'),
    Quote(text: 'Маленькие шаги каждый день приводят к большим результатам.', author: 'Народная мудрость'),
    Quote(text: 'Начни там, где ты есть. Используй то, что у тебя есть.', author: 'Артур Эш'),
  ];

  Future<Quote> getQuoteOfTheDay({bool forceRefresh = false}) async {
    final cachedRaw = _storage.settings.get(_cacheKey);
    Map<String, dynamic>? cached;
    if (cachedRaw != null) cached = jsonDecode(cachedRaw) as Map<String, dynamic>;

    if (!forceRefresh && cached != null && cached['date'] == dateKey(today())) {
      return Quote.fromJson(cached['quote'] as Map<String, dynamic>);
    }

    try {
      final quote = await _api.fetchRandom();
      await _storage.settings.put(
        _cacheKey,
        jsonEncode({'date': dateKey(today()), 'quote': quote.toJson()}),
      );
      return quote;
    } catch (_) {
      if (cached != null) {
        return Quote.fromJson(cached['quote'] as Map<String, dynamic>);
      }
      return _fallback[Random().nextInt(_fallback.length)];
    }
  }
}
