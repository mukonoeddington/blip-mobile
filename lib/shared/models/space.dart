import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

class Space extends Equatable {
  const Space({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    required this.isDeleted,
    required this.createdAt,
    this.settings = const {},
    this.updatedAt,
  });

  factory Space.fromJson(String id, Map<String, Object?> json) {
    return Space(
      id: id,
      name: (json['name'] as String?) ?? 'Untitled Space',
      slug: (json['slug'] as String?) ?? id,
      isActive: (json['isActive'] as bool?) ?? true,
      settings: Map<String, Object?>.from(
        (json['settings'] as Map?) ?? const {},
      ),
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String name;
  final String slug;
  final bool isActive;
  final Map<String, Object?> settings;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    isActive,
    settings,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}
