import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/sync_operation.dart';

class OutboxRepository {
  final HiveService _hiveService;

  OutboxRepository(this._hiveService);

  Future<void> enqueue(SyncOperation op) async {
    await _hiveService.saveOutboxOperation(op.operationId, op.toJson());
  }

  List<SyncOperation> getPendingOperations({String? uid}) {
    final ops = _hiveService
        .getAllOutboxOperations()
        .map(SyncOperation.fromJson)
        .where((op) => uid == null || op.uid == uid)
        .toList();
    ops.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return ops;
  }

  bool hasPendingForRecord(String recordType, String recordId, {String? uid}) {
    return getPendingOperations(uid: uid).any(
      (op) =>
          op.recordType == recordType &&
          op.recordId == recordId &&
          op.remoteStatus != SyncRecordStatus.synced,
    );
  }

  Future<void> updateOperation(SyncOperation op) async {
    await _hiveService.saveOutboxOperation(op.operationId, op.toJson());
  }

  Future<void> removeOperation(String operationId) async {
    await _hiveService.deleteOutboxOperation(operationId);
  }

  Future<void> recordLog(SyncOperation op) async {
    await _hiveService.appendSyncLog(
      '${op.createdAt.millisecondsSinceEpoch}_${op.operationId}',
      {
        'operationId': op.operationId,
        'recordType': op.recordType,
        'recordId': op.recordId,
        'platform': op.platform,
        'uid': op.uid,
        'localStatus': op.localStatus.name,
        'remoteStatus': op.remoteStatus.name,
        'attemptCount': op.attemptCount,
        'errorCode': op.errorCode,
        'lastAttemptAt': op.lastAttemptAt?.toIso8601String(),
        'syncedAt': op.syncedAt?.toIso8601String(),
      },
    );
  }

  List<Map<String, dynamic>> getLogs() => _hiveService.getSyncLogs();
}

final outboxRepositoryProvider = Provider<OutboxRepository>((ref) {
  final hive = ref.watch(hiveServiceProvider);
  return OutboxRepository(hive);
});
