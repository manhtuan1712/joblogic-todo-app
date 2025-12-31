import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';

class UpdateItemToSell implements UseCase<ItemToSell, ItemToSell> {
  final ToSellRepository repository;

  UpdateItemToSell(this.repository);

  @override
  Future<Either<Failure, ItemToSell>> call(ItemToSell item) {
    return repository.updateItem(item);
  }
}

