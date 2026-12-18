import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expense_tracker/features/budget/presentation/controllers/budget_controller.dart';
import 'package:expense_tracker/features/dashboard/presentation/widgets/weekly_spending_chart.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/recurring/domain/entities/recurring_transaction_entity.dart';
import 'package:expense_tracker/features/recurring/presentation/controllers/recurring_controller.dart';
import 'package:expense_tracker/features/savings_goals/domain/entities/savings_goal_entity.dart';
import 'package:expense_tracker/features/savings_goals/presentation/controllers/savings_goal_controller.dart';
import 'package:expense_tracker/features/savings_goals/presentation/screens/savings_goal_detail_screen.dart';

class PersonalFinanceDashboardScreen extends ConsumerWidget {
  const PersonalFinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fp = context.fpColors;
    final authState = ref.watch(authControllerProvider);
    final expenseState = ref.watch(expenseControllerProvider);
    final budgetState = ref.watch(budgetControllerProvider);
    final goalsState = ref.watch(savingsGoalControllerProvider);
    final recurringState = ref.watch(recurringControllerProvider);

    final userName = authState.user?.displayName ?? 'Financial Portfolio';
    final totalIncome = expenseState.totalIncome;
    final totalExpense = expenseState.totalExpense;
    final netBalance = totalIncome - totalExpense;
    final totalLimit = budgetState.activeBudget?.totalLimit ?? 0.0;
    final budgetUtil = totalLimit > 0
        ? ((budgetState.totalSpent / totalLimit) * 100).clamp(0.0, 999.0)
        : 0.0;
    final savingsRate = totalIncome > 0
        ? (((totalIncome - totalExpense) / totalIncome) * 100).clamp(0.0, 100.0)
        : 0.0;

    final recentTx = expenseState.expenses.take(6).toList();
    final activeGoals = goalsState.goals.take(3).toList();
    final upcomingRecurring = recurringState.upcomingPayments.take(3).toList();

    return ResponsiveLayout(
      builder: (context, tier, constraints) {
        final isDesktop = tier == ScreenTier.compactDesktop || tier == ScreenTier.largeDesktop;
        final isCompactMobile = tier == ScreenTier.compactMobile;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header & Quick Actions
                Wrap(
                  spacing: FinPilotSpacing.s16,
                  runSpacing: FinPilotSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, $userName',
                          style: isCompactMobile
                              ? FinPilotTypography.heading3(fp.textPrimary)
                              : FinPilotTypography.heading2(fp.textPrimary),
                        ),
                        FinPilotSpacing.gap4,
                        Text(
                          'Here is your real-time financial overview.',
                          style: FinPilotTypography.bodySmall(fp.textSecondary),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: FinPilotSpacing.s8,
                      runSpacing: FinPilotSpacing.s8,
                      children: [
                        FinPilotButton(
                          label: 'Add Expense',
                          icon: Icons.add_rounded,
                          onPressed: () => context.push('/add-expense'),
                        ),
                        FinPilotButton(
                          label: 'AI Insights',
                          icon: Icons.auto_awesome_rounded,
                          variant: FinPilotButtonVariant.outline,
                          onPressed: () => context.push('/ai-insights'),
                        ),
                      ],
                    ),
                  ],
                ),
                FinPilotSpacing.gap24,

                // 2. Hero Net Balance Card
                BalanceCard(
                  netBalance: netBalance,
                  totalIncome: totalIncome,
                  totalExpense: totalExpense,
                  savingsRate: savingsRate,
                  onAddExpense: () => context.push('/add-expense'),
                ),
                FinPilotSpacing.gap16,

