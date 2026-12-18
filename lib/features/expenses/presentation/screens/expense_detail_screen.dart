import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';

class ExpenseDetailScreen extends ConsumerStatefulWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  ConsumerState<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends ConsumerState<ExpenseDetailScreen> {
  bool _isDeleting = false;

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  Future<void> _confirmDelete(ExpenseEntity expense) async {
    final confirmed = await FinPilotDialog.show(
      context,
      title: 'Delete Transaction',
      message: 'Are you sure you want to delete "${expense.title}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      isDanger: true,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final success = await ref.read(expenseControllerProvider.notifier).deleteExpense(expense.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted.')),
      );
      _navigateBack();
    } else {
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to delete transaction. Please try again.'),
          backgroundColor: context.fpColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final state = ref.watch(expenseControllerProvider);

    ExpenseEntity? expense;
    for (final item in state.expenses) {
      if (item.id == widget.expenseId) {
        expense = item;
        break;
      }
    }

    if (_isDeleting) {
      return Scaffold(
        backgroundColor: fp.background,
        appBar: FinPilotAppBar(
          title: 'Transaction Detail',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _navigateBack,
          ),
        ),
        body: const Center(child: FinPilotLoadingState(itemCount: 2)),
      );
    }

    if (expense == null) {
      return Scaffold(
        backgroundColor: fp.background,
        appBar: FinPilotAppBar(
          title: 'Transaction Detail',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _navigateBack,
          ),
        ),
        body: Center(
          child: Padding(
            padding: FinPilotSpacing.cardPadding,
            child: state.isLoading
                ? const FinPilotLoadingState(itemCount: 2)
                : FinPilotEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Transaction not found',
                    message: 'This transaction may have been deleted or is no longer available.',
                    actionLabel: 'Back',
                    onAction: _navigateBack,
                  ),
          ),
        ),
      );
    }

    final currentExpense = expense;
    final semanticColor = currentExpense.isIncome ? fp.income : fp.expense;
    final accountLabel = [
      if (currentExpense.accountType.isNotEmpty) currentExpense.accountType,
      if (currentExpense.accountSubType.isNotEmpty) currentExpense.accountSubType,
    ].join(' • ');

    return Scaffold(
      backgroundColor: fp.background,
      appBar: FinPilotAppBar(
        title: currentExpense.isIncome ? 'Income Detail' : 'Expense Detail',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: _navigateBack,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Transaction',
            onPressed: () => context.push('/edit-expense', extra: currentExpense),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: fp.error),
            tooltip: 'Delete Transaction',
            onPressed: () => _confirmDelete(currentExpense),
          ),
          FinPilotSpacing.gap8,
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 720,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Summary Card
                  FinPilotCard(
                    padding: const EdgeInsets.all(FinPilotSpacing.s24),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: currentExpense.category.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusLg),
                          ),
                          child: Icon(
                            currentExpense.category.icon,
                            color: currentExpense.category.color,
                            size: 30,
                          ),
                        ),
                        FinPilotSpacing.gap16,
                        Text(
                          currentExpense.title,
                          style: FinPilotTypography.heading2(fp.textPrimary),
                          textAlign: TextAlign.center,
                        ),
                        FinPilotSpacing.gap8,
                        FinancialAmountText(
                          amount: currentExpense.amount,
                          prefix: currentExpense.isIncome ? '+' : '-',
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: semanticColor,
                        ),
                        FinPilotSpacing.gap12,
                        Wrap(
                          spacing: FinPilotSpacing.s8,
                          runSpacing: FinPilotSpacing.s8,
                          alignment: WrapAlignment.center,
                          children: [
                            _BadgeChip(
                              icon: currentExpense.category.icon,
                              label: currentExpense.category.name,
                              color: currentExpense.category.color,
                            ),
                            _BadgeChip(
                              icon: currentExpense.isIncome
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              label: currentExpense.isIncome ? 'Income' : 'Expense',
                              color: semanticColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FinPilotSpacing.gap16,

                  // Metadata Card
                  FinPilotCard(
                    padding: FinPilotSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transaction Details',
                          style: FinPilotTypography.title(fp.textPrimary),
                        ),
                        FinPilotSpacing.gap16,
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          title: 'Date & Time',
                          value: DateFormatter.formatFull(currentExpense.date),
                        ),
                        Divider(height: 24, color: fp.border),
                        _DetailRow(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Account & Payment Method',
                          value: accountLabel.isNotEmpty
                              ? accountLabel
                              : (currentExpense.paymentMethod.isNotEmpty
                                  ? currentExpense.paymentMethod
                                  : 'Not specified'),
                        ),
                        if (currentExpense.payerOrVendor != null &&
                            currentExpense.payerOrVendor!.isNotEmpty) ...[
                          Divider(height: 24, color: fp.border),
                          _DetailRow(
                            icon: Icons.storefront_outlined,
                            title: currentExpense.isIncome ? 'Payer / Client' : 'Merchant / Vendor',
                            value: currentExpense.payerOrVendor!,
                          ),
                        ],
                        if (currentExpense.tags.isNotEmpty) ...[
                          Divider(height: 24, color: fp.border),
                          _DetailRow(
                            icon: Icons.label_outline_rounded,
                            title: 'Tags',
                            value: currentExpense.tags.join(', '),
                          ),
                        ],
                        if (currentExpense.note != null && currentExpense.note!.isNotEmpty) ...[
                          Divider(height: 24, color: fp.border),
                          _DetailRow(
                            icon: Icons.notes_rounded,
                            title: 'Notes',
                            value: currentExpense.note!,
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (currentExpense.receiptUrl != null &&
                      currentExpense.receiptUrl!.isNotEmpty) ...[
                    FinPilotSpacing.gap16,
                    FinPilotCard(
                      padding: FinPilotSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.receipt_outlined, color: fp.primary, size: 20),
                              FinPilotSpacing.gap8,
                              Text(
                                'Receipt Attachment',
                                style: FinPilotTypography.title(fp.textPrimary),
                              ),
                            ],
                          ),
                          FinPilotSpacing.gap12,
                          ClipRRect(
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                            child: Image.network(
                              currentExpense.receiptUrl!,
                              width: double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 120,
                                  color: fp.secondaryBackground,
                                  child: Center(
                                    child: Text(
                                      'Receipt image preview unavailable',
                                      style: FinPilotTypography.bodySmall(fp.textSecondary),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  FinPilotSpacing.gap24,

                  // Primary Actions
                  Row(
                    children: [
                      Expanded(
                        child: FinPilotButton(
                          label: 'Edit',
                          icon: Icons.edit_outlined,
                          onPressed: () => context.push('/edit-expense', extra: currentExpense),
                        ),
                      ),
                      FinPilotSpacing.gap12,
                      Expanded(
                        child: FinPilotButton(
                          label: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          variant: FinPilotButtonVariant.danger,
                          onPressed: () => _confirmDelete(currentExpense),
                        ),
                      ),
                    ],
                  ),
                  FinPilotSpacing.gap32,
                ],
              ),
            ),
          ),
        ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _BadgeChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FinPilotSpacing.s12,
        vertical: FinPilotSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          FinPilotSpacing.gap4,
          Text(
            label,
            style: FinPilotTypography.caption(color).copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: fp.textSecondary),
        ),
        FinPilotSpacing.gap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: FinPilotTypography.caption(fp.textSecondary),
              ),
              FinPilotSpacing.gap4,
              Text(
                value,
                style: FinPilotTypography.body(fp.textPrimary).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
