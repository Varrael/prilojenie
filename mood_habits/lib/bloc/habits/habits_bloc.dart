import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/habits_repository.dart';
import '../../models/habit.dart';

// ---------- События ----------

abstract class HabitsEvent extends Equatable {
  const HabitsEvent();
  @override
  List<Object?> get props => [];
}

class HabitsStarted extends HabitsEvent {
  const HabitsStarted();
}

/// Добавление новой или сохранение изменённой привычки.
class HabitSaved extends HabitsEvent {
  const HabitSaved(this.habit);
  final Habit habit;
  @override
  List<Object?> get props => [habit];
}

class HabitDeleted extends HabitsEvent {
  const HabitDeleted(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class HabitToggled extends HabitsEvent {
  const HabitToggled(this.id, this.day);
  final String id;
  final DateTime day;
  @override
  List<Object?> get props => [id, day];
}

// ---------- Состояние ----------

class HabitsState extends Equatable {
  const HabitsState({this.isLoading = true, this.habits = const []});

  final bool isLoading;
  final List<Habit> habits;

  int doneOn(DateTime day) => habits.where((h) => h.isDoneOn(day)).length;

  int get bestStreak => habits.fold(0, (best, h) => h.currentStreak > best ? h.currentStreak : best);

  @override
  List<Object?> get props => [isLoading, habits];
}

// ---------- Bloc ----------

class HabitsBloc extends Bloc<HabitsEvent, HabitsState> {
  HabitsBloc(this._repository) : super(const HabitsState()) {
    on<HabitsStarted>(_onStarted);
    on<HabitSaved>(_onSaved);
    on<HabitDeleted>(_onDeleted);
    on<HabitToggled>(_onToggled);
  }

  final HabitsRepository _repository;

  Future<void> _onStarted(HabitsStarted event, Emitter<HabitsState> emit) async {
    await _repository.seedIfNeeded();
    emit(HabitsState(isLoading: false, habits: _repository.getAll()));
  }

  Future<void> _onSaved(HabitSaved event, Emitter<HabitsState> emit) async {
    await _repository.save(event.habit);
    emit(HabitsState(isLoading: false, habits: _repository.getAll()));
  }

  Future<void> _onDeleted(HabitDeleted event, Emitter<HabitsState> emit) async {
    await _repository.delete(event.id);
    emit(HabitsState(isLoading: false, habits: _repository.getAll()));
  }

  Future<void> _onToggled(HabitToggled event, Emitter<HabitsState> emit) async {
    final habit = state.habits.firstWhere((h) => h.id == event.id);
    await _repository.save(habit.toggle(event.day));
    emit(HabitsState(isLoading: false, habits: _repository.getAll()));
  }
}
