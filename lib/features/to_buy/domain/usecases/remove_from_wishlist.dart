import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';

class RemoveFromWishlist implements UseCase<void, String> {
  final ToBuyRepository repository;

  RemoveFromWishlist(this.repository);

  @override
  Future<Either<Failure, void>> call(String itemId) {
    return repository.removeFromWishlist(itemId);
  }
}

