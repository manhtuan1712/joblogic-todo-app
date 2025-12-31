import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';

class SyncItems implements UseCase<void, NoParams> {
  final SyncRepository repository;

  SyncItems(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.syncAll();
  }
}

