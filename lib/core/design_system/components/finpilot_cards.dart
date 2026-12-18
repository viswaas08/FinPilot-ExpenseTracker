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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? fp.surface;
    final border = borderColor ?? (isDark ? fp.border : Colors.transparent);

    final content = Container(
      padding: padding ?? FinPilotSpacing.cardPadding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border, width: 1),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF3629B7).withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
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

/// Represents a single account slide in [BalanceCard].
class WalletAccountSlide {
  final String accountName;
  final String accountType;
  final double balance;
  final double totalIncome;
  final double totalExpense;

  const WalletAccountSlide({
    required this.accountName,
    required this.accountType,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
  });
}

/// Primary hero balance card displaying swipeable Net Balance, Linked Account
/// balances with owner username, Income, and Expense summary.
class BalanceCard extends StatefulWidget {
  final double netBalance;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final String ownerName;
  final List<WalletAccountSlide> accounts;
  final VoidCallback? onAddExpense;

  const BalanceCard({
    super.key,
    required this.netBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.savingsRate,
    this.ownerName = 'FinPilot User',
    this.accounts = const [],
    this.onAddExpense,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<WalletAccountSlide> get _slides {
    final allSlide = WalletAccountSlide(
      accountName: 'All Linked Accounts',
      accountType: 'Portfolio',
      balance: widget.netBalance,
      totalIncome: widget.totalIncome,
      totalExpense: widget.totalExpense,
    );
    if (widget.accounts.isNotEmpty) {
      return [allSlide, ...widget.accounts];
    }
    return [
      allSlide,
      const WalletAccountSlide(
        accountName: 'Primary Bank',
        accountType: 'Bank Account',
        balance: 0,
        totalIncome: 0,
        totalExpense: 0,
      ),
      const WalletAccountSlide(
        accountName: 'Digital Wallet',
        accountType: 'E-Wallet',
        balance: 0,
        totalIncome: 0,
        totalExpense: 0,
      ),
      const WalletAccountSlide(
        accountName: 'Physical Cash',
        accountType: 'Cash',
        balance: 0,
        totalIncome: 0,
        totalExpense: 0,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final slides = _slides;
    final safeIndex = _currentIndex.clamp(0, slides.length - 1);
    final activeSlide = slides[safeIndex];
    final isPositive = activeSlide.balance >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // CaBank 3D Layered Swipeable Virtual Card
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 24,
              right: 24,
              bottom: -10,
              child: Container(
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF5655D2),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: -5,
              child: Container(
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4267),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            Container(
              height: 204,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1C1566),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1C1566).withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    top: -30,
                    bottom: -30,
                    width: 170,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0D6EFD),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.elliptical(140, 220),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -24,
                    top: -36,
                    child: Container(
                      width: 132,
                      height: 132,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3CA3FA),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  PageView.builder(
                    controller: _pageController,
                    itemCount: slides.length,
                    onPageChanged: (idx) => setState(() => _currentIndex = idx),
                    itemBuilder: (context, index) {
                      final slide = slides[index];
                      final slidePositive = slide.balance >= 0;
                      return Padding(
                        padding: const EdgeInsets.all(FinPilotSpacing.s20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.ownerName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FinPilotTypography.heading3(Colors.white).copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${slide.accountName} • ${slide.accountType}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FinPilotTypography.caption(
                                          Colors.white.withValues(alpha: 0.85),
                                        ),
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
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                                  ),
                                  child: Text(
                                    index == 0
                                        ? '${widget.savingsRate.toStringAsFixed(1)}% saved'
                                        : '$index/${slides.length - 1}',
                                    style: FinPilotTypography.caption(Colors.white).copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '4756  ••••  ••••  9018',
                                  style: FinPilotTypography.body(
                                    Colors.white.withValues(alpha: 0.9),
                                  ).copyWith(letterSpacing: 1.4, fontSize: 13),
                                ),
                                FinPilotSpacing.gap4,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: FinancialAmountText(
                                        amount: slide.balance,
                                        fontSize: 28,
                                        color: slidePositive
                                            ? Colors.white
                                            : const Color(0xFFFFB4C2),
                                      ),
                                    ),
                                    Text(
                                      'FINPAY',
                                      style: FinPilotTypography.heading3(Colors.white).copyWith(
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        if (slides.length > 1) ...[
          FinPilotSpacing.gap16,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Previous account',
                icon: Icon(Icons.chevron_left_rounded, color: fp.textSecondary, size: 20),
                onPressed: safeIndex > 0
                    ? () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                        )
                    : null,
              ),
              for (int i = 0; i < slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == safeIndex ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == safeIndex ? fp.primary : fp.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Next account',
                icon: Icon(Icons.chevron_right_rounded, color: fp.textSecondary, size: 20),
                onPressed: safeIndex < slides.length - 1
                    ? () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                        )
                    : null,
              ),
            ],
          ),
        ] else
          FinPilotSpacing.gap20,
        // Compact Income / Expense summary row for active account slide
        FinPilotCard(
          padding: FinPilotSpacing.compactCardPadding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _MiniFlowStat(
                  label: safeIndex == 0 ? 'Total Income' : '${activeSlide.accountName} In',
                  amount: activeSlide.totalIncome,
                  icon: Icons.arrow_downward_rounded,
                  color: fp.income,
                ),
              ),
              FinPilotSpacing.gap12,
              Expanded(
                child: _MiniFlowStat(
                  label: safeIndex == 0 ? 'Total Expenses' : '${activeSlide.accountName} Out',
                  amount: activeSlide.totalExpense,
                  icon: Icons.arrow_upward_rounded,
                  color: isPositive ? fp.expense : fp.error,
                ),
              ),
            ],
          ),
        ),
      ],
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
