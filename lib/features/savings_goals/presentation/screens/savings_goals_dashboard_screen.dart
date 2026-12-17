import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart' hide SavingsGoalCard;
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/features/savings_goals/presentation/controllers/savings_goal_controller.dart';
import 'package:expense_tracker/features/savings_goals/presentation/screens/savings_goal_detail_screen.dart';
import 'package:expense_tracker/features/savings_goals/presentation/screens/savings_goal_form_screen.dart';
import 'package:expense_tracker/features/savings_goals/presentation/widgets/savings_goal_card.dart';

class SavingsGoalsDashboardScreen extends ConsumerStatefulWidget {
  const SavingsGoalsDashboardScreen({super.key});

  @override
  ConsumerState<SavingsGoalsDashboardScreen> createState() =>
      _SavingsGoalsDashboardScreenState();
}

class _SavingsGoalsDashboardScreenState
    extends ConsumerState<SavingsGoalsDashboardScreen> {
  int _selectedFilterIndex = 0; // 0: All, 1: Active, 2: Completed

  void _showDepositDialog(String goalId, String goalName) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final fp = dialogContext.fpColors;
        return Dialog(
          backgroundColor: fp.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusXl),
            side: BorderSide(color: fp.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: FinPilotSpacing.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Savings Deposit', style: FinPilotTypography.heading3(fp.textPrimary)),
                  FinPilotSpacing.gap4,
                  Text(
                    'Goal: $goalName',
                    style: FinPilotTypography.label(fp.primary),
                  ),
                  FinPilotSpacing.gap16,
                  FinPilotTextField(
                    label: 'Deposit Amount (${CurrencyFormatter.defaultSymbol})',
                    hintText: '1000',
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: Icons.savings_outlined,
                  ),
                  FinPilotSpacing.gap12,
                  FinPilotTextField(
                    label: 'Note (Optional)',
                    hintText: 'e.g. Monthly salary contribution',
                    controller: noteController,
                    prefixIcon: Icons.edit_note_rounded,
                  ),
                  FinPilotSpacing.gap24,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FinPilotButton(
                        label: 'Cancel',
                        variant: FinPilotButtonVariant.ghost,
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                      FinPilotSpacing.gap8,
                      FinPilotButton(
                        label: 'Deposit',
                        icon: Icons.check_rounded,
                        onPressed: () async {
                          final amt = double.tryParse(amountController.text.trim().replaceAll(',', ''));
                          if (amt != null && amt > 0) {
                            await ref.read(savingsGoalControllerProvider.notifier).addContribution(
                                  goalId: goalId,
                                  amount: amt,
                                  note: noteController.text.trim().isNotEmpty
                                      ? noteController.text.trim()
                                      : null,
                                );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openCreateGoal() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SavingsGoalFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final state = ref.watch(savingsGoalControllerProvider);

    final filteredGoals = state.goals.where((g) {
      if (_selectedFilterIndex == 1) return !g.isCompleted;
      if (_selectedFilterIndex == 2) return g.isCompleted;
      return true;
    }).toList();

    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: fp.background,
      appBar: canPop
          ? FinPilotAppBar(
              title: 'Savings Goals',
              actions: [
                IconButton(
                  tooltip: 'New Goal',
                  icon: Icon(Icons.add_rounded, color: fp.primary),
                  onPressed: _openCreateGoal,
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: FinPilotSpacing.s16,
                  runSpacing: FinPilotSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Savings Goals', style: FinPilotTypography.heading2(fp.textPrimary)),
                        FinPilotSpacing.gap4,
                        Text(
                          'Create, track, edit, and fund your financial targets.',
                          style: FinPilotTypography.bodySmall(fp.textSecondary),
                        ),
                      ],
                    ),
                    FinPilotButton(
                      label: 'New Goal',
                      icon: Icons.add_rounded,
                      onPressed: _openCreateGoal,
                    ),
                  ],
                ),
                FinPilotSpacing.gap20,

                // Overall Hero Summary Card
                FinPilotCard(
                  borderColor: fp.primary.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TOTAL SAVINGS ACCUMULATED',
                                  style: FinPilotTypography.caption(fp.textSecondary).copyWith(
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                FinPilotSpacing.gap4,
                                FinancialAmountText(
                                  amount: state.totalSaved,
                                  fontSize: 28,
                                  color: fp.primary,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FinPilotSpacing.s12,
                              vertical: FinPilotSpacing.s4,
                            ),
                            decoration: BoxDecoration(
                              color: fp.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                            ),
                            child: Text(
                              '${state.overallProgress.toStringAsFixed(0)}% of Target',
                              style: FinPilotTypography.caption(fp.primary).copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      FinPilotSpacing.gap16,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                        child: LinearProgressIndicator(
                          value: (state.overallProgress / 100.0).clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: fp.secondaryBackground,
                          valueColor: AlwaysStoppedAnimation<Color>(fp.primary),
                        ),
                      ),
                      FinPilotSpacing.gap12,
                      Wrap(
                        spacing: FinPilotSpacing.s16,
                        runSpacing: FinPilotSpacing.s4,
                        children: [
                          Text(
                            'Total Target: ${CurrencyFormatter.format(state.totalTarget)}',
                            style: FinPilotTypography.caption(fp.textSecondary),
                          ),
                          Text(
                            'Active: ${state.activeGoalsCount} • Completed: ${state.completedGoalsCount}',
                            style: FinPilotTypography.caption(fp.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap20,

                // Filter Chips
                Wrap(
                  spacing: FinPilotSpacing.s8,
                  runSpacing: FinPilotSpacing.s8,
                  children: [
                    _buildFilterChip('All (${state.goals.length})', 0),
                    _buildFilterChip('Active (${state.activeGoalsCount})', 1),
                    _buildFilterChip('Completed (${state.completedGoalsCount})', 2),
                  ],
                ),
                FinPilotSpacing.gap16,

                // Goals List
                if (filteredGoals.isEmpty)
                  FinPilotEmptyState(
                    icon: Icons.savings_outlined,
                    title: state.goals.isEmpty
                        ? 'No savings goals yet'
                        : 'No goals match this filter',
                    message: state.goals.isEmpty
                        ? 'Create a savings goal to track progress towards purchases, emergency funds, or investments.'
                        : 'Try switching the filter above or create a new savings goal.',
                    actionLabel: 'Create Goal',
                    onAction: _openCreateGoal,
                  )
                else
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    children: filteredGoals.map((item) {
                      return SavingsGoalCard(
                        goal: item,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => SavingsGoalDetailScreen(goalId: item.id),
                            ),
                          );
                        },
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => SavingsGoalFormScreen(existingGoal: item),
                            ),
                          );
                        },
                        onAddContribution: () => _showDepositDialog(item.id, item.name),
                      );
                    }).toList(),
                  ),
                FinPilotSpacing.gap40,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final fp = context.fpColors;
    final isSelected = _selectedFilterIndex == index;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilterIndex = index);
      },
      selectedColor: fp.primary.withValues(alpha: 0.16),
      backgroundColor: fp.secondaryBackground,
      labelStyle: FinPilotTypography.caption(
        isSelected ? fp.primary : fp.textPrimary,
      ).copyWith(fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500),
      side: BorderSide(color: isSelected ? fp.primary : fp.border),
      showCheckmark: false,
    );
  }
}
