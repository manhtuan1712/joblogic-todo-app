import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:joblogic_todo_app/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/bloc/to_buy_bloc.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/bloc/to_call_bloc.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/bloc/to_sell_bloc.dart';

// Events
abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomeData extends HomeEvent {}

class RefreshCounts extends HomeEvent {}

// States
abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final int toCallCount;
  final int toBuyCount;
  final int toSellCount;
  final int pendingSyncCount;

  const HomeLoaded({
    this.toCallCount = 0,
    this.toBuyCount = 0,
    this.toSellCount = 0,
    this.pendingSyncCount = 0,
  });

  HomeLoaded copyWith({
    int? toCallCount,
    int? toBuyCount,
    int? toSellCount,
    int? pendingSyncCount,
  }) {
    return HomeLoaded(
      toCallCount: toCallCount ?? this.toCallCount,
      toBuyCount: toBuyCount ?? this.toBuyCount,
      toSellCount: toSellCount ?? this.toSellCount,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
    );
  }

  @override
  List<Object?> get props => [
    toCallCount,
    toBuyCount,
    toSellCount,
    pendingSyncCount,
  ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ToCallBloc toCallBloc;
  final ToBuyBloc toBuyBloc;
  final ToSellBloc toSellBloc;
  final SyncBloc syncBloc;

  HomeBloc({
    required this.toCallBloc,
    required this.toBuyBloc,
    required this.toSellBloc,
    required this.syncBloc,
  }) : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshCounts>(_onRefreshCounts);

    toCallBloc.stream.listen((_) => add(RefreshCounts()));
    toBuyBloc.stream.listen((_) => add(RefreshCounts()));
    toSellBloc.stream.listen((_) => add(RefreshCounts()));
    syncBloc.stream.listen((_) => add(RefreshCounts()));
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());

    toCallBloc.add(const LoadPersonsToCall());
    toBuyBloc.add(const LoadItemsToBuy());
    toSellBloc.add(const LoadItemsToSell());
    syncBloc.add(CheckPendingSync());

    emit(const HomeLoaded());
  }

  void _onRefreshCounts(RefreshCounts event, Emitter<HomeState> emit) {
    emit(
      HomeLoaded(
        toCallCount: toCallBloc.itemCount,
        toBuyCount: toBuyBloc.itemCount,
        toSellCount: toSellBloc.itemCount,
        pendingSyncCount: syncBloc.pendingCount,
      ),
    );
  }
}
