import 'package:flutter/material.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';
import 'package:expense_tracker/core/design_system/components/finpilot_states.dart';

class FinPilotNavDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String? badge;

  const FinPilotNavDestination({
    required this.label,
    required this.icon,
    IconData? activeIcon,
    this.badge,
  }) : activeIcon = activeIcon ?? icon;
}

class FinPilotAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showSyncIndicator;
  final VoidCallback? onSyncTap;

  const FinPilotAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showSyncIndicator = true,
    this.onSyncTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Container(
      height: 64 + MediaQuery.paddingOf(context).top,
      decoration: BoxDecoration(
        color: fp.surface,
        border: Border(bottom: BorderSide(color: fp.border, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: FinPilotSpacing.s16),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                FinPilotSpacing.gap12,
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FinPilotTypography.heading3(fp.textPrimary),
                ),
              ),
              if (showSyncIndicator) ...[
                SyncStatusIndicator(
                  compact: MediaQuery.sizeOf(context).width < 420,
                  onTap: onSyncTap,
                ),
                FinPilotSpacing.gap8,
              ],
              if (actions != null) ...actions!,
            ],
          ),
        ),
      ),
    );
  }
}

class FinPilotSidebar extends StatelessWidget {
  final List<FinPilotNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? header;
  final Widget? footer;
  final double width;

  const FinPilotSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.header,
    this.footer,
    this.width = 248,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: fp.surface,
        border: Border(right: BorderSide(color: fp.border, width: 1)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) header!,
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s12,
                  vertical: FinPilotSpacing.s16,
                ),
                itemCount: destinations.length,
                separatorBuilder: (_, __) => FinPilotSpacing.gap4,
                itemBuilder: (context, index) {
                  final dest = destinations[index];
                  final selected = index == selectedIndex;

                  return InkWell(
                    onTap: () => onDestinationSelected(index),
                    borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: FinPilotSpacing.minTouchTarget),
                      padding: const EdgeInsets.symmetric(
                        horizontal: FinPilotSpacing.s12,
                        vertical: FinPilotSpacing.s12,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? fp.primary.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
                        border: Border.all(
                          color: selected
                              ? fp.primary.withValues(alpha: 0.35)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected ? dest.activeIcon : dest.icon,
                            size: 20,
                            color: selected ? fp.primary : fp.textSecondary,
                          ),
                          FinPilotSpacing.gap12,
                          Expanded(
                            child: Text(
                              dest.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FinPilotTypography.label(
                                selected ? fp.primary : fp.textPrimary,
                              ).copyWith(
                                fontSize: 14,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (dest.badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: fp.primary,
                                borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                              ),
                              child: Text(
                                dest.badge!,
                                style: FinPilotTypography.caption(Colors.white).copyWith(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

class FinPilotNavigationRail extends StatelessWidget {
  final List<FinPilotNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? leading;
  final Widget? trailing;

  const FinPilotNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Container(
      decoration: BoxDecoration(
        color: fp.surface,
        border: Border(right: BorderSide(color: fp.border, width: 1)),
      ),
      child: NavigationRail(
        backgroundColor: fp.surface,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        labelType: NavigationRailLabelType.all,
        indicatorColor: fp.primary.withValues(alpha: 0.14),
        selectedIconTheme: IconThemeData(color: fp.primary),
        unselectedIconTheme: IconThemeData(color: fp.textSecondary),
        selectedLabelTextStyle: FinPilotTypography.caption(fp.primary).copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: FinPilotTypography.caption(fp.textSecondary),
        leading: leading,
        trailing: trailing,
        destinations: destinations
            .map(
              (d) => NavigationRailDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.activeIcon),
                label: Text(d.label),
              ),
            )
            .toList(),
      ),
    );
  }
}

class FinPilotBottomNavigation extends StatelessWidget {
  final List<FinPilotNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const FinPilotBottomNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: fp.surface,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF3629B7).withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
        border: isDark ? Border(top: BorderSide(color: fp.border, width: 1)) : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < destinations.length; i++)
                _CaBankNavPill(
                  destination: destinations[i],
                  selected: i == selectedIndex,
                  onTap: () => onDestinationSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaBankNavPill extends StatelessWidget {
  final FinPilotNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _CaBankNavPill({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 14 : 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: selected ? fp.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 20,
                color: selected ? Colors.white : fp.textMuted,
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Text(
                  destination.label,
                  style: FinPilotTypography.caption(Colors.white).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
