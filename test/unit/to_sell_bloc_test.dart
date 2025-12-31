import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:joblogic_todo_app/core/errors/failures.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/get_items_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/add_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/update_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/delete_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/bulk_delete_items.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/bloc/to_sell_bloc.dart';

@GenerateMocks([
  GetItemsToSell,
  AddItemToSell,
  UpdateItemToSell,
  DeleteItemToSell,
  BulkDeleteItems,
])
import 'to_sell_bloc_test.mocks.dart';

void main() {
  late ToSellBloc bloc;
  late MockGetItemsToSell mockGetItemsToSell;
  late MockAddItemToSell mockAddItemToSell;
  late MockUpdateItemToSell mockUpdateItemToSell;
  late MockDeleteItemToSell mockDeleteItemToSell;
  late MockBulkDeleteItems mockBulkDeleteItems;

  setUp(() {
    mockGetItemsToSell = MockGetItemsToSell();
    mockAddItemToSell = MockAddItemToSell();
    mockUpdateItemToSell = MockUpdateItemToSell();
    mockDeleteItemToSell = MockDeleteItemToSell();
    mockBulkDeleteItems = MockBulkDeleteItems();

    bloc = ToSellBloc(
      getItemsToSell: mockGetItemsToSell,
      addItemToSell: mockAddItemToSell,
      updateItemToSell: mockUpdateItemToSell,
      deleteItemToSell: mockDeleteItemToSell,
      bulkDeleteItems: mockBulkDeleteItems,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final testItem = ItemToSell(
    id: '1',
    name: 'Test Item',
    description: 'Test Description',
    price: 99.99,
    quantity: 1,
    category: 'Electronics',
    createdAt: DateTime(2024, 12, 1),
    updatedAt: DateTime(2024, 12, 1),
    isSold: false,
    isSynced: true,
  );

  final testItems = [testItem];

  group('ToSellBloc', () {
    test('initial state is ToSellInitial', () {
      expect(bloc.state, isA<ToSellInitial>());
    });

    group('LoadItemsToSell', () {
      blocTest<ToSellBloc, ToSellState>(
        'emits [ToSellLoading, ToSellLoaded] when loading items succeeds',
        build: () {
          when(mockGetItemsToSell(any))
              .thenAnswer((_) async => Right(testItems));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadItemsToSell()),
        expect: () => [
          isA<ToSellLoading>(),
          isA<ToSellLoaded>()
              .having((s) => s.items.length, 'items length', 1)
              .having((s) => s.items.first.name, 'first item name', 'Test Item'),
        ],
        verify: (_) {
          verify(mockGetItemsToSell(any)).called(1);
        },
      );

      blocTest<ToSellBloc, ToSellState>(
        'emits [ToSellLoading, ToSellError] when loading items fails',
        build: () {
          when(mockGetItemsToSell(any)).thenAnswer(
            (_) async => const Left(DatabaseFailure(message: 'Database error')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadItemsToSell()),
        expect: () => [
          isA<ToSellLoading>(),
          isA<ToSellError>()
              .having((s) => s.message, 'error message', 'Database error'),
        ],
      );

      blocTest<ToSellBloc, ToSellState>(
        'filters items by category when category is provided',
        build: () {
          when(mockGetItemsToSell(any))
              .thenAnswer((_) async => Right(testItems));
          return bloc;
        },
        act: (bloc) =>
            bloc.add(const LoadItemsToSell(category: 'Electronics')),
        expect: () => [
          isA<ToSellLoading>(),
          isA<ToSellLoaded>().having(
            (s) => s.category,
            'category',
            'Electronics',
          ),
        ],
        verify: (_) {
          verify(mockGetItemsToSell(const GetItemsToSellParams(
            category: 'Electronics',
          ))).called(1);
        },
      );
    });

    group('AddItem', () {
      blocTest<ToSellBloc, ToSellState>(
        'adds item and reloads list on success',
        build: () {
          when(mockAddItemToSell(any))
              .thenAnswer((_) async => Right(testItem));
          when(mockGetItemsToSell(any))
              .thenAnswer((_) async => Right(testItems));
          return bloc;
        },
        seed: () => ToSellLoaded(items: const []),
        act: (bloc) => bloc.add(AddItem(testItem)),
        verify: (_) {
          verify(mockAddItemToSell(testItem)).called(1);
        },
      );

      blocTest<ToSellBloc, ToSellState>(
        'emits error when add item fails',
        build: () {
          when(mockAddItemToSell(any)).thenAnswer(
            (_) async => const Left(DatabaseFailure(message: 'Insert failed')),
          );
          return bloc;
        },
        seed: () => ToSellLoaded(items: const []),
        act: (bloc) => bloc.add(AddItem(testItem)),
        expect: () => [
          isA<ToSellError>()
              .having((s) => s.message, 'error message', 'Insert failed'),
        ],
      );
    });

    group('DeleteItem', () {
      blocTest<ToSellBloc, ToSellState>(
        'removes item from list and stores for undo',
        build: () {
          when(mockDeleteItemToSell(any))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        seed: () => ToSellLoaded(items: testItems),
        act: (bloc) => bloc.add(const DeleteItem('1')),
        expect: () => [
          isA<ToSellLoaded>()
              .having((s) => s.items.isEmpty, 'items empty', true)
              .having((s) => s.lastDeletedItem?.id, 'last deleted id', '1'),
        ],
        verify: (_) {
          verify(mockDeleteItemToSell('1')).called(1);
        },
      );
    });

    group('Selection Mode', () {
      blocTest<ToSellBloc, ToSellState>(
        'toggles selection mode',
        build: () => bloc,
        seed: () => ToSellLoaded(items: testItems, isSelectionMode: false),
        act: (bloc) => bloc.add(ToggleSelectionMode()),
        expect: () => [
          isA<ToSellLoaded>()
              .having((s) => s.isSelectionMode, 'selection mode', true),
        ],
      );

      blocTest<ToSellBloc, ToSellState>(
        'toggles item selection',
        build: () => bloc,
        seed: () => ToSellLoaded(
          items: testItems,
          isSelectionMode: true,
          selectedIds: const {},
        ),
        act: (bloc) => bloc.add(const ToggleItemSelection('1')),
        expect: () => [
          isA<ToSellLoaded>()
              .having((s) => s.selectedIds.contains('1'), 'item selected', true),
        ],
      );

      blocTest<ToSellBloc, ToSellState>(
        'selects all items',
        build: () => bloc,
        seed: () => ToSellLoaded(
          items: testItems,
          isSelectionMode: true,
          selectedIds: const {},
        ),
        act: (bloc) => bloc.add(SelectAllItems()),
        expect: () => [
          isA<ToSellLoaded>()
              .having((s) => s.selectedIds.length, 'selected count', 1),
        ],
      );
    });

    group('BulkDelete', () {
      blocTest<ToSellBloc, ToSellState>(
        'deletes multiple items and exits selection mode',
        build: () {
          when(mockBulkDeleteItems(any))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        seed: () => ToSellLoaded(
          items: testItems,
          isSelectionMode: true,
          selectedIds: const {'1'},
        ),
        act: (bloc) => bloc.add(const BulkDelete(['1'])),
        expect: () => [
          isA<ToSellLoaded>()
              .having((s) => s.items.isEmpty, 'items empty', true)
              .having((s) => s.isSelectionMode, 'selection mode', false)
              .having((s) => s.selectedIds.isEmpty, 'selected empty', true),
        ],
        verify: (_) {
          verify(mockBulkDeleteItems(['1'])).called(1);
        },
      );
    });
  });
}

