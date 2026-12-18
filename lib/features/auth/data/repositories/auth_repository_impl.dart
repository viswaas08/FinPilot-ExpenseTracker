import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:expense_tracker/core/errors/failures.dart';
import 'package:expense_tracker/core/firebase/canonical_identity.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/services/brevo_email_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:expense_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:expense_tracker/features/auth/data/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseService _firebaseService;
  final HiveService _hiveService;
  final BrevoEmailService _brevoEmailService;
  final StreamController<UserEntity?> _authStateController = StreamController<UserEntity?>.broadcast();

  UserEntity? _cachedUser;
  bool _rememberMe = true;

  AuthRepositoryImpl({
    required FirebaseService firebaseService,
    required HiveService hiveService,
    required BrevoEmailService brevoEmailService,
  })  : _firebaseService = firebaseService,
        _hiveService = hiveService,
        _brevoEmailService = brevoEmailService {
    _initSession();
  }

  /// Canonical user ID: ALWAYS prefer FirebaseAuth UID so Android and Web
  /// resolve to the exact same Firestore `users/{uid}` document.
  String _deriveStableUserId(String? email, String? firebaseUid) {
    if (firebaseUid != null && firebaseUid.trim().isNotEmpty) {
      return firebaseUid.trim();
    }
    if (email != null && email.trim().contains('@')) {
      final sanitized = email.trim().toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      return 'local_$sanitized';
    }
    return 'local_user';
  }

  String _formatDisplayName(String? name, String? email) {
    if (name != null &&
        name.trim().isNotEmpty &&
        name != 'Expense User' &&
        name != 'Google User' &&
        name != 'Google Account User') {
      return name.trim();
    }
    if (email != null && email.contains('@')) {
      final prefix = email.split('@').first;
      final clean = prefix.replaceAll(RegExp(r'[0-9_\.]'), '');
      if (clean.isNotEmpty) {
        return clean[0].toUpperCase() + clean.substring(1);
      }
      return prefix[0].toUpperCase() + prefix.substring(1);
    }
    return 'Viswaa';
  }

  void _initSession() {
    final rawSession = _hiveService.getUserSession();
    final session = rawSession != null ? Map<String, dynamic>.from(rawSession as Map) : null;
    final savedRemember = session?['rememberMe'] as bool?;
    _rememberMe = savedRemember ?? true;

    if (session != null && _rememberMe) {
      final cached = UserModel.fromJson(session);
      // Only restore cached session immediately if it's not a stale email-derived ID when Firebase is active
      if (!_firebaseService.isInitialized || !cached.id.startsWith('user_')) {
        _cachedUser = cached;
        _authStateController.add(_cachedUser);
      }
    } else {
      _authStateController.add(null);
    }

    if (_firebaseService.isInitialized) {
      if (kIsWeb) {
        unawaited(() async {
          try {
            await fb.FirebaseAuth.instance.getRedirectResult();
          } catch (_) {}
        }());
      }
      fb.FirebaseAuth.instance.authStateChanges().listen((fbUser) async {
        if (fbUser != null) {
          final email = fbUser.email ?? 'viswaas08@gmail.com';
          final resolvedName = _formatDisplayName(fbUser.displayName, email);
          final canonicalUid = await CanonicalIdentity.resolveAndBindForFirebaseUser(fbUser);
          final stableId = _deriveStableUserId(email, canonicalUid);
          final user = UserEntity(
            id: stableId,
            email: email,
            displayName: resolvedName,
            photoUrl: fbUser.photoURL,
            createdAt: DateTime.now(),
          );
          _cachedUser = user;
          if (_rememberMe) {
            final json = UserModel.fromEntity(user).toJson();
            json['rememberMe'] = _rememberMe;
            await _hiveService.saveUserSession(json);
          }
          _authStateController.add(user);
        }
      });
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges => _authStateController.stream;

  @override
  UserEntity? get currentUser => _cachedUser;

  @override
  bool get isRememberMe => _rememberMe;

  @override
  Future<void> setRememberMe(bool remember) async {
    _rememberMe = remember;
    if (_cachedUser != null) {
      final json = UserModel.fromEntity(_cachedUser!).toJson();
      json['rememberMe'] = remember;
      await _hiveService.saveUserSession(json);
    }
  }

  @override
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      if (_firebaseService.isInitialized) {
        final credential = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          throw const AuthFailure(message: 'User authentication failed: user profile is empty');
        }
        final userEmail = fbUser.email ?? email;
        final resolvedName = _formatDisplayName(fbUser.displayName, userEmail);
        final canonicalUid = await CanonicalIdentity.resolveAndBindForFirebaseUser(fbUser);
        final stableId = _deriveStableUserId(userEmail, canonicalUid);
        final user = UserEntity(
          id: stableId,
          email: userEmail,
          displayName: resolvedName,
          photoUrl: fbUser.photoURL,
          createdAt: DateTime.now(),
        );
        _cachedUser = user;
        if (_rememberMe) {
          final json = UserModel.fromEntity(user).toJson();
          json['rememberMe'] = true;
          await _hiveService.saveUserSession(json);
        }
        _authStateController.add(user);
        return user;
      } else {
        final resolvedName = _formatDisplayName(null, email);
        final stableId = _deriveStableUserId(email, null);
        final user = UserEntity(
          id: stableId,
          email: email,
          displayName: resolvedName,
          createdAt: DateTime.now(),
        );
        _cachedUser = user;
        if (_rememberMe) {
          final json = UserModel.fromEntity(user).toJson();
          json['rememberMe'] = true;
          await _hiveService.saveUserSession(json);
        }
        _authStateController.add(user);
        return user;
      }
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthFailure(
          message: 'Invalid email or password. If you signed up using Google, please tap "Continue with Google" or use "Forgot Password" to set a password.',
          code: 'invalid-credential',
        );
      }
      throw AuthFailure(message: e.message ?? 'Authentication failed', code: e.code);
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<UserEntity> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final formattedName = _formatDisplayName(displayName, email);
      if (_firebaseService.isInitialized) {
        final credential = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          throw const AuthFailure(message: 'User registration failed: user profile is empty');
        }
        try {
          await fbUser.updateDisplayName(formattedName);
        } catch (_) {}
        if (!fbUser.emailVerified) {
          try {
            await fbUser.sendEmailVerification();
          } catch (_) {}
        }
        final canonicalUid = await CanonicalIdentity.resolveAndBindForFirebaseUser(fbUser);
        try {
          await FirebaseFirestore.instance.collection('users').doc(canonicalUid).set(
            {
              'email': email,
              'displayName': formattedName,
              'updatedAt': FieldValue.serverTimestamp(),
              'createdAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        } catch (_) {}
        final stableId = _deriveStableUserId(email, canonicalUid);
        final user = UserEntity(
          id: stableId,
          email: email,
          displayName: formattedName,
          createdAt: DateTime.now(),
        );
        _cachedUser = user;
        if (_rememberMe) {
          final json = UserModel.fromEntity(user).toJson();
          json['rememberMe'] = true;
          await _hiveService.saveUserSession(json);
        }
        _authStateController.add(user);
        return user;
      } else {
        final stableId = _deriveStableUserId(email, null);
        final user = UserEntity(
          id: stableId,
          email: email,
          displayName: formattedName,
          createdAt: DateTime.now(),
        );
        _cachedUser = user;
        if (_rememberMe) {
          final json = UserModel.fromEntity(user).toJson();
          json['rememberMe'] = true;
          await _hiveService.saveUserSession(json);
        }
        _authStateController.add(user);
        return user;
      }
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use' || e.code == 'account-exists-with-different-credential') {
        throw const AuthFailure(
          message: 'An account already exists with this email address. Try signing in with "Continue with Google" or use "Forgot Password".',
          code: 'email-already-in-use',
        );
      }
      throw AuthFailure(message: e.message ?? 'Registration failed', code: e.code);
    } catch (e) {
      throw AuthFailure(message: e.toString());
    }
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    GoogleSignInAccount? googleUser;
    try {
      if (kIsWeb) {
        final googleProvider = fb.GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        fb.UserCredential userCredential;
        try {
          userCredential = await fb.FirebaseAuth.instance.signInWithPopup(googleProvider);
        } on fb.FirebaseAuthException catch (e) {
          if (e.code == 'popup-blocked' ||
              e.code == 'operation-not-supported-in-this-environment') {
            await fb.FirebaseAuth.instance.signInWithRedirect(googleProvider);
            throw const AuthFailure(
              message: 'Redirecting to Google Sign-In...',
              code: 'redirect-started',
            );
          }
          if (e.code == 'account-exists-with-different-credential') {
            throw const AuthFailure(
              message: 'An account already exists with this email using password sign-in. Sign in with your email and password first — both methods share your synced FinPilot data.',
              code: 'account-exists-with-different-credential',
            );
          }
          rethrow;
        }
        final fbUser = userCredential.user;
        if (fbUser == null) {
          throw const AuthFailure(message: 'Google Sign-In failed: user profile is empty');
        }
        final email = fbUser.email ?? 'viswaas08@gmail.com';
        final resolvedName = _formatDisplayName(fbUser.displayName, email);
        final canonicalUid = await CanonicalIdentity.resolveAndBindForFirebaseUser(fbUser);
        final stableId = _deriveStableUserId(email, canonicalUid);
        final user = UserEntity(
          id: stableId,
          email: email,
          displayName: resolvedName,
          photoUrl: fbUser.photoURL,
          createdAt: DateTime.now(),
        );
        _cachedUser = user;
        if (_rememberMe) {
          final json = UserModel.fromEntity(user).toJson();
          json['rememberMe'] = true;
          await _hiveService.saveUserSession(json);
        }
        _authStateController.add(user);
        return user;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      try {
        await googleSignIn.signOut();
      } catch (_) {}

      fb.User? fbUser;
      try {
        googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthFailure(message: 'Google Sign-In canceled by user');
        }

        if (_firebaseService.isInitialized) {
          try {
            final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
            final fb.AuthCredential credential = fb.GoogleAuthProvider.credential(
              accessToken: googleAuth.accessToken,
              idToken: googleAuth.idToken,
            );
            final userCredential = await fb.FirebaseAuth.instance.signInWithCredential(credential);
            fbUser = userCredential.user;
          } on fb.FirebaseAuthException catch (e) {
            if (e.code == 'account-exists-with-different-credential') {
              throw const AuthFailure(
                message: 'An account already exists with this email using password sign-in. Sign in with your email and password — both methods share your synced FinPilot data.',
                code: 'account-exists-with-different-credential',
              );
            }
            throw AuthFailure(
              message: e.message ?? 'Firebase Google authentication failed (${e.code}).',
              code: e.code,
            );
          }
        }
      } catch (e) {
        if (e is AuthFailure) rethrow;
        final errStr = e.toString();
        // If native GoogleSignIn fails due to SHA-1 mismatch (ApiException: 10) on ephemeral CI builds,
        // fall back to Firebase Auth's web/CustomTab OAuth flow which does not require keystore SHA-1.
        if (_firebaseService.isInitialized &&
            (errStr.contains('ApiException: 10') || errStr.contains('sign_in_failed'))) {
          final googleProvider = fb.GoogleAuthProvider();
          googleProvider.setCustomParameters({'prompt': 'select_account'});
          final userCredential = await fb.FirebaseAuth.instance.signInWithProvider(googleProvider);
          fbUser = userCredential.user;
        } else {
          rethrow;
        }
      }

      if (_firebaseService.isInitialized && fbUser == null) {
        throw const AuthFailure(
          message: 'Google Sign-In could not authenticate with Firebase. Please check your connection and try again.',
          code: 'firebase-google-auth-failed',
        );
      }

      final email = fbUser?.email ?? googleUser?.email ?? '';
      final resolvedName = _formatDisplayName(
        fbUser?.displayName ?? googleUser?.displayName,
        email,
      );
      if (fbUser != null && fbUser.displayName != resolvedName) {
        try {
          await fbUser.updateDisplayName(resolvedName);
        } catch (_) {}
      }

      final canonicalUid = fbUser != null
          ? await CanonicalIdentity.resolveAndBindForFirebaseUser(fbUser)
          : null;
      final stableId = _deriveStableUserId(email, canonicalUid);
      final user = UserEntity(
        id: stableId,
        email: email,
        displayName: resolvedName,
        photoUrl: fbUser?.photoURL ?? googleUser?.photoUrl ?? 'https://picsum.photos/seed/googleuser/200',
        createdAt: DateTime.now(),
      );

      _cachedUser = user;
      if (_rememberMe) {
        final json = UserModel.fromEntity(user).toJson();
        json['rememberMe'] = true;
        await _hiveService.saveUserSession(json);
      }
      _authStateController.add(user);
      return user;
    } catch (e) {
      if (e is AuthFailure) rethrow;
      final errStr = e.toString();
      debugPrint('Google Sign-In Exception: $errStr');

      if (errStr.contains('canceled') || errStr.contains('cancelled')) {
        throw const AuthFailure(message: 'Google Sign-In canceled');
      }
      if (errStr.contains('ApiException: 10') || errStr.contains('sign_in_failed')) {
        throw const AuthFailure(
          message: 'Android Google OAuth SHA-1 mismatch (ApiException 10). Add your build keystore SHA-1 in Firebase Console -> Project Settings -> Android App, or sign in with Email & Password.',
          code: 'google-sha1-mismatch',
        );
      }

      throw AuthFailure(
        message: 'Google Sign-In failed: ${errStr.replaceAll('Exception: ', '')}',
        code: 'google-sign-in-failed',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    bool firebaseSuccess = false;
    bool brevoSuccess = false;
    String? lastError;

    // 1. Try Firebase Auth Password Reset Email
    try {
      if (_firebaseService.isInitialized) {
        await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: email);
        firebaseSuccess = true;
      }
    } on fb.FirebaseAuthException catch (e) {
      lastError = e.message;
      debugPrint('Firebase password reset error: ${e.code} - ${e.message}');
    } catch (e) {
      lastError = e.toString();
    }

    // 2. Try Brevo REST API Custom HTML Email
    try {
      brevoSuccess = await _brevoEmailService.sendPasswordResetEmail(
        recipientEmail: email,
        resetLink: 'https://expense-tracker-f9567.web.app/reset-password?email=$email',
        displayName: email.contains('@') ? email.split('@').first : 'Valued User',
      );
    } catch (e) {
      debugPrint('Brevo email error: $e');
    }

    if (!firebaseSuccess && !brevoSuccess) {
      throw AuthFailure(
        message: lastError ?? 'Failed to send password reset email. Please verify your email address.',
      );
    }
  }

  @override
  bool hasPasswordProvider() {
    if (!_firebaseService.isInitialized) return true;
    final fbUser = fb.FirebaseAuth.instance.currentUser;
    if (fbUser == null) return true;
    return fbUser.providerData.any((p) => p.providerId == 'password');
  }

  @override
  Future<void> linkPasswordToCurrentUser(String password) async {
    if (!_firebaseService.isInitialized) return;
    final fbUser = fb.FirebaseAuth.instance.currentUser;
    if (fbUser == null || fbUser.email == null || fbUser.email!.isEmpty) {
      throw const AuthFailure(message: 'No authenticated email found to link password.');
    }
    try {
      final cred = fb.EmailAuthProvider.credential(
        email: fbUser.email!,
        password: password,
      );
      await fbUser.linkWithCredential(cred);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'provider-already-linked') return;
      if (e.code == 'credential-already-in-use' || e.code == 'email-already-in-use') {
        throw const AuthFailure(
          message: 'An email/password account already exists for this email. Both accounts will share your synced data once verified.',
          code: 'credential-already-in-use',
        );
      }
      throw AuthFailure(message: e.message ?? 'Could not link password.', code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    if (_firebaseService.isInitialized) {
      await fb.FirebaseAuth.instance.signOut();
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
    _cachedUser = null;
    CanonicalIdentity.clear();
    await _hiveService.clearUserSession();
    await _hiveService.clearAllFinancialBoxes();
    _authStateController.add(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  final brevoService = ref.watch(brevoEmailServiceProvider);
  return AuthRepositoryImpl(
    firebaseService: firebaseService,
    hiveService: hiveService,
    brevoEmailService: brevoService,
  );
});
