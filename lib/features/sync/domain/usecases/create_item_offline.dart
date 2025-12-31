import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';

class CreateItemOffline {
  final SyncRepository repository;

  CreateItemOffline(this.repository);

  Future<Either<Failure, void>> call(Map<String, dynamic> itemData) {
    return repository.createItemOffline(itemData);
  }
}
