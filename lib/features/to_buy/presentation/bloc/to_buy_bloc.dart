import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/wishlist_item.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/get_items_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/add_to_wishlist.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/remove_from_wishlist.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/get_wishlist.dart';

// Events
abstract class ToBuyEvent extends Equatable {
  const ToBuyEvent();

  @override
  List<Object?> get props => [];
}

class LoadItemsToBuy extends ToBuyEvent {
  final int page;
  final String? category;
  final String? sortBy;
  final bool ascending;
  final bool refresh;

  const LoadItemsToBuy({
    this.page = 1,
    this.category,
    this.sortBy,
    this.ascending = true,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, category, sortBy, ascending, refresh];
}

class AddItemToWishlist extends ToBuyEvent {
  final ItemToBuy item;

  const AddItemToWishlist(this.item);

  @override
  List<Object?> get props => [item];
}

class RemoveItemFromWishlist extends ToBuyEvent {
  final String itemId;

  const RemoveItemFromWishlist(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

class LoadWishlist extends ToBuyEvent {}

class SortChanged extends ToBuyEvent {
  final String sortBy;
  final bool ascending;

  const SortChanged({required this.sortBy, required this.ascending});

  @override
  List<Object?> get props => [sortBy, ascending];
}

class CategoryChanged extends ToBuyEvent {
  final String? category;

  const CategoryChanged(this.category);

  @override
  List<Object?> get props => [category];
}

// States
abstract class ToBuyState extends Equatable {
  const ToBuyState();

  @override
  List<Object?> get props => [];
}

class ToBuyInitial extends ToBuyState {}

class ToBuyLoading extends ToBuyState {}

class ToBuyLoaded extends ToBuyState {
  final List<ItemToBuy> items;
  final List<WishlistItem> wishlist;
  final int currentPage;
  final bool hasMore;
  final String? category;
  final String? sortBy;
  final bool ascending;

  const ToBuyLoaded({
    required this.items,
    this.wishlist = const [],
    this.currentPage = 1,
    this.hasMore = true,
    this.category,
    this.sortBy,
    this.ascending = true,
  });

  ToBuyLoaded copyWith({
    List<ItemToBuy>? items,
    List<WishlistItem>? wishlist,
    int? currentPage,
    bool? hasMore,
    String? category,
    String? sortBy,
    bool? ascending,
  }) {
    return ToBuyLoaded(
      items: items ?? this.items,
      wishlist: wishlist ?? this.wishlist,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      category: category ?? this.category,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }

  bool isInWishlist(String itemId) {
    return wishlist.any((w) => w.itemId == itemId);
  }

  @override
  List<Object?> get props => [items, wishlist, currentPage, hasMore, category, sortBy, ascending];
}

class ToBuyError extends ToBuyState {
  final String message;

  const ToBuyError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ToBuyBloc extends Bloc<ToBuyEvent, ToBuyState> {
  final GetItemsToBuy getItemsToBuy;
  final AddToWishlist addToWishlist;
  final RemoveFromWishlist removeFromWishlist;
  final GetWishlist getWishlist;
  static const int _pageSize = 10;

  ToBuyBloc({
    required this.getItemsToBuy,
    required this.addToWishlist,
    required this.removeFromWishlist,
    required this.getWishlist,
  }) : super(ToBuyInitial()) {
    on<LoadItemsToBuy>(_onLoadItemsToBuy);
    on<AddItemToWishlist>(_onAddItemToWishlist);
    on<RemoveItemFromWishlist>(_onRemoveItemFromWishlist);
    on<LoadWishlist>(_onLoadWishlist);
    on<SortChanged>(_onSortChanged);
    on<CategoryChanged>(_onCategoryChanged);
  }

  Future<void> _onLoadItemsToBuy(
    LoadItemsToBuy event,
    Emitter<ToBuyState> emit,
  ) async {
    final currentState = state;
    
    if (event.refresh || currentState is! ToBuyLoaded) {
      emit(ToBuyLoading());
    }

    final result = await getItemsToBuy(GetItemsParams(
      page: event.page,
      limit: _pageSize,
      category: event.category,
      sortBy: event.sortBy,
      ascending: event.ascending,
    ));

    final wishlistResult = await getWishlist(const NoParams());
    final wishlistItems = wishlistResult.fold((_) => <WishlistItem>[], (w) => w);

    result.fold(
      (failure) => emit(ToBuyError(failure.message)),
      (items) {
        if (currentState is ToBuyLoaded && event.page > 1 && !event.refresh) {
          emit(currentState.copyWith(
            items: [...currentState.items, ...items],
            wishlist: wishlistItems,
            currentPage: event.page,
            hasMore: items.length >= _pageSize,
          ));
        } else {
          emit(ToBuyLoaded(
            items: items,
            wishlist: wishlistItems,
            currentPage: event.page,
            hasMore: items.length >= _pageSize,
            category: event.category,
            sortBy: event.sortBy,
            ascending: event.ascending,
          ));
        }
      },
    );
  }

  Future<void> _onAddItemToWishlist(
    AddItemToWishlist event,
    Emitter<ToBuyState> emit,
  ) async {
    await addToWishlist(event.item);
    
    final wishlistResult = await getWishlist(const NoParams());
    wishlistResult.fold(
      (_) {},
      (wishlist) {
        final currentState = state;
        if (currentState is ToBuyLoaded) {
          emit(currentState.copyWith(wishlist: wishlist));
        }
      },
    );
  }

  Future<void> _onRemoveItemFromWishlist(
    RemoveItemFromWishlist event,
    Emitter<ToBuyState> emit,
  ) async {
    await removeFromWishlist(event.itemId);
    
    final wishlistResult = await getWishlist(const NoParams());
    wishlistResult.fold(
      (_) {},
      (wishlist) {
        final currentState = state;
        if (currentState is ToBuyLoaded) {
          emit(currentState.copyWith(wishlist: wishlist));
        }
      },
    );
  }

  Future<void> _onLoadWishlist(
    LoadWishlist event,
    Emitter<ToBuyState> emit,
  ) async {
    final wishlistResult = await getWishlist(const NoParams());
    wishlistResult.fold(
      (_) {},
      (wishlist) {
        final currentState = state;
        if (currentState is ToBuyLoaded) {
          emit(currentState.copyWith(wishlist: wishlist));
        }
      },
    );
  }

  Future<void> _onSortChanged(
    SortChanged event,
    Emitter<ToBuyState> emit,
  ) async {
    final currentState = state;
    String? category;
    if (currentState is ToBuyLoaded) {
      category = currentState.category;
    }
    
    add(LoadItemsToBuy(
      page: 1,
      category: category,
      sortBy: event.sortBy,
      ascending: event.ascending,
      refresh: true,
    ));
  }

  Future<void> _onCategoryChanged(
    CategoryChanged event,
    Emitter<ToBuyState> emit,
  ) async {
    final currentState = state;
    String? sortBy;
    bool ascending = true;
    if (currentState is ToBuyLoaded) {
      sortBy = currentState.sortBy;
      ascending = currentState.ascending;
    }
    
    add(LoadItemsToBuy(
      page: 1,
      category: event.category,
      sortBy: sortBy,
      ascending: ascending,
      refresh: true,
    ));
  }

  int get itemCount {
    final currentState = state;
    if (currentState is ToBuyLoaded) {
      return currentState.items.length;
    }
    return 0;
  }

  int get wishlistCount {
    final currentState = state;
    if (currentState is ToBuyLoaded) {
      return currentState.wishlist.length;
    }
    return 0;
  }
}

