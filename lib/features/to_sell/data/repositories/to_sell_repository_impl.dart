import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';
import 'package:joblogic_todo_app/features/to_sell/data/datasources/to_sell_local_datasource.dart';
import 'package:joblogic_todo_app/features/to_sell/data/models/item_to_sell_model.dart';

class ToSellRepositoryImpl implements ToSellRepository {
  final ToSellLocalDataSource localDataSource;

  ToSellRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ItemToSell>>> getItemsToSell({
    String? category,
    bool? isSold,
  }) async {
    try {
      final result = await localDataSource.getItems(
        category: category,
        isSold: isSold,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, ItemToSell>> getItemById(String id) async {
    try {
      final result = await localDataSource.getItemById(id);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, ItemToSell>> addItem(ItemToSell item) async {
    try {
      final model = ItemToSellModel.fromEntity(item);
      final result = await localDataSource.addItem(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, ItemToSell>> updateItem(ItemToSell item) async {
    try {
      final model = ItemToSellModel.fromEntity(item);
      final result = await localDataSource.updateItem(model);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteItem(String id) async {
    try {
      await localDataSource.deleteItem(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> bulkDelete(List<String> ids) async {
    try {
      await localDataSource.bulkDelete(ids);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getItemCount() async {
    try {
      final count = await localDataSource.getItemCount();
      return Right(count);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getUnsyncedCount() async {
    try {
      final count = await localDataSource.getUnsyncedCount();
      return Right(count);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }
}

