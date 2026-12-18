import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';
import 'package:expense_tracker/core/design_system/components/finpilot_cards.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';

class ExpenseTransactionTile extends StatelessWidget {
  final String title;
  final String categoryName;
  final DateTime date;
  final double amount;
  final IconData icon;
  final Color? categoryColor;
  final VoidCallback? onTap;

  const ExpenseTransactionTile({
    super.key,
    required this.title,
    required this.categoryName,
    required this.date,
    required this.amount,
    this.icon = Icons.receipt_long_rounded,
    this.categoryColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final badgeColor = categoryColor ?? fp.expense;

    return _TransactionTileBase(
      title: title,
      subtitle: '$categoryName • ${DateFormatter.formatShort(date)}',
      amount: amount,
      prefix: '-',
      amountColor: fp.expense,
      icon: icon,
      badgeColor: badgeColor,
      onTap: onTap,
    );
  }
}

class IncomeTransactionTile extends StatelessWidget {
  final String title;
  final String sourceName;
  final DateTime date;
  final double amount;
  final IconData icon;
  final VoidCallback? onTap;

  const IncomeTransactionTile({
    super.key,
    required this.title,
    required this.sourceName,
    required this.date,
    required this.amount,
    this.icon = Icons.account_balance_wallet_rounded,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return _TransactionTileBase(
      title: title,
      subtitle: '$sourceName • ${DateFormatter.formatShort(date)}',
      amount: amount,
      prefix: '+',
      amountColor: fp.income,
      icon: icon,
      badgeColor: fp.income,
      onTap: onTap,
    );
  }
}

class _TransactionTileBase extends StatelessWidget {
  final String title;
  final String subtitle;
  final double amount;
  final String prefix;
  final Color amountColor;
  final IconData icon;
  final Color badgeColor;
  final VoidCallback? onTap;

  const _TransactionTileBase({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.prefix,
    required this.amountColor,
    required this.icon,
    required this.badgeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return FinPilotCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: FinPilotSpacing.s16,
        vertical: FinPilotSpacing.s12,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
            ),
            child: Icon(icon, size: 20, color: badgeColor),
          ),
          FinPilotSpacing.gap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
                ),
                FinPilotSpacing.gap4,
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.caption(fp.textSecondary),
                ),
              ],
            ),
          ),
          FinPilotSpacing.gap12,
          FinancialAmountText(
            amount: amount,
            prefix: prefix,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: amountColor,
          ),
          if (onTap != null) ...[
            FinPilotSpacing.gap4,
            Icon(Icons.chevron_right_rounded, size: 18, color: fp.textMuted),
          ],
        ],
      ),
    );
  }
}

class BudgetProgressCard extends StatelessWidget {
  final String categoryName;
  final double spent;
  final double limit;
  final IconData icon;
  final VoidCallback? onTap;

  const BudgetProgressCard({
    super.key,
    required this.categoryName,
    required this.spent,
    required this.limit,
    this.icon = Icons.pie_chart_rounded,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final isOver = limit > 0 && spent > limit;
    final isNear = limit > 0 && ratio >= 0.8 && !isOver;
    final barColor = isOver ? fp.error : (isNear ? fp.warning : fp.primary);
    final statusText = isOver
        ? 'Over budget'
        : (isNear ? 'Near limit' : 'On track');

    return FinPilotCard(
      onTap: onTap,
      padding: FinPilotSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: barColor),
              FinPilotSpacing.gap8,
              Expanded(
                child: Text(
                  categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
                ),
              ),
              Text(
                statusText,
                style: FinPilotTypography.caption(barColor).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          FinPilotSpacing.gap12,
          ClipRRect(
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: fp.secondaryBackground,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          FinPilotSpacing.gap8,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${CurrencyFormatter.format(spent)} spent',
                style: FinPilotTypography.caption(fp.textSecondary),
              ),
              Text(
                'Limit ${CurrencyFormatter.format(limit)}',
                style: FinPilotTypography.caption(fp.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SavingsGoalCard extends StatelessWidget {
  final String title;
  final double savedAmount;
  final double targetAmount;
  final DateTime? targetDate;
  final VoidCallback? onTap;

  const SavingsGoalCard({
    super.key,
    required this.title,
    required this.savedAmount,
    required this.targetAmount,
    this.targetDate,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final progress = targetAmount > 0 ? (savedAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
    final percent = (progress * 100).toStringAsFixed(0);
    final remaining = (targetAmount - savedAmount).clamp(0.0, double.infinity);

    return FinPilotCard(
      onTap: onTap,
      padding: FinPilotSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s8,
                  vertical: FinPilotSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: fp.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                ),
                child: Text(
                  '$percent%',
                  style: FinPilotTypography.caption(fp.primary).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          FinPilotSpacing.gap12,
          ClipRRect(
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: fp.secondaryBackground,
              valueColor: AlwaysStoppedAnimation<Color>(fp.primary),
            ),
          ),
          FinPilotSpacing.gap8,
          Wrap(
            spacing: FinPilotSpacing.s12,
            runSpacing: FinPilotSpacing.s4,
            children: [
              Text(
                '${CurrencyFormatter.format(savedAmount)} / ${CurrencyFormatter.format(targetAmount)}',
                style: FinPilotTypography.caption(fp.textSecondary),
              ),
              Text(
                '${CurrencyFormatter.format(remaining)} left',
                style: FinPilotTypography.caption(fp.textMuted),
              ),
              if (targetDate != null)
                Text(
                  'Due ${DateFormatter.formatShort(targetDate!)}',
                  style: FinPilotTypography.caption(fp.textMuted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
