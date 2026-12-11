import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/meal.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_form_sheet.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({
    super.key,
    required this.dataVersion,
    required this.onDataChanged,
  });

  final int dataVersion;
  final VoidCallback onDataChanged;

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  late DateTime _selectedDate;
  MealCategory? _selectedCategory;
  List<Meal> _meals = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _loadMeals();
  }

  @override
  void didUpdateWidget(covariant MealPlannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataVersion != widget.dataVersion) {
      _loadMeals();
    }
  }

  Future<void> _loadMeals() async {
    final meals = await DatabaseHelper.instance.getMealsByDate(_selectedDate);
    if (mounted) {
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _isLoading = true;
      });
      await _loadMeals();
    }
  }

  Future<void> _shiftDay(int delta) async {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: delta));
      _isLoading = true;
    });
    await _loadMeals();
  }

  Future<void> _openAddMeal() async {
    final saved = await showMealFormSheet(
      context: context,
      initialDate: _selectedDate,
      initialCategory: _selectedCategory ?? MealCategory.breakfast,
    );
    if (saved) {
      widget.onDataChanged();
    }
  }

  Future<void> _editMeal(Meal meal) async {
    final saved = await showMealFormSheet(
      context: context,
      existingMeal: meal,
    );
    if (saved) {
      widget.onDataChanged();
    }
  }

  Future<void> _deleteMeal(Meal meal) async {
    if (meal.id == null) return;
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Delete Meal',
      message: 'Are you sure you want to delete "${meal.name}"?',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteMeal(meal.id!);
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredMeals = _selectedCategory == null
        ? _meals
        : _meals.where((m) => m.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        actions: [
          TextButton.icon(
            onPressed: _openAddMeal,
            icon: const Icon(Icons.add),
            label: const Text('Add Meal'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'meal_planner_fab',
        onPressed: _openAddMeal,
        icon: const Icon(Icons.add),
        label: const Text('Add Meal'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous day',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _shiftDay(-1),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  DateFormat('EEE, MMM d, yyyy')
                                      .format(_selectedDate),
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next day',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _shiftDay(1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                for (final category in MealCategory.values) ...[
                  FilterChip(
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory =
                            _selectedCategory == category ? null : category;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredMeals.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        children: [
                          EmptyStateCard(
                            icon: Icons.restaurant_menu_outlined,
                            title: 'No meals planned',
                            subtitle: _selectedCategory == null
                                ? 'Add breakfast, lunch, dinner, or snacks for this date.'
                                : 'No ${_selectedCategory!.label.toLowerCase()} meals planned for this date.',
                            actionLabel: 'Add Meal',
                            onAction: _openAddMeal,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: filteredMeals.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final meal = filteredMeals[index];
                          return MealCard(
                            meal: meal,
                            onEdit: () => _editMeal(meal),
                            onDelete: () => _deleteMeal(meal),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
