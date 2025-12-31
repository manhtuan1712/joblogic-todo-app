import 'package:joblogic_todo_app/core/constants/db_constants.dart';
import 'package:joblogic_todo_app/features/to_sell/domain/entities/item_to_sell.dart';

class ItemToSellModel extends ItemToSell {
  const ItemToSellModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    super.quantity,
    super.category,
    required super.createdAt,
    required super.updatedAt,
    super.isSold,
    super.soldAt,
    super.isSynced,
  });

  factory ItemToSellModel.fromJson(Map<String, dynamic> json) {
    return ItemToSellModel(
      id: json[DbConstants.columnId] as String,
      name: json[DbConstants.columnName] as String,
      description: json[DbConstants.columnDescription] as String?,
      price: (json[DbConstants.columnPrice] as num).toDouble(),
      quantity: json[DbConstants.columnQuantity] as int? ?? 1,
      category: json[DbConstants.columnCategory] as String?,
      createdAt: DateTime.parse(json[DbConstants.columnCreatedAt] as String),
      updatedAt: DateTime.parse(json[DbConstants.columnUpdatedAt] as String),
      isSold: (json[DbConstants.columnIsSold] as int?) == 1,
      soldAt: json[DbConstants.columnSoldAt] != null
          ? DateTime.parse(json[DbConstants.columnSoldAt] as String)
          : null,
      isSynced: (json[DbConstants.columnIsSynced] as int?) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      DbConstants.columnId: id,
      DbConstants.columnName: name,
      DbConstants.columnDescription: description,
      DbConstants.columnPrice: price,
      DbConstants.columnQuantity: quantity,
      DbConstants.columnCategory: category,
      DbConstants.columnCreatedAt: createdAt.toIso8601String(),
      DbConstants.columnUpdatedAt: updatedAt.toIso8601String(),
      DbConstants.columnIsSold: isSold ? 1 : 0,
      DbConstants.columnSoldAt: soldAt?.toIso8601String(),
      DbConstants.columnIsSynced: isSynced ? 1 : 0,
    };
  }

  factory ItemToSellModel.fromEntity(ItemToSell entity) {
    return ItemToSellModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      quantity: entity.quantity,
      category: entity.category,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isSold: entity.isSold,
      soldAt: entity.soldAt,
      isSynced: entity.isSynced,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSold': isSold,
      'soldAt': soldAt?.toIso8601String(),
    };
  }
}
