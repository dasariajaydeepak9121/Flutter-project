class ShoppingItem {
  const ShoppingItem({
    this.id,
    required this.name,
    this.quantity = '',
    this.isPurchased = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String quantity;
  final bool isPurchased;
  final DateTime createdAt;

  ShoppingItem copyWith({
    int? id,
    String? name,
    String? quantity,
    bool? isPurchased,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isPurchased: isPurchased ?? this.isPurchased,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'quantity': quantity,
      'is_purchased': isPurchased ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ShoppingItem.fromMap(Map<String, Object?> map) {
    return ShoppingItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      quantity: (map['quantity'] as String?) ?? '',
      isPurchased: (map['is_purchased'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
