import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/add_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/bulk_delete_items.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/delete_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/get_items_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/update_item_to_sell.dart';

// Events
abstract class ToSellEvent extends Equatable {
  const ToSellEvent();

  @override
  List<Object?> get props => [];
}

class LoadItemsToSell extends ToSellEvent {
  final String? category;
  final bool? isSold;

  const LoadItemsToSell({this.category, this.isSold});

  @override
  List<Object?> get props => [category, isSold];
}

class AddItem extends ToSellEvent {
  final ItemToSell item;

  const AddItem(this.item);

  @override
  List<Object?> get props => [item];
}

class UpdateItem extends ToSellEvent {
  final ItemToSell item;

  const UpdateItem(this.item);

  @override
  List<Object?> get props => [item];
}

class DeleteItem extends ToSellEvent {
  final String id;

  const DeleteItem(this.id);

  @override
  List<Object?> get props => [id];
}

class BulkDelete extends ToSellEvent {
  final List<String> ids;

  const BulkDelete(this.ids);

  @override
  List<Object?> get props => [ids];
}

class UndoDelete extends ToSellEvent {
  final ItemToSell item;

  const UndoDelete(this.item);

  @override
  List<Object?> get props => [item];
}

class ToggleSelectionMode extends ToSellEvent {}

class ToggleItemSelection extends ToSellEvent {
  final String id;

  const ToggleItemSelection(this.id);

  @override
  List<Object?> get props => [id];
}

class SelectAllItems extends ToSellEvent {}

class ClearSelection extends ToSellEvent {}

// States
abstract class ToSellState extends Equatable {
  const ToSellState();

  @override
  List<Object?> get props => [];
}

class ToSellInitial extends ToSellState {}

class ToSellLoading extends ToSellState {}

class ToSellLoaded extends ToSellState {
  final List<ItemToSell> items;
  final String? category;
  final bool? isSold;
  final bool isSelectionMode;
  final Set<String> selectedIds;
  final ItemToSell? lastDeletedItem;

  const ToSellLoaded({
    required this.items,
    this.category,
    this.isSold,
    this.isSelectionMode = false,
    this.selectedIds = const {},
    this.lastDeletedItem,
  });

  ToSellLoaded copyWith({
    List<ItemToSell>? items,
    String? category,
    bool? isSold,
    bool? isSelectionMode,
    Set<String>? selectedIds,
    ItemToSell? lastDeletedItem,
  }) {
    return ToSellLoaded(
      items: items ?? this.items,
      category: category ?? this.category,
      isSold: isSold ?? this.isSold,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectedIds: selectedIds ?? this.selectedIds,
      lastDeletedItem: lastDeletedItem,
    );
  }

  @override
  List<Object?> get props => [
    items,
    category,
    isSold,
    isSelectionMode,
    selectedIds,
    lastDeletedItem,
  ];
}

class ToSellError extends ToSellState {
  final String message;

