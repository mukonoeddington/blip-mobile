import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.activeSpaceId,
    required this.onboarded,
    required this.isDeleted,
    required this.createdAt,
    this.phoneNumber,
    this.whatsappId,
    this.linkedChannelIds = const {},
    this.updatedAt,
  });

  factory AppUser.fromJson(String id, Map<String, Object?> json) {
    return AppUser(
      id: id,
      phoneNumber: json['phoneNumber'] as String?,
      whatsappId: json['whatsappId'] as String?,
      linkedChannelIds: Map<String, String>.from(
        (json['linkedChannelIds'] as Map?) ?? const {},
      ),
      activeSpaceId: (json['activeSpaceId'] as String?) ?? 'personal',
      onboarded: (json['onboarded'] as bool?) ?? false,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String? phoneNumber;
  final String? whatsappId;
  final Map<String, String> linkedChannelIds;
  final String activeSpaceId;
  final bool onboarded;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'whatsappId': whatsappId,
      'linkedChannelIds': linkedChannelIds,
      'activeSpaceId': activeSpaceId,
      'onboarded': onboarded,
      'isDeleted': isDeleted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  List<Object?> get props => [
    id,
    phoneNumber,
    whatsappId,
    linkedChannelIds,
    activeSpaceId,
    onboarded,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}
