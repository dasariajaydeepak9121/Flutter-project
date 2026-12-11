import 'dart:io';

import 'package:daily_meal_planner/database/database_helper.dart';
import 'package:daily_meal_planner/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('daily_meal_widget_test_');
    await DatabaseHelper.instance.close();
    DatabaseHelper.instance
        .configureForTesting(p.join(tempDir.path, 'widget_test.db'));
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> settleAsync(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pumpAndSettle();
  }

  testWidgets('Full user flow across all 6 screens on 360x800 phone viewport',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const DailyMealPlannerApp());
    await settleAsync(tester);

    // 1. Home Screen checks
    expect(find.text('Daily Meal Planner'), findsOneWidget);
    expect(find.text("Today's Meal Summary"), findsOneWidget);
    expect(find.text('Breakfast'), findsWidgets);
    expect(find.text('Lunch'), findsWidgets);
    expect(find.text('Dinner'), findsWidgets);

    // 2. Navigate to Meal Planner and add a meal
    await tester.tap(find.text('Planner'));
    await tester.pumpAndSettle();
    expect(find.text('Meal Planner'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Meal'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meal Name'),
      'Quinoa Salad',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description / Notes'),
      'Fresh greens and lemon dressing',
    );
    await tester.tap(find.text('Save Meal'));
    await settleAsync(tester);

    expect(find.text('Quinoa Salad'), findsOneWidget);

    // Edit the meal
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meal Name'),
      'Herb Quinoa Salad',
    );
    await tester.tap(find.text('Update Meal'));
    await settleAsync(tester);
    expect(find.text('Herb Quinoa Salad'), findsOneWidget);

    // 3. Weekly Planner shows the planned meal
    await tester.tap(find.text('Weekly'));
    await settleAsync(tester);
    expect(find.text('Weekly Planner'), findsOneWidget);
    expect(find.text('Herb Quinoa Salad'), findsOneWidget);

    // Delete the meal from Weekly Planner
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settleAsync(tester);
    expect(find.text('Herb Quinoa Salad'), findsNothing);

    // 4. Recipes search and detail -> add ingredients to shopping list
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    expect(find.text('Avocado Egg Toast'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Salmon');
    await tester.pumpAndSettle();
    expect(find.text('Herb Baked Salmon & Asparagus'), findsOneWidget);
    expect(find.text('Avocado Egg Toast'), findsNothing);

    await tester.tap(find.text('Herb Baked Salmon & Asparagus'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Preparation Instructions'), findsOneWidget);

    await tester.tap(find.text('Add to List'));
    await settleAsync(tester);
    await tester.pageBack();
    await settleAsync(tester);

    // 5. Shopping List shows added items and supports adding, toggling, deleting
    await tester.tap(find.text('Shop'));
    await settleAsync(tester);
    expect(find.text('Salt and black pepper to taste'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Grocery Item'),
      'Organic Milk',
    );
    await tester.tap(find.text('Add Item'));
    await settleAsync(tester);
    expect(find.text('Organic Milk'), findsOneWidget);

    // Toggle first item checkbox
    await tester.tap(find.byType(Checkbox).first);
    await settleAsync(tester);

    // Delete first item
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await settleAsync(tester);

    // 6. Settings screen toggles dark mode & displays About info
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Dark Theme'), findsOneWidget);
    expect(find.text('com.mealplanner.dailymealplanner'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Dark green theme enabled'), findsOneWidget);
  });
}
