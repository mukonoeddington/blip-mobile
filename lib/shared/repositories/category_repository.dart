import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/firestore_model_helpers.dart';
import 'firestore_paths.dart';

class CategoryRepository {
  CategoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _categoriesRef(
    String uid,
    String spaceId,
  ) {
    return _firestore.collection(FirestorePaths.categories(uid, spaceId));
  }

  DocumentReference<Map<String, dynamic>> _categoryRef(
    String uid,
    String spaceId,
    String categoryId,
  ) {
    return _firestore.doc(FirestorePaths.category(uid, spaceId, categoryId));
  }

  Stream<List<FinanceCategory>> watchCategories(String uid, String spaceId) {
    return _categoriesRef(uid, spaceId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FinanceCategory.fromJson(doc.id, documentData(doc)))
              .toList(),
        );
  }

  Future<void> upsertCategory(
    String uid,
    String spaceId, {
    required String name,
    required String type,
  }) {
    final categoryId = _slugFor(name);
    return _categoryRef(uid, spaceId, categoryId).set({
      'spaceId': spaceId,
      'name': categoryId,
      'type': type,
      'isDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> softDeleteCategory(
    String uid,
    String spaceId,
    String categoryId,
  ) {
    return _categoryRef(
      uid,
      spaceId,
      categoryId,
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
