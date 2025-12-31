import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';

class SellItemOffline implements UseCase<void, String> {
  final SyncRepository repository;

  SellItemOffline(this.repository);

  @override
  Future<Either<Failure, void>> call(String itemId) {
    return repository.sellItemOffline(itemId);
  }
}

