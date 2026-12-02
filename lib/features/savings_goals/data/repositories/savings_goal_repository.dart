import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/firestore_collection_sync.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/features/savings_goals/domain/entities/savings_goal_entity.dart';

class SavingsGoalRepository {
  final HiveService _hiveService;
  final FirestoreCollectionSync _cloudSync;
  static const String _collection = 'savings_goals';

  SavingsGoalRepository(this._hiveService, this._cloudSync);

  List<SavingsGoalEntity> getSavingsGoals() {
    final raw = _hiveService.getAllSavingsGoals();
    return raw.map((json) => SavingsGoalEntity.fromJson(Map<String, dynamic>.from(json))).toList();
  }

  Future<void> saveSavingsGoal(SavingsGoalEntity goal) async {
    final json = goal.toJson();
    await _hiveService.saveSavingsGoal(goal.id, json);
    await _cloudSync.upsert(
      recordType: 'savings_goal',
      collectionName: _collection,
      recordId: goal.id,
      payload: json,
    );
  }

  Future<void> deleteSavingsGoal(String id) async {
    await _hiveService.deleteSavingsGoal(id);
    await _cloudSync.delete(
      recordType: 'savings_goal',
      collectionName: _collection,
      recordId: id,
    );
  }

  Stream<List<SavingsGoalEntity>> watchSavingsGoals() {
    return _cloudSync.watchCollection(_collection).asyncMap((items) async {
      final result = <SavingsGoalEntity>[];
      for (final item in items) {
        final goal = SavingsGoalEntity.fromJson(item);
        await _hiveService.saveSavingsGoal(goal.id, goal.toJson());
        result.add(goal);
      }
      return result;
    });
  }
}

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  final firebase = ref.watch(firebaseServiceProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return SavingsGoalRepository(
    hiveService,
    FirestoreCollectionSync(firebase, syncEngine),
  );
});
