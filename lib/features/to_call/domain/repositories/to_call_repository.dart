import 'package:dartz/dartz.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';

abstract class ToCallRepository {
  Future<Either<Failure, List<PersonToCall>>> getPersonsToCall({
    int page = 1,
    int limit = 10,
    String? filter,
    String? priority,
  });

  Future<Either<Failure, PersonToCall>> markAsCalled(String id);

  Future<Either<Failure, DateTime>> getLastSyncedTime();
}

