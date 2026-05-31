import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/debt.dart';
import '../models/firestore_model_helpers.dart';
import 'firestore_paths.dart';

class DebtRepository {
  DebtRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<Debt>> watchOpenDebts(String uid, String spaceId) {
    return _firestore
        .collection(FirestorePaths.debts(uid, spaceId))
        .where('isDeleted', isEqualTo: false)
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Debt.fromJson(doc.id, documentData(doc)))
              .where((debt) => !debt.isSettled)
              .toList(),
        );
  }

  Stream<Debt?> watchDebt(String uid, String spaceId, String debtId) {
    return _firestore
        .doc(FirestorePaths.debt(uid, spaceId, debtId))
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return null;
          return Debt.fromJson(snapshot.id, documentData(snapshot));
        });
  }

  Stream<List<DebtPayment>> watchDebtPayments(
    String uid,
    String spaceId, {
    String? debtId,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(FirestorePaths.debtPayments(uid, spaceId))
        .where('isDeleted', isEqualTo: false);

    if (debtId != null) {
      query = query.where('debtId', isEqualTo: debtId);
    }

    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DebtPayment.fromJson(doc.id, documentData(doc)))
              .toList(),
        );
  }
}
