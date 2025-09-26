import 'package:shopping_list_app/model/category.dart';

class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
  });

  final String id;
  final String name;
  final int quantity;
  final Category category;

  Map<String, dynamic> toMap(GroceryItem item) {
    return {
      'id': item.id,
      'name': item.name,
      'quantity': item.quantity,
      'category': item.category,
    };
  }

  factory GroceryItem.fromMap(Map<String, dynamic> map) => GroceryItem(
    id: map['id'] as String,
    name: map['name'] as String,
    quantity: map['quantity'] as int,
    category: map['category'],
  );
}
