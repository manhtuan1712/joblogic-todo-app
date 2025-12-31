import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/domain/usecases/get_persons_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/bloc/to_call_bloc.dart';

@GenerateMocks([GetPersonsToCall])
import 'to_call_bloc_test.mocks.dart';

void main() {
  late ToCallBloc bloc;
  late MockGetPersonsToCall mockGetPersonsToCall;

  setUp(() {
    mockGetPersonsToCall = MockGetPersonsToCall();
    bloc = ToCallBloc(getPersonsToCall: mockGetPersonsToCall);
  });

  tearDown(() {
    bloc.close();
  });

  final testPerson = PersonToCall(
    id: '1',
    name: 'John Doe',
    phoneNumber: '+1 234 567 8901',
    email: 'john@example.com',
    company: 'Tech Corp',
    notes: 'Follow up',
    priority: 'high',
    isCalled: false,
    createdAt: DateTime(2024, 12, 1),
  );

  final testPersons = [testPerson];

  group('ToCallBloc', () {
    test('initial state is ToCallInitial', () {
      expect(bloc.state, isA<ToCallInitial>());
    });

    group('LoadPersonsToCall', () {
      blocTest<ToCallBloc, ToCallState>(
        'emits [ToCallLoading, ToCallLoaded] when loading persons succeeds',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadPersonsToCall()),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallLoaded>()
              .having((s) => s.persons.length, 'persons length', 1)
              .having((s) => s.persons.first.name, 'first person name', 'John Doe')
              .having((s) => s.currentPage, 'current page', 1)
              .having((s) => s.lastSynced, 'last synced', isNotNull),
        ],
        verify: (_) {
          verify(mockGetPersonsToCall(any)).called(1);
        },
      );

      blocTest<ToCallBloc, ToCallState>(
        'emits [ToCallLoading, ToCallError] when loading persons fails',
        build: () {
          when(mockGetPersonsToCall(any)).thenAnswer(
            (_) async => const Left(NetworkFailure(message: 'No connection')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadPersonsToCall()),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallError>()
              .having((s) => s.message, 'error message', 'No connection'),
        ],
      );

      blocTest<ToCallBloc, ToCallState>(
        'correctly handles pagination by appending results',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        seed: () => ToCallLoaded(
          persons: testPersons,
          currentPage: 1,
          hasMore: true,
        ),
        act: (bloc) => bloc.add(const LoadPersonsToCall(page: 2)),
        expect: () => [
          isA<ToCallLoaded>()
              .having((s) => s.persons.length, 'persons length', 2)
              .having((s) => s.currentPage, 'current page', 2),
        ],
      );

      blocTest<ToCallBloc, ToCallState>(
        'sets hasMore to false when less than page size items returned',
        build: () {
          // Return less than 10 items (page size)
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right([testPerson]));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadPersonsToCall()),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallLoaded>()
              .having((s) => s.hasMore, 'has more', false),
        ],
      );

      blocTest<ToCallBloc, ToCallState>(
        'passes filter and priority parameters correctly',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadPersonsToCall(
          filter: 'John',
          priority: 'high',
        )),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallLoaded>()
              .having((s) => s.filter, 'filter', 'John')
              .having((s) => s.priority, 'priority', 'high'),
        ],
        verify: (_) {
          verify(mockGetPersonsToCall(const GetPersonsParams(
            page: 1,
            limit: 10,
            filter: 'John',
            priority: 'high',
          ))).called(1);
        },
      );
    });

    group('RefreshPersonsToCall', () {
      blocTest<ToCallBloc, ToCallState>(
        'refreshes list from page 1 while preserving filters',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        seed: () => const ToCallLoaded(
          persons: [],
          currentPage: 3,
          filter: 'John',
          priority: 'high',
        ),
        act: (bloc) => bloc.add(RefreshPersonsToCall()),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallLoaded>()
              .having((s) => s.currentPage, 'current page', 1)
              .having((s) => s.filter, 'filter', 'John')
              .having((s) => s.priority, 'priority', 'high'),
        ],
      );
    });

    group('FilterChanged', () {
      blocTest<ToCallBloc, ToCallState>(
        'applies new filter and reloads from page 1',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        seed: () => const ToCallLoaded(
          persons: [],
          currentPage: 5,
          filter: 'Old',
          priority: 'low',
        ),
        act: (bloc) => bloc.add(const FilterChanged(
          filter: 'New',
          priority: 'high',
        )),
        expect: () => [
          isA<ToCallLoading>(),
          isA<ToCallLoaded>()
              .having((s) => s.currentPage, 'current page', 1)
              .having((s) => s.filter, 'filter', 'New')
              .having((s) => s.priority, 'priority', 'high'),
        ],
      );
    });

    group('itemCount', () {
      test('returns 0 when state is not ToCallLoaded', () {
        expect(bloc.itemCount, 0);
      });

      blocTest<ToCallBloc, ToCallState>(
        'returns correct count when state is ToCallLoaded',
        build: () {
          when(mockGetPersonsToCall(any))
              .thenAnswer((_) async => Right(testPersons));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadPersonsToCall()),
        verify: (bloc) {
          expect(bloc.itemCount, 1);
        },
      );
    });
  });
}

