import 'dart:io';

import 'package:daily_meal_planner/data/sample_recipes.dart';
import 'package:daily_meal_planner/database/database_helper.dart';
import 'package:daily_meal_planner/models/meal.dart';
import 'package:daily_meal_planner/models/shopping_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('daily_meal_planner_test_');
    final dbPath = p.join(tempDir.path, 'test_meals.db');
    await DatabaseHelper.instance.close();
    DatabaseHelper.instance.configureForTesting(dbPath);
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('sampleRecipes contains 10 complete recipes', () {
    expect(sampleRecipes.length, 10);
    for (final recipe in sampleRecipes) {
      expect(recipe.title.trim(), isNotEmpty);
      expect(recipe.ingredients, isNotEmpty);
      expect(recipe.instructions, isNotEmpty);
    }
  });

  test('Meal CRUD and persistence across database reopen', () async {
    final targetDate = DateTime(2026, 12, 11);
    final insertedId = await DatabaseHelper.instance.insertMeal(
      Meal(
        name: 'Oatmeal',
        description: 'Warm oats with banana',
        category: MealCategory.breakfast,
        date: targetDate,
        createdAt: DateTime(2026, 12, 11, 8, 0),
      ),
    );
    expect(insertedId, greaterThan(0));

    // Close and reopen to simulate app restart
    await DatabaseHelper.instance.close();
    final mealsAfterReopen =
        await DatabaseHelper.instance.getMealsByDate(targetDate);
    expect(mealsAfterReopen.length, 1);
    expect(mealsAfterReopen.first.name, 'Oatmeal');
    expect(mealsAfterReopen.first.description, 'Warm oats with banana');
    expect(mealsAfterReopen.first.category, MealCategory.breakfast);

    // Update meal
    final updated = mealsAfterReopen.first.copyWith(
      name: 'Berry Oatmeal',
      category: MealCategory.snack,
    );
    await DatabaseHelper.instance.updateMeal(updated);
    final afterUpdate = await DatabaseHelper.instance.getMealsByDate(targetDate);
    expect(afterUpdate.first.name, 'Berry Oatmeal');
    expect(afterUpdate.first.category, MealCategory.snack);

    // Date range query
    await DatabaseHelper.instance.insertMeal(
      Meal(
        name: 'Grilled Chicken',
        description: 'With salad',
        category: MealCategory.dinner,
        date: DateTime(2026, 12, 13),
        createdAt: DateTime(2026, 12, 11, 9, 0),
      ),
    );
    final rangeMeals = await DatabaseHelper.instance.getMealsInDateRange(
      DateTime(2026, 12, 11),
      DateTime(2026, 12, 17),
    );
    expect(rangeMeals.length, 2);

    // Delete meal
    await DatabaseHelper.instance.deleteMeal(insertedId);
    final afterDelete = await DatabaseHelper.instance.getMealsByDate(targetDate);
    expect(afterDelete, isEmpty);
  });

  test('ShoppingItem CRUD, toggle purchased, and persistence across reopen',
      () async {
    final id = await DatabaseHelper.instance.insertShoppingItem(
      ShoppingItem(
        name: 'Avocados',
        quantity: '3 pcs',
        createdAt: DateTime(2026, 12, 11, 10, 0),
      ),
    );
    expect(id, greaterThan(0));

    await DatabaseHelper.instance.toggleShoppingItemPurchased(id, true);
    await DatabaseHelper.instance.close();

    final items = await DatabaseHelper.instance.getAllShoppingItems();
    expect(items.length, 1);
    expect(items.first.name, 'Avocados');
    expect(items.first.quantity, '3 pcs');
    expect(items.first.isPurchased, isTrue);

    await DatabaseHelper.instance.clearPurchasedShoppingItems();
    final afterClear = await DatabaseHelper.instance.getAllShoppingItems();
    expect(afterClear, isEmpty);
  });
}
