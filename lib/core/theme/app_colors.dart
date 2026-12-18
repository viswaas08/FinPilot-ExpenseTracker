import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';

/// Centralized color tokens aligned with the FINPILOT QUANTUM FINANCE DESIGN SYSTEM.
/// New code should prefer `context.fpColors` for automatic light/dark adaptation.
abstract class AppColors {
  // CaBank / FinPay Primary Royal Indigo Brand Tokens
  static const Color primary = Color(0xFF3629B7);
  static const Color primaryLightMode = Color(0xFF3629B7);
  static const Color secondaryAccent = Color(0xFF0890FE);
  static const Color softAccentDark = Color(0xFF2A285B);
  static const Color softAccentLight = Color(0xFFF2F1F9);

  // Backward-compatible brand aliases
  static const Color bluePrimary = primary;
  static const Color blueHover = Color(0xFF2A1F9E);
  static const Color blueLight = secondaryAccent;
  static const Color blueSoft = softAccentLight;
  static const Color blueMuted = secondaryAccent;
  static const Color blueDark = Color(0xFF1C1566);

  // Dark Mode Surfaces
  static const Color background = Color(0xFF0F1123);
  static const Color secondaryBackground = Color(0xFF1A1D36);
  static const Color surface = Color(0xFF171932);
  static const Color card = surface;
  static const Color elevatedSurface = Color(0xFF222647);

  // Semantic Status
  static const Color primaryVariant = Color(0xFF5B4FE9);
  static const Color secondary = secondaryAccent;
  static const Color tertiary = Color(0xFFFFAF2A);
  static const Color success = Color(0xFF4DC9A4);
  static const Color warning = Color(0xFFFFAF2A);
  static const Color error = Color(0xFFFF4267);

  // Dark Text & Borders
  static const Color primaryText = Color(0xFFF4F5FB);
  static const Color secondaryText = Color(0xFF9CA0BA);
  static const Color mutedText = Color(0xFF6E7391);
  static const Color border = Color(0xFF2A2E52);
  static const Color divider = border;

  // Semantic Financial Aliases
  static const Color income = Color(0xFF3629B7);
  static const Color expense = Color(0xFFFF4267);

  // Legacy aliases
  static const Color fintechBackground = background;
  static const Color fintechSurface = surface;
  static const Color fintechElevated = elevatedSurface;
  static const Color fintechBorder = border;
  static const Color fintechPrimary = primary;
  static const Color fintechIncome = income;
  static const Color fintechExpense = expense;
  static const Color fintechTextPrimary = primaryText;
  static const Color fintechTextSecondary = secondaryText;

  static const Color darkBackground = background;
  static const Color darkSurface = surface;
  static const Color darkSurfaceVariant = elevatedSurface;
  static const Color darkCard = card;
  static const Color darkTextPrimary = primaryText;
  static const Color darkTextSecondary = secondaryText;
  static const Color darkTextMuted = mutedText;
  static const Color darkBorder = border;

  // Light Mode Surfaces & Text
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSecondaryBackground = Color(0xFFF2F1F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF2F1F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF343434);
  static const Color lightTextSecondary = Color(0xFF898989);
  static const Color lightTextMuted = Color(0xFF979797);
  static const Color lightBorder = Color(0xFFE5E5EC);
  static const Color lightSuccess = Color(0xFF4DC9A4);
  static const Color lightWarning = Color(0xFFFFAF2A);
  static const Color lightError = Color(0xFFFF4267);

  // Legacy Gold aliases mapped cleanly
  static const Color goldPrimary = primary;
  static const Color goldBright = secondaryAccent;
  static const Color goldLight = secondaryAccent;
  static const Color goldDark = blueDark;
  static const Color goldAccent = secondaryAccent;
  static const Color goldMuted = secondaryAccent;
  static const Color goldBorder = border;
  static const Color goldGlow = Colors.transparent;

  // Subtle functional gradients (restrained usage)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3629B7), Color(0xFF5B4FE9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = primaryGradient;
  static const LinearGradient goldGradient = primaryGradient;

  static const LinearGradient goldCardGradient = LinearGradient(
    colors: [Color(0xFF182630), Color(0xFF101820)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient titaniumBackgroundGradient = LinearGradient(
    colors: [Color(0xFF141F29), Color(0xFF101820)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [Color(0xFFF87171), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF182630), Color(0xFF141F29)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static FinPilotColors of(BuildContext context) => context.fpColors;
}
