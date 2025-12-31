import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';

import 'package:joblogic_todo_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:joblogic_todo_app/features/sync/data/datasources/sync_local_datasource.dart';
import 'package:joblogic_todo_app/features/sync/data/datasources/sync_remote_datasource.dart';
import 'package:joblogic_todo_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:joblogic_todo_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/create_item_offline.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/get_pending_sync_count.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/sell_item_offline.dart';
import 'package:joblogic_todo_app/features/sync/domain/usecases/sync_items.dart';
import 'package:joblogic_todo_app/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:joblogic_todo_app/features/to_buy/data/datasources/to_buy_local_datasource.dart';
import 'package:joblogic_todo_app/features/to_buy/data/datasources/to_buy_remote_datasource.dart';
import 'package:joblogic_todo_app/features/to_buy/data/repositories/to_buy_repository_impl.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/repositories/to_buy_repository.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/add_to_wishlist.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/get_items_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/get_wishlist.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/usecases/remove_from_wishlist.dart';
import 'package:joblogic_todo_app/features/to_buy/presentation/bloc/to_buy_bloc.dart';
// Features
import 'package:joblogic_todo_app/features/to_call/data/datasources/to_call_remote_datasource.dart';
import 'package:joblogic_todo_app/features/to_call/data/repositories/to_call_repository_impl.dart';
import 'package:joblogic_todo_app/features/to_call/domain/repositories/to_call_repository.dart';
import 'package:joblogic_todo_app/features/to_call/domain/usecases/get_persons_to_call.dart';
import 'package:joblogic_todo_app/features/to_call/presentation/bloc/to_call_bloc.dart';
import 'package:joblogic_todo_app/features/to_sell/data/datasources/to_sell_local_datasource.dart';
import 'package:joblogic_todo_app/features/to_sell/data/repositories/to_sell_repository_impl.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/repositories/to_sell_repository.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/add_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/bulk_delete_items.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/delete_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/get_items_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/usecases/update_item_to_sell.dart';
import 'package:joblogic_todo_app/features/to_sell/presentation/bloc/to_sell_bloc.dart';
import 'package:joblogic_todo_app/core/database/database_helper.dart';
import 'package:joblogic_todo_app/core/network/api_client.dart';
import 'package:joblogic_todo_app/core/network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(
    () => HomeBloc(
      toCallBloc: sl(),
      toBuyBloc: sl(),
      toSellBloc: sl(),
      syncBloc: sl(),
    ),
  );

  //! Features - To Call
  // Bloc
  sl.registerFactory(() => ToCallBloc(getPersonsToCall: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetPersonsToCall(sl()));

  // Repository
  sl.registerLazySingleton<ToCallRepository>(
    () => ToCallRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ToCallRemoteDataSource>(
    () => ToCallRemoteDataSourceImpl(apiClient: sl()),
  );

  //! Features - To Buy
  // Bloc
  sl.registerFactory(
    () => ToBuyBloc(
      getItemsToBuy: sl(),
      addToWishlist: sl(),
      removeFromWishlist: sl(),
      getWishlist: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetItemsToBuy(sl()));
  sl.registerLazySingleton(() => AddToWishlist(sl()));
  sl.registerLazySingleton(() => RemoveFromWishlist(sl()));
  sl.registerLazySingleton(() => GetWishlist(sl()));

  // Repository
  sl.registerLazySingleton<ToBuyRepository>(
    () => ToBuyRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ToBuyRemoteDataSource>(
    () => ToBuyRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ToBuyLocalDataSource>(
    () => ToBuyLocalDataSourceImpl(databaseHelper: sl()),
  );

  //! Features - To Sell
  // Bloc
  sl.registerFactory(
    () => ToSellBloc(
      getItemsToSell: sl(),
      addItemToSell: sl(),
      updateItemToSell: sl(),
      deleteItemToSell: sl(),
      bulkDeleteItems: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetItemsToSell(sl()));
  sl.registerLazySingleton(() => AddItemToSell(sl()));
  sl.registerLazySingleton(() => UpdateItemToSell(sl()));
  sl.registerLazySingleton(() => DeleteItemToSell(sl()));
  sl.registerLazySingleton(() => BulkDeleteItems(sl()));

  // Repository
  sl.registerLazySingleton<ToSellRepository>(
    () => ToSellRepositoryImpl(localDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ToSellLocalDataSource>(
    () => ToSellLocalDataSourceImpl(databaseHelper: sl()),
  );

  //! Features - Sync
  // Bloc
  sl.registerFactory(
    () => SyncBloc(
      syncItems: sl(),
      getPendingSyncCount: sl(),
      sellItemOffline: sl(),
      createItemOffline: sl(),
      networkInfo: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => SyncItems(sl()));
  sl.registerLazySingleton(() => GetPendingSyncCount(sl()));
  sl.registerLazySingleton(() => SellItemOffline(sl()));
  sl.registerLazySingleton(() => CreateItemOffline(sl()));

  // Repository
  sl.registerLazySingleton<SyncRepository>(
    () => SyncRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<SyncLocalDataSource>(
    () => SyncLocalDataSourceImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<SyncRemoteDataSource>(
    () => SyncRemoteDataSourceImpl(apiClient: sl()),
  );

  //! Core
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton(() => ApiClient());
  sl.registerLazySingleton(() => DatabaseHelper());
  sl.registerLazySingleton(() => Connectivity());
}
