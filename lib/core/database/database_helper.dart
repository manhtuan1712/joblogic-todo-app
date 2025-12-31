import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:joblogic_todo_app/core/constants/db_constants.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, DbConstants.databaseName);

    return await openDatabase(
      path,
      version: DbConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableItemToSell} (
        ${DbConstants.columnId} TEXT PRIMARY KEY,
        ${DbConstants.columnName} TEXT NOT NULL,
        ${DbConstants.columnDescription} TEXT,
        ${DbConstants.columnPrice} REAL NOT NULL,
        ${DbConstants.columnQuantity} INTEGER NOT NULL DEFAULT 1,
        ${DbConstants.columnCategory} TEXT,
        ${DbConstants.columnCreatedAt} TEXT NOT NULL,
        ${DbConstants.columnUpdatedAt} TEXT NOT NULL,
        ${DbConstants.columnIsSold} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.columnSoldAt} TEXT,
        ${DbConstants.columnIsSynced} INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableWishlist} (
        ${DbConstants.columnId} TEXT PRIMARY KEY,
        ${DbConstants.columnItemId} TEXT NOT NULL,
        ${DbConstants.columnName} TEXT NOT NULL,
        ${DbConstants.columnDescription} TEXT,
        ${DbConstants.columnPrice} REAL NOT NULL,
        ${DbConstants.columnCategory} TEXT,
        ${DbConstants.columnAddedAt} TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSyncQueue} (
        ${DbConstants.columnId} TEXT PRIMARY KEY,
        ${DbConstants.columnAction} TEXT NOT NULL,
        ${DbConstants.columnPayload} TEXT NOT NULL,
        ${DbConstants.columnStatus} TEXT NOT NULL DEFAULT 'pending',
        ${DbConstants.columnCreatedAt} TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migration v1 -> v2: Mark non-sold items as synced by default
      // Only items that are sold and pending sync should remain unsynced
      await db.execute('''
        UPDATE ${DbConstants.tableItemToSell} 
        SET ${DbConstants.columnIsSynced} = 1 
        WHERE ${DbConstants.columnIsSold} = 0
      ''');
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
