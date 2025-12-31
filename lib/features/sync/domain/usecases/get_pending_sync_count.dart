import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';

class GetPendingSyncCount implements UseCase<int, NoParams> {
  final SyncRepository repository;

  GetPendingSyncCount(this.repository);

  @override
  Future<Either<Failure, int>> call(NoParams params) {
    return repository.getPendingSyncCount();
  }
}

