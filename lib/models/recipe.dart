import 'meal.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.prepTimeMinutes,
    required this.servings,
    required this.description,
    required this.ingredients,
    required this.instructions,
  });

  final String id;
  final String title;
  final MealCategory category;
  final int prepTimeMinutes;
  final int servings;
  final String description;
  final List<String> ingredients;
  final List<String> instructions;
}
