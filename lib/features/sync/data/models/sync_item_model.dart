import 'package:joblogic_todo_app/core/constants/db_constants.dart';
import 'package:joblogic_todo_app/features/sync/domain/entities/sync_item.dart';

class SyncItemModel extends SyncItem {
  const SyncItemModel({
    required super.id,
    required super.action,
    required super.payload,
    required super.status,
    required super.createdAt,
  });

  factory SyncItemModel.fromJson(Map<String, dynamic> json) {
    return SyncItemModel(
      id: json[DbConstants.columnId] as String,
      action: json[DbConstants.columnAction] as String,
      payload: json[DbConstants.columnPayload] as String,
      status: json[DbConstants.columnStatus] as String,
      createdAt: DateTime.parse(json[DbConstants.columnCreatedAt] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      DbConstants.columnId: id,
      DbConstants.columnAction: action,
      DbConstants.columnPayload: payload,
      DbConstants.columnStatus: status,
      DbConstants.columnCreatedAt: createdAt.toIso8601String(),
    };
  }

  factory SyncItemModel.fromEntity(SyncItem entity) {
    return SyncItemModel(
      id: entity.id,
      action: entity.action,
      payload: entity.payload,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}

