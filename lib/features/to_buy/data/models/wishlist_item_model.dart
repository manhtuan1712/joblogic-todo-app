import 'package:joblogic_todo_app/features/to_buy/domain/entities/wishlist_item.dart';
import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';

class WishlistItemModel extends WishlistItem {
  const WishlistItemModel({
    required super.id,
    required super.itemId,
    required super.name,
    super.description,
    required super.price,
    super.category,
    required super.addedAt,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['id'] as String,
      itemId: json['item_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String?,
      addedAt: DateTime.parse(json['added_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'added_at': addedAt.toIso8601String(),
    };
  }

  factory WishlistItemModel.fromItemToBuy(ItemToBuy item, String wishlistId) {
    return WishlistItemModel(
      id: wishlistId,
      itemId: item.id,
      name: item.name,
      description: item.description,
      price: item.price,
      category: item.category,
      addedAt: DateTime.now(),
    );
  }
}

