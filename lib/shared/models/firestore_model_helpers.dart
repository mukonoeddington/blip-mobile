import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? optionalDateTimeFromJson(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  throw FormatException('Unsupported timestamp value: $value');
}

DateTime requiredDateTimeFromJson(Object? value) {
  final parsed = optionalDateTimeFromJson(value);
  if (parsed == null) {
    throw const FormatException('Expected a timestamp value');
  }
  return parsed;
}

double requiredAmountFromJson(Object? value) {
  if (value is num) return value.toDouble();
  throw FormatException('Expected a numeric amount, got: $value');
}

Map<String, Object?> documentData(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
) {
  final data = snapshot.data();
  if (data == null) {
    throw StateError(
      'Missing Firestore document data for ${snapshot.reference.path}',
    );
  }
  return data;
}
