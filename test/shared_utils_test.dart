import 'package:blip_mobile/shared/models/models.dart';
import 'package:blip_mobile/shared/repositories/repositories.dart';
import 'package:blip_mobile/shared/utils/finance_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('slugToLabel formats category slugs for display', () {
    expect(slugToLabel('car_fixes'), 'Car Fixes');
  });

  test('groupTransactionsByCurrency keeps currencies separate', () {
    final transactions = [
      MoneyTransaction(
        id: 'one',
        spaceId: 'personal',
        type: 'expense',
        amount: 10,
        currency: 'USD',
        description: 'Lunch',
        isDeleted: false,
        createdAt: DateTime(2026),
      ),
      MoneyTransaction(
        id: 'two',
        spaceId: 'personal',
        type: 'expense',
        amount: 20,
        currency: 'ZAR',
        description: 'Fuel',
        isDeleted: false,
        createdAt: DateTime(2026),
      ),
      MoneyTransaction(
        id: 'three',
        spaceId: 'personal',
        type: 'expense',
        amount: 5,
        currency: 'USD',
        description: 'Coffee',
        isDeleted: false,
        createdAt: DateTime(2026),
      ),
    ];

    expect(groupTransactionsByCurrency(transactions, type: 'expense'), {
      'USD': 15,
      'ZAR': 20,
    });
  });

  test('transaction parsing requires currency', () {
    expect(
      () => MoneyTransaction.fromJson('tx', {
        'spaceId': 'personal',
        'type': 'expense',
        'amount': 10,
        'description': 'Fuel',
        'isDeleted': false,
        'createdAt': DateTime(2026),
      }),
      throwsFormatException,
    );
  });

  test('FirestorePaths builds user-scoped collection paths', () {
    expect(
      FirestorePaths.transaction('uid', 'personal', 'tx'),
      'users/uid/spaces/personal/transactions/tx',
    );
  });
}
