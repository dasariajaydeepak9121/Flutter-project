import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'meal_planner_screen.dart';
import 'recipes_screen.dart';
import 'settings_screen.dart';
import 'shopping_list_screen.dart';
import 'weekly_planner_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _dataVersion = 0;

  void _notifyDataChanged() {
    setState(() => _dataVersion++);
  }

  void _openTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        dataVersion: _dataVersion,
        onDataChanged: _notifyDataChanged,
        onOpenTab: _openTab,
      ),
      MealPlannerScreen(
        dataVersion: _dataVersion,
        onDataChanged: _notifyDataChanged,
      ),
      WeeklyPlannerScreen(
        dataVersion: _dataVersion,
        onDataChanged: _notifyDataChanged,
      ),
      RecipesScreen(
        onDataChanged: _notifyDataChanged,
      ),
      ShoppingListScreen(
        dataVersion: _dataVersion,
        onDataChanged: _notifyDataChanged,
      ),
      SettingsScreen(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        dataVersion: _dataVersion,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _openTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_calendar_outlined),
            selectedIcon: Icon(Icons.edit_calendar),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_week_outlined),
            selectedIcon: Icon(Icons.view_week),
            label: 'Weekly',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
