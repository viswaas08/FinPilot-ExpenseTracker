import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';

/// Centralized color tokens aligned with the FINPILOT QUANTUM FINANCE DESIGN SYSTEM.
/// New code should prefer `context.fpColors` for automatic light/dark adaptation.
abstract class AppColors {
  // Primary Emerald Brand Tokens
  static const Color primary = Color(0xFF10B981);
  static const Color primaryLightMode = Color(0xFF059669);
  static const Color secondaryAccent = Color(0xFF34D399);
  static const Color softAccentDark = Color(0xFFA7F3D0);
  static const Color softAccentLight = Color(0xFFD1FAE5);

  // Backward-compatible brand aliases mapped to FinPilot Quantum Emerald
  static const Color bluePrimary = primary;
  static const Color blueHover = Color(0xFF059669);
  static const Color blueLight = secondaryAccent;
  static const Color blueSoft = softAccentLight;
  static const Color blueMuted = secondaryAccent;
  static const Color blueDark = Color(0xFF047857);

  // Dark Mode Surfaces
  static const Color background = Color(0xFF101820);
  static const Color secondaryBackground = Color(0xFF141F29);
  static const Color surface = Color(0xFF182630);
  static const Color card = surface;
  static const Color elevatedSurface = Color(0xFF20313C);

  // Semantic Status
  static const Color primaryVariant = secondaryAccent;
  static const Color secondary = secondaryAccent;
  static const Color tertiary = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFF87171);

  // Dark Text & Borders
  static const Color primaryText = Color(0xFFF1F5F9);
  static const Color secondaryText = Color(0xFF94A3B8);
  static const Color mutedText = Color(0xFF64748B);
  static const Color border = Color(0xFF2B3A45);
  static const Color divider = border;

  // Semantic Financial Aliases
  static const Color income = Color(0xFF10B981);
  static const Color expense = Color(0xFFF87171);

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
  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSecondaryBackground = Color(0xFFF1F5F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF17212B);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightSuccess = Color(0xFF059669);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightError = Color(0xFFDC2626);

  // Legacy Gold aliases mapped cleanly
  static const Color goldPrimary = primary;
  static const Color goldBright = secondaryAccent;
  static const Color goldLight = secondaryAccent;
  static const Color goldDark = primaryLightMode;
  static const Color goldAccent = secondaryAccent;
  static const Color goldMuted = secondaryAccent;
  static const Color goldBorder = border;
  static const Color goldGlow = Colors.transparent;

  // Subtle functional gradients (restrained usage)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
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
