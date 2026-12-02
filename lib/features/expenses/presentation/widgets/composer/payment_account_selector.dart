import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';

class PaymentAccountSelector extends ConsumerWidget {
  final String selectedAccountType; // 'Bank Account', 'E-Wallet', 'Cash'
  final String selectedAccountSubType;
  final bool isCustomAccount;
  final TextEditingController customAccountController;
  final ValueChanged<String> onAccountTypeChanged;
  final ValueChanged<String> onAccountSubTypeChanged;

  const PaymentAccountSelector({
    super.key,
    required this.selectedAccountType,
    required this.selectedAccountSubType,
    required this.isCustomAccount,
    required this.customAccountController,
    required this.onAccountTypeChanged,
    required this.onAccountSubTypeChanged,
  });

  static const List<({String type, String label, IconData icon})> _methods = [
    (type: 'Bank Account', label: 'Bank', icon: Icons.account_balance_outlined),
    (type: 'E-Wallet', label: 'Wallet', icon: Icons.account_balance_wallet_outlined),
    (type: 'Cash', label: 'Cash', icon: Icons.payments_outlined),
  ];

  static const Map<String, List<String>> _fallbackAccounts = {
    'Bank Account': ['HDFC Bank', 'SBI', 'ICICI Bank', 'Axis Bank', 'Kotak Bank'],
    'E-Wallet': ['PhonePe', 'Google Pay', 'Paytm', 'Amazon Pay'],
  };

  List<String> _resolveAccounts(WidgetRef ref, String type) {
    final expenses = ref.watch(expenseControllerProvider).expenses;
    final Set<String> accounts = {};

    for (final tx in expenses) {
      if (tx.accountType == type && tx.accountSubType.trim().isNotEmpty) {
        accounts.add(tx.accountSubType.trim());
      }
    }

    for (final def in (_fallbackAccounts[type] ?? const <String>[])) {
      accounts.add(def);
    }

    return [...accounts, '+ Custom'];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fp = context.fpColors;
    final showAccountOptions = selectedAccountType != 'Cash';
    final accountOptions = showAccountOptions ? _resolveAccounts(ref, selectedAccountType) : const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Method', style: FinPilotTypography.label(fp.textSecondary)),
        FinPilotSpacing.gap8,
        Row(
          children: [
            for (int i = 0; i < _methods.length; i++) ...[
              Expanded(
                child: _MethodChip(
                  label: _methods[i].label,
                  icon: _methods[i].icon,
                  selected: selectedAccountType == _methods[i].type,
                  onTap: () => onAccountTypeChanged(_methods[i].type),
                ),
              ),
              if (i < _methods.length - 1) FinPilotSpacing.gap8,
            ],
          ],
        ),
        if (showAccountOptions) ...[
          FinPilotSpacing.gap16,
          Text(
            selectedAccountType == 'Bank Account' ? 'Select Bank Account' : 'Select Wallet Account',
            style: FinPilotTypography.label(fp.textSecondary),
          ),
          FinPilotSpacing.gap8,
          Wrap(
            spacing: FinPilotSpacing.s8,
            runSpacing: FinPilotSpacing.s8,
            children: accountOptions.map((acc) {
              final isCustomOption = acc == '+ Custom';
              final selected = isCustomOption
                  ? isCustomAccount
                  : (!isCustomAccount && selectedAccountSubType == acc);

              return ChoiceChip(
                label: Text(acc),
                selected: selected,
                onSelected: (_) => onAccountSubTypeChanged(acc),
                selectedColor: fp.primary.withValues(alpha: 0.16),
                backgroundColor: fp.secondaryBackground,
                side: BorderSide(
                  color: selected ? fp.primary : fp.border,
                ),
                labelStyle: FinPilotTypography.caption(
                  selected ? fp.primary : fp.textPrimary,
                ).copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                showCheckmark: false,
              );
            }).toList(),
          ),
          if (isCustomAccount) ...[
            FinPilotSpacing.gap12,
            FinPilotTextField(
              controller: customAccountController,
              label: 'Custom Account Name',
              hintText: selectedAccountType == 'Bank Account'
                  ? 'e.g., Standard Chartered'
                  : 'e.g., Apple Pay',
              prefixIcon: Icons.edit_outlined,
            ),
          ],
        ],
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _MethodChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Semantics(
      selected: selected,
      button: true,
      label: '$label payment method',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
        child: Container(
          constraints: const BoxConstraints(minHeight: FinPilotSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: FinPilotSpacing.s8,
            vertical: FinPilotSpacing.s8,
          ),
          decoration: BoxDecoration(
            color: selected ? fp.primary.withValues(alpha: 0.14) : fp.secondaryBackground,
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
            border: Border.all(
              color: selected ? fp.primary : fp.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? fp.primary : fp.textSecondary),
              FinPilotSpacing.gap8,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.label(
                    selected ? fp.primary : fp.textPrimary,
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
