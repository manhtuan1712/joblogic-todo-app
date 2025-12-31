import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/network/network_info.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/wishlist_item.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';
import 'package:joblogic_todo_app/features/to_buy/data/datasources/to_buy_local_datasource.dart';
import 'package:joblogic_todo_app/features/to_buy/data/datasources/to_buy_remote_datasource.dart';

class ToBuyRepositoryImpl implements ToBuyRepository {
  final ToBuyRemoteDataSource remoteDataSource;
  final ToBuyLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ToBuyRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ItemToBuy>>> getItemsToBuy({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
    bool ascending = true,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getItemsToBuy(
          page: page,
          limit: limit,
          category: category,
          sortBy: sortBy,
          ascending: ascending,
        );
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
  Future<Either<Failure, ItemToBuy>> getItemDetails(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getItemDetails(id);
        return Right(result);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> addToWishlist(ItemToBuy item) async {
    try {
      await localDataSource.addToWishlist(item);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromWishlist(String itemId) async {
    try {
      await localDataSource.removeFromWishlist(itemId);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<WishlistItem>>> getWishlist() async {
    try {
      final result = await localDataSource.getWishlist();
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isInWishlist(String itemId) async {
    try {
      final result = await localDataSource.isInWishlist(itemId);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }
}

