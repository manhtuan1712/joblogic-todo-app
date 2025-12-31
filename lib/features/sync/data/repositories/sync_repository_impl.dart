import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/constants/app_constants.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/network/network_info.dart';
import 'package:joblogic_todo_app/features/sync/data/datasources/sync_local_datasource.dart';
import 'package:joblogic_todo_app/features/sync/data/datasources/sync_remote_datasource.dart';
import 'package:joblogic_todo_app/features/sync/data/models/sync_item_model.dart';
import 'package:joblogic_todo_app/features/sync/domain/entities/sync_item.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';

class SyncRepositoryImpl implements SyncRepository {
  final SyncLocalDataSource localDataSource;
  final SyncRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  DateTime? _lastSyncTime;

  SyncRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, void>> syncAll() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final pendingItems = await localDataSource.getPendingSyncItems();

      for (final item in pendingItems) {
        try {
          await localDataSource.updateSyncStatus(
            item.id,
            AppConstants.syncInProgress,
          );
          await remoteDataSource.syncItem(item);
          await localDataSource.removeSyncItem(item.id);

          final payloadMap = _parsePayload(item.payload);
          if (payloadMap != null) {
            String? itemId;

            if (item.action == AppConstants.actionSell) {
              itemId = payloadMap['itemId'];
            } else if (item.action == AppConstants.actionCreate) {
              itemId = payloadMap['id'];
            }

            if (itemId != null) {
              await localDataSource.updateItemSyncStatus(itemId, true);
            }
          }
        } catch (e) {
          await localDataSource.updateSyncStatus(
            item.id,
            AppConstants.syncFailed,
          );
        }
      }

      _lastSyncTime = DateTime.now();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  Map<String, dynamic>? _parsePayload(String payload) {
    try {
      if (payload.startsWith('{') && payload.endsWith('}')) {
        final content = payload.substring(1, payload.length - 1);
        final parts = content.split(',');
        final result = <String, dynamic>{};
        for (final part in parts) {
          final keyValue = part.split(':');
          if (keyValue.length == 2) {
            final key = keyValue[0].trim().replaceAll('"', '');
            final value = keyValue[1].trim().replaceAll('"', '');
            result[key] = value;
          }
        }
        return result;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<Either<Failure, List<SyncItem>>> getPendingSyncItems() async {
    try {
      final result = await localDataSource.getPendingSyncItems();
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getPendingSyncCount() async {
    try {
      final count = await localDataSource.getPendingSyncCount();
      return Right(count);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addToSyncQueue(SyncItem item) async {
    try {
      final model = SyncItemModel.fromEntity(item);
      await localDataSource.addToSyncQueue(model);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> markSynced(String id) async {
    try {
      await localDataSource.removeSyncItem(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> sellItemOffline(String itemId) async {
    try {
      await localDataSource.markItemAsSold(itemId);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, DateTime?>> getLastSyncTime() async {
    return Right(_lastSyncTime);
  }

  @override
  Future<Either<Failure, void>> createItemOffline(
    Map<String, dynamic> itemData,
  ) async {
    try {
      await localDataSource.createItemOffline(itemData);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }
}
