import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/canonical_identity.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/features/expenses/data/models/expense_model.dart';

class ExpenseRemoteDatasource {
  final FirebaseService _firebaseService;
  static const String canonicalCollection = 'transactions';
  static const String legacyCollection = 'expenses';

  ExpenseRemoteDatasource(this._firebaseService);

  FirebaseFirestore? get _firestore {
    if (!_firebaseService.isInitialized) return null;
    return FirebaseFirestore.instance;
  }

  /// Canonical Firebase UID. Resolves OAuth & Email/Password to the same UID.
  String? resolveCanonicalUid([String? fallbackUserId]) {
    if (_firebaseService.isInitialized) {
      final uid = CanonicalIdentity.resolveUid(fallbackUserId);
      if (uid != null && uid.isNotEmpty) return uid;
    }
    if (fallbackUserId != null &&
        fallbackUserId.isNotEmpty &&
        fallbackUserId != 'current_user') {
      return fallbackUserId;
    }
    return null;
  }

  /// Safely migrates any legacy documents from `users/{uid}/expenses` into
  /// the canonical `users/{uid}/transactions` collection.
  Future<void> migrateLegacyExpensesToTransactions(
    FirebaseFirestore firestore,
    String uid,
  ) async {
    try {
      final legacySnap = await firestore
          .collection('users')
          .doc(uid)
          .collection(legacyCollection)
          .get();

      if (legacySnap.docs.isEmpty) return;

      debugPrint(
        'Migrating ${legacySnap.docs.length} legacy docs from users/$uid/$legacyCollection -> $canonicalCollection',
      );
      final batch = firestore.batch();
      for (final doc in legacySnap.docs) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = data['id'] ?? doc.id;
        data['userId'] = uid;
        data['version'] = data['version'] ?? 1;
        data['deleted'] = false;

        final targetRef = firestore
            .collection('users')
            .doc(uid)
            .collection(canonicalCollection)
            .doc(doc.id);
        batch.set(targetRef, data, SetOptions(merge: true));
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Legacy expenses->transactions migration skipped: $e');
    }
  }

  Future<List<ExpenseModel>> getExpenses(String userId, {int limit = 200}) async {
    final firestore = _firestore;
    final uid = resolveCanonicalUid(userId);
    if (firestore == null || uid == null) return [];

    await migrateLegacyExpensesToTransactions(firestore, uid);

    final snapshot = await firestore
        .collection('users')
        .doc(uid)
        .collection(canonicalCollection)
        .limit(limit)
        .get();

    final list = snapshot.docs
        .where((doc) => doc.data()['deleted'] != true)
        .map((doc) {
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = data['id'] ?? doc.id;
          data['userId'] = uid;
          return ExpenseModel.fromJson(data);
        })
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Stream<List<ExpenseModel>> watchExpenses(String userId, {int limit = 200}) {
    final firestore = _firestore;
    final uid = resolveCanonicalUid(userId);
    if (firestore == null || uid == null) return Stream.value([]);

    migrateLegacyExpensesToTransactions(firestore, uid);

    return firestore
        .collection('users')
        .doc(uid)
        .collection(canonicalCollection)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .where((doc) => doc.data()['deleted'] != true)
          .map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = data['id'] ?? doc.id;
            data['userId'] = uid;
            return ExpenseModel.fromJson(data);
          })
          .toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    }).handleError((e) {
      debugPrint('Firestore watchExpenses error: $e');
    });
  }

  Future<ExpenseModel?> getExpenseById(String id, {String? userId}) async {
    final firestore = _firestore;
    final uid = resolveCanonicalUid(userId);
    if (firestore == null || uid == null) return null;

    final doc = await firestore
        .collection('users')
        .doc(uid)
        .collection(canonicalCollection)
        .doc(id)
        .get();
    if (!doc.exists || doc.data() == null || doc.data()!['deleted'] == true) {
      return null;
    }
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = data['id'] ?? doc.id;
    data['userId'] = uid;
    return ExpenseModel.fromJson(data);
  }
}

final expenseRemoteDatasourceProvider = Provider<ExpenseRemoteDatasource>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return ExpenseRemoteDatasource(firebaseService);
});
