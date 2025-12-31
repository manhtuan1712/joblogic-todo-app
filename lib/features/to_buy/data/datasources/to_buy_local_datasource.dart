import 'package:uuid/uuid.dart';
import 'package:joblogic_todo_app/core/constants/db_constants.dart';
import 'package:joblogic_todo_app/core/database/database_helper.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';
import 'package:joblogic_todo_app/features/to_buy/data/models/wishlist_item_model.dart';

abstract class ToBuyLocalDataSource {
  Future<void> addToWishlist(ItemToBuy item);
  Future<void> removeFromWishlist(String itemId);
  Future<List<WishlistItemModel>> getWishlist();
  Future<bool> isInWishlist(String itemId);
}

class ToBuyLocalDataSourceImpl implements ToBuyLocalDataSource {
  final DatabaseHelper databaseHelper;
  final _uuid = const Uuid();

  ToBuyLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<void> addToWishlist(ItemToBuy item) async {
    final db = await databaseHelper.database;
    final wishlistItem = WishlistItemModel.fromItemToBuy(item, _uuid.v4());
    
    await db.insert(
      DbConstants.tableWishlist,
      wishlistItem.toJson(),
    );
  }

  @override
  Future<void> removeFromWishlist(String itemId) async {
    final db = await databaseHelper.database;
    
    await db.delete(
      DbConstants.tableWishlist,
      where: '${DbConstants.columnItemId} = ?',
      whereArgs: [itemId],
    );
  }

  @override
  Future<List<WishlistItemModel>> getWishlist() async {
    final db = await databaseHelper.database;
    
    final result = await db.query(
      DbConstants.tableWishlist,
      orderBy: '${DbConstants.columnAddedAt} DESC',
    );

    return result.map((json) => WishlistItemModel.fromJson(json)).toList();
  }

  @override
  Future<bool> isInWishlist(String itemId) async {
    final db = await databaseHelper.database;
    
    final result = await db.query(
      DbConstants.tableWishlist,
      where: '${DbConstants.columnItemId} = ?',
      whereArgs: [itemId],
    );

    return result.isNotEmpty;
  }
}

