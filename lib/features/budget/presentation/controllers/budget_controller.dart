import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expense_tracker/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:expense_tracker/features/budget/domain/entities/budget_entity.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';

class BudgetState {
  final BudgetEntity? activeBudget;
  final double totalSpent;
  final double remainingBalance;
  final double dailyAllowance;
  final int daysLeftInMonth;
  final int healthScore; // 0 - 100
  final String healthLabel;
  final String? activeAlertMessage;
  final String? alertSeverity; // 'healthy', 'watch', 'warning', 'critical'
  final bool isLoading;

  const BudgetState({
    this.activeBudget,
    this.totalSpent = 0.0,
    this.remainingBalance = 0.0,
    this.dailyAllowance = 0.0,
    this.daysLeftInMonth = 1,
    this.healthScore = 92,
    this.healthLabel = 'Excellent Budget Control',
    this.activeAlertMessage,
    this.alertSeverity,
    this.isLoading = false,
  });

  BudgetState copyWith({
    BudgetEntity? activeBudget,
    double? totalSpent,
    double? remainingBalance,
    double? dailyAllowance,
    int? daysLeftInMonth,
    int? healthScore,
    String? healthLabel,
    String? activeAlertMessage,
    String? alertSeverity,
    bool? isLoading,
  }) {
    return BudgetState(
      activeBudget: activeBudget ?? this.activeBudget,
      totalSpent: totalSpent ?? this.totalSpent,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      dailyAllowance: dailyAllowance ?? this.dailyAllowance,
      daysLeftInMonth: daysLeftInMonth ?? this.daysLeftInMonth,
      healthScore: healthScore ?? this.healthScore,
      healthLabel: healthLabel ?? this.healthLabel,
      activeAlertMessage: activeAlertMessage,
      alertSeverity: alertSeverity,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class BudgetController extends StateNotifier<BudgetState> {
  final BudgetRepositoryImpl _repository;
  final List<ExpenseEntity> _expenses;
  StreamSubscription<List<BudgetEntity>>? _sub;

  BudgetController(this._repository, this._expenses) : super(const BudgetState()) {
    _loadOrInitializeBudget();
    _sub = _repository.watchBudgets().listen((budgets) {
      final now = DateTime.now();
      final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final match = budgets.where((b) => b.monthYear == monthYear).toList();
      if (match.isNotEmpty) {
        _calculateBudgetMetrics(match.first);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _loadOrInitializeBudget() {
    final now = DateTime.now();
    final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    BudgetEntity? budget = _repository.getBudget(monthYear);

    budget ??= BudgetEntity(
      id: monthYear,
      monthYear: monthYear,
      totalLimit: 0.0,
      categoryBudgets: const [],
      createdAt: DateTime.now(),
    );

    _calculateBudgetMetrics(budget);
  }

  double _matchCategorySpent(String budgetCatName, Map<String, double> catSpentMap) {
    final target = budgetCatName.trim().toLowerCase();
    double sum = 0.0;
    catSpentMap.forEach((expenseCat, amount) {
      final expLower = expenseCat.trim().toLowerCase();
      if (expLower == target ||
          expLower.contains(target) ||
          target.contains(expLower)) {
        sum += amount;
      }
    });
    return sum;
  }

  /// Pure in-memory metric calculation — never writes back to Firestore to avoid
  /// snapshot feedback loops.
  void _calculateBudgetMetrics(BudgetEntity budget) {
    final now = DateTime.now();
    final currentMonthExpenses = _expenses.where((e) {
      return !e.isIncome && e.date.month == now.month && e.date.year == now.year;
    }).toList();

    double totalSpent = 0.0;
    final Map<String, double> catSpentMap = {};

    for (final exp in currentMonthExpenses) {
      totalSpent += exp.amount;
      final name = exp.category.name;
      catSpentMap[name] = (catSpentMap[name] ?? 0.0) + exp.amount;
    }

    final updatedCategoryBudgets = budget.categoryBudgets.map((catB) {
      final spent = _matchCategorySpent(catB.categoryName, catSpentMap);
      return catB.copyWith(spentAmount: spent);
    }).toList();

    final updatedBudget = budget.copyWith(categoryBudgets: updatedCategoryBudgets);

    final hasLimit = updatedBudget.totalLimit > 0;
    final effectiveLimit = hasLimit ? updatedBudget.totalLimit : 1.0;
    final remaining = hasLimit
        ? (updatedBudget.totalLimit - totalSpent).clamp(0.0, double.infinity)
        : 0.0;

    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (lastDayOfMonth - now.day + 1).clamp(1, 31);
    final dailyAllow = remaining / daysLeft;

    final pctUsed = hasLimit ? (totalSpent / effectiveLimit) * 100 : 0.0;
    final int health = hasLimit
        ? (100 - pctUsed * 0.7).clamp(20, 98).toInt()
        : 100;

    String healthText = hasLimit ? 'Excellent Budget Control' : 'Set a Monthly Limit';
    if (hasLimit) {
      if (health >= 90) {
        healthText = 'Excellent Budget Control';
      } else if (health >= 75) {
        healthText = 'Good Budget Adherence';
      } else if (health >= 50) {
        healthText = 'Moderate Budget Watch';
      } else {
        healthText = 'High Budget Risk Alert';
      }
    }

    String? alertMsg;
    String? severity;

    if (hasLimit) {
      if (pctUsed >= 100) {
        alertMsg = 'Critical: Monthly budget limit exceeded!';
        severity = 'critical';
      } else if (pctUsed >= 90) {
        alertMsg = 'Warning: 90% of monthly budget limit reached.';
        severity = 'warning';
      } else if (pctUsed >= 75) {
        alertMsg = 'Notice: 75% of monthly budget limit used.';
        severity = 'watch';
      }
    }

    state = state.copyWith(
      activeBudget: updatedBudget,
      totalSpent: totalSpent,
      remainingBalance: remaining,
      dailyAllowance: dailyAllow,
      daysLeftInMonth: daysLeft,
      healthScore: health,
      healthLabel: healthText,
      activeAlertMessage: alertMsg,
      alertSeverity: severity,
    );
  }

  Future<void> updateBudgetLimits({
    required double totalLimit,
    required List<CategoryBudget> categoryBudgets,
    required bool isCarryForward,
  }) async {
    final now = DateTime.now();
    final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final base = state.activeBudget ??
        BudgetEntity(
          id: monthYear,
          monthYear: monthYear,
          totalLimit: totalLimit,
          categoryBudgets: categoryBudgets,
          isCarryForwardEnabled: isCarryForward,
          createdAt: now,
        );

    final updated = base.copyWith(
      totalLimit: totalLimit,
      categoryBudgets: categoryBudgets,
      isCarryForwardEnabled: isCarryForward,
    );

    _calculateBudgetMetrics(updated);
    await _repository.saveBudget(updated);
  }

  Future<void> addCategoryBudget(CategoryBudget categoryBudget) async {
    final now = DateTime.now();
    final monthYear = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final base = state.activeBudget ??
        BudgetEntity(
          id: monthYear,
          monthYear: monthYear,
          totalLimit: 0.0,
          categoryBudgets: const [],
          createdAt: now,
        );

    final currentBudgets = List<CategoryBudget>.from(base.categoryBudgets);
    currentBudgets.removeWhere(
      (b) => b.categoryName.trim().toLowerCase() == categoryBudget.categoryName.trim().toLowerCase(),
    );
    currentBudgets.add(categoryBudget);

    final newTotal = base.totalLimit > 0
        ? base.totalLimit
        : currentBudgets.fold<double>(0.0, (sum, b) => sum + b.limitAmount);

    final updated = base.copyWith(
      totalLimit: newTotal,
      categoryBudgets: currentBudgets,
    );

    _calculateBudgetMetrics(updated);
    await _repository.saveBudget(updated);
  }

  Future<void> deleteCategoryBudget(String categoryName) async {
    if (state.activeBudget == null) return;

    final currentBudgets = List<CategoryBudget>.from(state.activeBudget!.categoryBudgets);
    currentBudgets.removeWhere((b) => b.categoryName == categoryName);

    final updated = state.activeBudget!.copyWith(categoryBudgets: currentBudgets);
    _calculateBudgetMetrics(updated);
    await _repository.saveBudget(updated);
  }
}

final budgetControllerProvider =
    StateNotifierProvider<BudgetController, BudgetState>((ref) {
  ref.watch(authControllerProvider);
  final repository = ref.watch(budgetRepositoryProvider);
  final expenseState = ref.watch(expenseControllerProvider);
  return BudgetController(repository, expenseState.expenses);
});
