import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:expense_tracker/core/firebase/canonical_identity.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/sync/outbox_repository.dart';
import 'package:expense_tracker/core/sync/sync_operation.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';

/// Centralized synchronization engine (single application-level sync owner).
/// Persists every mutation to the Hive Outbox first, then flushes to Firestore
/// with idempotent mutation IDs, version numbers, and exponential backoff + jitter.
class SyncEngine {
  final FirebaseService _firebaseService;
  final OutboxRepository _outbox;
  final SyncStatusNotifier _statusNotifier;

  final _uuid = const Uuid();
  final _random = Random();
  Timer? _retryTimer;
  StreamSubscription<User?>? _authSub;
  bool _isFlushing = false;

  SyncEngine({
    required FirebaseService firebaseService,
    required OutboxRepository outbox,
    required SyncStatusNotifier statusNotifier,
  })  : _firebaseService = firebaseService,
        _outbox = outbox,
        _statusNotifier = statusNotifier {
    if (_firebaseService.isInitialized) {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          flushOutbox();
        } else {
          _statusNotifier.markOffline();
        }
      });
    }
  }

  String? get currentFirebaseUid {
    if (!_firebaseService.isInitialized) return null;
    return CanonicalIdentity.resolveUid();
  }

  static bool isPermanentError(String? code) {
    return code == 'permission-denied' ||
        code == 'unauthenticated' ||
        code == 'invalid-argument' ||
        code == 'failed-precondition';
  }

  Duration _computeBackoff(int attempt) {
    final baseMs = min(1000 * pow(2, attempt).toInt(), 60000);
    final jitterMs = _random.nextInt(500);
    return Duration(milliseconds: baseMs + jitterMs);
  }

  Future<void> enqueueUpsert({
    required String recordType,
    required String collectionName,
    required String recordId,
    required Map<String, dynamic> payload,
    int version = 1,
  }) async {
    final uid = currentFirebaseUid;
    if (uid == null || uid.isEmpty) {
      _statusNotifier.markOffline();
      return;
    }

    final opId = _uuid.v4();
    final enrichedPayload = <String, dynamic>{
      ...payload,
      'userId': uid,
      'version': version,
      'mutationId': opId,
      'deleted': false,
    };

    final op = SyncOperation(
      operationId: opId,
      recordType: recordType,
      collectionName: collectionName,
      recordId: recordId,
      action: SyncAction.upsert,
      payload: enrichedPayload,
      version: version,
      platform: SyncOperation.currentPlatformLabel(),
      uid: uid,
      localStatus: SyncRecordStatus.synced,
      remoteStatus: SyncRecordStatus.pending,
      createdAt: DateTime.now(),
    );

    await _outbox.enqueue(op);
    await _outbox.recordLog(op);
    _statusNotifier.markPending();
    await flushOutbox();
  }

  Future<void> enqueueDelete({
    required String recordType,
    required String collectionName,
    required String recordId,
    int version = 1,
  }) async {
    final uid = currentFirebaseUid;
    if (uid == null || uid.isEmpty) {
      _statusNotifier.markOffline();
      return;
    }

    final opId = _uuid.v4();
    final op = SyncOperation(
      operationId: opId,
      recordType: recordType,
      collectionName: collectionName,
      recordId: recordId,
      action: SyncAction.delete,
      payload: {
        'id': recordId,
        'userId': uid,
        'version': version,
        'mutationId': opId,
        'deleted': true,
      },
      version: version,
      platform: SyncOperation.currentPlatformLabel(),
      uid: uid,
      localStatus: SyncRecordStatus.synced,
      remoteStatus: SyncRecordStatus.pending,
      createdAt: DateTime.now(),
    );

    await _outbox.enqueue(op);
    await _outbox.recordLog(op);
    _statusNotifier.markPending();
    await flushOutbox();
  }

  Future<void> flushOutbox() async {
    if (_isFlushing) return;
    final uid = currentFirebaseUid;
    if (!_firebaseService.isInitialized || uid == null || uid.isEmpty) {
      _statusNotifier.markOffline();
      return;
    }

    final pending = _outbox.getPendingOperations(uid: uid);
    if (pending.isEmpty) {
      _statusNotifier.markSynced();
      return;
    }

    _isFlushing = true;
    _statusNotifier.markSynchronizing();
    final firestore = FirebaseFirestore.instance;
    int maxAttemptSeen = 0;
    bool hasTransientFailure = false;

    try {
      for (final op in pending) {
        if (op.remoteStatus == SyncRecordStatus.failed &&
            isPermanentError(op.errorCode)) {
          continue;
        }

        final docRef = firestore
            .collection('users')
            .doc(uid)
            .collection(op.collectionName)
            .doc(op.recordId);

        try {
          if (op.action == SyncAction.delete) {
            // Soft-delete tombstone first for cross-device propagation, then delete
            await docRef.set(
              {
                ...op.payload,
                'deleted': true,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );
            await docRef.delete();
          } else {
            await docRef.set(
              {
                ...op.payload,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );
          }

          final completed = op.copyWith(
            remoteStatus: SyncRecordStatus.synced,
            lastAttemptAt: DateTime.now(),
            syncedAt: DateTime.now(),
          );
          await _outbox.removeOperation(op.operationId);
          await _outbox.recordLog(completed);
        } on FirebaseException catch (e) {
          final attempt = op.attemptCount + 1;
          maxAttemptSeen = max(maxAttemptSeen, attempt);
          final permanent = isPermanentError(e.code);

          final failedOp = op.copyWith(
            remoteStatus: permanent ? SyncRecordStatus.failed : SyncRecordStatus.pending,
            attemptCount: attempt,
            errorCode: e.code,
            errorMessage: e.message ?? e.code,
            lastAttemptAt: DateTime.now(),
          );
          await _outbox.updateOperation(failedOp);
          await _outbox.recordLog(failedOp);

          debugPrint(
            'SyncEngine FirebaseException [${op.recordType}/${op.recordId}]: ${e.code} - ${e.message}',
          );

          if (permanent) {
            _statusNotifier.markFailed('${e.code}: ${e.message ?? "Access denied"}');
          } else {
            hasTransientFailure = true;
          }
        } catch (e) {
          final attempt = op.attemptCount + 1;
          maxAttemptSeen = max(maxAttemptSeen, attempt);
          hasTransientFailure = true;

          final failedOp = op.copyWith(
            remoteStatus: SyncRecordStatus.pending,
            attemptCount: attempt,
            errorCode: 'network-or-unknown',
            errorMessage: e.toString(),
            lastAttemptAt: DateTime.now(),
          );
          await _outbox.updateOperation(failedOp);
          await _outbox.recordLog(failedOp);
        }
      }
    } finally {
      _isFlushing = false;
    }

    final remaining = _outbox.getPendingOperations(uid: uid);
    final permanentFailures = remaining
        .where((op) => op.remoteStatus == SyncRecordStatus.failed)
        .toList();

    if (permanentFailures.isNotEmpty) {
      final first = permanentFailures.first;
      _statusNotifier.markFailed(
        '${first.errorCode ?? "sync-error"}: ${first.errorMessage ?? "Check permissions"}',
      );
    } else if (hasTransientFailure && remaining.isNotEmpty) {
      _statusNotifier.markOffline();
      _scheduleRetry(maxAttemptSeen);
    } else if (remaining.isEmpty) {
      _statusNotifier.markSynced();
    }
  }

  void _scheduleRetry(int attempt) {
    _retryTimer?.cancel();
    _retryTimer = Timer(_computeBackoff(attempt), () {
      flushOutbox();
    });
  }

  void dispose() {
    _retryTimer?.cancel();
    _authSub?.cancel();
  }
}

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final firebase = ref.watch(firebaseServiceProvider);
  final outbox = ref.watch(outboxRepositoryProvider);
  final statusNotifier = ref.watch(syncStatusProvider.notifier);

  final engine = SyncEngine(
    firebaseService: firebase,
    outbox: outbox,
    statusNotifier: statusNotifier,
  );

  ref.onDispose(engine.dispose);
  return engine;
});
