import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/features/categories/presentation/controllers/category_controller.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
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
  final List<ExpenseEntity> _items = [];

  @override
  Future<void> addExpense(ExpenseEntity expense) async => _items.add(expense);

  @override
  Future<void> deleteExpense(String id) async => _items.removeWhere((e) => e.id == id);

  @override
  Future<ExpenseEntity?> getExpenseById(String id) async => null;

  @override
  Future<List<ExpenseEntity>> getExpenses([String userId = 'current_user']) async => _items;

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {}

  @override
  Stream<List<ExpenseEntity>> watchExpenses([String userId = 'current_user']) =>
      Stream.value(_items);
}

class _FakeCategoryNotifier extends CategoryController {
  _FakeCategoryNotifier() : super(_FakeHiveService());
}

void main() {
  Widget buildTestApp({
    required Size size,
    ThemeMode themeMode = ThemeMode.dark,
  }) {
    return ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(_FakeHiveService()),
        firebaseServiceProvider.overrideWithValue(_FakeFirebaseService()),
        expenseControllerProvider.overrideWith(
          (ref) => ExpenseController(_FakeExpenseRepository()),
        ),
        categoryControllerProvider.overrideWith((ref) => _FakeCategoryNotifier()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ExpenseFormScreen(),
        ),
      ),
    );
  }

  final widths = <double>[320, 360, 393, 412, 480, 600, 800, 1024, 1280, 1440];

  for (final width in widths) {
    testWidgets('renders without overflow at ${width.toInt()}px (dark & light)', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp(size: Size(width, 800), themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Add Transaction'), findsOneWidget);

      await tester.pumpWidget(buildTestApp(size: Size(width, 800), themeMode: ThemeMode.light));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('landscape orientation renders without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(size: const Size(800, 400)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches between Expense and Income and updates payment options', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(size: const Size(1280, 900)));
    await tester.pumpAndSettle();

    expect(find.text('EXPENSE AMOUNT'), findsOneWidget);
    expect(find.text('Select Bank Account'), findsOneWidget);

    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('INCOME AMOUNT'), findsOneWidget);

    await tester.ensureVisible(find.text('Cash'));
    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('Select Bank Account'), findsNothing);
    expect(find.text('Select Wallet Account'), findsNothing);
  });

  testWidgets('validates empty amount and description on save', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildTestApp(size: const Size(1280, 900)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid amount greater than 0.'), findsOneWidget);
    expect(find.text('Enter a short description for this transaction.'), findsOneWidget);
  });
}
