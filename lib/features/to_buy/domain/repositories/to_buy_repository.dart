import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/wishlist_item.dart';

abstract class ToBuyRepository {
  Future<Either<Failure, List<ItemToBuy>>> getItemsToBuy({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
    bool ascending = true,
  });

  Future<Either<Failure, ItemToBuy>> getItemDetails(String id);

  Future<Either<Failure, void>> addToWishlist(ItemToBuy item);

  Future<Either<Failure, void>> removeFromWishlist(String itemId);

  Future<Either<Failure, List<WishlistItem>>> getWishlist();

  Future<Either<Failure, bool>> isInWishlist(String itemId);
}

