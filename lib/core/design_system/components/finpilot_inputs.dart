import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';

enum FinPilotButtonVariant { primary, secondary, outline, danger, ghost }

/// Accessible button with 48dp minimum touch target and consistent loading state.
class FinPilotButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FinPilotButtonVariant variant;
  final bool isLoading;
  final bool expand;

  const FinPilotButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = FinPilotButtonVariant.primary,
    this.isLoading = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    Color bg;
    Color fg;
    BorderSide? side;

    switch (variant) {
      case FinPilotButtonVariant.primary:
        bg = fp.primary;
        fg = Colors.white;
        side = null;
        break;
      case FinPilotButtonVariant.secondary:
        bg = fp.elevatedSurface;
        fg = fp.textPrimary;
        side = BorderSide(color: fp.border);
        break;
      case FinPilotButtonVariant.outline:
        bg = Colors.transparent;
        fg = fp.textPrimary;
        side = BorderSide(color: fp.border);
        break;
      case FinPilotButtonVariant.danger:
        bg = fp.error;
        fg = Colors.white;
        side = null;
        break;
      case FinPilotButtonVariant.ghost:
        bg = Colors.transparent;
        fg = fp.primary;
        side = null;
        break;
    }

    final child = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                FinPilotSpacing.gap8,
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.label(fg).copyWith(fontSize: 14),
                ),
              ),
            ],
          );

    final btn = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withValues(alpha: 0.5),
        elevation: 0,
        minimumSize: const Size(FinPilotSpacing.minTouchTarget, FinPilotSpacing.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: FinPilotSpacing.s20,
          vertical: FinPilotSpacing.s12,
        ),
        side: side,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
        ),
      ),
      child: child,
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: btn);
    }
    return btn;
  }
}

/// Accessible text input field using semantic FinPilot tokens.
class FinPilotTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const FinPilotTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: FinPilotTypography.label(fp.textSecondary)),
          FinPilotSpacing.gap8,
        ],
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          style: FinPilotTypography.body(fp.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20, color: fp.textSecondary) : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Search field with clear action and accessible minimum touch target.
class FinPilotSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  const FinPilotSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search transactions...',
    this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final hasText = controller != null && controller!.text.isNotEmpty;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: FinPilotTypography.body(fp.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: fp.textSecondary),
        suffixIcon: hasText
            ? IconButton(
                tooltip: 'Clear search',
                icon: Icon(Icons.close_rounded, size: 18, color: fp.textSecondary),
                onPressed: () {
                  controller?.clear();
                  onClear?.call();
                },
              )
            : null,
      ),
    );
  }
}
