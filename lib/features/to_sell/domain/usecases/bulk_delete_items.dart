import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';

class BulkDeleteItems implements UseCase<void, List<String>> {
  final ToSellRepository repository;

  BulkDeleteItems(this.repository);

  @override
  Future<Either<Failure, void>> call(List<String> ids) {
    return repository.bulkDelete(ids);
  }
}

