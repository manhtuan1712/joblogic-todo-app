import 'package:joblogic_todo_app/core/constants/db_constants.dart';
import 'package:joblogic_todo_app/core/database/database_helper.dart';
import 'package:joblogic_todo_app/core/errors/exceptions.dart';
import 'package:joblogic_todo_app/features/to_sell/data/models/item_to_sell_model.dart';

abstract class ToSellLocalDataSource {
  Future<List<ItemToSellModel>> getItems({String? category, bool? isSold});
  Future<ItemToSellModel> getItemById(String id);
  Future<ItemToSellModel> addItem(ItemToSellModel item);
  Future<ItemToSellModel> updateItem(ItemToSellModel item);
  Future<void> deleteItem(String id);
  Future<void> bulkDelete(List<String> ids);
  Future<int> getItemCount();
  Future<int> getUnsyncedCount();
  Future<List<ItemToSellModel>> getUnsyncedItems();
  Future<void> markAsSynced(String id);
}

class ToSellLocalDataSourceImpl implements ToSellLocalDataSource {
  final DatabaseHelper databaseHelper;

  ToSellLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<List<ItemToSellModel>> getItems({String? category, bool? isSold}) async {
    final db = await databaseHelper.database;
    
    String? where;
    List<dynamic>? whereArgs;
    
    if (category != null && isSold != null) {
      where = '${DbConstants.columnCategory} = ? AND ${DbConstants.columnIsSold} = ?';
      whereArgs = [category, isSold ? 1 : 0];
    } else if (category != null) {
      where = '${DbConstants.columnCategory} = ?';
      whereArgs = [category];
    } else if (isSold != null) {
      where = '${DbConstants.columnIsSold} = ?';
      whereArgs = [isSold ? 1 : 0];
    }

    final result = await db.query(
      DbConstants.tableItemToSell,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DbConstants.columnUpdatedAt} DESC',
    );

    return result.map((json) => ItemToSellModel.fromJson(json)).toList();
  }

  @override
  Future<ItemToSellModel> getItemById(String id) async {
    final db = await databaseHelper.database;
    
    final result = await db.query(
      DbConstants.tableItemToSell,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) {
      throw DatabaseException(message: 'Item not found');
    }

    return ItemToSellModel.fromJson(result.first);
  }

  @override
  Future<ItemToSellModel> addItem(ItemToSellModel item) async {
    final db = await databaseHelper.database;
    
    await db.insert(DbConstants.tableItemToSell, item.toJson());
    
    return item;
  }

  @override
  Future<ItemToSellModel> updateItem(ItemToSellModel item) async {
    final db = await databaseHelper.database;
    
    final count = await db.update(
      DbConstants.tableItemToSell,
      item.toJson(),
      where: '${DbConstants.columnId} = ?',
      whereArgs: [item.id],
    );

    if (count == 0) {
      throw DatabaseException(message: 'Item not found');
    }

    return item;
  }

  @override
  Future<void> deleteItem(String id) async {
    final db = await databaseHelper.database;
    
    await db.delete(
      DbConstants.tableItemToSell,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> bulkDelete(List<String> ids) async {
    final db = await databaseHelper.database;
    
    final placeholders = ids.map((_) => '?').join(', ');
    
    await db.delete(
      DbConstants.tableItemToSell,
      where: '${DbConstants.columnId} IN ($placeholders)',
      whereArgs: ids,
    );
  }

  @override
  Future<int> getItemCount() async {
    final db = await databaseHelper.database;
    
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DbConstants.tableItemToSell} WHERE ${DbConstants.columnIsSold} = 0',
    );
    
    return result.first['count'] as int;
  }

  @override
  Future<int> getUnsyncedCount() async {
    final db = await databaseHelper.database;
    
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DbConstants.tableItemToSell} WHERE ${DbConstants.columnIsSynced} = 0',
    );
    
    return result.first['count'] as int;
  }

  @override
  Future<List<ItemToSellModel>> getUnsyncedItems() async {
    final db = await databaseHelper.database;
    
    final result = await db.query(
      DbConstants.tableItemToSell,
      where: '${DbConstants.columnIsSynced} = ?',
      whereArgs: [0],
    );

    return result.map((json) => ItemToSellModel.fromJson(json)).toList();
  }

  @override
  Future<void> markAsSynced(String id) async {
    final db = await databaseHelper.database;
    
    await db.update(
      DbConstants.tableItemToSell,
      {DbConstants.columnIsSynced: 1},
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );
  }
}

