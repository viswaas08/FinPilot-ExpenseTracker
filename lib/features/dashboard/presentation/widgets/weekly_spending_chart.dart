import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';

class WeeklySpendingChart extends ConsumerStatefulWidget {
  const WeeklySpendingChart({super.key});

  @override
  ConsumerState<WeeklySpendingChart> createState() => _WeeklySpendingChartState();
}

class _WeeklySpendingChartState extends ConsumerState<WeeklySpendingChart> {
  int _touchedDayIndex = 6;

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final expenseState = ref.watch(expenseControllerProvider);
    final now = DateTime.now();

    final List<double> dailyExpense = List.filled(7, 0.0);
    final List<double> dailyIncome = List.filled(7, 0.0);
    final List<String> dayLabels = List.filled(7, '');

    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: 6 - i));
      dayLabels[i] = _getDayLabel(date.weekday);

      double expSum = 0.0;
      double incSum = 0.0;
      for (final e in expenseState.expenses) {
        if (e.date.year == date.year &&
            e.date.month == date.month &&
            e.date.day == date.day) {
          if (e.isIncome) {
            incSum += e.amount;
          } else {
            expSum += e.amount;
          }
        }
      }
      dailyExpense[i] = expSum;
      dailyIncome[i] = incSum;
    }

    final totalWeeklySpent = dailyExpense.fold(0.0, (sum, val) => sum + val);
    final maxExpense = dailyExpense.fold(0.0, (m, v) => v > m ? v : m);
    final maxIncome = dailyIncome.fold(0.0, (m, v) => v > m ? v : m);
    final maxY = (maxIncome > maxExpense ? maxIncome : maxExpense);
    final bound = maxY > 0 ? maxY * 1.25 : 100.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidget = BarChart(
          BarChartData(
            minY: -bound,
            maxY: bound,
            alignment: BarChartAlignment.spaceAround,
            barTouchData: BarTouchData(
              enabled: true,
              touchCallback: (event, response) {
                if (response?.spot != null) {
                  setState(() => _touchedDayIndex = response!.spot!.touchedBarGroupIndex);
                }
              },
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => fp.elevatedSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final inc = dailyIncome[group.x];
                  final exp = dailyExpense[group.x];
                  return BarTooltipItem(
                    '${dayLabels[group.x]}\n+${CurrencyFormatter.format(inc)}\n-${CurrencyFormatter.format(exp)}',
                    FinPilotTypography.caption(fp.textPrimary).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: bound / 2,
              getDrawingHorizontalLine: (value) => FlLine(
                color: value == 0 ? fp.border : fp.border.withValues(alpha: 0.45),
                strokeWidth: value == 0 ? 1.2 : 1,
                dashArray: value == 0 ? null : [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= 7) return const SizedBox.shrink();
                    final isActive = idx == _touchedDayIndex;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        dayLabels[idx],
                        style: FinPilotTypography.caption(
                          isActive ? fp.primary : fp.textMuted,
                        ).copyWith(
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: List.generate(7, (i) {
              final inc = dailyIncome[i];
              final exp = dailyExpense[i];
              return BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    fromY: -exp,
                    toY: inc,
                    width: 8,
                    borderRadius: BorderRadius.circular(999),
                    rodStackItems: [
                      if (exp > 0) BarChartRodStackItem(-exp, 0, fp.expense),
                      if (inc > 0) BarChartRodStackItem(0, inc, fp.income),
                      if (exp == 0 && inc == 0)
                        BarChartRodStackItem(
                          -bound * 0.04,
                          bound * 0.04,
                          fp.border.withValues(alpha: 0.6),
                        ),
                    ],
                  ),
                ],
              );
            }),
          ),
        );

        return Column(
          mainAxisSize: constraints.hasBoundedHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '7-Day Cash Flow (${CurrencyFormatter.format(totalWeeklySpent)} spent)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinPilotTypography.caption(fp.textSecondary),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(color: fp.income, label: 'In'),
                    FinPilotSpacing.gap12,
                    _LegendDot(color: fp.expense, label: 'Out'),
                  ],
                ),
              ],
            ),
            FinPilotSpacing.gap12,
            if (constraints.hasBoundedHeight)
              Expanded(child: chartWidget)
            else
              SizedBox(height: 190, child: chartWidget),
          ],
        );
      },
    );
  }

  String _getDayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: FinPilotTypography.caption(context.fpColors.textSecondary)),
      ],
    );
  }
}
