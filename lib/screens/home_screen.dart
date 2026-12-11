import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/meal.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_form_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.dataVersion,
    required this.onDataChanged,
    required this.onOpenTab,
  });

  final int dataVersion;
  final VoidCallback onDataChanged;
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Meal> _todayMeals = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodayMeals();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataVersion != widget.dataVersion) {
      _loadTodayMeals();
    }
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _loadTodayMeals() async {
    final meals = await DatabaseHelper.instance.getMealsByDate(_today);
    if (mounted) {
      setState(() {
        _todayMeals = meals;
        _isLoading = false;
      });
    }
  }

  String _welcomeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning!';
    if (hour < 17) return 'Good Afternoon!';
    return 'Good Evening!';
  }

  Future<void> _addMealForCategory(MealCategory category) async {
    final saved = await showMealFormSheet(
      context: context,
      initialDate: _today,
      initialCategory: category,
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
      message: 'Remove "${meal.name}" from today\'s plan?',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteMeal(meal.id!);
    widget.onDataChanged();
  }

  List<Meal> _mealsFor(MealCategory category) {
    return _todayMeals.where((m) => m.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final todayFormatted = DateFormat('EEEE, MMM d, yyyy').format(_today);

    final breakfastMeals = _mealsFor(MealCategory.breakfast);
    final lunchMeals = _mealsFor(MealCategory.lunch);
    final dinnerMeals = _mealsFor(MealCategory.dinner);
    final snackMeals = _mealsFor(MealCategory.snack);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Meal Planner'),
        actions: [
          IconButton(
            tooltip: 'Weekly Planner',
            icon: const Icon(Icons.date_range_outlined),
            onPressed: () => widget.onOpenTab(2),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => widget.onOpenTab(5),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTodayMeals,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _WelcomeBanner(
              greeting: _welcomeGreeting(),
              dateText: todayFormatted,
              totalMeals: _todayMeals.length,
              onPlanMeal: () => _addMealForCategory(MealCategory.breakfast),
            ),
            const SizedBox(height: 16),
            _TodaySummaryCard(
              breakfastCount: breakfastMeals.length,
              lunchCount: lunchMeals.length,
              dinnerCount: dinnerMeals.length,
              snackCount: snackMeals.length,
              totalCount: _todayMeals.length,
              colorScheme: colorScheme,
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              _MealSection(
                category: MealCategory.breakfast,
                meals: breakfastMeals,
                onAdd: () => _addMealForCategory(MealCategory.breakfast),
                onEdit: _editMeal,
                onDelete: _deleteMeal,
              ),
              const SizedBox(height: 16),
              _MealSection(
                category: MealCategory.lunch,
                meals: lunchMeals,
                onAdd: () => _addMealForCategory(MealCategory.lunch),
                onEdit: _editMeal,
                onDelete: _deleteMeal,
              ),
              const SizedBox(height: 16),
              _MealSection(
                category: MealCategory.dinner,
                meals: dinnerMeals,
                onAdd: () => _addMealForCategory(MealCategory.dinner),
                onEdit: _editMeal,
                onDelete: _deleteMeal,
              ),
              if (snackMeals.isNotEmpty) ...[
                const SizedBox(height: 16),
                _MealSection(
                  category: MealCategory.snack,
                  meals: snackMeals,
                  onAdd: () => _addMealForCategory(MealCategory.snack),
                  onEdit: _editMeal,
                  onDelete: _deleteMeal,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.greeting,
    required this.dateText,
    required this.totalMeals,
    required this.onPlanMeal,
  });

  final String greeting;
  final String dateText;
  final int totalMeals;
  final VoidCallback onPlanMeal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1F4E27), Color(0xFF15381C)]
              : const [Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Welcome back to your Daily Meal Planner',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      dateText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: onPlanMeal,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1B5E20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Quick Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.breakfastCount,
    required this.lunchCount,
    required this.dinnerCount,
    required this.snackCount,
    required this.totalCount,
    required this.colorScheme,
  });

  final int breakfastCount;
  final int lunchCount;
  final int dinnerCount;
  final int snackCount;
  final int totalCount;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summaryText = totalCount == 0
        ? 'No meals planned for today yet. Tap + Add below to start.'
        : 'You have $totalCount ${totalCount == 1 ? 'meal' : 'meals'} planned for today.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.summarize_outlined,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Today\'s Meal Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summaryText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _SummaryPill(
                  label: 'Breakfast',
                  count: breakfastCount,
                  icon: MealCategory.breakfast.icon,
                ),
                const SizedBox(width: 8),
                _SummaryPill(
                  label: 'Lunch',
                  count: lunchCount,
                  icon: MealCategory.lunch.icon,
                ),
                const SizedBox(width: 8),
                _SummaryPill(
                  label: 'Dinner',
                  count: dinnerCount,
                  icon: MealCategory.dinner.icon,
                ),
                if (snackCount > 0) ...[
                  const SizedBox(width: 8),
                  _SummaryPill(
                    label: 'Snack',
                    count: snackCount,
                    icon: MealCategory.snack.icon,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.count,
    required this.icon,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection({
    required this.category,
    required this.meals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final MealCategory category;
  final List<Meal> meals;
  final VoidCallback onAdd;
  final ValueChanged<Meal> onEdit;
  final ValueChanged<Meal> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(category.icon, color: colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (meals.isEmpty)
          Card(
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No ${category.label.toLowerCase()} planned. Tap to add one.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < meals.length; i++) ...[
                MealCard(
                  meal: meals[i],
                  showCategoryBadge: false,
                  onEdit: () => onEdit(meals[i]),
                  onDelete: () => onDelete(meals[i]),
                ),
                if (i < meals.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}
