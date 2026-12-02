import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';
import 'package:expense_tracker/core/design_system/components/finpilot_inputs.dart';

/// Responsive, theme-aware dialog following FinPilot Quantum Finance tokens.
class FinPilotDialog extends StatelessWidget {
  final String title;
  final String? message;
  final Widget? content;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final bool isDanger;

  const FinPilotDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.onConfirm,
    this.isDanger = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    String? message,
    Widget? content,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDanger = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => FinPilotDialog(
        title: title,
        message: message,
        content: content,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDanger: isDanger,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Dialog(
      backgroundColor: fp.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusXl),
        side: BorderSide(color: fp.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: FinPilotSpacing.cardPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: FinPilotTypography.heading3(fp.textPrimary)),
              if (message != null) ...[
                FinPilotSpacing.gap12,
                Text(message!, style: FinPilotTypography.bodySmall(fp.textSecondary)),
              ],
              if (content != null) ...[
                FinPilotSpacing.gap16,
                content!,
              ],
              FinPilotSpacing.gap24,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FinPilotButton(
                    label: cancelLabel,
                    variant: FinPilotButtonVariant.ghost,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  FinPilotSpacing.gap8,
                  FinPilotButton(
                    label: confirmLabel,
                    variant: isDanger
                        ? FinPilotButtonVariant.danger
                        : FinPilotButtonVariant.primary,
                    onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Adaptive bottom sheet / centered modal helper.
class FinPilotBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;

  const FinPilotBottomSheet({
    super.key,
    required this.title,
    required this.child,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FinPilotBottomSheet(title: title, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: FinPilotSpacing.s20,
          right: FinPilotSpacing.s20,
          top: FinPilotSpacing.s16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + FinPilotSpacing.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: fp.border,
                  borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                ),
              ),
            ),
            FinPilotSpacing.gap16,
            Row(
              children: [
                Expanded(
                  child: Text(title, style: FinPilotTypography.heading3(fp.textPrimary)),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: fp.textSecondary),
                ),
              ],
            ),
            FinPilotSpacing.gap12,
            Flexible(child: SingleChildScrollView(child: child)),
          ],
        ),
      ),
    );
  }
}
