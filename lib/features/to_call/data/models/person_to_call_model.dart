import 'package:joblogic_todo_app/features/to_call/domain/entities/person_to_call.dart';

class PersonToCallModel extends PersonToCall {
  const PersonToCallModel({
    required super.id,
    required super.name,
    required super.phoneNumber,
    super.email,
    super.company,
    super.notes,
    required super.priority,
    super.isCalled,
    super.lastCalledAt,
    required super.createdAt,
  });

  factory PersonToCallModel.fromJson(Map<String, dynamic> json) {
    return PersonToCallModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String?,
      company: json['company'] as String?,
      notes: json['notes'] as String?,
      priority: json['priority'] as String? ?? 'medium',
      isCalled: json['isCalled'] as bool? ?? false,
      lastCalledAt: json['lastCalledAt'] != null
          ? DateTime.parse(json['lastCalledAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'company': company,
      'notes': notes,
      'priority': priority,
      'isCalled': isCalled,
      'lastCalledAt': lastCalledAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PersonToCallModel.fromEntity(PersonToCall entity) {
    return PersonToCallModel(
      id: entity.id,
      name: entity.name,
      phoneNumber: entity.phoneNumber,
      email: entity.email,
      company: entity.company,
      notes: entity.notes,
      priority: entity.priority,
      isCalled: entity.isCalled,
      lastCalledAt: entity.lastCalledAt,
      createdAt: entity.createdAt,
    );
  }
}