  const ToSellError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ToSellBloc extends Bloc<ToSellEvent, ToSellState> {
  final GetItemsToSell getItemsToSell;
  final AddItemToSell addItemToSell;
  final UpdateItemToSell updateItemToSell;
  final DeleteItemToSell deleteItemToSell;
  final BulkDeleteItems bulkDeleteItems;

  ToSellBloc({
    required this.getItemsToSell,
    required this.addItemToSell,
    required this.updateItemToSell,
    required this.deleteItemToSell,
    required this.bulkDeleteItems,
  }) : super(ToSellInitial()) {
    on<LoadItemsToSell>(_onLoadItemsToSell);
    on<AddItem>(_onAddItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
    on<BulkDelete>(_onBulkDelete);
    on<UndoDelete>(_onUndoDelete);
    on<ToggleSelectionMode>(_onToggleSelectionMode);
    on<ToggleItemSelection>(_onToggleItemSelection);
    on<SelectAllItems>(_onSelectAllItems);
    on<ClearSelection>(_onClearSelection);
  }

  Future<void> _onLoadItemsToSell(
    LoadItemsToSell event,
    Emitter<ToSellState> emit,
  ) async {
    emit(ToSellLoading());

    final result = await getItemsToSell(
      GetItemsToSellParams(category: event.category, isSold: event.isSold),
    );

    result.fold(
      (failure) => emit(ToSellError(failure.message)),
      (items) => emit(
        ToSellLoaded(
          items: items,
          category: event.category,
          isSold: event.isSold,
        ),
      ),
    );
  }

  Future<void> _onAddItem(AddItem event, Emitter<ToSellState> emit) async {
    final result = await addItemToSell(event.item);

    result.fold((failure) => emit(ToSellError(failure.message)), (_) {
      final currentState = state;
      if (currentState is ToSellLoaded) {
        add(
          LoadItemsToSell(
            category: currentState.category,
            isSold: currentState.isSold,
          ),
        );
      }
    });
  }

  Future<void> _onUpdateItem(
    UpdateItem event,
    Emitter<ToSellState> emit,
  ) async {
    final result = await updateItemToSell(event.item);

    result.fold((failure) => emit(ToSellError(failure.message)), (_) {
      final currentState = state;
      if (currentState is ToSellLoaded) {
        add(
          LoadItemsToSell(
            category: currentState.category,
            isSold: currentState.isSold,
          ),
        );
      }
    });
  }

  Future<void> _onDeleteItem(
    DeleteItem event,
    Emitter<ToSellState> emit,
  ) async {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      final deletedItem = currentState.items.firstWhere(
        (item) => item.id == event.id,
        orElse: () => throw Exception('Item not found'),
      );

      final result = await deleteItemToSell(event.id);

      result.fold((failure) => emit(ToSellError(failure.message)), (_) {
        final updatedItems = currentState.items
            .where((i) => i.id != event.id)
            .toList();
        emit(
          currentState.copyWith(
            items: updatedItems,
            lastDeletedItem: deletedItem,
          ),
        );
      });
    }
  }

  Future<void> _onBulkDelete(
    BulkDelete event,
    Emitter<ToSellState> emit,
  ) async {
    final result = await bulkDeleteItems(event.ids);

    result.fold((failure) => emit(ToSellError(failure.message)), (_) {
      final currentState = state;
      if (currentState is ToSellLoaded) {
        final updatedItems = currentState.items
            .where((i) => !event.ids.contains(i.id))
            .toList();
        emit(
          currentState.copyWith(
            items: updatedItems,
            isSelectionMode: false,
            selectedIds: {},
          ),
        );
      }
    });
  }

  Future<void> _onUndoDelete(
    UndoDelete event,
    Emitter<ToSellState> emit,
  ) async {
    final result = await addItemToSell(event.item);

    result.fold((failure) => emit(ToSellError(failure.message)), (_) {
      final currentState = state;
      if (currentState is ToSellLoaded) {
        add(
          LoadItemsToSell(
            category: currentState.category,
            isSold: currentState.isSold,
          ),
        );
      }
    });
  }

  void _onToggleSelectionMode(
    ToggleSelectionMode event,
    Emitter<ToSellState> emit,
  ) {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      emit(
        currentState.copyWith(
          isSelectionMode: !currentState.isSelectionMode,
          selectedIds: {},
        ),
      );
    }
  }

  void _onToggleItemSelection(
    ToggleItemSelection event,
    Emitter<ToSellState> emit,
  ) {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      final newSelection = Set<String>.from(currentState.selectedIds);
      if (newSelection.contains(event.id)) {
        newSelection.remove(event.id);
      } else {
        newSelection.add(event.id);
      }
      emit(currentState.copyWith(selectedIds: newSelection));
    }
  }

  void _onSelectAllItems(SelectAllItems event, Emitter<ToSellState> emit) {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      final allIds = currentState.items.map((i) => i.id).toSet();
      emit(currentState.copyWith(selectedIds: allIds));
    }
  }

  void _onClearSelection(ClearSelection event, Emitter<ToSellState> emit) {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      emit(currentState.copyWith(selectedIds: {}));
    }
  }

  int get itemCount {
    final currentState = state;
    if (currentState is ToSellLoaded) {
      return currentState.items.where((i) => !i.isSold).length;
    }
    return 0;
  }
}
