import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/firestore_model_helpers.dart';
import '../models/money_transaction.dart';
import 'firestore_paths.dart';

class TransactionRepository {
  TransactionRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _transactionsRef(
    String uid,
    String spaceId,
  ) {
    return _firestore.collection(FirestorePaths.transactions(uid, spaceId));
  }

  DocumentReference<Map<String, dynamic>> _transactionRef(
    String uid,
    String spaceId,
    String transactionId,
  ) {
    return _firestore.doc(
      FirestorePaths.transaction(uid, spaceId, transactionId),
    );
  }

  Stream<List<MoneyTransaction>> watchTransactions(String uid, String spaceId) {
    return _transactionsRef(uid, spaceId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => MoneyTransaction.fromJson(doc.id, documentData(doc)),
              )
              .toList(),
        );
  }

  Stream<MoneyTransaction?> watchTransaction(
    String uid,
    String spaceId,
    String transactionId,
  ) {
    return _transactionRef(uid, spaceId, transactionId).snapshots().map((
      snapshot,
    ) {
      if (!snapshot.exists) return null;
      return MoneyTransaction.fromJson(snapshot.id, documentData(snapshot));
    });
  }

  Future<void> updateTransaction(
    String uid,
    String spaceId,
    String transactionId, {
    String? description,
    String? type,
    String? category,
    String? paymentMethod,
  }) {
    final updates = <String, Object?>{
      'updatedVia': 'mobile_app',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (description != null) updates['description'] = description;
    if (type != null) updates['type'] = type;
    if (category != null) updates['category'] = category;
    if (paymentMethod != null) updates['paymentMethod'] = paymentMethod;

    return _transactionRef(uid, spaceId, transactionId).update(updates);
  }

  Future<void> softDeleteTransaction(
    String uid,
    String spaceId,
    String transactionId,
  ) {
    return _transactionRef(uid, spaceId, transactionId).update({
      'isDeleted': true,
      'updatedVia': 'mobile_app',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
