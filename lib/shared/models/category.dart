import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

class FinanceCategory extends Equatable {
  const FinanceCategory({
    required this.id,
    required this.spaceId,
    required this.name,
    required this.type,
    required this.isDeleted,
    required this.createdAt,
    this.updatedAt,
  });

  factory FinanceCategory.fromJson(String id, Map<String, Object?> json) {
    return FinanceCategory(
      id: id,
      spaceId: (json['spaceId'] as String?) ?? 'personal',
      name: (json['name'] as String?) ?? id,
      type: (json['type'] as String?) ?? 'expense',
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String spaceId;
  final String name;
  final String type;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    spaceId,
    name,
    type,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}
