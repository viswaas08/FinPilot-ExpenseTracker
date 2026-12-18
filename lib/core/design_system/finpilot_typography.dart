import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Complete typography scale for the FinPilot x CaBank Design System.
/// Uses Poppins with tabular numerals (`FontFeature.tabularFigures()`)
/// for all monetary amounts.
abstract class FinPilotTypography {
  static const String fontFamily = 'Poppins';
  static const List<String> fontFamilyFallback = ['Inter', 'Roboto', 'sans-serif'];

  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  static TextStyle display(Color color) => GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading1(Color color) => GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.2,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading2(Color color) => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.25,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading3(Color color) => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle title(Color color) => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
        height: 1.35,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle body(Color color) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.45,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle bodySmall(Color color) => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.4,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle label(Color color) => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle caption(Color color) => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle financialNumber(
    Color color, {
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: -0.4,
        height: 1.15,
        color: color,
        fontFeatures: tabularFigures,
        decoration: TextDecoration.none,
      );
}
