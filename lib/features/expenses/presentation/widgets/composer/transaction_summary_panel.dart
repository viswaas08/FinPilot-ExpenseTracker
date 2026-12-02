import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';

class TransactionSummaryPanel extends StatelessWidget {
  final bool isIncome;
  final double amount;
  final String description;
  final CategoryEntity category;
  final String accountType;
  final String accountSubType;
  final DateTime date;
  final List<String> tags;
  final bool isSaving;
  final bool isEditing;
  final VoidCallback onSave;

  const TransactionSummaryPanel({
    super.key,
    required this.isIncome,
    required this.amount,
    required this.description,
    required this.category,
    required this.accountType,
    required this.accountSubType,
    required this.date,
    this.tags = const [],
    required this.isSaving,
    required this.isEditing,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final accent = isIncome ? fp.income : fp.expense;
    final accountLabel = accountType == 'Cash' ? 'Cash' : '$accountType • $accountSubType';

    return Container(
      padding: FinPilotSpacing.cardPadding,
      decoration: BoxDecoration(
        color: fp.secondaryBackground,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusLg),
        border: Border.all(color: fp.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transaction Summary',
                  style: FinPilotTypography.title(fp.textPrimary),
                ),
              ),
              const SyncStatusIndicator(compact: false),
            ],
          ),
          FinPilotSpacing.gap16,
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: FinPilotSpacing.s16,
              vertical: FinPilotSpacing.s16,
            ),
            decoration: BoxDecoration(
              color: fp.surface,
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
              border: Border.all(color: fp.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isIncome ? 'INCOMING CREDIT' : 'OUTGOING DEBIT',
                  style: FinPilotTypography.caption(accent).copyWith(
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                FinPilotSpacing.gap8,
                FinancialAmountText(
                  amount: amount,
                  prefix: isIncome ? '+' : '-',
                  fontSize: 28,
                  color: accent,
                ),
              ],
            ),
          ),
          FinPilotSpacing.gap20,
          _SummaryRow(
            label: 'Description',
            value: description.trim().isEmpty ? 'Not entered yet' : description.trim(),
            muted: description.trim().isEmpty,
          ),
          FinPilotSpacing.gap12,
          _SummaryRow(
            label: 'Category',
            value: category.name,
            leadingIcon: category.icon,
            leadingColor: category.color,
          ),
          FinPilotSpacing.gap12,
          _SummaryRow(
            label: 'Account',
            value: accountLabel,
          ),
          FinPilotSpacing.gap12,
          _SummaryRow(
            label: 'Date',
            value: DateFormatter.formatFull(date),
          ),
          if (tags.isNotEmpty) ...[
            FinPilotSpacing.gap12,
            _SummaryRow(
              label: 'Tags',
              value: tags.map((t) => '#$t').join(' '),
            ),
          ],
          FinPilotSpacing.gap24,
          FinPilotButton(
            label: isEditing ? 'Update Transaction' : 'Save Transaction',
            icon: Icons.check_rounded,
            expand: true,
            isLoading: isSaving,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool muted;
  final IconData? leadingIcon;
  final Color? leadingColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.muted = false,
    this.leadingIcon,
    this.leadingColor,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: FinPilotTypography.caption(fp.textSecondary)),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 15, color: leadingColor ?? fp.primary),
                FinPilotSpacing.gap4,
              ],
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.bodySmall(
                    muted ? fp.textMuted : fp.textPrimary,
                  ).copyWith(
                    fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
