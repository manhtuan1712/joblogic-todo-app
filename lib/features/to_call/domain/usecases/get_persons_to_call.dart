import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/core/usecases/usecase.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/domain/repositories/to_call_repository.dart';

class GetPersonsToCall implements UseCase<List<PersonToCall>, GetPersonsParams> {
  final ToCallRepository repository;

  GetPersonsToCall(this.repository);

  @override
  Future<Either<Failure, List<PersonToCall>>> call(GetPersonsParams params) {
    return repository.getPersonsToCall(
      page: params.page,
      limit: params.limit,
      filter: params.filter,
      priority: params.priority,
    );
  }
}

class GetPersonsParams extends Equatable {
  final int page;
  final int limit;
  final String? filter;
  final String? priority;

  const GetPersonsParams({
    this.page = 1,
    this.limit = 10,
    this.filter,
    this.priority,
  });

  @override
  List<Object?> get props => [page, limit, filter, priority];
}

