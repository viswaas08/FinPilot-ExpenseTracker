import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';

/// Tabular-numeral monetary text that never hardcodes colors and respects
/// light/dark theme tokens and system text scaling.
class FinancialAmountText extends StatelessWidget {
  final double amount;
  final String? prefix;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final int maxLines;

  const FinancialAmountText({
    super.key,
    required this.amount,
    this.prefix,
    this.fontSize = 24,
    this.fontWeight = FontWeight.w700,
    this.color,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final formatted = CurrencyFormatter.format(amount);
    final text = prefix != null ? '$prefix$formatted' : formatted;

    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: FinPilotTypography.financialNumber(
        color ?? fp.textPrimary,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}

/// Clean minimalist card surface with semantic 1px border and optional tap feedback.
class FinPilotCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double radius;

  const FinPilotCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.radius = FinPilotSpacing.radiusLg,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final bg = backgroundColor ?? fp.surface;
    final border = borderColor ?? fp.border;

    final content = Container(
      padding: padding ?? FinPilotSpacing.cardPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border, width: 1),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

/// Compact KPI card for Income, Expenses, Savings, or Utilization metrics.
class FinancialMetricCard extends StatelessWidget {
  final String label;
  final double amount;
  final String? customValue;
  final IconData icon;
  final Color? accentColor;
  final String? subtitle;
  final VoidCallback? onTap;

  const FinancialMetricCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    this.customValue,
    this.accentColor,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final accent = accentColor ?? fp.primary;

    return FinPilotCard(
      onTap: onTap,
      padding: FinPilotSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(FinPilotSpacing.s8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              FinPilotSpacing.gap12,
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.label(fp.textSecondary),
                ),
              ),
            ],
          ),
          FinPilotSpacing.gap12,
          if (customValue != null)
            Text(
              customValue!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FinPilotTypography.financialNumber(
                fp.textPrimary,
                fontSize: 22,
              ),
            )
          else
            FinancialAmountText(
              amount: amount,
              fontSize: 22,
              color: fp.textPrimary,
            ),
          if (subtitle != null) ...[
            FinPilotSpacing.gap4,
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FinPilotTypography.caption(fp.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Primary hero balance card displaying Net Balance, Income, and Expense summary.
class BalanceCard extends StatelessWidget {
  final double netBalance;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final VoidCallback? onAddExpense;

  const BalanceCard({
    super.key,
    required this.netBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.savingsRate,
    this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final isPositive = netBalance >= 0;

    return FinPilotCard(
      backgroundColor: fp.surface,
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
                      'TOTAL NET BALANCE',
                      style: FinPilotTypography.caption(fp.textSecondary).copyWith(
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    FinPilotSpacing.gap8,
                    FinancialAmountText(
                      amount: netBalance,
                      fontSize: 32,
                      color: isPositive ? fp.textPrimary : fp.error,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s12,
                  vertical: FinPilotSpacing.s8,
                ),
                decoration: BoxDecoration(
                  color: (isPositive ? fp.success : fp.error).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 16,
                      color: isPositive ? fp.success : fp.error,
                    ),
                    FinPilotSpacing.gap4,
                    Text(
                      '${savingsRate.toStringAsFixed(1)}% saved',
                      style: FinPilotTypography.label(
                        isPositive ? fp.success : fp.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          FinPilotSpacing.gap20,
          Divider(color: fp.border, height: 1),
          FinPilotSpacing.gap16,
          Wrap(
            spacing: FinPilotSpacing.s24,
            runSpacing: FinPilotSpacing.s12,
            children: [
              _MiniFlowStat(
                label: 'Total Income',
                amount: totalIncome,
                icon: Icons.arrow_downward_rounded,
                color: fp.income,
              ),
              _MiniFlowStat(
                label: 'Total Expenses',
                amount: totalExpense,
                icon: Icons.arrow_upward_rounded,
                color: fp.expense,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniFlowStat extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  const _MiniFlowStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(FinPilotSpacing.s8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        FinPilotSpacing.gap8,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: FinPilotTypography.caption(fp.textSecondary)),
            FinancialAmountText(amount: amount, fontSize: 16, color: fp.textPrimary),
          ],
        ),
      ],
    );
  }
}

/// Container card for charts and analytics visualizations.
class AnalyticsChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget chart;
  final Widget? trailing;

  const AnalyticsChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.chart,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return FinPilotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: FinPilotTypography.title(fp.textPrimary)),
                    if (subtitle != null) ...[
                      FinPilotSpacing.gap4,
                      Text(subtitle!, style: FinPilotTypography.caption(fp.textSecondary)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          FinPilotSpacing.gap16,
          chart,
        ],
      ),
    );
  }
}