                // 3. Adaptive KPI Grid
                ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 4,
                  children: [
                    FinancialMetricCard(
                      label: 'Monthly Income',
                      amount: totalIncome,
                      icon: Icons.arrow_downward_rounded,
                      accentColor: fp.income,
                      subtitle: '${expenseState.expenses.where((e) => e.isIncome).length} entries',
                      onTap: () => context.push('/income'),
                    ),
                    FinancialMetricCard(
                      label: 'Monthly Expenses',
                      amount: totalExpense,
                      icon: Icons.arrow_upward_rounded,
                      accentColor: fp.expense,
                      subtitle: '${expenseState.expenses.where((e) => !e.isIncome).length} entries',
                      onTap: () => context.push('/add-expense'),
                    ),
                    FinancialMetricCard(
                      label: 'Budget Utilization',
                      amount: budgetState.totalSpent,
                      customValue: '${budgetUtil.toStringAsFixed(0)}%',
                      icon: Icons.pie_chart_outline_rounded,
                      accentColor: budgetUtil > 90 ? fp.error : fp.primary,
                      subtitle: totalLimit > 0
                          ? 'of ${CurrencyFormatter.format(totalLimit)} limit'
                          : 'No monthly budget set',
                      onTap: () => context.push('/budget'),
                    ),
                    FinancialMetricCard(
                      label: 'Financial Health',
                      amount: budgetState.healthScore.toDouble(),
                      customValue: '${budgetState.healthScore}/100',
                      icon: Icons.favorite_border_rounded,
                      accentColor: fp.primary,
                      subtitle: budgetState.healthLabel,
                      onTap: () => context.push('/ai-insights'),
                    ),
                  ],
                ),
                FinPilotSpacing.gap24,

                // 4. Main Content Columns (2-column on desktop, 1-column on mobile/tablet)
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _PrimaryDashboardColumn(
                          recentTx: recentTx,
                          isLoading: expenseState.isLoading,
                        ),
                      ),
                      FinPilotSpacing.gap20,
                      Expanded(
                        flex: 2,
                        child: _SecondaryDashboardColumn(
                          budgetState: budgetState,
                          activeGoals: activeGoals,
                          upcomingRecurring: upcomingRecurring,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _PrimaryDashboardColumn(
                    recentTx: recentTx,
                    isLoading: expenseState.isLoading,
                  ),
                  FinPilotSpacing.gap20,
                  _SecondaryDashboardColumn(
                    budgetState: budgetState,
                    activeGoals: activeGoals,
                    upcomingRecurring: upcomingRecurring,
                  ),
                ],
                FinPilotSpacing.gap32,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PrimaryDashboardColumn extends StatelessWidget {
  final List<ExpenseEntity> recentTx;
  final bool isLoading;

  const _PrimaryDashboardColumn({
    required this.recentTx,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnalyticsChartCard(
          title: 'Weekly Spending Trend',
          subtitle: 'Expenses across the last 7 days',
          trailing: TextButton(
            onPressed: () => context.push('/analytics'),
            child: const Text('Full Analytics'),
          ),
          chart: const SizedBox(
            height: 220,
            child: WeeklySpendingChart(),
          ),
        ),
        FinPilotSpacing.gap20,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text('Recent Transactions', style: FinPilotTypography.heading3(fp.textPrimary)),
            ),
            TextButton(
              onPressed: () => context.push('/expenses'),
              child: const Text('View All'),
            ),
            TextButton(
              onPressed: () => context.push('/add-expense'),
              child: const Text('+ Add New'),
            ),
          ],
        ),
        FinPilotSpacing.gap12,
        if (isLoading && recentTx.isEmpty)
          const FinPilotLoadingState(itemCount: 3)
        else if (recentTx.isEmpty)
          FinPilotEmptyState(
            icon: Icons.receipt_long_rounded,
            title: 'No transactions yet',
            message: 'Record your first expense or income entry to see live cash flow.',
            actionLabel: 'Add Expense',
            onAction: () => context.push('/add-expense'),
          )
        else
          Column(
            children: [
              for (int i = 0; i < recentTx.length; i++) ...[
                if (recentTx[i].isIncome == true)
                  IncomeTransactionTile(
                    title: recentTx[i].title,
                    sourceName: recentTx[i].category.name,
                    date: recentTx[i].date,
                    amount: recentTx[i].amount,
                    onTap: () => context.push('/expense-detail/${recentTx[i].id}'),
                  )
                else
                  ExpenseTransactionTile(
                    title: recentTx[i].title,
                    categoryName: recentTx[i].category.name,
                    date: recentTx[i].date,
                    amount: recentTx[i].amount,
                    onTap: () => context.push('/expense-detail/${recentTx[i].id}'),
                  ),
                if (i < recentTx.length - 1) FinPilotSpacing.gap8,
              ],
            ],
          ),
      ],
    );
  }
}

