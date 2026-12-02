import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/diary_repository.dart';
import '../../models/diary_entry.dart';
import '../../utils/date_utils.dart';

// ---------- События ----------

abstract class DiaryEvent extends Equatable {
  const DiaryEvent();
  @override
  List<Object?> get props => [];
}

class DiaryStarted extends DiaryEvent {
  const DiaryStarted();
}

class DiaryEntrySaved extends DiaryEvent {
  const DiaryEntrySaved(this.entry);
  final DiaryEntry entry;
  @override
  List<Object?> get props => [entry];
}

class DiaryEntryDeleted extends DiaryEvent {
  const DiaryEntryDeleted(this.date);
  final DateTime date;
  @override
  List<Object?> get props => [date];
}

// ---------- Состояние ----------

class DiaryState extends Equatable {
  const DiaryState({this.entries = const []});

  final List<DiaryEntry> entries;

  DiaryEntry? entryFor(DateTime day) {
    final key = dateKey(day);
    for (final e in entries) {
      if (e.id == key) return e;
    }
    return null;
  }

  @override
  List<Object?> get props => [entries];
}

// ---------- Bloc ----------

class DiaryBloc extends Bloc<DiaryEvent, DiaryState> {
  DiaryBloc(this._repository) : super(const DiaryState()) {
    on<DiaryStarted>((event, emit) => emit(DiaryState(entries: _repository.getAll())));

    on<DiaryEntrySaved>((event, emit) async {
      await _repository.save(event.entry);
      emit(DiaryState(entries: _repository.getAll()));
    });

    on<DiaryEntryDeleted>((event, emit) async {
      await _repository.delete(dateKey(event.date));
      emit(DiaryState(entries: _repository.getAll()));
    });
  }

  final DiaryRepository _repository;
}
