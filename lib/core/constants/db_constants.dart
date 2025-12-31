class DbConstants {
  static const String databaseName = 'joblogic_todo.db';
  static const int databaseVersion = 1;

  // Table names
  static const String tableItemToSell = 'ItemToSell';
  static const String tableWishlist = 'Wishlist';
  static const String tableSyncQueue = 'SyncQueue';

  // ItemToSell columns
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnDescription = 'description';
  static const String columnPrice = 'price';
  static const String columnQuantity = 'quantity';
  static const String columnCategory = 'category';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';
  static const String columnIsSold = 'is_sold';
  static const String columnSoldAt = 'sold_at';
  static const String columnIsSynced = 'is_synced';

  // Wishlist columns
  static const String columnItemId = 'item_id';
  static const String columnAddedAt = 'added_at';

  // SyncQueue columns
  static const String columnAction = 'action';
  static const String columnPayload = 'payload';
  static const String columnStatus = 'status';
}
