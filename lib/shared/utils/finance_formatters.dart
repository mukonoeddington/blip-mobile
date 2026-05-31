import '../models/money_transaction.dart';

String slugToLabel(String value) {
  return value
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase())
      .join(' ');
}

String formatMoney(num amount, String currency) {
  final value = amount % 1 == 0
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$currency $value';
}

Map<String, double> groupTransactionsByCurrency(
  Iterable<MoneyTransaction> transactions, {
  required String type,
}) {
  final totals = <String, double>{};
  for (final transaction in transactions) {
    if (transaction.isDeleted || transaction.type != type) continue;
    totals.update(
      transaction.currency,
      (total) => total + transaction.amount,
      ifAbsent: () => transaction.amount,
    );
  }
  return totals;
}
