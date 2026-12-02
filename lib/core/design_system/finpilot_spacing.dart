import 'package:flutter/material.dart';

/// Consistent 4dp-based spacing and radius tokens for FinPilot 2.0.
abstract class FinPilotSpacing {
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusPill = 999.0;

  static const double minTouchTarget = 48.0;
  static const double maxDesktopContentWidth = 1360.0;

  static const SizedBox gap4 = SizedBox(width: s4, height: s4);
  static const SizedBox gap8 = SizedBox(width: s8, height: s8);
  static const SizedBox gap12 = SizedBox(width: s12, height: s12);
  static const SizedBox gap16 = SizedBox(width: s16, height: s16);
  static const SizedBox gap20 = SizedBox(width: s20, height: s20);
  static const SizedBox gap24 = SizedBox(width: s24, height: s24);
  static const SizedBox gap32 = SizedBox(width: s32, height: s32);
  static const SizedBox gap40 = SizedBox(width: s40, height: s40);
  static const SizedBox gap48 = SizedBox(width: s48, height: s48);

  static const EdgeInsets cardPadding = EdgeInsets.all(s20);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(s16);
}
