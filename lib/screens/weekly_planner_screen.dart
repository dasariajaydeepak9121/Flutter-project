import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/meal.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_form_sheet.dart';

class WeeklyPlannerScreen extends StatefulWidget {
  const WeeklyPlannerScreen({
    super.key,
    required this.dataVersion,
    required this.onDataChanged,
  });

  final int dataVersion;
  final VoidCallback onDataChanged;

  @override
  State<WeeklyPlannerScreen> createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  late DateTime _weekStart; // Always a Monday
  late int _selectedDayIndex; // 0 = Monday .. 6 = Sunday
  List<Meal> _weekMeals = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _weekStart = _mondayOf(today);
    _selectedDayIndex = today.weekday - 1;
    _loadWeekMeals();
  }

  @override
  void didUpdateWidget(covariant WeeklyPlannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataVersion != widget.dataVersion) {
      _loadWeekMeals();
    }
  }

  DateTime _mondayOf(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  DateTime get _selectedDate => _weekStart.add(Duration(days: _selectedDayIndex));

  Future<void> _loadWeekMeals() async {
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final meals =
        await DatabaseHelper.instance.getMealsInDateRange(_weekStart, weekEnd);
    if (mounted) {
      setState(() {
        _weekMeals = meals;
        _isLoading = false;
      });
    }
  }

  Future<void> _shiftWeek(int weeks) async {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: weeks * 7));
      _isLoading = true;
    });
    await _loadWeekMeals();
  }

  Future<void> _goToThisWeek() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _weekStart = _mondayOf(today);
      _selectedDayIndex = today.weekday - 1;
      _isLoading = true;
    });
    await _loadWeekMeals();
  }

  Future<void> _addMealForSelectedDay() async {
    final saved = await showMealFormSheet(
      context: context,
      initialDate: _selectedDate,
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
      message: 'Remove "${meal.name}" from this day?',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteMeal(meal.id!);
    widget.onDataChanged();
  }

  List<Meal> _mealsForDate(DateTime date) {
    final key = Meal.formatDateKey(date);
    return _weekMeals.where((m) => m.dateKey == key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final weekRangeLabel =
        '${DateFormat('MMM d').format(_weekStart)} - ${DateFormat('MMM d, yyyy').format(weekEnd)}';
    final selectedDayMeals = _mealsForDate(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Planner'),
        actions: [
          TextButton(
            onPressed: _goToThisWeek,
            child: const Text('This Week'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'weekly_planner_fab',
        onPressed: _addMealForSelectedDay,
        icon: const Icon(Icons.add),
        label: Text('Add ${DateFormat('EEE').format(_selectedDate)}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous week',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _shiftWeek(-1),
                    ),
                    Expanded(
                      child: Text(
                        weekRangeLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next week',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _shiftWeek(1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dayDate = _weekStart.add(Duration(days: index));
                final count = _mealsForDate(dayDate).length;
                final isSelected = index == _selectedDayIndex;
                return InkWell(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 66,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary
                          : theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : theme.dividerColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(dayDate),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : theme.textTheme.bodySmall?.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${dayDate.day}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isSelected ? Colors.white : null,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.25)
                                : colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$count',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('EEEE, MMM d').format(_selectedDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${selectedDayMeals.length} ${selectedDayMeals.length == 1 ? 'meal' : 'meals'}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : selectedDayMeals.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        children: [
                          EmptyStateCard(
                            icon: Icons.event_note_outlined,
                            title:
                                'Nothing planned for ${DateFormat('EEEE').format(_selectedDate)}',
                            subtitle:
                                'Tap below to plan breakfast, lunch, dinner, or snacks for this day.',
                            actionLabel: 'Plan a Meal',
                            onAction: _addMealForSelectedDay,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: selectedDayMeals.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final meal = selectedDayMeals[index];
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
