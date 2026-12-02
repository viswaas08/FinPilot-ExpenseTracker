import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/firestore_collection_sync.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/features/recurring/domain/entities/recurring_transaction_entity.dart';

class RecurringRepositoryImpl {
  final HiveService _hiveService;
  final FirestoreCollectionSync _cloudSync;
  static const String _collection = 'recurring_transactions';

  RecurringRepositoryImpl(this._hiveService, this._cloudSync);

  Future<void> saveRecurringTransaction(RecurringTransactionEntity item) async {
    final json = item.toJson();
    await _hiveService.saveRecurringTransaction(item.id, json);
    await _cloudSync.upsert(
      recordType: 'recurring',
      collectionName: _collection,
      recordId: item.id,
      payload: json,
    );
  }

  List<RecurringTransactionEntity> getAllRecurringTransactions() {
    final rawList = _hiveService.getAllRecurringTransactions();
    return rawList
        .map((e) => RecurringTransactionEntity.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> deleteRecurringTransaction(String id) async {
    await _hiveService.deleteRecurringTransaction(id);
    await _cloudSync.delete(
      recordType: 'recurring',
      collectionName: _collection,
      recordId: id,
    );
  }

  Stream<List<RecurringTransactionEntity>> watchRecurringTransactions() {
    return _cloudSync.watchCollection(_collection).asyncMap((items) async {
      final result = <RecurringTransactionEntity>[];
      for (final item in items) {
        final entity = RecurringTransactionEntity.fromJson(item);
        await _hiveService.saveRecurringTransaction(entity.id, entity.toJson());
        result.add(entity);
      }
      return result;
    });
  }
}

final recurringRepositoryProvider = Provider<RecurringRepositoryImpl>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  final firebase = ref.watch(firebaseServiceProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return RecurringRepositoryImpl(
    hiveService,
    FirestoreCollectionSync(firebase, syncEngine),
  );
});
