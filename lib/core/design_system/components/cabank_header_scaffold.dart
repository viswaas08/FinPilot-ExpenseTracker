import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';

/// Signature CaBank / FinPay curved Royal Indigo (`#3629B7`) header
/// paired with a rounded `30px` surface content sheet.
class CaBankHeaderScaffold extends StatelessWidget {
  final String? title;
  final Widget? headerContent;
  final Widget body;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final double headerHeight;
  final Color? headerColor;

  const CaBankHeaderScaffold({
    super.key,
    this.title,
    this.headerContent,
    required this.body,
    this.onBack,
    this.actions,
    this.headerHeight = 108,
    this.headerColor,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final topColor = headerColor ?? const Color(0xFF3629B7);

    return Scaffold(
      backgroundColor: topColor,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              constraints: BoxConstraints(minHeight: headerHeight - 36),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: headerContent ??
                  Row(
                    children: [
                      if (onBack != null)
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          tooltip: 'Back',
                          onPressed: onBack,
                        ),
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FinPilotTypography.heading3(Colors.white).copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (actions != null) ...actions!,
                    ],
                  ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: fp.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              clipBehavior: Clip.antiAlias,
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

/// Soft lavender circular illustration badge with floating colored dots,
/// matching the CaBank Sign In / Sign Up / Empty State aesthetic.
class CaBankIllustrationBadge extends StatelessWidget {
  final IconData icon;
  final double size;

  const CaBankIllustrationBadge({
    super.key,
    required this.icon,
    this.size = 156,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final haloColor = isDark ? fp.elevatedSurface : const Color(0xFFF2F1F9);

    return SizedBox(
      width: size + 56,
      height: size + 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: haloColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: size * 0.46,
                height: size * 0.46,
                decoration: BoxDecoration(
                  color: fp.primary,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: fp.primary.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: size * 0.24),
              ),
            ),
          ),
          // Floating CaBank accent dots
          Positioned(
            top: 6,
            left: (size + 56) * 0.36,
            child: _dot(10, const Color(0xFF3629B7)),
          ),
          Positioned(
            top: 28,
            right: 12,
            child: _dot(22, const Color(0xFFFF4267)),
          ),
          Positioned(
            left: 16,
            top: size * 0.44,
            child: _dot(10, const Color(0xFF4DC9A4)),
          ),
          Positioned(
            bottom: 16,
            left: 34,
            child: _dot(18, const Color(0xFFFFAF2A)),
          ),
          Positioned(
            bottom: 24,
            right: 26,
            child: _dot(10, const Color(0xFF0890FE)),
          ),
        ],
      ),
    );
  }

  Widget _dot(double diameter, Color color) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
