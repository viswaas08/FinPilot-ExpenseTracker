import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:expense_tracker/core/firebase/canonical_identity.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';

/// Shared helper for synchronizing non-transaction financial collections
/// (`budgets`, `savings_goals`, `recurring_transactions`, `categories`, `income`)
/// under the canonical `users/{uid}/{collectionName}` path.
class FirestoreCollectionSync {
  final FirebaseService _firebaseService;
  final SyncEngine _syncEngine;

  FirestoreCollectionSync(this._firebaseService, this._syncEngine);

  String? get currentUid {
    if (!_firebaseService.isInitialized) return null;
    return CanonicalIdentity.resolveUid();
  }

  Stream<List<Map<String, dynamic>>> watchCollection(String collectionName) {
    final uid = currentUid;
    if (!_firebaseService.isInitialized || uid == null || uid.isEmpty) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection(collectionName)
        .snapshots()
        .map((snap) {
      return snap.docs
          .where((doc) => doc.data()['deleted'] != true)
          .map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] ??= doc.id;
            return data;
          })
          .toList();
    }).handleError((e) {
      debugPrint('Firestore watchCollection($collectionName) error: $e');
    });
  }

  Future<void> upsert({
    required String recordType,
    required String collectionName,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    await _syncEngine.enqueueUpsert(
      recordType: recordType,
      collectionName: collectionName,
      recordId: recordId,
      payload: payload,
    );
  }

  Future<void> delete({
    required String recordType,
    required String collectionName,
    required String recordId,
  }) async {
    await _syncEngine.enqueueDelete(
      recordType: recordType,
      collectionName: collectionName,
      recordId: recordId,
    );
  }
}
