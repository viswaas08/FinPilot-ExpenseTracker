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
    background: Color(0xFF0F1123),
    secondaryBackground: Color(0xFF1A1D36),
    surface: Color(0xFF171932),
    elevatedSurface: Color(0xFF222647),
    primary: Color(0xFF5B4FE9),
    secondaryAccent: Color(0xFF0890FE),
    softAccent: Color(0xFF2A285B),
    textPrimary: Color(0xFFF4F5FB),
    textSecondary: Color(0xFF9CA0BA),
    textMuted: Color(0xFF6E7391),
    border: Color(0xFF2A2E52),
    success: Color(0xFF4DC9A4),
    warning: Color(0xFFFFAF2A),
    error: Color(0xFFFF6B86),
    income: Color(0xFF6C63FF),
    expense: Color(0xFFFF6B86),
  );

  static const FinPilotColors light = FinPilotColors(
    background: Color(0xFFFFFFFF),
    secondaryBackground: Color(0xFFF2F1F9),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFF8F7FD),
    primary: Color(0xFF3629B7),
    secondaryAccent: Color(0xFF0890FE),
    softAccent: Color(0xFFEDEAF8),
    textPrimary: Color(0xFF343434),
    textSecondary: Color(0xFF898989),
    textMuted: Color(0xFF979797),
    border: Color(0xFFE5E5EC),
    success: Color(0xFF4DC9A4),
    warning: Color(0xFFFFAF2A),
    error: Color(0xFFFF4267),
    income: Color(0xFF3629B7),
    expense: Color(0xFFFF4267),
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
