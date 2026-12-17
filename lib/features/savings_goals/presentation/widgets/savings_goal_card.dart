import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/features/savings_goals/domain/entities/savings_goal_entity.dart';

class SavingsGoalCard extends StatelessWidget {
  final SavingsGoalEntity goal;
  final VoidCallback onTap;
  final VoidCallback onAddContribution;
  final VoidCallback? onEdit;

  const SavingsGoalCard({
    super.key,
    required this.goal,
    required this.onTap,
    required this.onAddContribution,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final pct = goal.percentageSaved;
    final accent = goal.isCompleted ? fp.success : goal.color;

    return FinPilotCard(
      onTap: onTap,
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(FinPilotSpacing.s12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                ),
                child: Icon(goal.icon, color: accent, size: 22),
              ),
              FinPilotSpacing.gap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: FinPilotTypography.title(fp.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    FinPilotSpacing.gap4,
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 12, color: fp.textSecondary),
                        FinPilotSpacing.gap4,
                        Text(
                          'Target: ${goal.targetDate.day}/${goal.targetDate.month}/${goal.targetDate.year}',
                          style: FinPilotTypography.caption(fp.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Edit Goal',
                  icon: Icon(Icons.edit_outlined, size: 18, color: fp.textSecondary),
                  onPressed: onEdit,
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s8,
                  vertical: FinPilotSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                ),
                child: Text(
                  goal.isCompleted ? 'Completed' : '${pct.toStringAsFixed(0)}%',
                  style: FinPilotTypography.caption(accent).copyWith(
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
              value: (pct / 100.0).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: fp.secondaryBackground,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          FinPilotSpacing.gap12,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved', style: FinPilotTypography.caption(fp.textSecondary)),
                  FinPilotSpacing.gap4,
                  FinancialAmountText(
                    amount: goal.savedAmount,
                    fontSize: 16,
                    color: accent,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Target', style: FinPilotTypography.caption(fp.textSecondary)),
                  FinPilotSpacing.gap4,
                  FinancialAmountText(
                    amount: goal.targetAmount,
                    fontSize: 16,
                    color: fp.textPrimary,
                  ),
                ],
              ),
            ],
          ),
          FinPilotSpacing.gap12,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: FinPilotSpacing.s8,
            runSpacing: FinPilotSpacing.s8,
            children: [
              Text(
                goal.isCompleted
                    ? 'Goal reached!'
                    : '${goal.daysLeft} days left'
                        '${goal.dailySavingsNeeded > 0 ? ' • ${CurrencyFormatter.format(goal.dailySavingsNeeded)}/day' : ''}',
                style: FinPilotTypography.caption(fp.textSecondary),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: onTap,
                    child: const Text('Track'),
                  ),
                  FinPilotSpacing.gap4,
                  FinPilotButton(
                    label: 'Deposit',
                    icon: Icons.add_rounded,
                    onPressed: onAddContribution,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
