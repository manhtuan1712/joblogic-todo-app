import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/network/network_info.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/domain/repositories/to_call_repository.dart';
import 'package:joblogic_todo_app/features/to_call/data/datasources/to_call_remote_datasource.dart';

class ToCallRepositoryImpl implements ToCallRepository {
  final ToCallRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  DateTime? _lastSyncedTime;

  ToCallRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<PersonToCall>>> getPersonsToCall({
    int page = 1,
    int limit = 10,
    String? filter,
    String? priority,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getPersonsToCall(
          page: page,
          limit: limit,
          filter: filter,
          priority: priority,
        );
        _lastSyncedTime = DateTime.now();
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, PersonToCall>> markAsCalled(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.markAsCalled(id);
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, DateTime>> getLastSyncedTime() async {
    if (_lastSyncedTime != null) {
      return Right(_lastSyncedTime!);
    }
    return Left(const CacheFailure(message: 'No sync time available'));
  }
}

