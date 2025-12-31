import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';

class GetItemsToSell implements UseCase<List<ItemToSell>, GetItemsToSellParams> {
  final ToSellRepository repository;

  GetItemsToSell(this.repository);

  @override
  Future<Either<Failure, List<ItemToSell>>> call(GetItemsToSellParams params) {
    return repository.getItemsToSell(
      category: params.category,
      isSold: params.isSold,
    );
  }
}

class GetItemsToSellParams extends Equatable {
  final String? category;
  final bool? isSold;

  const GetItemsToSellParams({
    this.category,
    this.isSold,
  });

  @override
  List<Object?> get props => [category, isSold];
}