class _SecondaryDashboardColumn extends StatelessWidget {
  final BudgetState budgetState;
  final List<SavingsGoalEntity> activeGoals;
  final List<RecurringTransactionEntity> upcomingRecurring;

  const _SecondaryDashboardColumn({
    required this.budgetState,
    required this.activeGoals,
    required this.upcomingRecurring,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final totalLimit = budgetState.activeBudget?.totalLimit ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Budget Summary
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Monthly Budget', style: FinPilotTypography.heading3(fp.textPrimary)),
            TextButton(
              onPressed: () => context.push('/budget'),
              child: const Text('Manage'),
            ),
          ],
        ),
        FinPilotSpacing.gap8,
        if (totalLimit > 0)
          BudgetProgressCard(
            categoryName: 'Overall Monthly Budget',
            spent: budgetState.totalSpent,
            limit: totalLimit,
            onTap: () => context.push('/budget'),
          )
        else
          FinPilotEmptyState(
            icon: Icons.pie_chart_outline_rounded,
            title: 'No budget configured',
            message: 'Set a monthly spending limit to track utilization.',
            actionLabel: 'Set Budget',
            onAction: () => context.push('/budget'),
          ),
        FinPilotSpacing.gap20,

        // Savings Goals
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Savings Goals', style: FinPilotTypography.heading3(fp.textPrimary)),
            TextButton(
              onPressed: () => context.push('/savings-goals'),
              child: const Text('View All'),
            ),
          ],
        ),
        FinPilotSpacing.gap8,
        if (activeGoals.isEmpty)
          FinPilotEmptyState(
            icon: Icons.savings_outlined,
            title: 'No savings goals yet',
            message: 'Create a savings target to track your progress.',
            actionLabel: 'New Goal',
            onAction: () => context.push('/savings-goals'),
          )
        else
          Column(
            children: [
              for (int i = 0; i < activeGoals.length; i++) ...[
                SavingsGoalCard(
                  title: activeGoals[i].name,
                  savedAmount: activeGoals[i].savedAmount,
                  targetAmount: activeGoals[i].targetAmount,
                  targetDate: activeGoals[i].targetDate,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SavingsGoalDetailScreen(goalId: activeGoals[i].id),
                      ),
                    );
                  },
                ),
                if (i < activeGoals.length - 1) FinPilotSpacing.gap8,
              ],
            ],
          ),
        FinPilotSpacing.gap20,

        // Upcoming Recurring Payments
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Upcoming Recurring', style: FinPilotTypography.heading3(fp.textPrimary)),
            TextButton(
              onPressed: () => context.push('/recurring'),
              child: const Text('Manage'),
            ),
          ],
        ),
        FinPilotSpacing.gap8,
        if (upcomingRecurring.isEmpty)
          FinPilotCard(
            padding: FinPilotSpacing.compactCardPadding,
            onTap: () => context.push('/recurring'),
            child: Row(
              children: [
                Icon(Icons.repeat_rounded, color: fp.textSecondary, size: 20),
                FinPilotSpacing.gap12,
                Expanded(
                  child: Text(
                    'No upcoming recurring bills scheduled.',
                    style: FinPilotTypography.bodySmall(fp.textSecondary),
                  ),
                ),
              ],
            ),
          )
        else
          FinPilotCard(
            padding: FinPilotSpacing.compactCardPadding,
            child: Column(
              children: [
                for (int i = 0; i < upcomingRecurring.length; i++) ...[
                  Row(
                    children: [
                      Icon(Icons.repeat_rounded, size: 18, color: fp.primary),
                      FinPilotSpacing.gap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              upcomingRecurring[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FinPilotTypography.label(fp.textPrimary),
                            ),
                            Text(
                              DateFormatter.formatShort(upcomingRecurring[i].nextDueDate),
                              style: FinPilotTypography.caption(fp.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      FinancialAmountText(
                        amount: upcomingRecurring[i].amount,
                        fontSize: 14,
                        color: fp.textPrimary,
                      ),
                    ],
                  ),
                  if (i < upcomingRecurring.length - 1) ...[
                    FinPilotSpacing.gap12,
                    Divider(color: fp.border, height: 1),
                    FinPilotSpacing.gap12,
                  ],
                ],
              ],
            ),
          ),
      ],
    );
  }
}
