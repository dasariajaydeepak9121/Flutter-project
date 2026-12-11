import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/meal.dart';
import '../models/shopping_item.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _databaseName = 'daily_meal_planner.db';
  static const _databaseVersion = 1;

  static const mealsTable = 'meals';
  static const shoppingTable = 'shopping_items';

  Database? _database;
  Future<Database>? _openFuture;
  String? _customPath;

  /// Allows tests to point [DatabaseHelper] at an in-memory or temp database.
  void configureForTesting(String databasePath) {
    _customPath = databasePath;
  }

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    _openFuture ??= _openDatabase().then((db) {
      _database = db;
      _openFuture = null;
      return db;
    }, onError: (Object error, StackTrace stackTrace) {
      _openFuture = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
    return _openFuture!;
  }

  Future<Database> _openDatabase() async {
    final dbPath =
        _customPath ?? p.join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      dbPath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $mealsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_meals_date ON $mealsTable (date)',
    );

    await db.execute('''
      CREATE TABLE $shoppingTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity TEXT NOT NULL,
        is_purchased INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ---- Meals CRUD ----

  Future<int> insertMeal(Meal meal) async {
    final db = await database;
    return db.insert(
      mealsTable,
      meal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateMeal(Meal meal) async {
    if (meal.id == null) {
      throw ArgumentError('Cannot update a Meal without an id.');
    }
    final db = await database;
    return db.update(
      mealsTable,
      meal.toMap(),
      where: 'id = ?',
      whereArgs: [meal.id],
    );
  }

  Future<int> deleteMeal(int id) async {
    final db = await database;
    return db.delete(
      mealsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Meal>> getMealsByDate(DateTime date) async {
    final db = await database;
    final dateKey = Meal.formatDateKey(date);
    final rows = await db.query(
      mealsTable,
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'id ASC',
    );
    return rows.map(Meal.fromMap).toList();
  }

  Future<List<Meal>> getMealsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final startKey = Meal.formatDateKey(startDate);
    final endKey = Meal.formatDateKey(endDate);
    final rows = await db.query(
      mealsTable,
      where: 'date >= ? AND date <= ?',
      whereArgs: [startKey, endKey],
      orderBy: 'date ASC, id ASC',
    );
    return rows.map(Meal.fromMap).toList();
  }

  Future<List<Meal>> getAllMeals() async {
    final db = await database;
    final rows = await db.query(
      mealsTable,
      orderBy: 'date ASC, id ASC',
    );
    return rows.map(Meal.fromMap).toList();
  }

  Future<int> getTotalMealsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM $mealsTable');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---- Shopping List CRUD ----

  Future<int> insertShoppingItem(ShoppingItem item) async {
    final db = await database;
    return db.insert(
      shoppingTable,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertShoppingItems(List<ShoppingItem> items) async {
    final db = await database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        shoppingTable,
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> toggleShoppingItemPurchased(int id, bool isPurchased) async {
    final db = await database;
    return db.update(
      shoppingTable,
      {'is_purchased': isPurchased ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteShoppingItem(int id) async {
    final db = await database;
    return db.delete(
      shoppingTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearPurchasedShoppingItems() async {
    final db = await database;
    return db.delete(
      shoppingTable,
      where: 'is_purchased = ?',
      whereArgs: [1],
    );
  }

  Future<List<ShoppingItem>> getAllShoppingItems() async {
    final db = await database;
    final rows = await db.query(
      shoppingTable,
      orderBy: 'is_purchased ASC, id DESC',
    );
    return rows.map(ShoppingItem.fromMap).toList();
  }

  Future<int> getTotalShoppingItemsCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as total FROM $shoppingTable');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    _openFuture = null;
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
