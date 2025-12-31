import 'package:equatable/equatable.dart';

class PersonToCall extends Equatable {
  final String id;
  final String name;
  final String phoneNumber;
  final String? email;
  final String? company;
  final String? notes;
  final String priority;
  final bool isCalled;
  final DateTime? lastCalledAt;
  final DateTime createdAt;

  const PersonToCall({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.company,
    this.notes,
    required this.priority,
    this.isCalled = false,
    this.lastCalledAt,
    required this.createdAt,
  });

  PersonToCall copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? company,
    String? notes,
    String? priority,
    bool? isCalled,
    DateTime? lastCalledAt,
    DateTime? createdAt,
  }) {
    return PersonToCall(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      isCalled: isCalled ?? this.isCalled,
      lastCalledAt: lastCalledAt ?? this.lastCalledAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    phoneNumber,
    email,
    company,
    notes,
    priority,
    isCalled,
    lastCalledAt,
    createdAt,
  ];
}
