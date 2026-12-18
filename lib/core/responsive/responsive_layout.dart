import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';

/// Adaptive layout thresholds (logical pixels).
enum ScreenTier {
  compactMobile, // 0 - 359
  standardMobile, // 360 - 599
  tablet, // 600 - 899
  compactDesktop, // 900 - 1199
  largeDesktop, // 1200+
}

abstract class ResponsiveBreakpoints {
  static const double compactMobileMax = 359.0;
  static const double standardMobileMax = 599.0;
  static const double tabletMax = 899.0;
  static const double compactDesktopMax = 1199.0;

  static ScreenTier fromWidth(double width) {
    if (width <= compactMobileMax) return ScreenTier.compactMobile;
    if (width <= standardMobileMax) return ScreenTier.standardMobile;
    if (width <= tabletMax) return ScreenTier.tablet;
    if (width <= compactDesktopMax) return ScreenTier.compactDesktop;
    return ScreenTier.largeDesktop;
  }
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  Orientation get screenOrientation => MediaQuery.orientationOf(this);
  bool get isLandscape => screenOrientation == Orientation.landscape;
  bool get disableAnimations => MediaQuery.disableAnimationsOf(this);

  ScreenTier get screenTier => ResponsiveBreakpoints.fromWidth(screenWidth);
  bool get isCompactMobile => screenTier == ScreenTier.compactMobile;
  bool get isMobile =>
      screenTier == ScreenTier.compactMobile || screenTier == ScreenTier.standardMobile;
  bool get isTablet => screenTier == ScreenTier.tablet;
  bool get isDesktop =>
      screenTier == ScreenTier.compactDesktop || screenTier == ScreenTier.largeDesktop;
  bool get isLargeDesktop => screenTier == ScreenTier.largeDesktop;

  double get horizontalPadding {
    switch (screenTier) {
      case ScreenTier.compactMobile:
        return FinPilotSpacing.s12;
      case ScreenTier.standardMobile:
        return FinPilotSpacing.s16;
      case ScreenTier.tablet:
        return FinPilotSpacing.s24;
      case ScreenTier.compactDesktop:
        return FinPilotSpacing.s24;
      case ScreenTier.largeDesktop:
        return FinPilotSpacing.s32;
    }
  }
}

/// Adaptive builder that selects mobile, tablet, or desktop layouts cleanly
/// using `LayoutBuilder` rather than fixed screen assumptions.
class ResponsiveLayout extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenTier tier, BoxConstraints constraints) builder;

  const ResponsiveLayout({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final tier = ResponsiveBreakpoints.fromWidth(width);
        return builder(context, tier, constraints);
      },
    );
  }
}

/// Centers content on wide desktop screens and enforces maximum readable width
/// with adaptive horizontal padding.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = FinPilotSpacing.maxDesktopContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: context.horizontalPadding,
                vertical: FinPilotSpacing.s20,
              ),
          child: child,
        ),
      ),
    );
  }
}

/// Adaptive multi-column grid that computes item widths from available space
/// to prevent RenderFlex overflow on any viewport or text scale.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 4,
    this.spacing = FinPilotSpacing.s16,
    this.runSpacing = FinPilotSpacing.s16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tier = ResponsiveBreakpoints.fromWidth(constraints.maxWidth);
        final int cols;
        switch (tier) {
          case ScreenTier.compactMobile:
          case ScreenTier.standardMobile:
            cols = mobileColumns;
            break;
          case ScreenTier.tablet:
            cols = tabletColumns;
            break;
          case ScreenTier.compactDesktop:
          case ScreenTier.largeDesktop:
            cols = desktopColumns;
            break;
        }

        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final itemWidth = (constraints.maxWidth - (spacing * (cols - 1))) / cols;
        final safeWidth = itemWidth > 0 ? itemWidth.clamp(64.0, constraints.maxWidth) : constraints.maxWidth;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children
              .map((child) => SizedBox(width: safeWidth, child: child))
              .toList(),
        );
      },
    );
  }
}
