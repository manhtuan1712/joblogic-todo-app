import 'package:equatable/equatable.dart';

class ItemToBuy extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final String category;
  final double? rating;
  final int? reviewCount;
  final bool inStock;
  final DateTime createdAt;

  const ItemToBuy({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    required this.category,
    this.rating,
    this.reviewCount,
    this.inStock = true,
    required this.createdAt,
  });

  ItemToBuy copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    double? rating,
    int? reviewCount,
    bool? inStock,
    DateTime? createdAt,
  }) {
    return ItemToBuy(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      inStock: inStock ?? this.inStock,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        imageUrl,
        category,
        rating,
        reviewCount,
        inStock,
        createdAt,
      ];
}

