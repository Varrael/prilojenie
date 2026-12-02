import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/quote_repository.dart';
import '../../models/quote.dart';

class QuoteState extends Equatable {
  const QuoteState({this.isLoading = false, this.quote});

  final bool isLoading;
  final Quote? quote;

  @override
  List<Object?> get props => [isLoading, quote];
}

/// Cubit — упрощённый Bloc (методы вместо событий).
class QuoteCubit extends Cubit<QuoteState> {
  QuoteCubit(this._repository) : super(const QuoteState());

  final QuoteRepository _repository;

  Future<void> load({bool force = false}) async {
    emit(QuoteState(isLoading: true, quote: state.quote));
    final quote = await _repository.getQuoteOfTheDay(forceRefresh: force);
    if (isClosed) return;
    emit(QuoteState(quote: quote));
  }
}

