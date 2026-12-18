import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/presentation/widgets/receipt_image_picker.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense_entity.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/settings/presentation/controllers/settings_controller.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/composer/amount_hero_editor.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/composer/category_selector_grid.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/composer/payment_account_selector.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/composer/transaction_summary_panel.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/composer/transaction_type_switch.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  final ExpenseEntity? initialExpense;

  const ExpenseFormScreen({super.key, this.initialExpense});

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _payerVendorController = TextEditingController();
  final _customAccountController = TextEditingController();
  final _tagsController = TextEditingController();

  final _amountFocusNode = FocusNode();

  late bool _isIncome;
  late CategoryEntity _selectedCategory;
  late DateTime _selectedDate;
  late String _selectedAccountType; // 'Bank Account', 'E-Wallet', 'Cash'
  late String _selectedAccountSubType;
  bool _isCustomAccount = false;
  bool _showAdditionalDetails = false;
  bool _isSaving = false;
  bool _hasChanges = false;
  String? _receiptUrl;
  String? _amountError;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    final item = widget.initialExpense;
    if (item != null) {
      _titleController.text = item.title;
      _amountController.text = item.amount.toStringAsFixed(item.amount.truncateToDouble() == item.amount ? 0 : 2);
      _noteController.text = item.note ?? '';
      _payerVendorController.text = item.payerOrVendor ?? '';
      _tagsController.text = item.tags.join(', ');
      _isIncome = item.isIncome;
      _selectedCategory = item.category;
      _selectedDate = item.date;
      _receiptUrl = item.receiptUrl;
      _selectedAccountType = item.accountType.isNotEmpty ? item.accountType : 'Bank Account';
      _selectedAccountSubType = item.accountSubType.isNotEmpty ? item.accountSubType : 'HDFC Bank';

      if ((item.note != null && item.note!.isNotEmpty) ||
          item.receiptUrl != null ||
          item.tags.isNotEmpty ||
          (item.payerOrVendor != null && item.payerOrVendor!.isNotEmpty)) {
        _showAdditionalDetails = true;
      }
    } else {
      _isIncome = false;
      _selectedCategory = CategoryEntity.defaultCategories.first;
      _selectedDate = DateTime.now();
      final prefs = ref.read(settingsControllerProvider).preferences;
      _selectedAccountType = prefs.defaultAccountType;
      _selectedAccountSubType = prefs.defaultAccountName;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _payerVendorController.dispose();
    _customAccountController.dispose();
    _tagsController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  double get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', '')) ?? 0.0;

  List<String> get _parsedTags => _tagsController.text
      .split(',')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  String get _effectiveAccountSubType {
    if (_selectedAccountType == 'Cash') return 'Physical Cash';
    if (_isCustomAccount) {
      final custom = _customAccountController.text.trim();
      return custom.isNotEmpty ? custom : 'Custom Account';
    }
    return _selectedAccountSubType;
  }

  void _markDirty() {
    if (!_hasChanges) {
      _hasChanges = true;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _markDirty();
      });
    }
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasChanges || _isSaving) return true;
    final discard = await FinPilotDialog.show(
      context,
      title: 'Discard unsaved changes?',
      message: 'You have unsaved transaction details. Leaving now will discard them.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep Editing',
      isDanger: true,
    );
    return discard ?? false;
  }

  Future<void> _handleBack() async {
    if (await _confirmDiscardIfNeeded() && mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  Future<void> _deleteCurrent() async {
    final initial = widget.initialExpense;
    if (initial == null || _isSaving) return;

    final confirmed = await FinPilotDialog.show(
      context,
      title: 'Delete Transaction',
      message: 'Are you sure you want to delete "${initial.title}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      isDanger: true,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    final success = await ref.read(expenseControllerProvider.notifier).deleteExpense(initial.id);
    if (!mounted) return;

    if (success) {
      _hasChanges = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } else {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to delete transaction. Please try again.'),
          backgroundColor: context.fpColors.error,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final amountParsed = double.tryParse(_amountController.text.trim().replaceAll(',', ''));
    final titleText = _titleController.text.trim();

    setState(() {
      _amountError = (amountParsed == null || amountParsed <= 0)
          ? 'Enter a valid amount greater than 0.'
          : null;
      _titleError = titleText.isEmpty ? 'Enter a short description for this transaction.' : null;
    });

    if (_amountError != null || _titleError != null) return;

    setState(() => _isSaving = true);
    final syncNotifier = ref.read(syncStatusProvider.notifier);
    syncNotifier.markSynchronizing();

    final controller = ref.read(expenseControllerProvider.notifier);
    final subType = _effectiveAccountSubType;
    final note = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    final vendor = _payerVendorController.text.trim().isEmpty
        ? null
        : _payerVendorController.text.trim();

    bool success;
    if (widget.initialExpense != null) {
      final updated = widget.initialExpense!.copyWith(
        title: titleText,
        amount: amountParsed!,
        date: _selectedDate,
        category: _selectedCategory,
        note: note,
        receiptUrl: _receiptUrl,
        isIncome: _isIncome,
        paymentMethod: subType,
        accountType: _selectedAccountType,
        accountSubType: subType,
        payerOrVendor: vendor,
        tags: _parsedTags,
      );
      success = await controller.updateExpense(updated);
    } else {
      success = await controller.addExpense(
        title: titleText,
        amount: amountParsed!,
        date: _selectedDate,
        category: _selectedCategory,
        note: note,
        receiptUrl: _receiptUrl,
        isIncome: _isIncome,
        paymentMethod: subType,
        accountType: _selectedAccountType,
        accountSubType: subType,
        payerOrVendor: vendor,
        tags: _parsedTags,
      );
    }

    if (!mounted) return;

    if (success) {
      syncNotifier.markSynced();
      _hasChanges = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.initialExpense != null ? 'Transaction updated.' : 'Transaction saved.',
          ),
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } else {
      syncNotifier.markFailed('Unable to save transaction');
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save transaction. Please try again.'),
          backgroundColor: context.fpColors.error,
        ),
      );
    }
  }

  void _openMobileSummarySheet() {
    FinPilotBottomSheet.show<void>(
      context,
      title: 'Live Transaction Summary',
      child: TransactionSummaryPanel(
        isIncome: _isIncome,
        amount: _parsedAmount,
        description: _titleController.text,
        category: _selectedCategory,
        accountType: _selectedAccountType,
        accountSubType: _effectiveAccountSubType,
        date: _selectedDate,
        tags: _parsedTags,
        isSaving: _isSaving,
        isEditing: widget.initialExpense != null,
        onSave: () {
          Navigator.of(context).pop();
          _submit();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final isEditing = widget.initialExpense != null;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter, control: true): _submit,
          const SingleActivator(LogicalKeyboardKey.enter, meta: true): _submit,
          const SingleActivator(LogicalKeyboardKey.escape): _handleBack,
        },
        child: Focus(
          autofocus: false,
          child: ResponsiveLayout(
            builder: (context, tier, constraints) {
              final isDesktop =
                  tier == ScreenTier.compactDesktop || tier == ScreenTier.largeDesktop;

              return Scaffold(
                backgroundColor: fp.background,
                appBar: FinPilotAppBar(
                  title: isEditing ? 'Edit Transaction' : 'Add Transaction',
                  leading: IconButton(
                    tooltip: 'Back',
                    icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
                    onPressed: _handleBack,
                  ),
                  actions: [
                    if (isEditing)
                      IconButton(
                        tooltip: 'Delete Transaction',
                        icon: Icon(Icons.delete_outline_rounded, color: fp.error),
                        onPressed: _isSaving ? null : _deleteCurrent,
                      ),
                    if (isDesktop)
                      Padding(
                        padding: const EdgeInsets.only(right: FinPilotSpacing.s8),
                        child: Center(
                          child: Text(
                            'Ctrl+Enter to save',
                            style: FinPilotTypography.caption(fp.textMuted),
                          ),
                        ),
                      ),
                  ],
                ),
                body: SafeArea(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ResponsiveContainer(
                      maxWidth: 1240,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing
                                ? 'Update transaction details and sync across your devices.'
                                : 'Record a new expense or income entry with instant local & cloud sync.',
                            style: FinPilotTypography.bodySmall(fp.textSecondary),
                          ),
                          FinPilotSpacing.gap24,

                          if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: _buildComposerBody(context, isDesktop: true),
                                ),
                                FinPilotSpacing.gap32,
                                Expanded(
                                  flex: 3,
                                  child: TransactionSummaryPanel(
                                    isIncome: _isIncome,
                                    amount: _parsedAmount,
                                    description: _titleController.text,
                                    category: _selectedCategory,
                                    accountType: _selectedAccountType,
                                    accountSubType: _effectiveAccountSubType,
                                    date: _selectedDate,
                                    tags: _parsedTags,
                                    isSaving: _isSaving,
                                    isEditing: isEditing,
                                    onSave: _submit,
                                  ),
                                ),
                              ],
                            )
                          else
                            _buildComposerBody(context, isDesktop: false),

                          FinPilotSpacing.gap32,
                        ],
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: isDesktop
                    ? null
                    : Container(
                        decoration: BoxDecoration(
                          color: fp.surface,
                          border: Border(top: BorderSide(color: fp.border)),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FinPilotSpacing.s16,
                              vertical: FinPilotSpacing.s12,
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: _openMobileSummarySheet,
                                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: FinPilotSpacing.s8,
                                      vertical: FinPilotSpacing.s4,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _isIncome ? 'INCOME' : 'EXPENSE',
                                          style: FinPilotTypography.caption(
                                            _isIncome ? fp.income : fp.expense,
                                          ).copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        FinancialAmountText(
                                          amount: _parsedAmount,
                                          fontSize: 18,
                                          color: fp.textPrimary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                FinPilotSpacing.gap16,
                                Expanded(
                                  child: FinPilotButton(
                                    label: isEditing ? 'Update' : 'Save Transaction',
                                    icon: Icons.check_rounded,
                                    isLoading: _isSaving,
                                    onPressed: _submit,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildComposerBody(BuildContext context, {required bool isDesktop}) {
    final fp = context.fpColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A. Transaction Type Switch
        TransactionTypeSwitch(
          isIncome: _isIncome,
          onChanged: (val) {
            setState(() {
              _isIncome = val;
              _markDirty();
            });
          },
        ),
        FinPilotSpacing.gap16,

        // B. Focal-Point Amount Editor
        AmountHeroEditor(
          controller: _amountController,
          focusNode: _amountFocusNode,
          isIncome: _isIncome,
          errorText: _amountError,
          onChanged: (_) {
            setState(() {
              if (_amountError != null) _amountError = null;
              _markDirty();
            });
          },
        ),
        FinPilotSpacing.gap24,

        // C. Core Transaction Details (clean surface, no repetitive cards)
        FinPilotTextField(
          controller: _titleController,
          label: 'Description',
          hintText: _isIncome ? 'e.g., Monthly Salary, Freelance Invoice' : 'e.g., Grocery Run, Coffee',
          prefixIcon: Icons.description_outlined,
          onChanged: (_) {
            setState(() {
              if (_titleError != null) _titleError = null;
              _markDirty();
            });
          },
        ),
        if (_titleError != null) ...[
          FinPilotSpacing.gap4,
          Text(
            _titleError!,
            style: FinPilotTypography.caption(fp.error).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
        FinPilotSpacing.gap20,

        // Category Selector Grid
        CategorySelectorGrid(
          selectedCategory: _selectedCategory,
          isIncome: _isIncome,
          onSelected: (cat) {
            setState(() {
              _selectedCategory = cat;
              _markDirty();
            });
          },
          onManageCategories: () => context.push('/categories'),
        ),
        FinPilotSpacing.gap24,

        // Payment Method & Account Selection
        PaymentAccountSelector(
          selectedAccountType: _selectedAccountType,
          selectedAccountSubType: _selectedAccountSubType,
          isCustomAccount: _isCustomAccount,
          customAccountController: _customAccountController,
          onAccountTypeChanged: (type) {
            setState(() {
              _selectedAccountType = type;
              _isCustomAccount = false;
              if (type == 'Bank Account') {
                _selectedAccountSubType = 'HDFC Bank';
              } else if (type == 'E-Wallet') {
                _selectedAccountSubType = 'PhonePe';
              } else {
                _selectedAccountSubType = 'Physical Cash';
              }
              _markDirty();
            });
          },
          onAccountSubTypeChanged: (sub) {
            setState(() {
              if (sub == '+ Custom') {
                _isCustomAccount = true;
              } else {
                _isCustomAccount = false;
                _selectedAccountSubType = sub;
              }
              _markDirty();
            });
          },
        ),
        FinPilotSpacing.gap20,

        // Date Selection
        Text('Transaction Date', style: FinPilotTypography.label(fp.textSecondary)),
        FinPilotSpacing.gap8,
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
          child: Container(
            constraints: const BoxConstraints(minHeight: FinPilotSpacing.minTouchTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: FinPilotSpacing.s16,
              vertical: FinPilotSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: fp.secondaryBackground,
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
              border: Border.all(color: fp.border),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 18, color: fp.primary),
                FinPilotSpacing.gap12,
                Expanded(
                  child: Text(
                    DateFormatter.formatFull(_selectedDate),
                    style: FinPilotTypography.body(fp.textPrimary),
                  ),
                ),
                Text('Change', style: FinPilotTypography.label(fp.primary)),
              ],
            ),
          ),
        ),
        FinPilotSpacing.gap20,

        // D. Additional Details Toggle
        InkWell(
          onTap: () => setState(() => _showAdditionalDetails = !_showAdditionalDetails),
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: FinPilotSpacing.s8),
            child: Row(
              children: [
                Icon(
                  _showAdditionalDetails
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: fp.primary,
                  size: 20,
                ),
                FinPilotSpacing.gap8,
                Expanded(
                  child: Text(
                    _showAdditionalDetails
                        ? 'Hide additional details'
                        : 'Add notes, vendor, tags & receipt',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FinPilotTypography.label(fp.primary),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_showAdditionalDetails) ...[
          FinPilotSpacing.gap12,
          FinPilotTextField(
            controller: _payerVendorController,
            label: _isIncome ? 'Payer / Client (Optional)' : 'Merchant / Vendor (Optional)',
            hintText: _isIncome ? 'e.g., Acme Corp' : 'e.g., Whole Foods',
            prefixIcon: Icons.storefront_outlined,
            onChanged: (_) => _markDirty(),
          ),
          FinPilotSpacing.gap16,
          FinPilotTextField(
            controller: _tagsController,
            label: 'Tags (comma separated)',
            hintText: 'e.g., groceries, weekend, reimbursable',
            prefixIcon: Icons.tag_rounded,
            onChanged: (_) {
              setState(() => _markDirty());
            },
          ),
          FinPilotSpacing.gap16,
          FinPilotTextField(
            controller: _noteController,
            label: 'Notes (Optional)',
            hintText: 'Add any context for this transaction',
            maxLines: 3,
            onChanged: (_) => _markDirty(),
          ),
          FinPilotSpacing.gap16,
          ReceiptImagePicker(
            imageUrl: _receiptUrl,
            onImageSelected: (url) {
              setState(() {
                _receiptUrl = url;
                _markDirty();
              });
            },
          ),
        ],
      ],
    );
  }
}
