import 'package:joblogic_todo_app/features/to_buy/domain/entities/item_to_buy.dart';

class ItemToBuyModel extends ItemToBuy {
  const ItemToBuyModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    super.imageUrl,
    required super.category,
    super.rating,
    super.reviewCount,
    super.inStock,
    required super.createdAt,
  });

  factory ItemToBuyModel.fromJson(Map<String, dynamic> json) {
    return ItemToBuyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String? ?? 'Uncategorized',
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['reviewCount'] as int?,
      inStock: json['inStock'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'reviewCount': reviewCount,
      'inStock': inStock,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ItemToBuyModel.fromEntity(ItemToBuy entity) {
    return ItemToBuyModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      imageUrl: entity.imageUrl,
      category: entity.category,
      rating: entity.rating,
      reviewCount: entity.reviewCount,
      inStock: entity.inStock,
      createdAt: entity.createdAt,
    );
  }
}

