import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:joblogic_todo_app/core/network/network_info.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/create_item_offline.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/get_pending_sync_count.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/sell_item_offline.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/sync_items.dart';

// Events
abstract class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

class StartSync extends SyncEvent {}

class CheckPendingSync extends SyncEvent {}

class InitializeSync extends SyncEvent {}

class SellItemOfflineEvent extends SyncEvent {
  final String itemId;

  const SellItemOfflineEvent(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

class CreateItemOfflineEvent extends SyncEvent {
  final Map<String, dynamic> itemData;

  const CreateItemOfflineEvent(this.itemData);

  @override
  List<Object?> get props => [itemData];
}

class ConnectivityChanged extends SyncEvent {
  final bool isConnected;

  const ConnectivityChanged(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

// States
abstract class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

class SyncInitial extends SyncState {}

class SyncInProgress extends SyncState {
  final int totalItems;
  final int syncedItems;

  const SyncInProgress({this.totalItems = 0, this.syncedItems = 0});

  @override
  List<Object?> get props => [totalItems, syncedItems];
}

class SyncIdle extends SyncState {
  final int pendingCount;
  final DateTime? lastSyncTime;
  final bool isOnline;

  const SyncIdle({
    this.pendingCount = 0,
    this.lastSyncTime,
    this.isOnline = true,
  });

  SyncIdle copyWith({
    int? pendingCount,
    DateTime? lastSyncTime,
    bool? isOnline,
  }) {
    return SyncIdle(
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [pendingCount, lastSyncTime, isOnline];
}

class SyncSuccess extends SyncState {
  final DateTime syncTime;

  const SyncSuccess({required this.syncTime});

  @override
  List<Object?> get props => [syncTime];
}

class SyncError extends SyncState {
  final String message;

  const SyncError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final SyncItems syncItems;
  final GetPendingSyncCount getPendingSyncCount;
  final SellItemOffline sellItemOffline;
  final CreateItemOffline createItemOffline;
  final NetworkInfo networkInfo;

  SyncBloc({
    required this.syncItems,
    required this.getPendingSyncCount,
    required this.sellItemOffline,
    required this.createItemOffline,
    required this.networkInfo,
  }) : super(SyncInitial()) {
    on<StartSync>(_onStartSync);
    on<CheckPendingSync>(_onCheckPendingSync);
    on<SellItemOfflineEvent>(_onSellItemOffline);
    on<CreateItemOfflineEvent>(_onCreateItemOffline);
    on<ConnectivityChanged>(_onConnectivityChanged);
    on<InitializeSync>(_onInitializeSync);
    networkInfo.onConnectivityChanged.listen((isConnected) {
      add(ConnectivityChanged(isConnected));
    });
  }

  Future<void> _onStartSync(StartSync event, Emitter<SyncState> emit) async {
    final countResult = await getPendingSyncCount(const NoParams());
    final totalItems = countResult.fold((_) => 0, (count) => count);

    if (totalItems == 0) {
      emit(
        SyncIdle(
          pendingCount: 0,
          lastSyncTime: DateTime.now(),
          isOnline: await networkInfo.isConnected,
        ),
      );
      return;
    }

    emit(SyncInProgress(totalItems: totalItems, syncedItems: 0));

    final result = await syncItems(const NoParams());

    result.fold((failure) => emit(SyncError(failure.message)), (_) {
      final syncTime = DateTime.now();
      emit(SyncSuccess(syncTime: syncTime));
      emit(SyncIdle(pendingCount: 0, lastSyncTime: syncTime, isOnline: true));
    });
  }

  Future<void> _onCheckPendingSync(
    CheckPendingSync event,
    Emitter<SyncState> emit,
  ) async {
    final result = await getPendingSyncCount(const NoParams());
    final isOnline = await networkInfo.isConnected;

    result.fold((failure) => emit(SyncError(failure.message)), (count) {
      final currentState = state;
      DateTime? lastSync;
      if (currentState is SyncIdle) {
        lastSync = currentState.lastSyncTime;
      }
      emit(
        SyncIdle(
          pendingCount: count,
          lastSyncTime: lastSync,
          isOnline: isOnline,
        ),
      );
    });
  }

  Future<void> _onSellItemOffline(
    SellItemOfflineEvent event,
    Emitter<SyncState> emit,
  ) async {
    final result = await sellItemOffline(event.itemId);

    result.fold(
      (failure) => emit(SyncError(failure.message)),
      (_) => add(CheckPendingSync()),
    );
  }

  Future<void> _onCreateItemOffline(
    CreateItemOfflineEvent event,
    Emitter<SyncState> emit,
  ) async {
    final result = await createItemOffline(event.itemData);

    result.fold(
      (failure) => emit(SyncError(failure.message)),
      (_) => add(CheckPendingSync()),
    );
  }

  Future<void> _onConnectivityChanged(
    ConnectivityChanged event,
    Emitter<SyncState> emit,
  ) async {
    final currentState = state;
    if (currentState is SyncIdle) {
      emit(currentState.copyWith(isOnline: event.isConnected));
      if (event.isConnected && currentState.pendingCount > 0) {
        add(StartSync());
      }
    }
  }

  Future<void> _onInitializeSync(
    InitializeSync event,
    Emitter<SyncState> emit,
  ) async {
    final isOnline = await networkInfo.isConnected;
    final countResult = await getPendingSyncCount(const NoParams());

    final pendingCount = countResult.fold((_) => 0, (count) => count);

    emit(SyncIdle(pendingCount: pendingCount, isOnline: isOnline));

    if (isOnline && pendingCount > 0) {
      add(StartSync());
    }
  }

  int get pendingCount {
    final currentState = state;
    if (currentState is SyncIdle) {
      return currentState.pendingCount;
    }
    return 0;
  }
}
