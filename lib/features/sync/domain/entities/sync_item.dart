import 'package:equatable/equatable.dart';

class SyncItem extends Equatable {
  final String id;
  final String action;
  final String payload;
  final String status;
  final DateTime createdAt;

  const SyncItem({
    required this.id,
    required this.action,
    required this.payload,
    required this.status,
    required this.createdAt,
  });

  SyncItem copyWith({
    String? id,
    String? action,
    String? payload,
    String? status,
    DateTime? createdAt,
  }) {
    return SyncItem(
      id: id ?? this.id,
      action: action ?? this.action,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, action, payload, status, createdAt];
}
