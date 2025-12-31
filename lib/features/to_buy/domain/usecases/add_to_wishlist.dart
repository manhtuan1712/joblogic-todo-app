import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';

class AddToWishlist implements UseCase<void, ItemToBuy> {
  final ToBuyRepository repository;

  AddToWishlist(this.repository);

  @override
  Future<Either<Failure, void>> call(ItemToBuy item) {
    return repository.addToWishlist(item);
  }
}

