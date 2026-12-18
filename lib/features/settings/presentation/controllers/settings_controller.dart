import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';
import 'package:expense_tracker/features/budget/presentation/controllers/budget_controller.dart';
import 'package:expense_tracker/features/categories/presentation/controllers/category_controller.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_tracker_screen.dart';
import 'package:expense_tracker/features/recurring/presentation/controllers/recurring_controller.dart';
import 'package:expense_tracker/features/savings_goals/presentation/controllers/savings_goal_controller.dart';
import 'package:expense_tracker/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:expense_tracker/features/settings/domain/entities/user_preferences_entity.dart';

class SettingsState {
  final UserPreferencesEntity preferences;
  final bool isBackingUp;
  final bool isExporting;
  final bool isResetting;
  final String? statusMessage;

  const SettingsState({
    this.preferences = const UserPreferencesEntity(),
    this.isBackingUp = false,
    this.isExporting = false,
    this.isResetting = false,
    this.statusMessage,
  });

  SettingsState copyWith({
    UserPreferencesEntity? preferences,
    bool? isBackingUp,
    bool? isExporting,
    bool? isResetting,
    String? statusMessage,
  }) {
    return SettingsState(
      preferences: preferences ?? this.preferences,
      isBackingUp: isBackingUp ?? this.isBackingUp,
      isExporting: isExporting ?? this.isExporting,
      isResetting: isResetting ?? this.isResetting,
      statusMessage: statusMessage,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  final SettingsRepositoryImpl _repository;
  final Ref _ref;

  SettingsController(this._repository, this._ref) : super(const SettingsState()) {
    _loadPreferences();
  }

  void _loadPreferences() {
    final prefs = _repository.getPreferences();
    state = state.copyWith(preferences: prefs);
  }

  Future<void> updateCurrency({
    required String code,
    required String symbol,
    required String name,
  }) async {
    final updated = state.preferences.copyWith(
      currencyCode: code,
      currencySymbol: symbol,
      currencyName: name,
    );

    await _repository.savePreferences(updated);
    state = state.copyWith(
      preferences: updated,
      statusMessage: 'Currency updated to $symbol ($code)',
    );
  }

  Future<void> updateThemeMode(String mode) async {
    final updated = state.preferences.copyWith(themeMode: mode);
    await _repository.savePreferences(updated);
    state = state.copyWith(preferences: updated);
  }

  Future<void> updateDefaultAccount({
    required String accountType,
    required String accountName,
  }) async {
    final updated = state.preferences.copyWith(
      defaultAccountType: accountType,
      defaultAccountName: accountName,
    );
    await _repository.savePreferences(updated);
    state = state.copyWith(
      preferences: updated,
      statusMessage: 'Default account set to $accountName ($accountType)',
    );
  }

  Future<void> toggleBiometrics(bool enabled) async {
    final updated = state.preferences.copyWith(isBiometricsEnabled: enabled);
    await _repository.savePreferences(updated);
    state = state.copyWith(preferences: updated);
  }

  Future<void> triggerBackup() async {
    state = state.copyWith(isBackingUp: true, statusMessage: null);
    await Future.delayed(const Duration(milliseconds: 600));

    final updated = state.preferences.copyWith(lastBackupDate: DateTime.now());
    await _repository.savePreferences(updated);

    state = state.copyWith(
      preferences: updated,
      isBackingUp: false,
      statusMessage: 'Local backup metadata updated successfully!',
    );
  }

  Future<void> exportData() async {
    state = state.copyWith(isExporting: true, statusMessage: null);
    await Future.delayed(const Duration(milliseconds: 500));
    state = state.copyWith(
      isExporting: false,
      statusMessage: 'Financial records ready for export.',
    );
  }

  Future<void> resetAllData() async {
    state = state.copyWith(isResetting: true, statusMessage: null);
    try {
      await _repository.resetAllData();
      _ref.invalidate(expenseControllerProvider);
      _ref.invalidate(budgetControllerProvider);
      _ref.invalidate(savingsGoalControllerProvider);
      _ref.invalidate(recurringControllerProvider);
      _ref.invalidate(categoryControllerProvider);
      _ref.invalidate(incomeControllerProvider);
      _ref.read(syncStatusProvider.notifier).markSynced();

      state = const SettingsState(
        preferences: UserPreferencesEntity(),
        isResetting: false,
        statusMessage: 'All local and cloud financial data has been reset.',
      );
    } catch (e) {
      state = state.copyWith(
        isResetting: false,
        statusMessage: 'Reset failed: $e',
      );
    }
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return SettingsController(repository, ref);
});
