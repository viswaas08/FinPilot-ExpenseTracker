import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/features/categories/domain/entities/transaction_category.dart';
import 'package:expense_tracker/features/categories/presentation/controllers/category_controller.dart';
import 'package:expense_tracker/features/expenses/domain/entities/category_entity.dart';

class CategorySelectorGrid extends ConsumerWidget {
  final CategoryEntity selectedCategory;
  final bool isIncome;
  final ValueChanged<CategoryEntity> onSelected;
  final VoidCallback? onManageCategories;

  const CategorySelectorGrid({
    super.key,
    required this.selectedCategory,
    required this.isIncome,
    required this.onSelected,
    this.onManageCategories,
  });

  List<CategoryEntity> _buildCategories(List<TransactionCategory> customCats) {
    final Map<String, CategoryEntity> byId = {};

    for (final cat in CategoryEntity.defaultCategories) {
      byId[cat.id] = cat;
    }

    for (final c in customCats) {
      byId[c.id] = CategoryEntity(
        id: c.id,
        name: c.name,
        icon: c.icon,
        color: c.color,
      );
    }

    if (!byId.containsKey(selectedCategory.id)) {
      byId[selectedCategory.id] = selectedCategory;
    }

    final all = byId.values.toList();
    // Distinguish expense vs income categories by ordering relevant ones first
    if (isIncome) {
      all.sort((a, b) {
        final aScore = (a.id == 'salary' || a.name.toLowerCase().contains('income')) ? 0 : 1;
        final bScore = (b.id == 'salary' || b.name.toLowerCase().contains('income')) ? 0 : 1;
        return aScore.compareTo(bScore);
      });
    } else {
      all.sort((a, b) {
        final aScore = a.id == 'salary' ? 1 : 0;
        final bScore = b.id == 'salary' ? 1 : 0;
        return aScore.compareTo(bScore);
      });
    }
    return all;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fp = context.fpColors;
    final categoryState = ref.watch(categoryControllerProvider);
    final categories = _buildCategories(categoryState.categories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isIncome ? 'Income Category' : 'Expense Category',
                style: FinPilotTypography.label(fp.textSecondary),
              ),
            ),
            if (onManageCategories != null)
              TextButton(
                onPressed: onManageCategories,
                child: const Text('Manage'),
              ),
          ],
        ),
        FinPilotSpacing.gap8,
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final int cols = width >= 640
                ? 4
                : (width >= 400 ? 3 : 2);
            const spacing = FinPilotSpacing.s8;
            final itemWidth = (width - (spacing * (cols - 1))) / cols;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: categories.map((cat) {
                final isSelected = cat.id == selectedCategory.id;
                return SizedBox(
                  width: itemWidth,
                  child: _CategoryTile(
                    category: cat,
                    isSelected: isSelected,
                    onTap: () => onSelected(cat),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryEntity category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Semantics(
      selected: isSelected,
      button: true,
      label: '${category.name} category',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
        child: AnimatedContainer(
          duration: context.disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(
            horizontal: FinPilotSpacing.s8,
            vertical: FinPilotSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? category.color.withValues(alpha: 0.14)
                : fp.secondaryBackground,
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
            border: Border.all(
              color: isSelected ? category.color.withValues(alpha: 0.65) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: isSelected ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                    ),
                    child: Icon(
                      category.icon,
                      size: 18,
                      color: category.color,
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: category.color,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              FinPilotSpacing.gap8,
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: FinPilotTypography.caption(
                  isSelected ? fp.textPrimary : fp.textSecondary,
                ).copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
