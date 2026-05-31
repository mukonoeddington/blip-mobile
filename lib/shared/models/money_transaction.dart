import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

const supportedCurrencies = {'USD', 'ZAR', 'ZiG', 'BWP'};
const transactionTypes = {'expense', 'income', 'transfer'};
const unknownTransactionType = 'unknown';

class MoneyTransaction extends Equatable {
  const MoneyTransaction({
    required this.id,
    required this.spaceId,
    required this.type,
    required this.amount,
    required this.currency,
    required this.description,
    required this.isDeleted,
    required this.createdAt,
    this.category,
    this.paymentMethod,
    this.createdVia,
    this.updatedVia,
    this.rawMessage,
    this.updatedAt,
  }) : assert(amount > 0, 'amount must be greater than zero'),
       assert(currency != '', 'currency is required');

  factory MoneyTransaction.fromJson(String id, Map<String, Object?> json) {
    final amount = requiredAmountFromJson(json['amount']);
    final currency = normalizeCurrency(json['currency']);
    if (currency == null) {
      throw const FormatException('Transaction currency is required');
    }

    return MoneyTransaction(
      id: id,
      spaceId: (json['spaceId'] as String?) ?? 'personal',
      type: normalizeTransactionType(json['type']),
      amount: amount,
      currency: currency,
      description: (json['description'] as String?) ?? '',
      category: json['category'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      createdVia: json['createdVia'] as String?,
      updatedVia: json['updatedVia'] as String?,
      rawMessage: json['rawMessage'] as String?,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String spaceId;
  final String type;
  final double amount;
  final String currency;
  final String description;
  final String? category;
  final String? paymentMethod;
  final String? createdVia;
  final String? updatedVia;
  final String? rawMessage;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    spaceId,
    type,
    amount,
    currency,
    description,
    category,
    paymentMethod,
    createdVia,
    updatedVia,
    rawMessage,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}

String normalizeTransactionType(Object? value) {
  final raw = (value as String?)?.trim().toLowerCase();
  if (raw == null || raw.isEmpty) return unknownTransactionType;
  if (transactionTypes.contains(raw)) return raw;
  return unknownTransactionType;
}

String? normalizeCurrency(Object? value) {
  final raw = (value as String?)?.trim();
  if (raw == null || raw.isEmpty) return null;

  final normalized = raw.toUpperCase();
  if (normalized == 'ZIG') return 'ZiG';
  if (supportedCurrencies.contains(normalized)) return normalized;
  if (supportedCurrencies.contains(raw)) return raw;
  throw FormatException('Unsupported currency: $raw');
}
