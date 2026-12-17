import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/conflict_resolver.dart';
import 'package:expense_tracker/core/sync/outbox_repository.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';
import 'package:expense_tracker/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:expense_tracker/features/expenses/data/datasources/expense_remote_datasource.dart';
import 'package:expense_tracker/features/expenses/data/models/expense_model.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDatasource _localDataSource;
  final ExpenseRemoteDatasource _remoteDataSource;
  final SyncEngine _syncEngine;
  final OutboxRepository _outbox;
  final SyncStatusNotifier _syncStatus;
  final HiveService _hiveService;

  ExpenseRepositoryImpl({
    required ExpenseLocalDatasource localDataSource,
    required ExpenseRemoteDatasource remoteDataSource,
    required SyncEngine syncEngine,
    required OutboxRepository outbox,
    required SyncStatusNotifier syncStatus,
    required HiveService hiveService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _syncEngine = syncEngine,
        _outbox = outbox,
        _syncStatus = syncStatus,
        _hiveService = hiveService;

  String _resolveUserId(String fallback) {
    return _remoteDataSource.resolveCanonicalUid(fallback) ?? fallback;
  }

  @override
  Future<List<ExpenseEntity>> getExpenses([String userId = 'current_user']) async {
    final uid = _resolveUserId(userId);
    try {
      final remoteModels = await _remoteDataSource.getExpenses(uid);
      final merged = await _mergeRemoteWithLocal(uid, remoteModels);
      _syncStatus.markSynced();
      return merged;
    } catch (e) {
      debugPrint('ExpenseRepositoryImpl.getExpenses remote error: $e');
      _syncStatus.markOffline();
      return _localDataSource.getExpenses(uid);
    }
  }

  @override
  Stream<List<ExpenseEntity>> watchExpenses([String userId = 'current_user']) {
    final uid = _resolveUserId(userId);
    return _remoteDataSource.watchExpenses(uid).asyncMap((remoteModels) async {
      final merged = await _mergeRemoteWithLocal(uid, remoteModels);
      return merged;
    });
  }

  Future<List<ExpenseModel>> _mergeRemoteWithLocal(
    String uid,
    List<ExpenseModel> remoteModels,
  ) async {
    final localModels = await _localDataSource.getExpenses(uid);
    final localById = {for (final m in localModels) m.id: m};
    final remoteIds = <String>{};
    final List<ExpenseModel> result = [];

    for (final remote in remoteModels) {
      remoteIds.add(remote.id);
      final hasPending = _outbox.hasPendingForRecord('transaction', remote.id, uid: uid);
      final decision = ConflictResolver.resolve(
        localVersion: 1,
        remoteVersion: 1,
        hasPendingLocalMutation: hasPending,
      );

      if (decision.decision == ConflictDecision.keepLocalPending &&
          localById.containsKey(remote.id)) {
        result.add(localById[remote.id]!);
      } else {
        await _localDataSource.saveExpense(remote);
        result.add(remote);
      }
    }

    final migrationFlagKey = 'legacy_tx_uploaded_$uid';
    final alreadyMigratedLocal = _hiveService.getBoolFlag(migrationFlagKey);

    // Preserve local items that are still pending upload in the Outbox,
    // or migrate pre-existing local Android/Web records on first sync.
    for (final local in localModels) {
      if (!remoteIds.contains(local.id)) {
        if (_outbox.hasPendingForRecord('transaction', local.id, uid: uid)) {
          result.add(local);
        } else if (!alreadyMigratedLocal) {
          final migrated = ExpenseModel.fromEntity(local.copyWith(userId: uid));
          await _localDataSource.saveExpense(migrated);
          await _syncEngine.enqueueUpsert(
            recordType: 'transaction',
            collectionName: ExpenseRemoteDatasource.canonicalCollection,
            recordId: migrated.id,
            payload: migrated.toJson(),
          );
          result.add(migrated);
        } else {
          // Deleted remotely on another device -> remove locally
          await _localDataSource.deleteExpense(local.id);
        }
      }
    }

    if (!alreadyMigratedLocal) {
      await _hiveService.setBoolFlag(migrationFlagKey, true);
    }

    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  @override
  Future<ExpenseEntity?> getExpenseById(String id) async {
    final local = await _localDataSource.getExpenseById(id);
    if (local != null) return local;
    return _remoteDataSource.getExpenseById(id);
  }

  @override
  Future<void> addExpense(ExpenseEntity expense) async {
    final uid = _resolveUserId(expense.userId);
    final model = ExpenseModel.fromEntity(expense.copyWith(userId: uid));
    await _localDataSource.saveExpense(model);
    await _syncEngine.enqueueUpsert(
      recordType: 'transaction',
      collectionName: ExpenseRemoteDatasource.canonicalCollection,
      recordId: model.id,
      payload: model.toJson(),
    );
  }

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {
    final uid = _resolveUserId(expense.userId);
    final model = ExpenseModel.fromEntity(expense.copyWith(userId: uid));
    await _localDataSource.saveExpense(model);
    await _syncEngine.enqueueUpsert(
      recordType: 'transaction',
      collectionName: ExpenseRemoteDatasource.canonicalCollection,
      recordId: model.id,
      payload: model.toJson(),
    );
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _localDataSource.deleteExpense(id);
    await _syncEngine.enqueueDelete(
      recordType: 'transaction',
      collectionName: ExpenseRemoteDatasource.canonicalCollection,
      recordId: id,
    );
  }
}

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final localDataSource = ref.watch(expenseLocalDatasourceProvider);
  final remoteDataSource = ref.watch(expenseRemoteDatasourceProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  final outbox = ref.watch(outboxRepositoryProvider);
  final syncStatus = ref.watch(syncStatusProvider.notifier);
  final hiveService = ref.watch(hiveServiceProvider);

  return ExpenseRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    syncEngine: syncEngine,
    outbox: outbox,
    syncStatus: syncStatus,
    hiveService: hiveService,
  );
});
