import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/domain/usecases/get_persons_to_call.dart';

// Events
abstract class ToCallEvent extends Equatable {
  const ToCallEvent();

  @override
  List<Object?> get props => [];
}

class LoadPersonsToCall extends ToCallEvent {
  final int page;
  final String? filter;
  final String? priority;
  final bool refresh;

  const LoadPersonsToCall({
    this.page = 1,
    this.filter,
    this.priority,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, filter, priority, refresh];
}

class RefreshPersonsToCall extends ToCallEvent {}

class FilterChanged extends ToCallEvent {
  final String? filter;
  final String? priority;

  const FilterChanged({this.filter, this.priority});

  @override
  List<Object?> get props => [filter, priority];
}

// States
abstract class ToCallState extends Equatable {
  const ToCallState();

  @override
  List<Object?> get props => [];
}

class ToCallInitial extends ToCallState {}

class ToCallLoading extends ToCallState {}

class ToCallLoaded extends ToCallState {
  final List<PersonToCall> persons;
  final int currentPage;
  final bool hasMore;
  final String? filter;
  final String? priority;
  final DateTime? lastSynced;

  const ToCallLoaded({
    required this.persons,
    this.currentPage = 1,
    this.hasMore = true,
    this.filter,
    this.priority,
    this.lastSynced,
  });

  ToCallLoaded copyWith({
    List<PersonToCall>? persons,
    int? currentPage,
    bool? hasMore,
    String? filter,
    String? priority,
    DateTime? lastSynced,
  }) {
    return ToCallLoaded(
      persons: persons ?? this.persons,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
      priority: priority ?? this.priority,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }

  @override
  List<Object?> get props => [persons, currentPage, hasMore, filter, priority, lastSynced];
}

class ToCallError extends ToCallState {
  final String message;

  const ToCallError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ToCallBloc extends Bloc<ToCallEvent, ToCallState> {
  final GetPersonsToCall getPersonsToCall;
  static const int _pageSize = 10;

  ToCallBloc({required this.getPersonsToCall}) : super(ToCallInitial()) {
    on<LoadPersonsToCall>(_onLoadPersonsToCall);
    on<RefreshPersonsToCall>(_onRefreshPersonsToCall);
    on<FilterChanged>(_onFilterChanged);
  }

  Future<void> _onLoadPersonsToCall(
    LoadPersonsToCall event,
    Emitter<ToCallState> emit,
  ) async {
    final currentState = state;
    
    if (event.refresh || currentState is! ToCallLoaded) {
      emit(ToCallLoading());
    }

    final result = await getPersonsToCall(GetPersonsParams(
      page: event.page,
      limit: _pageSize,
      filter: event.filter,
      priority: event.priority,
    ));

    result.fold(
      (failure) => emit(ToCallError(failure.message)),
      (persons) {
        if (currentState is ToCallLoaded && event.page > 1 && !event.refresh) {
          emit(currentState.copyWith(
            persons: [...currentState.persons, ...persons],
            currentPage: event.page,
            hasMore: persons.length >= _pageSize,
            lastSynced: DateTime.now(),
          ));
        } else {
          emit(ToCallLoaded(
            persons: persons,
            currentPage: event.page,
            hasMore: persons.length >= _pageSize,
            filter: event.filter,
            priority: event.priority,
            lastSynced: DateTime.now(),
          ));
        }
      },
    );
  }

  Future<void> _onRefreshPersonsToCall(
    RefreshPersonsToCall event,
    Emitter<ToCallState> emit,
  ) async {
    final currentState = state;
    String? filter;
    String? priority;

    if (currentState is ToCallLoaded) {
      filter = currentState.filter;
      priority = currentState.priority;
    }

    add(LoadPersonsToCall(
      page: 1,
      filter: filter,
      priority: priority,
      refresh: true,
    ));
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<ToCallState> emit,
  ) async {
    add(LoadPersonsToCall(
      page: 1,
      filter: event.filter,
      priority: event.priority,
      refresh: true,
    ));
  }

  int get itemCount {
    final currentState = state;
    if (currentState is ToCallLoaded) {
      return currentState.persons.length;
    }
    return 0;
  }
}

