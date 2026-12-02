import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/conflict_resolver.dart';
import 'package:expense_tracker/core/sync/outbox_repository.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/core/sync/sync_operation.dart';

class _InMemoryHiveService extends HiveService {
  final Map<String, Map<String, dynamic>> _outbox = {};
  final Map<String, Map<String, dynamic>> _logs = {};

  @override
  Future<void> saveOutboxOperation(String operationId, Map<String, dynamic> jsonMap) async {
    _outbox[operationId] = Map<String, dynamic>.from(jsonMap);
  }

  @override
  List<Map<String, dynamic>> getAllOutboxOperations() => _outbox.values.toList();

  @override
  Future<void> deleteOutboxOperation(String operationId) async {
    _outbox.remove(operationId);
  }

  @override
  Future<void> clearOutbox() async => _outbox.clear();

  @override
  Future<void> appendSyncLog(String id, Map<String, dynamic> logMap) async {
    _logs[id] = Map<String, dynamic>.from(logMap);
  }

  @override
  List<Map<String, dynamic>> getSyncLogs() => _logs.values.toList();
}

void main() {
  group('ConflictResolver', () {
    test('detects conflict when remote version advanced while local edit is pending', () {
      final res = ConflictResolver.resolve(
        localVersion: 1,
        remoteVersion: 2,
        hasPendingLocalMutation: true,
      );
      expect(res.decision, ConflictDecision.conflictDetected);
      expect(res.resolvedVersion, 3);
    });

    test('keeps local pending mutation when remote version is not newer', () {
      final res = ConflictResolver.resolve(
        localVersion: 2,
        remoteVersion: 2,
        hasPendingLocalMutation: true,
      );
      expect(res.decision, ConflictDecision.keepLocalPending);
    });

    test('applies remote when no local mutation is pending', () {
      final res = ConflictResolver.resolve(
        localVersion: 1,
        remoteVersion: 2,
        hasPendingLocalMutation: false,
      );
      expect(res.decision, ConflictDecision.applyRemote);
    });
  });

  group('OutboxRepository & SyncEngine', () {
    test('persists, queries, and removes pending operations', () async {
      final outbox = OutboxRepository(_InMemoryHiveService());
      final op = SyncOperation(
        operationId: 'op-1',
        recordType: 'transaction',
        collectionName: 'transactions',
        recordId: 'tx-1',
        action: SyncAction.upsert,
        payload: {'id': 'tx-1', 'amount': 250.0},
        platform: 'android',
        uid: 'uid-123',
        createdAt: DateTime.now(),
      );

      await outbox.enqueue(op);
      expect(outbox.getPendingOperations(uid: 'uid-123').length, 1);
      expect(outbox.hasPendingForRecord('transaction', 'tx-1', uid: 'uid-123'), isTrue);
      expect(outbox.hasPendingForRecord('transaction', 'tx-1', uid: 'other-uid'), isFalse);

      await outbox.removeOperation('op-1');
      expect(outbox.getPendingOperations(uid: 'uid-123'), isEmpty);
    });

    test('distinguishes permanent vs transient Firestore error codes', () {
      expect(SyncEngine.isPermanentError('permission-denied'), isTrue);
      expect(SyncEngine.isPermanentError('unauthenticated'), isTrue);
      expect(SyncEngine.isPermanentError('unavailable'), isFalse);
      expect(SyncEngine.isPermanentError('deadline-exceeded'), isFalse);
    });
  });
}
