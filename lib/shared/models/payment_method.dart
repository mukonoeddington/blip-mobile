import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.spaceId,
    required this.name,
    required this.isDeleted,
    required this.createdAt,
    this.updatedAt,
  });

  factory PaymentMethod.fromJson(String id, Map<String, Object?> json) {
    return PaymentMethod(
      id: id,
      spaceId: (json['spaceId'] as String?) ?? 'personal',
      name: (json['name'] as String?) ?? id,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String spaceId;
  final String name;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    spaceId,
    name,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}
