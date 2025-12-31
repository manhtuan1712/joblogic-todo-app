import 'package:equatable/equatable.dart';

class ItemToSell extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int quantity;
  final String? category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSold;
  final DateTime? soldAt;
  final bool isSynced;

  const ItemToSell({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.quantity = 1,
    this.category,
    required this.createdAt,
    required this.updatedAt,
    this.isSold = false,
    this.soldAt,
    this.isSynced = false,
  });

  ItemToSell copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? quantity,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSold,
    DateTime? soldAt,
    bool? isSynced,
  }) {
    return ItemToSell(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSold: isSold ?? this.isSold,
      soldAt: soldAt ?? this.soldAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        quantity,
        category,
        createdAt,
        updatedAt,
        isSold,
        soldAt,
        isSynced,
      ];
}

