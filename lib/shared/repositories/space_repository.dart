import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/firestore_model_helpers.dart';
import '../models/space.dart';
import 'firestore_paths.dart';

class SpaceRepository {
  SpaceRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _spacesRef(String uid) {
    return _firestore.collection(FirestorePaths.spaces(uid));
  }

  DocumentReference<Map<String, dynamic>> _spaceRef(
    String uid,
    String spaceId,
  ) {
    return _firestore.doc(FirestorePaths.space(uid, spaceId));
  }

  Stream<List<Space>> watchSpaces(String uid) {
    return _spacesRef(uid)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Space.fromJson(doc.id, documentData(doc)))
              .toList(),
        );
  }

  Stream<Space?> watchSpace(String uid, String spaceId) {
    return _spaceRef(uid, spaceId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return Space.fromJson(snapshot.id, documentData(snapshot));
    });
  }

  Future<void> createFirstSpace(String uid, {String name = 'Personal'}) async {
    final slug = _slugFor(name);
    final spaceId = slug.isEmpty ? 'personal' : slug;
    final spaceRef = _spaceRef(uid, spaceId);
    final userRef = _firestore.doc(FirestorePaths.user(uid));

    await _firestore.runTransaction((transaction) async {
      transaction.set(spaceRef, {
        'name': name,
        'slug': spaceId,
        'isActive': true,
        'settings': <String, Object?>{},
        'isDeleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      transaction.set(userRef, {
        'activeSpaceId': spaceId,
        'onboarded': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> renameSpace(String uid, String spaceId, String name) {
    return _spaceRef(
      uid,
      spaceId,
    ).update({'name': name, 'updatedAt': FieldValue.serverTimestamp()});
  }

  String _slugFor(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
