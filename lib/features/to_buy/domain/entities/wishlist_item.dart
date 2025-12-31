import 'package:equatable/equatable.dart';

class WishlistItem extends Equatable {
  final String id;
  final String itemId;
  final String name;
  final String? description;
  final double price;
  final String? category;
  final DateTime addedAt;

  const WishlistItem({
    required this.id,
    required this.itemId,
    required this.name,
    this.description,
    required this.price,
    this.category,
    required this.addedAt,
  });

  @override
  List<Object?> get props => [id, itemId, name, description, price, category, addedAt];
}

