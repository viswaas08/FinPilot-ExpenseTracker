import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/currency_formatter.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/savings_goals/domain/entities/savings_goal_entity.dart';
import 'package:expense_tracker/features/savings_goals/presentation/controllers/savings_goal_controller.dart';

class SavingsGoalFormScreen extends ConsumerStatefulWidget {
  final SavingsGoalEntity? existingGoal;

  const SavingsGoalFormScreen({super.key, this.existingGoal});

  @override
  ConsumerState<SavingsGoalFormScreen> createState() => _SavingsGoalFormScreenState();
}

class _SavingsGoalFormScreenState extends ConsumerState<SavingsGoalFormScreen> {
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _savedAmountController = TextEditingController(text: '0');
  final _notesController = TextEditingController();

  late DateTime _targetDate;
  late int _selectedColorValue;
  late IconData _selectedIcon;
  bool _isSaving = false;

  static const List<Color> _colorOptions = [
    Color(0xFF10B981),
    Color(0xFF0EA5E9),
    Color(0xFF8B5CF6),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFFEF4444),
  ];

  static const List<IconData> _iconOptions = [
    Icons.savings_rounded,
    Icons.laptop_mac_rounded,
    Icons.flight_takeoff_rounded,
    Icons.directions_car_rounded,
    Icons.home_rounded,
    Icons.shopping_bag_rounded,
    Icons.school_rounded,
    Icons.fitness_center_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final goal = widget.existingGoal;
    if (goal != null) {
      _nameController.text = goal.name;
      _targetAmountController.text = goal.targetAmount.toStringAsFixed(0);
      _savedAmountController.text = goal.savedAmount.toStringAsFixed(0);
      _targetDate = goal.targetDate;
      _selectedColorValue = goal.colorValue;
      _selectedIcon = goal.icon;
    } else {
      _targetDate = DateTime.now().add(const Duration(days: 90));
      _selectedColorValue = _colorOptions.first.toARGB32();
      _selectedIcon = _iconOptions.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    _savedAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _saveGoal() async {
    final name = _nameController.text.trim();
    final targetAmt = double.tryParse(_targetAmountController.text.trim().replaceAll(',', ''));
    final savedAmt = double.tryParse(_savedAmountController.text.trim().replaceAll(',', '')) ?? 0.0;

    if (name.isEmpty || targetAmt == null || targetAmt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid goal name and target amount.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final initialNote = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : 'Initial savings for $name';

    final initialContributions = widget.existingGoal?.contributions ??
        (savedAmt > 0
            ? [
                SavingsContribution(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  amount: savedAmt,
                  date: DateTime.now(),
                  note: initialNote,
                )
              ]
            : const <SavingsContribution>[]);

    final goalToSave = SavingsGoalEntity(
      id: widget.existingGoal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      targetAmount: targetAmt,
      savedAmount: savedAmt,
      targetDate: _targetDate,
      createdAt: widget.existingGoal?.createdAt ?? DateTime.now(),
      iconCodePoint: _selectedIcon.codePoint,
      iconFontFamily: _selectedIcon.fontFamily,
      colorValue: _selectedColorValue,
      isCompleted: savedAmt >= targetAmt,
      contributions: initialContributions,
    );

    if (widget.existingGoal != null) {
      await ref.read(savingsGoalControllerProvider.notifier).updateGoal(goalToSave);
    } else {
      await ref.read(savingsGoalControllerProvider.notifier).addGoal(goalToSave);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final isEditing = widget.existingGoal != null;

    return Scaffold(
      backgroundColor: fp.background,
      appBar: FinPilotAppBar(
        title: isEditing ? 'Edit Savings Goal' : 'Create Savings Goal',
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: fp.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ResponsiveContainer(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinPilotCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FinPilotTextField(
                        label: 'Goal Name',
                        hintText: 'e.g. Emergency Fund, MacBook Pro, Vacation',
                        controller: _nameController,
                        prefixIcon: Icons.savings_outlined,
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        label: 'Target Amount (${CurrencyFormatter.defaultSymbol})',
                        hintText: '50000',
                        controller: _targetAmountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        prefixIcon: Icons.flag_outlined,
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        label: isEditing
                            ? 'Current Saved Amount (${CurrencyFormatter.defaultSymbol})'
                            : 'Initial Saved Amount (${CurrencyFormatter.defaultSymbol})',
                        hintText: '0',
                        controller: _savedAmountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        prefixIcon: Icons.account_balance_wallet_outlined,
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        label: 'Notes (Optional)',
                        hintText: 'e.g. Setting aside ₹500/day',
                        controller: _notesController,
                        prefixIcon: Icons.edit_note_rounded,
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap16,
                FinPilotCard(
                  onTap: _pickTargetDate,
                  padding: FinPilotSpacing.compactCardPadding,
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: fp.primary, size: 20),
                      FinPilotSpacing.gap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Target Date', style: FinPilotTypography.caption(fp.textSecondary)),
                            Text(
                              DateFormatter.formatFull(_targetDate),
                              style: FinPilotTypography.body(fp.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      Text('Change', style: FinPilotTypography.label(fp.primary)),
                    ],
                  ),
                ),
                FinPilotSpacing.gap16,
                FinPilotCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Icon', style: FinPilotTypography.label(fp.textSecondary)),
                      FinPilotSpacing.gap12,
                      Wrap(
                        spacing: FinPilotSpacing.s8,
                        runSpacing: FinPilotSpacing.s8,
                        children: _iconOptions.map((iconData) {
                          final isSelected = _selectedIcon.codePoint == iconData.codePoint;
                          final accent = Color(_selectedColorValue);
                          return InkWell(
                            onTap: () => setState(() => _selectedIcon = iconData),
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                            child: Container(
                              padding: const EdgeInsets.all(FinPilotSpacing.s12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? accent.withValues(alpha: 0.16)
                                    : fp.secondaryBackground,
                                borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                                border: Border.all(
                                  color: isSelected ? accent : fp.border,
                                ),
                              ),
                              child: Icon(
                                iconData,
                                color: isSelected ? accent : fp.textSecondary,
                                size: 22,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      FinPilotSpacing.gap20,
                      Text('Accent Color', style: FinPilotTypography.label(fp.textSecondary)),
                      FinPilotSpacing.gap12,
                      Wrap(
                        spacing: FinPilotSpacing.s12,
                        runSpacing: FinPilotSpacing.s12,
                        children: _colorOptions.map((c) {
                          final isSelected = _selectedColorValue == c.toARGB32();
                          return InkWell(
                            onTap: () => setState(() => _selectedColorValue = c.toARGB32()),
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? fp.textPrimary : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap24,
                FinPilotButton(
                  label: isEditing ? 'Update Goal' : 'Create Goal',
                  icon: Icons.check_rounded,
                  expand: true,
                  isLoading: _isSaving,
                  onPressed: _saveGoal,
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
