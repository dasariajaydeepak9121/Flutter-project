import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/meal.dart';

Future<bool> showMealFormSheet({
  required BuildContext context,
  Meal? existingMeal,
  DateTime? initialDate,
  MealCategory? initialCategory,
  String? initialName,
  String? initialDescription,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _MealFormSheet(
      existingMeal: existingMeal,
      initialDate: initialDate,
      initialCategory: initialCategory,
      initialName: initialName,
      initialDescription: initialDescription,
    ),
  );
  return saved ?? false;
}

class _MealFormSheet extends StatefulWidget {
  const _MealFormSheet({
    this.existingMeal,
    this.initialDate,
    this.initialCategory,
    this.initialName,
    this.initialDescription,
  });

  final Meal? existingMeal;
  final DateTime? initialDate;
  final MealCategory? initialCategory;
  final String? initialName;
  final String? initialDescription;

  @override
  State<_MealFormSheet> createState() => _MealFormSheetState();
}

class _MealFormSheetState extends State<_MealFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late MealCategory _selectedCategory;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMeal != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMeal;
    _nameController = TextEditingController(
      text: existing?.name ?? widget.initialName ?? '',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? widget.initialDescription ?? '',
    );
    _selectedCategory =
        existing?.category ?? widget.initialCategory ?? MealCategory.breakfast;
    final rawDate = existing?.date ?? widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(rawDate.year, rawDate.month, rawDate.day);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _saveMeal() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final meal = Meal(
        id: widget.existingMeal?.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        date: _selectedDate,
        createdAt: widget.existingMeal?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await DatabaseHelper.instance.updateMeal(meal);
      } else {
        await DatabaseHelper.instance.insertMeal(meal);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isEditing ? 'Edit Meal' : 'Add Meal',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Meal Category',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MealCategory.values.map((category) {
                final selected = category == _selectedCategory;
                return ChoiceChip(
                  avatar: Icon(
                    category.icon,
                    size: 18,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.iconTheme.color,
                  ),
                  label: Text(category.label),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Date',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(
                      DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Today'),
                  onPressed: () => setState(() => _selectedDate = today),
                ),
                const SizedBox(width: 6),
                ActionChip(
                  label: const Text('Tomorrow'),
                  onPressed: () => setState(() => _selectedDate = tomorrow),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Meal Name',
                hintText: 'e.g., Oatmeal with Berries',
                prefixIcon: Icon(Icons.restaurant_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a meal name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description / Notes',
                hintText: 'Optional ingredients, portion size, or prep notes',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 36),
                  child: Icon(Icons.notes_outlined),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveMeal,
              icon: Icon(_isEditing ? Icons.check : Icons.add),
              label: Text(_isEditing ? 'Update Meal' : 'Save Meal'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
