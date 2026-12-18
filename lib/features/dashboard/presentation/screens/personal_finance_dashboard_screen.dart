import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/config/feature_flags_provider.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/theme/theme_provider.dart';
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

    // Build per-account slides for swipeable BalanceCard
    final Map<String, WalletAccountSlide> accountMap = {};
    for (final tx in expenseState.expenses) {
      final type = tx.accountType.trim().isNotEmpty ? tx.accountType.trim() : 'Bank Account';
      final name = tx.accountSubType.trim().isNotEmpty
          ? tx.accountSubType.trim()
          : (type == 'Cash' ? 'Physical Cash' : 'Primary Account');
      final key = '$type::$name';
      final prev = accountMap[key];
      final inc = (prev?.totalIncome ?? 0.0) + (tx.isIncome ? tx.amount : 0.0);
      final exp = (prev?.totalExpense ?? 0.0) + (tx.isIncome ? 0.0 : tx.amount);
      accountMap[key] = WalletAccountSlide(
        accountName: name,
        accountType: type,
        balance: inc - exp,
        totalIncome: inc,
        totalExpense: exp,
      );
    }
    final accountSlides = accountMap.values.toList()
      ..sort((a, b) => b.balance.compareTo(a.balance));

    return ResponsiveLayout(
      builder: (context, tier, constraints) {
        final isDesktop = tier == ScreenTier.compactDesktop || tier == ScreenTier.largeDesktop;

        final dashboardContent = ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop) ...[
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
                          'Hi, $userName',
                          style: FinPilotTypography.heading2(fp.textPrimary),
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
                          label: 'Add Transaction',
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
              ],

              // 1. Hero 3D Layered Swipeable Balance Card
              BalanceCard(
                netBalance: netBalance,
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                savingsRate: savingsRate,
                ownerName: userName,
                accounts: accountSlides,
                onAddExpense: () => context.push('/add-expense'),
              ),
              FinPilotSpacing.gap20,

              // 2. CaBank 3x3 Soft Elevated Quick Action Grid
              _CaBankActionGrid(isDesktop: isDesktop),
              FinPilotSpacing.gap20,

              // 3. Adaptive KPI Grid
              ResponsiveGrid(
                mobileColumns: 2,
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
                    onTap: () => context.push('/expenses'),
                  ),
                  FinancialMetricCard(
                    label: 'Budget Used',
                    amount: budgetState.totalSpent,
                    customValue: '${budgetUtil.toStringAsFixed(0)}%',
                    icon: Icons.pie_chart_outline_rounded,
                    accentColor: budgetUtil > 90 ? fp.error : fp.primary,
                    subtitle: totalLimit > 0
                        ? 'of ${CurrencyFormatter.format(totalLimit)}'
                        : 'Set budget',
                    onTap: () => context.push('/budget'),
                  ),
                  FinancialMetricCard(
                    label: 'Health Score',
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
        );

        if (isDesktop) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: dashboardContent,
          );
        }

        // Mobile & Tablet: Signature CaBank #3629B7 header + curved white sheet
        return Container(
          color: const Color(0xFF3629B7),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'F',
                            style: FinPilotTypography.heading3(Colors.white),
                          ),
                        ),
                        FinPilotSpacing.gap12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hi, $userName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FinPilotTypography.title(Colors.white).copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'FinPilot',
                                style: FinPilotTypography.caption(
                                  Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Toggle Theme',
                          icon: Icon(
                            Theme.of(context).brightness == Brightness.dark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
                        ),
                        IconButton(
                          tooltip: 'Notifications',
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: () => context.push('/notifications'),
                        ),
                        IconButton(
                          tooltip: 'Settings',
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => context.push('/settings'),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: fp.background,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    child: dashboardContent,
                  ),
                ],
              ),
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

class _CaBankActionGrid extends ConsumerWidget {
  final bool isDesktop;

  const _CaBankActionGrid({required this.isDesktop});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    final items = [
      (
        label: 'Accounts\nand Cards',
        icon: Icons.account_balance_wallet_rounded,
        color: const Color(0xFF3629B7),
        route: '/income',
      ),
      (
        label: 'Add\nTransaction',
        icon: Icons.swap_horiz_rounded,
        color: const Color(0xFFFF4267),
        route: '/add-expense',
      ),
      (
        label: 'All\nHistory',
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFF0890FE),
        route: '/expenses',
      ),
      (
        label: 'Monthly\nBudgets',
        icon: Icons.pie_chart_rounded,
        color: const Color(0xFFFFAF2A),
        route: '/budget',
      ),
      (
        label: 'Savings\nGoals',
        icon: Icons.savings_rounded,
        color: const Color(0xFF4DC9A4),
        route: '/savings-goals',
      ),
      (
        label: 'Recurring\nBills',
        icon: Icons.autorenew_rounded,
        color: const Color(0xFF5655D2),
        route: '/recurring',
      ),
      (
        label: 'Analytics\nReport',
        icon: Icons.bar_chart_rounded,
        color: const Color(0xFF3629B7),
        route: '/analytics',
      ),
      if (flags.sheetsEnabled)
        (
          label: 'Google\nSheets',
          icon: Icons.table_chart_rounded,
          color: const Color(0xFF0890FE),
          route: '/google-sheets',
        ),
      (
        label: 'AI\nInsights',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFFFF4267),
        route: '/ai-insights',
      ),
    ];

    return ResponsiveGrid(
      mobileColumns: 3,
      tabletColumns: 3,
      desktopColumns: isDesktop ? items.length : 3,
      spacing: FinPilotSpacing.s12,
      runSpacing: FinPilotSpacing.s12,
      children: items
          .map(
            (item) => FinPilotCard(
              radius: 15,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              onTap: () => context.push(item.route),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, size: 28, color: item.color),
                  FinPilotSpacing.gap8,
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FinPilotTypography.caption(context.fpColors.textSecondary).copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
