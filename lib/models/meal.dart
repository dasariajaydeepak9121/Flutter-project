import 'package:flutter/material.dart';

enum MealCategory {
  breakfast('Breakfast', Icons.wb_sunny_outlined),
  lunch('Lunch', Icons.lunch_dining_outlined),
  dinner('Dinner', Icons.dinner_dining_outlined),
  snack('Snack', Icons.apple_outlined);

  const MealCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static MealCategory fromStorage(String value) {
    return MealCategory.values.firstWhere(
      (c) => c.name == value || c.label.toLowerCase() == value.toLowerCase(),
      orElse: () => MealCategory.breakfast,
    );
  }
}

class Meal {
  const Meal({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.date,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String description;
  final MealCategory category;

  /// Normalized local calendar date (year, month, day).
  final DateTime date;
  final DateTime createdAt;

  /// Formats a [DateTime] as `YYYY-MM-DD` for SQLite storage and queries.
  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` into a local [DateTime].
  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  String get dateKey => formatDateKey(date);

  Meal copyWith({
    int? id,
    String? name,
    String? description,
    MealCategory? category,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'category': category.name,
      'date': dateKey,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Meal.fromMap(Map<String, Object?> map) {
    return Meal(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      category: MealCategory.fromStorage(map['category'] as String),
      date: parseDateKey(map['date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
