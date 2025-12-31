import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';

class DeleteItemToSell implements UseCase<void, String> {
  final ToSellRepository repository;

  DeleteItemToSell(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) {
    return repository.deleteItem(id);
  }
}

