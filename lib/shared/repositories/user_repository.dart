import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/firestore_model_helpers.dart';
import 'firestore_paths.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return _firestore.doc(FirestorePaths.user(uid));
  }

  Stream<AppUser?> watchUser(String uid) {
    return _userRef(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return AppUser.fromJson(snapshot.id, documentData(snapshot));
    });
  }

  Future<void> ensureUserDocument(String uid, {String? phoneNumber}) async {
    final ref = _userRef(uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;

    await ref.set({
      'phoneNumber': phoneNumber,
      'activeSpaceId': 'personal',
      'onboarded': false,
      'isDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setActiveSpace(String uid, String spaceId) {
    return _userRef(uid).set({
      'activeSpaceId': spaceId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> markOnboarded(String uid) {
    return _userRef(uid).set({
      'onboarded': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
