import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';

abstract class AppTheme {
  static ThemeData get lightTheme => _buildTheme(Brightness.light, FinPilotColors.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark, FinPilotColors.dark);

  static ThemeData _buildTheme(Brightness brightness, FinPilotColors fp) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: fp.primary,
      onPrimary: Colors.white,
      secondary: fp.secondaryAccent,
      onSecondary: isDark ? fp.background : Colors.white,
      tertiary: fp.warning,
      onTertiary: Colors.white,
      error: fp.error,
      onError: Colors.white,
      surface: fp.surface,
      onSurface: fp.textPrimary,
      surfaceContainerHighest: fp.secondaryBackground,
      outline: fp.border,
    );

    final baseTextTheme = GoogleFonts.poppinsTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: fp.background,
      fontFamily: FinPilotTypography.fontFamily,
      fontFamilyFallback: FinPilotTypography.fontFamilyFallback,
      extensions: <ThemeExtension<dynamic>>[fp],
      textTheme: baseTextTheme.copyWith(
        displayLarge: FinPilotTypography.display(fp.textPrimary),
        headlineLarge: FinPilotTypography.heading1(fp.textPrimary),
        headlineMedium: FinPilotTypography.heading2(fp.textPrimary),
        headlineSmall: FinPilotTypography.heading3(fp.textPrimary),
        titleLarge: FinPilotTypography.title(fp.textPrimary),
        titleMedium: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15),
        bodyLarge: FinPilotTypography.body(fp.textPrimary),
        bodyMedium: FinPilotTypography.bodySmall(fp.textSecondary),
        labelLarge: FinPilotTypography.label(fp.textPrimary),
        bodySmall: FinPilotTypography.caption(fp.textSecondary),
      ),
      dividerTheme: DividerThemeData(
        color: fp.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: fp.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: fp.textPrimary),
        titleTextStyle: FinPilotTypography.heading3(fp.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: fp.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusLg),
          side: BorderSide(color: fp.border, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fp.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusXl),
          side: BorderSide(color: fp.border, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: fp.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(FinPilotSpacing.radiusXl)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? fp.secondaryBackground : fp.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FinPilotSpacing.s16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: isDark ? fp.border : const Color(0xFFCBCBCB), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: isDark ? fp.border : const Color(0xFFCBCBCB), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: fp.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: fp.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: fp.error, width: 1.8),
        ),
        hintStyle: FinPilotTypography.bodySmall(fp.textMuted),
        labelStyle: FinPilotTypography.label(fp.textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: fp.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(FinPilotSpacing.minTouchTarget, FinPilotSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: FinPilotSpacing.s20,
            vertical: FinPilotSpacing.s12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: FinPilotTypography.label(Colors.white).copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fp.textPrimary,
          minimumSize: const Size(FinPilotSpacing.minTouchTarget, FinPilotSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: FinPilotSpacing.s20,
            vertical: FinPilotSpacing.s12,
          ),
          side: BorderSide(color: fp.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: fp.primary,
          minimumSize: const Size(FinPilotSpacing.minTouchTarget, FinPilotSpacing.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(FinPilotSpacing.minTouchTarget, FinPilotSpacing.minTouchTarget),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: fp.surface,
        indicatorColor: fp.primary.withValues(alpha: 0.14),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? fp.primary : fp.textSecondary, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return FinPilotTypography.caption(selected ? fp.primary : fp.textSecondary)
              .copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: fp.elevatedSurface,
        contentTextStyle: FinPilotTypography.bodySmall(fp.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
          side: BorderSide(color: fp.border),
        ),
      ),
    );
  }
}
