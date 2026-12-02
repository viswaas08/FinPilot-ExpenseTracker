import 'package:flutter/material.dart';

/// Complete typography scale for the FINPILOT QUANTUM FINANCE DESIGN SYSTEM.
/// Uses Inter / Manrope with tabular numerals (`FontFeature.tabularFigures()`)
/// for all monetary amounts.
abstract class FinPilotTypography {
  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = ['Manrope', 'Roboto', 'sans-serif'];

  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  static TextStyle display(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9,
        height: 1.15,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading1(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.2,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading2(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle heading3(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle title(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.35,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.1,
        height: 1.45,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle bodySmall(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.4,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle label(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        height: 1.3,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle financialNumber(
    Color color, {
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: -0.6,
        height: 1.15,
        color: color,
        fontFeatures: tabularFigures,
        decoration: TextDecoration.none,
      );
}
