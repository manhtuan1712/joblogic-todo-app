import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'package:joblogic_todo_app/core/constants/app_constants.dart';
import 'package:joblogic_todo_app/core/constants/db_constants.dart';
import 'package:joblogic_todo_app/core/database/database_helper.dart';
import 'package:joblogic_todo_app/features/sync/data/models/sync_item_model.dart';

abstract class SyncLocalDataSource {
  Future<List<SyncItemModel>> getPendingSyncItems();
  Future<int> getPendingSyncCount();
  Future<void> addToSyncQueue(SyncItemModel item);
  Future<void> updateSyncStatus(String id, String status);
  Future<void> removeSyncItem(String id);
  Future<void> markItemAsSold(String itemId);
  Future<Map<String, dynamic>?> getItemToSell(String itemId);
  Future<void> updateItemSyncStatus(String itemId, bool isSynced);
  Future<void> createItemOffline(Map<String, dynamic> itemData);
}

class SyncLocalDataSourceImpl implements SyncLocalDataSource {
  final DatabaseHelper databaseHelper;
  final _uuid = const Uuid();

  SyncLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<List<SyncItemModel>> getPendingSyncItems() async {
    final db = await databaseHelper.database;

    final result = await db.query(
      DbConstants.tableSyncQueue,
      where: '${DbConstants.columnStatus} = ?',
      whereArgs: [AppConstants.syncPending],
      orderBy: '${DbConstants.columnCreatedAt} ASC',
    );

    return result.map((json) => SyncItemModel.fromJson(json)).toList();
  }

  @override
  Future<int> getPendingSyncCount() async {
    final db = await databaseHelper.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DbConstants.tableSyncQueue} WHERE ${DbConstants.columnStatus} = ?',
      [AppConstants.syncPending],
    );

    return result.first['count'] as int;
  }

  @override
  Future<void> addToSyncQueue(SyncItemModel item) async {
    final db = await databaseHelper.database;
    await db.insert(DbConstants.tableSyncQueue, item.toJson());
  }

  @override
  Future<void> updateSyncStatus(String id, String status) async {
    final db = await databaseHelper.database;

    await db.update(
      DbConstants.tableSyncQueue,
      {DbConstants.columnStatus: status},
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> removeSyncItem(String id) async {
    final db = await databaseHelper.database;

    await db.delete(
      DbConstants.tableSyncQueue,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markItemAsSold(String itemId) async {
    final db = await databaseHelper.database;
    final now = DateTime.now();

    await db.update(
      DbConstants.tableItemToSell,
      {
        DbConstants.columnIsSold: 1,
        DbConstants.columnSoldAt: now.toIso8601String(),
        DbConstants.columnUpdatedAt: now.toIso8601String(),
        DbConstants.columnIsSynced: 0,
      },
      where: '${DbConstants.columnId} = ?',
      whereArgs: [itemId],
    );

    final syncItem = SyncItemModel(
      id: _uuid.v4(),
      action: AppConstants.actionSell,
      payload: jsonEncode({'itemId': itemId, 'soldAt': now.toIso8601String()}),
      status: AppConstants.syncPending,
      createdAt: now,
    );

    await db.insert(DbConstants.tableSyncQueue, syncItem.toJson());
  }

  @override
  Future<Map<String, dynamic>?> getItemToSell(String itemId) async {
    final db = await databaseHelper.database;

    final result = await db.query(
      DbConstants.tableItemToSell,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [itemId],
    );

    return result.isNotEmpty ? result.first : null;
  }

  @override
  Future<void> updateItemSyncStatus(String itemId, bool isSynced) async {
    final db = await databaseHelper.database;

    await db.update(
      DbConstants.tableItemToSell,
      {DbConstants.columnIsSynced: isSynced ? 1 : 0},
      where: '${DbConstants.columnId} = ?',
      whereArgs: [itemId],
    );
  }

  @override
  Future<void> createItemOffline(Map<String, dynamic> itemData) async {
    final db = await databaseHelper.database;
    final now = DateTime.now();

    final itemWithSync = Map<String, dynamic>.from(itemData);
    itemWithSync[DbConstants.columnIsSynced] = 0;

    await db.insert(DbConstants.tableItemToSell, itemWithSync);

    final syncItem = SyncItemModel(
      id: _uuid.v4(),
      action: AppConstants.actionCreate,
      payload: jsonEncode(itemData),
      status: AppConstants.syncPending,
      createdAt: now,
    );

    await db.insert(DbConstants.tableSyncQueue, syncItem.toJson());
  }
}
