import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';

class TransactionTypeSwitch extends StatelessWidget {
  final bool isIncome;
  final ValueChanged<bool> onChanged;

  const TransactionTypeSwitch({
    super.key,
    required this.isIncome,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Container(
      padding: const EdgeInsets.all(FinPilotSpacing.s4),
      decoration: BoxDecoration(
        color: fp.secondaryBackground,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
        border: Border.all(color: fp.border, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentOption(
              label: 'Expense',
              icon: Icons.arrow_upward_rounded,
              selected: !isIncome,
              activeColor: fp.expense,
              onTap: () => onChanged(false),
            ),
          ),
          FinPilotSpacing.gap4,
          Expanded(
            child: _SegmentOption(
              label: 'Income',
              icon: Icons.arrow_downward_rounded,
              selected: isIncome,
              activeColor: fp.income,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _SegmentOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Semantics(
      selected: selected,
      button: true,
      label: '$label transaction type',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
        child: AnimatedContainer(
          duration: context.disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: FinPilotSpacing.s12,
            vertical: FinPilotSpacing.s8,
          ),
          decoration: BoxDecoration(
            color: selected ? activeColor.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
            border: Border.all(
              color: selected ? activeColor.withValues(alpha: 0.45) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? activeColor : fp.textSecondary,
              ),
              FinPilotSpacing.gap8,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.label(
                    selected ? activeColor : fp.textSecondary,
                  ).copyWith(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
