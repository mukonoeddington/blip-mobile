import 'package:equatable/equatable.dart';

import 'firestore_model_helpers.dart';

const debtDirections = {'user_owes', 'owed_to_user'};
const debtPaymentDirections = {'paid_by_user', 'received_by_user'};

class Debt extends Equatable {
  const Debt({
    required this.id,
    required this.spaceId,
    required this.direction,
    required this.personName,
    required this.amount,
    required this.currency,
    required this.originalAmount,
    required this.outstandingAmount,
    required this.status,
    required this.isDeleted,
    required this.createdAt,
    this.createdVia,
    this.updatedVia,
    this.rawMessage,
    this.updatedAt,
  }) : assert(amount > 0, 'amount must be greater than zero'),
       assert(currency != '', 'currency is required');

  factory Debt.fromJson(String id, Map<String, Object?> json) {
    final currency = json['currency'] as String?;
    if (currency == null || currency.isEmpty) {
      throw const FormatException('Debt currency is required');
    }

    final direction = (json['direction'] as String?) ?? 'user_owes';
    if (!debtDirections.contains(direction)) {
      throw FormatException('Unsupported debt direction: $direction');
    }

    return Debt(
      id: id,
      spaceId: (json['spaceId'] as String?) ?? 'personal',
      direction: direction,
      personName: (json['personName'] as String?) ?? 'Unknown',
      amount: requiredAmountFromJson(json['amount']),
      currency: currency,
      originalAmount: requiredAmountFromJson(json['originalAmount']),
      outstandingAmount: requiredAmountFromJson(json['outstandingAmount']),
      status: (json['status'] as String?) ?? 'open',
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
  final String direction;
  final String personName;
  final double amount;
  final String currency;
  final double originalAmount;
  final double outstandingAmount;
  final String status;
  final String? createdVia;
  final String? updatedVia;
  final String? rawMessage;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  bool get isSettled => outstandingAmount <= 0 || status == 'settled';

  @override
  List<Object?> get props => [
    id,
    spaceId,
    direction,
    personName,
    amount,
    currency,
    originalAmount,
    outstandingAmount,
    status,
    createdVia,
    updatedVia,
    rawMessage,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}

class DebtPayment extends Equatable {
  const DebtPayment({
    required this.id,
    required this.spaceId,
    required this.debtId,
    required this.personName,
    required this.direction,
    required this.amount,
    required this.currency,
    required this.isDeleted,
    required this.createdAt,
    this.createdVia,
    this.rawMessage,
    this.updatedAt,
  }) : assert(amount > 0, 'amount must be greater than zero'),
       assert(currency != '', 'currency is required');

  factory DebtPayment.fromJson(String id, Map<String, Object?> json) {
    final currency = json['currency'] as String?;
    if (currency == null || currency.isEmpty) {
      throw const FormatException('Debt payment currency is required');
    }

    final direction = (json['direction'] as String?) ?? 'paid_by_user';
    if (!debtPaymentDirections.contains(direction)) {
      throw FormatException('Unsupported debt payment direction: $direction');
    }

    return DebtPayment(
      id: id,
      spaceId: (json['spaceId'] as String?) ?? 'personal',
      debtId: (json['debtId'] as String?) ?? '',
      personName: (json['personName'] as String?) ?? 'Unknown',
      direction: direction,
      amount: requiredAmountFromJson(json['amount']),
      currency: currency,
      createdVia: json['createdVia'] as String?,
      rawMessage: json['rawMessage'] as String?,
      isDeleted: (json['isDeleted'] as bool?) ?? false,
      createdAt: requiredDateTimeFromJson(json['createdAt']),
      updatedAt: optionalDateTimeFromJson(json['updatedAt']),
    );
  }

  final String id;
  final String spaceId;
  final String debtId;
  final String personName;
  final String direction;
  final double amount;
  final String currency;
  final String? createdVia;
  final String? rawMessage;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    spaceId,
    debtId,
    personName,
    direction,
    amount,
    currency,
    createdVia,
    rawMessage,
    isDeleted,
    createdAt,
    updatedAt,
  ];
}
