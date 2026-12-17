import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

/// Resolves a single canonical Firestore UID for a user regardless of whether
/// they signed in via Google OAuth or Email/Password for the same email.
abstract class CanonicalIdentity {
  static String? _canonicalUid;

  static String? get currentCanonicalUid => _canonicalUid;

  static void clear() {
    _canonicalUid = null;
  }

  static String? resolveUid([String? fallback]) {
    if (_canonicalUid != null && _canonicalUid!.isNotEmpty) {
      return _canonicalUid;
    }
    try {
      final fbUid = fb.FirebaseAuth.instance.currentUser?.uid;
      if (fbUid != null && fbUid.isNotEmpty) return fbUid;
    } catch (_) {}
    if (fallback != null && fallback.isNotEmpty && fallback != 'current_user') {
      return fallback;
    }
    return null;
  }

  /// Looks up or registers `email_links/{normalizedEmail}` in Firestore so
  /// Google OAuth and Email/Password logins with the same email map to the
  /// exact same `canonicalUid`.
  static Future<String> resolveAndBindForFirebaseUser(fb.User fbUser) async {
    final email = fbUser.email?.trim().toLowerCase();
    String resolvedUid = fbUser.uid;

    if (email != null && email.isNotEmpty) {
      try {
        final firestore = FirebaseFirestore.instance;
        final linkRef = firestore.collection('email_links').doc(email);
        final snap = await linkRef.get();

        if (snap.exists && snap.data() != null) {
          final linkedUid = snap.data()!['canonicalUid'] as String?;
          if (linkedUid != null && linkedUid.isNotEmpty) {
            resolvedUid = linkedUid;
          }
        } else {
          await linkRef.set(
            {
              'canonicalUid': fbUser.uid,
              'email': email,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
          resolvedUid = fbUser.uid;
        }
      } catch (e) {
        debugPrint('CanonicalIdentity email_links lookup skipped: $e');
        resolvedUid = fbUser.uid;
      }
    }

    _canonicalUid = resolvedUid;
    return resolvedUid;
  }
}
