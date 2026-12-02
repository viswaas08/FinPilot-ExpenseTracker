import 'package:flutter/material.dart';

/// Semantic color tokens for the FINPILOT QUANTUM FINANCE DESIGN SYSTEM.
/// Consumed via `Theme.of(context).extension<FinPilotColors>()` or `context.fpColors`.
@immutable
class FinPilotColors extends ThemeExtension<FinPilotColors> {
  final Color background;
  final Color secondaryBackground;
  final Color surface;
  final Color elevatedSurface;
  final Color primary;
  final Color secondaryAccent;
  final Color softAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color income;
  final Color expense;

  const FinPilotColors({
    required this.background,
    required this.secondaryBackground,
    required this.surface,
    required this.elevatedSurface,
    required this.primary,
    required this.secondaryAccent,
    required this.softAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.income,
    required this.expense,
  });

  static const FinPilotColors dark = FinPilotColors(
    background: Color(0xFF101820),
    secondaryBackground: Color(0xFF141F29),
    surface: Color(0xFF182630),
    elevatedSurface: Color(0xFF20313C),
    primary: Color(0xFF10B981),
    secondaryAccent: Color(0xFF34D399),
    softAccent: Color(0xFFA7F3D0),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    border: Color(0xFF2B3A45),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFF87171),
    income: Color(0xFF10B981),
    expense: Color(0xFFF87171),
  );

  static const FinPilotColors light = FinPilotColors(
    background: Color(0xFFF7F9FC),
    secondaryBackground: Color(0xFFF1F5F9),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFF8FAFC),
    primary: Color(0xFF059669),
    secondaryAccent: Color(0xFF10B981),
    softAccent: Color(0xFFD1FAE5),
    textPrimary: Color(0xFF17212B),
    textSecondary: Color(0xFF64748B),
    textMuted: Color(0xFF94A3B8),
    border: Color(0xFFE2E8F0),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    error: Color(0xFFDC2626),
    income: Color(0xFF059669),
    expense: Color(0xFFDC2626),
  );

  @override
  FinPilotColors copyWith({
    Color? background,
    Color? secondaryBackground,
    Color? surface,
    Color? elevatedSurface,
    Color? primary,
    Color? secondaryAccent,
    Color? softAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
    Color? income,
    Color? expense,
  }) {
    return FinPilotColors(
      background: background ?? this.background,
      secondaryBackground: secondaryBackground ?? this.secondaryBackground,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      primary: primary ?? this.primary,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      softAccent: softAccent ?? this.softAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }

  @override
  FinPilotColors lerp(ThemeExtension<FinPilotColors>? other, double t) {
    if (other is! FinPilotColors) return this;
    return FinPilotColors(
      background: Color.lerp(background, other.background, t)!,
      secondaryBackground: Color.lerp(secondaryBackground, other.secondaryBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
      softAccent: Color.lerp(softAccent, other.softAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
    );
  }
}

extension FinPilotThemeContext on BuildContext {
  FinPilotColors get fpColors =>
      Theme.of(this).extension<FinPilotColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? FinPilotColors.dark
          : FinPilotColors.light);

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
