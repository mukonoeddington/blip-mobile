import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/firestore_model_helpers.dart';
import '../models/payment_method.dart';
import 'firestore_paths.dart';

class PaymentMethodRepository {
  PaymentMethodRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _methodsRef(
    String uid,
    String spaceId,
  ) {
    return _firestore.collection(FirestorePaths.paymentMethods(uid, spaceId));
  }

  DocumentReference<Map<String, dynamic>> _methodRef(
    String uid,
    String spaceId,
    String methodId,
  ) {
    return _firestore.doc(FirestorePaths.paymentMethod(uid, spaceId, methodId));
  }

  Stream<List<PaymentMethod>> watchPaymentMethods(String uid, String spaceId) {
    return _methodsRef(uid, spaceId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentMethod.fromJson(doc.id, documentData(doc)))
              .toList(),
        );
  }

  Future<void> upsertPaymentMethod(String uid, String spaceId, String name) {
    final methodId = _slugFor(name);
    return _methodRef(uid, spaceId, methodId).set({
      'spaceId': spaceId,
      'name': methodId,
      'isDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> softDeletePaymentMethod(
    String uid,
    String spaceId,
    String methodId,
  ) {
    return _methodRef(
      uid,
      spaceId,
      methodId,
    ).update({'isDeleted': true, 'updatedAt': FieldValue.serverTimestamp()});
  }

  String _slugFor(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
