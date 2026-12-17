import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/savings_goals/presentation/controllers/savings_goal_controller.dart';
import 'package:expense_tracker/features/savings_goals/presentation/screens/savings_goal_form_screen.dart';

class SavingsGoalDetailScreen extends ConsumerStatefulWidget {
  final String goalId;

  const SavingsGoalDetailScreen({super.key, required this.goalId});

  @override
  ConsumerState<SavingsGoalDetailScreen> createState() => _SavingsGoalDetailScreenState();
}

class _SavingsGoalDetailScreenState extends ConsumerState<SavingsGoalDetailScreen> {
  void _showDepositDialog(String goalName) {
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
                  Text('Goal: $goalName', style: FinPilotTypography.label(fp.primary)),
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
                                  goalId: widget.goalId,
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

  Future<void> _confirmDelete() async {
    final confirmed = await FinPilotDialog.show(
      context,
      title: 'Delete Goal?',
      message: 'Are you sure you want to delete this savings goal? This action cannot be undone.',
      confirmLabel: 'Delete Goal',
      cancelLabel: 'Cancel',
      isDanger: true,
    );

    if (confirmed == true && mounted) {
      await ref.read(savingsGoalControllerProvider.notifier).deleteGoal(widget.goalId);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final state = ref.watch(savingsGoalControllerProvider);
    final goalIndex = state.goals.indexWhere((g) => g.id == widget.goalId);

    if (goalIndex == -1) {
      return Scaffold(
        backgroundColor: fp.background,
        appBar: FinPilotAppBar(
          title: 'Savings Goal',
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: FinPilotEmptyState(
              icon: Icons.savings_outlined,
              title: 'Goal not found',
              message: 'This savings goal may have been deleted.',
            ),
          ),
        ),
      );
    }

    final goal = state.goals[goalIndex];
    final pct = goal.percentageSaved;
    final accent = goal.isCompleted ? fp.success : goal.color;

    return Scaffold(
      backgroundColor: fp.background,
      appBar: FinPilotAppBar(
        title: goal.name,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Goal',
            icon: Icon(Icons.edit_outlined, color: fp.primary),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SavingsGoalFormScreen(existingGoal: goal),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete Goal',
            icon: Icon(Icons.delete_outline_rounded, color: fp.error),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveContainer(
            maxWidth: 820,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Progress Card
                FinPilotCard(
                  borderColor: accent.withValues(alpha: 0.4),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(FinPilotSpacing.s16),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(goal.icon, color: accent, size: 32),
                      ),
                      FinPilotSpacing.gap12,
                      FinancialAmountText(
                        amount: goal.savedAmount,
                        fontSize: 32,
                        color: accent,
                      ),
                      FinPilotSpacing.gap4,
                      Text(
                        'Target: ${CurrencyFormatter.format(goal.targetAmount)}',
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                      FinPilotSpacing.gap20,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                        child: LinearProgressIndicator(
                          value: (pct / 100.0).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: fp.secondaryBackground,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                      FinPilotSpacing.gap20,
                      Wrap(
                        spacing: FinPilotSpacing.s24,
                        runSpacing: FinPilotSpacing.s12,
                        alignment: WrapAlignment.spaceAround,
                        children: [
                          _MetricTile(
                            label: 'Completed',
                            value: '${pct.toStringAsFixed(1)}%',
                            color: accent,
                          ),
                          _MetricTile(
                            label: 'Remaining',
                            value: CurrencyFormatter.format(goal.remainingAmount),
                            color: fp.textPrimary,
                          ),
                          _MetricTile(
                            label: 'Days Left',
                            value: '${goal.daysLeft} days',
                            color: fp.textPrimary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap16,

                // Pace & Status Card
                FinPilotCard(
                  padding: FinPilotSpacing.compactCardPadding,
                  child: Row(
                    children: [
                      Icon(
                        goal.isOnTrack ? Icons.trending_up_rounded : Icons.info_outline_rounded,
                        color: goal.isOnTrack ? fp.success : fp.warning,
                        size: 24,
                      ),
                      FinPilotSpacing.gap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              goal.isCompleted
                                  ? 'Goal Completed!'
                                  : (goal.isOnTrack ? 'On Track to Reach Goal' : 'Needs Action'),
                              style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
                            ),
                            FinPilotSpacing.gap4,
                            Text(
                              goal.dailySavingsNeeded > 0
                                  ? 'Save ${CurrencyFormatter.format(goal.dailySavingsNeeded)}/day to reach target by ${DateFormatter.formatShort(goal.targetDate)}'
                                  : 'You have reached your savings target.',
                              style: FinPilotTypography.caption(fp.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap24,

                // Deposit History Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Deposit History (${goal.contributions.length})',
                      style: FinPilotTypography.heading3(fp.textPrimary),
                    ),
                    FinPilotButton(
                      label: 'Add Deposit',
                      icon: Icons.add_rounded,
                      onPressed: () => _showDepositDialog(goal.name),
                    ),
                  ],
                ),
                FinPilotSpacing.gap12,

                if (goal.contributions.isEmpty)
                  FinPilotEmptyState(
                    icon: Icons.history_rounded,
                    title: 'No deposits recorded yet',
                    message: 'Tap "Add Deposit" above to log your first contribution.',
                    actionLabel: 'Add Deposit',
                    onAction: () => _showDepositDialog(goal.name),
                  )
                else
                  Column(
                    children: [
                      for (int i = 0; i < goal.contributions.length; i++) ...[
                        FinPilotCard(
                          padding: FinPilotSpacing.compactCardPadding,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(FinPilotSpacing.s8),
                                decoration: BoxDecoration(
                                  color: fp.income.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.arrow_downward_rounded, color: fp.income, size: 18),
                              ),
                              FinPilotSpacing.gap12,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FinancialAmountText(
                                      amount: goal.contributions[i].amount,
                                      prefix: '+',
                                      fontSize: 16,
                                      color: fp.income,
                                    ),
                                    if (goal.contributions[i].note != null &&
                                        goal.contributions[i].note!.isNotEmpty) ...[
                                      FinPilotSpacing.gap4,
                                      Text(
                                        goal.contributions[i].note!,
                                        style: FinPilotTypography.caption(fp.textSecondary),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                DateFormatter.formatShort(goal.contributions[i].date),
                                style: FinPilotTypography.caption(fp.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (i < goal.contributions.length - 1) FinPilotSpacing.gap8,
                      ],
                    ],
                  ),
                FinPilotSpacing.gap40,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Column(
      children: [
        Text(
          value,
          style: FinPilotTypography.financialNumber(color, fontSize: 18),
        ),
        FinPilotSpacing.gap4,
        Text(label, style: FinPilotTypography.caption(fp.textSecondary)),
      ],
    );
  }
}
