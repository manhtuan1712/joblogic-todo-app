import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';

class GetItemsToBuy implements UseCase<List<ItemToBuy>, GetItemsParams> {
  final ToBuyRepository repository;

  GetItemsToBuy(this.repository);

  @override
  Future<Either<Failure, List<ItemToBuy>>> call(GetItemsParams params) {
    return repository.getItemsToBuy(
      page: params.page,
      limit: params.limit,
      category: params.category,
      sortBy: params.sortBy,
      ascending: params.ascending,
    );
  }
}

class GetItemsParams extends Equatable {
  final int page;
  final int limit;
  final String? category;
  final String? sortBy;
  final bool ascending;

  const GetItemsParams({
    this.page = 1,
    this.limit = 10,
    this.category,
    this.sortBy,
    this.ascending = true,
  });

  @override
  List<Object?> get props => [page, limit, category, sortBy, ascending];
}

