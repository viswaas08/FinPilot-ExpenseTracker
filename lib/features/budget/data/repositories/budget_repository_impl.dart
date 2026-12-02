import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/firestore_collection_sync.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/features/budget/domain/entities/budget_entity.dart';

class BudgetRepositoryImpl {
  final HiveService _hiveService;
  final FirestoreCollectionSync _cloudSync;
  static const String _collection = 'budgets';

  BudgetRepositoryImpl(this._hiveService, this._cloudSync);

  Future<void> saveBudget(BudgetEntity budget) async {
    final json = budget.toJson();
    await _hiveService.saveBudget(budget.monthYear, json);
    await _cloudSync.upsert(
      recordType: 'budget',
      collectionName: _collection,
      recordId: budget.monthYear,
      payload: json,
    );
  }

  BudgetEntity? getBudget(String monthYear) {
    final data = _hiveService.getBudget(monthYear);
    if (data == null) return null;
    return BudgetEntity.fromJson(Map<String, dynamic>.from(data));
  }

  Stream<List<BudgetEntity>> watchBudgets() {
    return _cloudSync.watchCollection(_collection).asyncMap((items) async {
      final result = <BudgetEntity>[];
      for (final item in items) {
        final entity = BudgetEntity.fromJson(item);
        await _hiveService.saveBudget(entity.monthYear, entity.toJson());
        result.add(entity);
      }
      return result;
    });
  }
}

final budgetRepositoryProvider = Provider<BudgetRepositoryImpl>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  final firebase = ref.watch(firebaseServiceProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return BudgetRepositoryImpl(
    hiveService,
    FirestoreCollectionSync(firebase, syncEngine),
  );
});
