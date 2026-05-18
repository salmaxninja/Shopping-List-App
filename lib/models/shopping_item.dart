import 'dart:convert';

class ShoppingItem {
  final int id;
  String name;
  String quantity;
  bool isBought;
  final String createdAt;

  ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = '',
    this.isBought = false,
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'is_bought': isBought,
        'created_at': createdAt,
      };

  factory ShoppingItem.fromMap(Map<String, dynamic> map) => ShoppingItem(
        id: map['id'],
        name: map['name'],
        quantity: map['quantity'] ?? '',
        isBought: map['is_bought'] ?? false,
        createdAt: map['created_at'],
      );

  String toJson() => jsonEncode(toMap());
  factory ShoppingItem.fromJson(String source) =>
      ShoppingItem.fromMap(jsonDecode(source));

  ShoppingItem copyWith({String? name, String? quantity, bool? isBought}) =>
      ShoppingItem(
        id: id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        isBought: isBought ?? this.isBought,
        createdAt: createdAt,
      );
}
