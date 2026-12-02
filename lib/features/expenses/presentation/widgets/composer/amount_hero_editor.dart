import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';

class AmountHeroEditor extends StatelessWidget {
  final TextEditingController controller;
  final bool isIncome;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  const AmountHeroEditor({
    super.key,
    required this.controller,
    required this.isIncome,
    this.errorText,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final accent = isIncome ? fp.income : fp.expense;
    const symbol = CurrencyFormatter.defaultSymbol;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FinPilotSpacing.s16,
        vertical: FinPilotSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: fp.secondaryBackground,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
        border: Border(
          bottom: BorderSide(
            color: errorText != null ? fp.error : accent.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isIncome ? 'INCOME AMOUNT' : 'EXPENSE AMOUNT',
                style: FinPilotTypography.caption(fp.textSecondary).copyWith(
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                ),
                child: Text(
                  'INR',
                  style: FinPilotTypography.caption(accent).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          FinPilotSpacing.gap8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                symbol,
                style: FinPilotTypography.financialNumber(
                  accent,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              FinPilotSpacing.gap8,
              Expanded(
                child: TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: FinPilotTypography.financialNumber(
                    fp.textPrimary,
                    fontSize: context.isCompactMobile ? 30 : 36,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: FinPilotTypography.financialNumber(
                      fp.textMuted,
                      fontSize: context.isCompactMobile ? 30 : 36,
                      fontWeight: FontWeight.w600,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          if (errorText != null) ...[
            FinPilotSpacing.gap8,
            Text(
              errorText!,
              style: FinPilotTypography.caption(fp.error).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
