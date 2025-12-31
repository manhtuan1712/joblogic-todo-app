import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/wishlist_item.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';

class GetWishlist implements UseCase<List<WishlistItem>, NoParams> {
  final ToBuyRepository repository;

  GetWishlist(this.repository);

  @override
  Future<Either<Failure, List<WishlistItem>>> call(NoParams params) {
    return repository.getWishlist();
  }
}

