import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';
import 'package:expense_tracker/core/sync/firestore_collection_sync.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/core/theme/app_colors.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/settings/presentation/controllers/settings_controller.dart';

class IncomeEntity {
  final String id;
  final String source;
  final double amount;
  final DateTime date;
  final String category;
  final bool isRecurring;

  IncomeEntity({
    required this.id,
    required this.source,
    required this.amount,
    required this.date,
    required this.category,
    this.isRecurring = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'source': source,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'isRecurring': isRecurring,
      };

  factory IncomeEntity.fromJson(Map<String, dynamic> jsonInput) {
    final json = Map<String, dynamic>.from(jsonInput);
    return IncomeEntity(
      id: json['id'] as String? ?? '',
      source: json['source'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : DateTime.now(),
      category: json['category'] as String? ?? 'General',
      isRecurring: json['isRecurring'] as bool? ?? false,
    );
  }
}

class IncomeNotifier extends StateNotifier<List<IncomeEntity>> {
  final HiveService _hiveService;
  final FirestoreCollectionSync? _cloudSync;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  static const String _collection = 'income';

  IncomeNotifier(this._hiveService, [this._cloudSync]) : super([]) {
    _loadIncomes();
    final cloudSync = _cloudSync;
    if (cloudSync != null) {
      _sub = cloudSync.watchCollection(_collection).listen((items) async {
        final parsed = items.map(IncomeEntity.fromJson).toList();
        for (final inc in parsed) {
          await _hiveService.saveIncome(inc.id, inc.toJson());
        }
        state = parsed;
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _loadIncomes() {
    final raw = _hiveService.getAllIncome();
    if (raw.isNotEmpty) {
      state = raw.map((json) => IncomeEntity.fromJson(Map<String, dynamic>.from(json))).toList();
    } else {
      state = [];
    }
  }

  Future<void> addIncome(IncomeEntity income) async {
    final json = income.toJson();
    await _hiveService.saveIncome(income.id, json);
    state = [...state, income];
    await _cloudSync?.upsert(
      recordType: 'income',
      collectionName: _collection,
      recordId: income.id,
      payload: json,
    );
  }

  Future<void> deleteIncome(String id) async {
    await _hiveService.deleteIncome(id);
    state = state.where((inc) => inc.id != id).toList();
    await _cloudSync?.delete(
      recordType: 'income',
      collectionName: _collection,
      recordId: id,
    );
  }
}

final incomeControllerProvider = StateNotifierProvider<IncomeNotifier, List<IncomeEntity>>((ref) {
  ref.watch(authControllerProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  final firebase = ref.watch(firebaseServiceProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return IncomeNotifier(
    hiveService,
    FirestoreCollectionSync(firebase, syncEngine),
  );
});

class _AccountBalanceSummary {
  final String accountType;
  final String accountName;
  double totalIncome = 0.0;
  double totalExpense = 0.0;
  int txCount = 0;

  _AccountBalanceSummary({
    required this.accountType,
    required this.accountName,
  });

  double get balance => totalIncome - totalExpense;
}

class IncomeTrackerScreen extends ConsumerStatefulWidget {
  const IncomeTrackerScreen({super.key});

  @override
  ConsumerState<IncomeTrackerScreen> createState() => _IncomeTrackerScreenState();
}

class _IncomeTrackerScreenState extends ConsumerState<IncomeTrackerScreen> {
  bool _showCardsTab = false;

  static const Map<String, List<String>> _accountOptions = {
    'Bank Account': ['HDFC Bank', 'SBI', 'ICICI Bank', 'Axis Bank', 'Kotak Bank'],
    'E-Wallet': ['PhonePe', 'Google Pay', 'Paytm', 'Amazon Pay'],
    'Cash': ['Physical Cash'],
  };

  List<_AccountBalanceSummary> _computeAccountBalances(List<ExpenseEntity> allExpenses) {
    final Map<String, _AccountBalanceSummary> map = {};
    for (final tx in allExpenses) {
      final type = tx.accountType.trim().isNotEmpty ? tx.accountType.trim() : 'Bank Account';
      final name = tx.accountSubType.trim().isNotEmpty
          ? tx.accountSubType.trim()
          : (type == 'Cash' ? 'Physical Cash' : 'Primary Account');
      final key = '$type::$name';
      final entry = map.putIfAbsent(
        key,
        () => _AccountBalanceSummary(accountType: type, accountName: name),
      );
      if (tx.isIncome) {
        entry.totalIncome += tx.amount;
      } else {
        entry.totalExpense += tx.amount;
      }
      entry.txCount++;
    }
    final list = map.values.toList()
      ..sort((a, b) => b.balance.compareTo(a.balance));
    return list;
  }

  void _showAddIncomeDialog() {
    final sourceController = TextEditingController();
    final amountController = TextEditingController();
    final customAccountController = TextEditingController();
    String selectedCategory = 'Salary';
    final prefs = ref.read(settingsControllerProvider).preferences;
    String selectedAccountType = prefs.defaultAccountType;
    String selectedAccountName = prefs.defaultAccountName;
    bool isCustomAccount = false;

    const categories = ['Salary', 'Freelance', 'Investments', 'Passive Income', 'Bonus', 'Other'];

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final fp = context.fpColors;
          final options = _accountOptions[selectedAccountType] ?? const ['Physical Cash'];

          return Dialog(
            backgroundColor: fp.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusXl),
              side: BorderSide(color: fp.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: FinPilotSpacing.cardPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add Income', style: FinPilotTypography.heading3(fp.textPrimary)),
                    FinPilotSpacing.gap16,
                    FinPilotTextField(
                      label: 'Income Source',
                      hintText: 'e.g. Monthly Salary, Freelance Client',
                      controller: sourceController,
                      prefixIcon: Icons.work_outline_rounded,
                    ),
                    FinPilotSpacing.gap12,
                    FinPilotTextField(
                      label: 'Amount (${CurrencyFormatter.defaultSymbol})',
                      hintText: '50000',
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: Icons.account_balance_wallet_outlined,
                    ),
                    FinPilotSpacing.gap16,
                    Text('Category', style: FinPilotTypography.label(fp.textSecondary)),
                    FinPilotSpacing.gap8,
                    Wrap(
                      spacing: FinPilotSpacing.s8,
                      runSpacing: FinPilotSpacing.s8,
                      children: categories.map((cat) {
                        final isSelected = selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) setDialogState(() => selectedCategory = cat);
                          },
                          selectedColor: fp.income.withValues(alpha: 0.16),
                          backgroundColor: fp.secondaryBackground,
                          labelStyle: FinPilotTypography.caption(
                            isSelected ? fp.income : fp.textPrimary,
                          ).copyWith(fontWeight: FontWeight.w700),
                          side: BorderSide(color: isSelected ? fp.income : fp.border),
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                    FinPilotSpacing.gap16,
                    Text('Deposit To Account', style: FinPilotTypography.label(fp.textSecondary)),
                    FinPilotSpacing.gap8,
                    Wrap(
                      spacing: FinPilotSpacing.s8,
                      runSpacing: FinPilotSpacing.s8,
                      children: _accountOptions.keys.map((type) {
                        final isSelected = selectedAccountType == type;
                        return ChoiceChip(
                          label: Text(type == 'Bank Account' ? 'Bank' : (type == 'E-Wallet' ? 'Wallet' : 'Cash')),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) {
                              setDialogState(() {
                                selectedAccountType = type;
                                isCustomAccount = false;
                                selectedAccountName = (_accountOptions[type] ?? ['Physical Cash']).first;
                              });
                            }
                          },
                          selectedColor: fp.primary.withValues(alpha: 0.16),
                          backgroundColor: fp.secondaryBackground,
                          labelStyle: FinPilotTypography.caption(
                            isSelected ? fp.primary : fp.textPrimary,
                          ).copyWith(fontWeight: FontWeight.w700),
                          side: BorderSide(color: isSelected ? fp.primary : fp.border),
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                    if (selectedAccountType != 'Cash') ...[
                      FinPilotSpacing.gap12,
                      Wrap(
                        spacing: FinPilotSpacing.s8,
                        runSpacing: FinPilotSpacing.s8,
                        children: [...options, '+ Custom'].map((acc) {
                          final isCustomOpt = acc == '+ Custom';
                          final isSelected = isCustomOpt
                              ? isCustomAccount
                              : (!isCustomAccount && selectedAccountName == acc);
                          return ChoiceChip(
                            label: Text(acc),
                            selected: isSelected,
                            onSelected: (_) {
                              setDialogState(() {
                                if (isCustomOpt) {
                                  isCustomAccount = true;
                                } else {
                                  isCustomAccount = false;
                                  selectedAccountName = acc;
                                }
                              });
                            },
                            selectedColor: fp.primary.withValues(alpha: 0.16),
                            backgroundColor: fp.secondaryBackground,
                            labelStyle: FinPilotTypography.caption(
                              isSelected ? fp.primary : fp.textPrimary,
                            ).copyWith(fontWeight: FontWeight.w600),
                            side: BorderSide(color: isSelected ? fp.primary : fp.border),
                            showCheckmark: false,
                          );
                        }).toList(),
                      ),
                      if (isCustomAccount) ...[
                        FinPilotSpacing.gap12,
                        FinPilotTextField(
                          label: 'Custom Account Name',
                          hintText: 'e.g. Standard Chartered',
                          controller: customAccountController,
                        ),
                      ],
                    ],
                    FinPilotSpacing.gap24,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FinPilotButton(
                          label: 'Cancel',
                          variant: FinPilotButtonVariant.ghost,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                        FinPilotSpacing.gap8,
                        FinPilotButton(
                          label: 'Add Income',
                          icon: Icons.check_rounded,
                          onPressed: () {
                            final name = sourceController.text.trim();
                            final amt = double.tryParse(amountController.text.trim().replaceAll(',', ''));
                            final finalAccount = isCustomAccount
                                ? (customAccountController.text.trim().isNotEmpty
                                    ? customAccountController.text.trim()
                                    : 'Custom Account')
                                : selectedAccountName;

                            if (name.isNotEmpty && amt != null && amt > 0) {
                              ref.read(expenseControllerProvider.notifier).addExpense(
                                    title: name,
                                    amount: amt,
                                    date: DateTime.now(),
                                    category: CategoryEntity(
                                      id: selectedCategory.toLowerCase().replaceAll(' ', '_'),
                                      name: selectedCategory,
                                      icon: Icons.account_balance_wallet_rounded,
                                      color: AppColors.income,
                                    ),
                                    isIncome: true,
                                    paymentMethod: finalAccount,
                                    accountType: selectedAccountType,
                                    accountSubType: finalAccount,
                                  );
                              Navigator.of(dialogContext).pop();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _accountIcon(String accountType) {
    if (accountType == 'Bank Account') return Icons.account_balance_rounded;
    if (accountType == 'E-Wallet') return Icons.account_balance_wallet_rounded;
    return Icons.payments_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final authUser = ref.watch(authControllerProvider).user;
    final ownerName = authUser?.displayName ?? authUser?.email ?? 'FinPilot User';
    final expenseState = ref.watch(expenseControllerProvider);
    final allExpenses = expenseState.expenses;
    final incomeList = allExpenses.where((e) => e.isIncome).toList();
    final totalIncome = incomeList.fold<double>(0.0, (sum, item) => sum + item.amount);
    final totalExpense = allExpenses.where((e) => !e.isIncome).fold<double>(0.0, (s, e) => s + e.amount);
    final netBalance = totalIncome - totalExpense;
    final accountBalances = _computeAccountBalances(allExpenses);
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: fp.background,
      appBar: canPop
          ? FinPilotAppBar(
              title: 'Income & Accounts',
              actions: [
                IconButton(
                  tooltip: 'Add Income',
                  icon: Icon(Icons.add_rounded, color: fp.primary),
                  onPressed: _showAddIncomeDialog,
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: FinPilotSpacing.s16,
                  runSpacing: FinPilotSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Income & Accounts', style: FinPilotTypography.heading2(fp.textPrimary)),
                        FinPilotSpacing.gap4,
                        Text(
                          'Individual account balances and recorded income streams.',
                          style: FinPilotTypography.bodySmall(fp.textSecondary),
                        ),
                      ],
                    ),
                    FinPilotButton(
                      label: 'Add Income',
                      icon: Icons.add_rounded,
                      onPressed: _showAddIncomeDialog,
                    ),
                  ],
                ),
                FinPilotSpacing.gap16,

                // CaBank Account / Card Pill Toggle
                Row(
                  children: [
                    Expanded(
                      child: _CaBankPillTab(
                        label: 'Account',
                        selected: !_showCardsTab,
                        onTap: () => setState(() => _showCardsTab = false),
                      ),
                    ),
                    FinPilotSpacing.gap12,
                    Expanded(
                      child: _CaBankPillTab(
                        label: 'Card',
                        selected: _showCardsTab,
                        onTap: () => setState(() => _showCardsTab = true),
                      ),
                    ),
                  ],
                ),
                FinPilotSpacing.gap20,

                if (_showCardsTab) ...[
                  BalanceCard(
                    netBalance: netBalance,
                    totalIncome: totalIncome,
                    totalExpense: totalExpense,
                    savingsRate: totalIncome > 0
                        ? (((totalIncome - totalExpense) / totalIncome) * 100).clamp(0.0, 100.0)
                        : 0.0,
                    ownerName: ownerName,
                    accounts: accountBalances
                        .map(
                          (acc) => WalletAccountSlide(
                            accountName: acc.accountName,
                            accountType: acc.accountType,
                            balance: acc.balance,
                            totalIncome: acc.totalIncome,
                            totalExpense: acc.totalExpense,
                          ),
                        )
                        .toList(),
                  ),
                  FinPilotSpacing.gap20,
                ],

                // Total Income & Net Available Summary
                FinPilotCard(
                  borderColor: fp.income.withValues(alpha: 0.35),
                  child: Wrap(
                    spacing: FinPilotSpacing.s24,
                    runSpacing: FinPilotSpacing.s16,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL INCOME',
                            style: FinPilotTypography.caption(fp.textSecondary).copyWith(
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          FinPilotSpacing.gap4,
                          FinancialAmountText(
                            amount: totalIncome,
                            fontSize: 30,
                            color: fp.income,
                          ),
                          FinPilotSpacing.gap4,
                          Text(
                            'Across ${incomeList.length} income entry(ies)',
                            style: FinPilotTypography.caption(fp.textSecondary),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NET AVAILABLE ACROSS ACCOUNTS',
                            style: FinPilotTypography.caption(fp.textSecondary).copyWith(
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          FinPilotSpacing.gap4,
                          FinancialAmountText(
                            amount: netBalance,
                            fontSize: 26,
                            color: netBalance >= 0 ? fp.textPrimary : fp.error,
                          ),
                          FinPilotSpacing.gap4,
                          Text(
                            '${accountBalances.length} active account(s)',
                            style: FinPilotTypography.caption(fp.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap24,

                // Individual Account Balances Section
                Text('Account Balances', style: FinPilotTypography.heading3(fp.textPrimary)),
                FinPilotSpacing.gap12,
                if (accountBalances.isEmpty)
                  FinPilotEmptyState(
                    icon: Icons.account_balance_outlined,
                    title: 'No account activity yet',
                    message: 'Add income or an expense to see live balances per bank, wallet, or cash account.',
                    actionLabel: 'Add Income',
                    onAction: _showAddIncomeDialog,
                  )
                else
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 3,
                    children: accountBalances.map((acc) {
                      final isPositive = acc.balance >= 0;
                      return FinPilotCard(
                        padding: FinPilotSpacing.compactCardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(FinPilotSpacing.s8),
                                  decoration: BoxDecoration(
                                    color: fp.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                                  ),
                                  child: Icon(
                                    _accountIcon(acc.accountType),
                                    size: 18,
                                    color: fp.primary,
                                  ),
                                ),
                                FinPilotSpacing.gap12,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        acc.accountName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
                                      ),
                                      Text(
                                        '${acc.accountType} • ${acc.txCount} tx',
                                        style: FinPilotTypography.caption(fp.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            FinPilotSpacing.gap12,
                            Text(
                              '$ownerName • Available Balance',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FinPilotTypography.caption(fp.textSecondary),
                            ),
                            FinPilotSpacing.gap4,
                            FinancialAmountText(
                              amount: acc.balance,
                              fontSize: 22,
                              color: isPositive ? fp.textPrimary : fp.error,
                            ),
                            FinPilotSpacing.gap12,
                            Divider(color: fp.border, height: 1),
                            FinPilotSpacing.gap8,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'In: ${CurrencyFormatter.format(acc.totalIncome)}',
                                  style: FinPilotTypography.caption(fp.income),
                                ),
                                Text(
                                  'Out: ${CurrencyFormatter.format(acc.totalExpense)}',
                                  style: FinPilotTypography.caption(fp.expense),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                FinPilotSpacing.gap24,

                // Income Sources List
                Text('Income Sources', style: FinPilotTypography.heading3(fp.textPrimary)),
                FinPilotSpacing.gap12,
                if (incomeList.isEmpty)
                  FinPilotEmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'No income streams recorded yet',
                    message: 'Tap "Add Income" above to record your salary, freelance earnings, or investments.',
                    actionLabel: 'Add Income',
                    onAction: _showAddIncomeDialog,
                  )
                else
                  Column(
                    children: [
                      for (int i = 0; i < incomeList.length; i++) ...[
                        IncomeTransactionTile(
                          title: incomeList[i].title,
                          sourceName: '${incomeList[i].category.name} • ${incomeList[i].accountSubType}',
                          date: incomeList[i].date,
                          amount: incomeList[i].amount,
                          onTap: () => context.push('/expense-detail/${incomeList[i].id}'),
                        ),
                        if (i < incomeList.length - 1) FinPilotSpacing.gap8,
                      ],
                    ],
                  ),
                FinPilotSpacing.gap40,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CaBankPillTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CaBankPillTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Material(
      color: selected ? fp.primary : fp.secondaryBackground,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Text(
            label,
            style: FinPilotTypography.label(
              selected ? Colors.white : fp.textPrimary,
            ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
