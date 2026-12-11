import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/shopping_item.dart';
import '../widgets/empty_state_card.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({
    super.key,
    required this.dataVersion,
    required this.onDataChanged,
  });

  final int dataVersion;
  final VoidCallback onDataChanged;

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  List<ShoppingItem> _items = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void didUpdateWidget(covariant ShoppingListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataVersion != widget.dataVersion) {
      _loadItems();
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    final items = await DatabaseHelper.instance.getAllShoppingItems();
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _addItem() async {
    final name = _itemController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a grocery item name.')),
      );
      return;
    }

    final item = ShoppingItem(
      name: name,
      quantity: _quantityController.text.trim(),
      createdAt: DateTime.now(),
    );
    await DatabaseHelper.instance.insertShoppingItem(item);
    _itemController.clear();
    _quantityController.clear();
    widget.onDataChanged();
  }

  Future<void> _togglePurchased(ShoppingItem item) async {
    if (item.id == null) return;
    await DatabaseHelper.instance.toggleShoppingItemPurchased(
      item.id!,
      !item.isPurchased,
    );
    widget.onDataChanged();
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    if (item.id == null) return;
    await DatabaseHelper.instance.deleteShoppingItem(item.id!);
    widget.onDataChanged();
  }

  Future<void> _clearPurchased() async {
    await DatabaseHelper.instance.clearPurchasedShoppingItems();
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final purchasedCount = _items.where((i) => i.isPurchased).length;
    final remainingCount = _items.length - purchasedCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        actions: [
          if (purchasedCount > 0)
            TextButton.icon(
              onPressed: _clearPurchased,
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: const Text('Clear Done'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _itemController,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Grocery Item',
                              hintText: 'e.g., Fresh Spinach',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _quantityController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addItem(),
                            decoration: const InputDecoration(
                              labelText: 'Qty',
                              hintText: 'e.g., 2 bunches',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add Item'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Text(
                    '$remainingCount to buy',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$purchasedCount purchased',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: const [
                          EmptyStateCard(
                            icon: Icons.shopping_basket_outlined,
                            title: 'Your shopping list is empty',
                            subtitle:
                                'Add grocery items above or send ingredients directly from any recipe.',
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              leading: Checkbox(
                                value: item.isPurchased,
                                onChanged: (_) => _togglePurchased(item),
                              ),
                              title: Text(
                                item.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  decoration: item.isPurchased
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: item.isPurchased
                                      ? theme.textTheme.bodySmall?.color
                                      : null,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: item.quantity.trim().isNotEmpty
                                  ? Text(
                                      item.quantity,
                                      style: theme.textTheme.bodySmall,
                                    )
                                  : null,
                              trailing: IconButton(
                                tooltip: 'Delete item',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colorScheme.error,
                                ),
                                onPressed: () => _deleteItem(item),
                              ),
                              onTap: () => _togglePurchased(item),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
