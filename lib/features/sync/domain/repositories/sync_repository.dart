import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/sync/domain/entities/sync_item.dart';

abstract class SyncRepository {
  Future<Either<Failure, void>> syncAll();

  Future<Either<Failure, List<SyncItem>>> getPendingSyncItems();

  Future<Either<Failure, int>> getPendingSyncCount();

  Future<Either<Failure, void>> addToSyncQueue(SyncItem item);

  Future<Either<Failure, void>> markSynced(String id);

  Future<Either<Failure, void>> sellItemOffline(String itemId);

  Future<Either<Failure, void>> createItemOffline(
    Map<String, dynamic> itemData,
  );

  Future<Either<Failure, DateTime?>> getLastSyncTime();
}
