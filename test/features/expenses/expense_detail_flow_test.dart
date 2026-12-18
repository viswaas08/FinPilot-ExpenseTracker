import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/features/categories/presentation/controllers/category_controller.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_form_screen.dart';

class _FakeHiveService extends HiveService {
  @override
  Future<void> init() async {}

  @override
  List<Map<String, dynamic>> getAllExpenses() => [];

  @override
  List<Map<String, dynamic>> getAllCategories() => [];

  @override
  Map<String, dynamic>? getUserSession() => null;

  @override
  Future<void> saveExpense(String id, Map<String, dynamic> json) async {}
}

class _FakeFirebaseService extends FirebaseService {
  @override
  bool get isInitialized => false;

  @override
  Future<void> init() async {}
}

class _FakeExpenseRepository implements ExpenseRepository {
  final List<ExpenseEntity> _items;

  _FakeExpenseRepository(this._items);

  @override
  Future<void> addExpense(ExpenseEntity expense) async => _items.add(expense);

  @override
  Future<void> deleteExpense(String id) async => _items.removeWhere((e) => e.id == id);

  @override
  Future<ExpenseEntity?> getExpenseById(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<ExpenseEntity>> getExpenses([String userId = 'current_user']) async =>
      List<ExpenseEntity>.from(_items);

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {
    final idx = _items.indexWhere((e) => e.id == expense.id);
    if (idx != -1) {
      _items[idx] = expense;
    }
  }

  @override
  Stream<List<ExpenseEntity>> watchExpenses([String userId = 'current_user']) =>
      Stream.value(List<ExpenseEntity>.from(_items));
}

class _FakeCategoryNotifier extends CategoryController {
  _FakeCategoryNotifier() : super(_FakeHiveService());
}

void main() {
  Widget buildRouterTestApp(_FakeExpenseRepository repo) {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) {
            return Consumer(
              builder: (context, ref, _) {
                final expenses = ref.watch(expenseControllerProvider).expenses;
                return Scaffold(
                  body: ListView(
                    children: [
                      for (final tx in expenses)
                        IncomeTransactionTile(
                          title: tx.title,
                          sourceName: tx.category.name,
                          date: tx.date,
                          amount: tx.amount,
                          onTap: () => context.push('/expense-detail/${tx.id}'),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        GoRoute(
          path: '/expense-detail/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return ExpenseDetailScreen(expenseId: id);
          },
        ),
        GoRoute(
          path: '/edit-expense',
          builder: (context, state) {
            final initial = state.extra is ExpenseEntity ? state.extra as ExpenseEntity : null;
            return ExpenseFormScreen(initialExpense: initial);
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(_FakeHiveService()),
        firebaseServiceProvider.overrideWithValue(_FakeFirebaseService()),
        expenseControllerProvider.overrideWith((ref) => ExpenseController(repo)),
        categoryControllerProvider.overrideWith((ref) => _FakeCategoryNotifier()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        routerConfig: router,
      ),
    );
  }

  testWidgets('Clicking a transaction opens detail, edits via GoRouter, and deletes cleanly',
      (tester) async {
    final repo = _FakeExpenseRepository([
      ExpenseEntity(
        id: 'tx_100',
        title: 'Monthly Salary',
        amount: 50000,
        date: DateTime(2026, 4, 10),
        category: const CategoryEntity(
          id: 'salary',
          name: 'Salary',
          icon: Icons.account_balance_wallet_rounded,
          color: Colors.green,
        ),
        isIncome: true,
        userId: 'user_1',
        paymentMethod: 'HDFC Bank',
        accountType: 'Bank Account',
        accountSubType: 'HDFC Bank',
      ),
    ]);

    await tester.pumpWidget(buildRouterTestApp(repo));
    await tester.pumpAndSettle();

    // Tap the tile to view detail
    await tester.tap(find.text('Monthly Salary'));
    await tester.pumpAndSettle();

    expect(find.text('Income Detail'), findsOneWidget);
    expect(find.text('Monthly Salary'), findsOneWidget);

    // Tap Edit button
    await tester.tap(find.widgetWithText(FinPilotButton, 'Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Transaction'), findsOneWidget);

    // Update description and save
    await tester.enterText(
      find.widgetWithText(FinPilotTextField, 'Description'),
      'Updated Salary',
    );
    await tester.tap(find.widgetWithText(FinPilotButton, 'Update'));
    await tester.pumpAndSettle();

    // Returned to Detail screen with updated title
    expect(find.text('Income Detail'), findsOneWidget);
    expect(find.text('Updated Salary'), findsOneWidget);

    // Scroll to Delete button, tap it, and confirm
    final deleteBtn = find.widgetWithText(FinPilotButton, 'Delete');
    await tester.ensureVisible(deleteBtn);
    await tester.pumpAndSettle();
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();

    expect(find.text('Delete Transaction'), findsOneWidget);
    await tester.tap(find.widgetWithText(FinPilotButton, 'Delete').last);
    await tester.pumpAndSettle();

    // Returned to Home and transaction is gone
    expect(find.text('Updated Salary'), findsNothing);
    expect(repo._items, isEmpty);
  });
}
