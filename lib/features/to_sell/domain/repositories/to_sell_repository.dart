import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';

abstract class ToSellRepository {
  Future<Either<Failure, List<ItemToSell>>> getItemsToSell({
    String? category,
    bool? isSold,
  });

  Future<Either<Failure, ItemToSell>> getItemById(String id);

  Future<Either<Failure, ItemToSell>> addItem(ItemToSell item);

  Future<Either<Failure, ItemToSell>> updateItem(ItemToSell item);

  Future<Either<Failure, void>> deleteItem(String id);

  Future<Either<Failure, void>> bulkDelete(List<String> ids);

  Future<Either<Failure, int>> getItemCount();

  Future<Either<Failure, int>> getUnsyncedCount();
}

