import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/canonical_identity.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/features/settings/domain/entities/user_preferences_entity.dart';

class SettingsRepositoryImpl {
  final HiveService _hiveService;
  final FirebaseService _firebaseService;

  SettingsRepositoryImpl(this._hiveService, this._firebaseService);

  Future<void> savePreferences(UserPreferencesEntity preferences) async {
    await _hiveService.savePreferences(preferences.toJson());
  }

  UserPreferencesEntity getPreferences() {
    try {
      final data = _hiveService.getPreferences();
      if (data == null) return const UserPreferencesEntity();
      return UserPreferencesEntity.fromJson(Map<String, dynamic>.from(data));
    } catch (_) {
      return const UserPreferencesEntity();
    }
  }

  Future<void> _deleteFirestoreCollection(
    FirebaseFirestore firestore,
    String uid,
    String collection,
  ) async {
    try {
      final snap = await firestore
          .collection('users')
          .doc(uid)
          .collection(collection)
          .get();
      if (snap.docs.isEmpty) return;

      WriteBatch batch = firestore.batch();
      int count = 0;
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
        count++;
        if (count >= 400) {
          await batch.commit();
          batch = firestore.batch();
          count = 0;
        }
      }
      if (count > 0) {
        await batch.commit();
      }
    } catch (e) {
      debugPrint('Reset Firestore collection $collection error: $e');
    }
  }

  /// Wipes both Firestore cloud financial collections (for the active UID)
  /// and local Hive financial/preferences boxes while keeping the auth session intact.
  Future<void> resetAllData() async {
    if (_firebaseService.isInitialized) {
      final uid = CanonicalIdentity.resolveUid();
      if (uid != null && uid.isNotEmpty) {
        final firestore = FirebaseFirestore.instance;
        const collections = [
          'transactions',
          'expenses',
          'budgets',
          'savings_goals',
          'recurring_transactions',
          'categories',
          'income',
        ];
        for (final col in collections) {
          await _deleteFirestoreCollection(firestore, uid, col);
        }
      }
    }

    await _hiveService.clearAllFinancialBoxes();
    await _hiveService.savePreferences(const UserPreferencesEntity().toJson());
    await _hiveService.clearAllNotifications();
  }
}

final settingsRepositoryProvider = Provider<SettingsRepositoryImpl>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  final firebaseService = ref.watch(firebaseServiceProvider);
  return SettingsRepositoryImpl(hiveService, firebaseService);
});
