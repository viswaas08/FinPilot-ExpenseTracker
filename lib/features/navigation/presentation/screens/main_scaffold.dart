import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/config/feature_flags_provider.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/theme/theme_provider.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expense_tracker/features/auth/presentation/widgets/link_password_dialog.dart';
import 'package:expense_tracker/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:expense_tracker/features/budget/presentation/screens/budget_dashboard_screen.dart';
import 'package:expense_tracker/features/dashboard/presentation/screens/personal_finance_dashboard_screen.dart';
import 'package:expense_tracker/features/google_sheets/presentation/controllers/google_sheets_controller.dart';
import 'package:expense_tracker/features/google_sheets/presentation/screens/google_sheets_screen.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_tracker_screen.dart';

class MainScaffold extends ConsumerStatefulWidget {
  final Widget? child;

  const MainScaffold({super.key, this.child});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _selectedIndex = 0;
  bool _passwordPromptOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(authControllerProvider).needsPasswordLink && !_passwordPromptOpen) {
        _openPasswordLinkDialog();
      }
    });
  }

  Future<void> _openPasswordLinkDialog() async {
    _passwordPromptOpen = true;
    await LinkPasswordDialog.show(context);
    _passwordPromptOpen = false;
  }

  static const List<Widget> _pages = [
    PersonalFinanceDashboardScreen(),
    GoogleSheetsScreen(),
    AnalyticsScreen(),
    IncomeTrackerScreen(),
    BudgetDashboardScreen(),
  ];

  static const List<FinPilotNavDestination> _destinations = [
    FinPilotNavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
    ),
    FinPilotNavDestination(
      label: 'Sheets',
      icon: Icons.table_chart_outlined,
      activeIcon: Icons.table_chart_rounded,
      badge: 'SYNC',
    ),
    FinPilotNavDestination(
      label: 'Analytics',
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
    ),
    FinPilotNavDestination(
      label: 'Accounts',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
    FinPilotNavDestination(
      label: 'Budgets',
      icon: Icons.pie_chart_outline_rounded,
      activeIcon: Icons.pie_chart_rounded,
    ),
  ];

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.needsPasswordLink && !_passwordPromptOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_passwordPromptOpen) {
            _openPasswordLinkDialog();
          }
        });
      }
    });
    final fp = context.fpColors;
    final isDark = context.isDarkMode;
    final flags = ref.watch(featureFlagsProvider);
    final sheetsController = ref.read(googleSheetsControllerProvider.notifier);

    final activePages = <Widget>[
      _pages[0],
      if (flags.sheetsEnabled) _pages[1],
      _pages[2],
      _pages[3],
      _pages[4],
    ];
    final activeDestinations = <FinPilotNavDestination>[
      _destinations[0],
      if (flags.sheetsEnabled) _destinations[1],
      _destinations[2],
      _destinations[3],
      _destinations[4],
    ];
    final safeIndex = _selectedIndex.clamp(0, activeDestinations.length - 1);

    return ResponsiveLayout(
      builder: (context, tier, constraints) {
        final isDesktop = tier == ScreenTier.compactDesktop || tier == ScreenTier.largeDesktop;
        final isTablet = tier == ScreenTier.tablet;
        final isMobile = !isDesktop && !isTablet;

        final pageTitle = activeDestinations[safeIndex].label;

        final topActions = <Widget>[
          if (!isMobile) ...[
            FinPilotButton(
              label: 'Add Expense',
              icon: Icons.add_rounded,
              onPressed: () => context.push('/add-expense'),
            ),
            FinPilotSpacing.gap8,
          ],
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: fp.textSecondary,
            ),
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: Icon(Icons.notifications_none_rounded, color: fp.textSecondary),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: Icon(Icons.settings_outlined, color: fp.textSecondary),
            onPressed: () => context.push('/settings'),
          ),
        ];

        final bodyContent = AnimatedSwitcher(
          duration: context.disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey(safeIndex),
            child: widget.child ?? activePages[safeIndex],
          ),
        );

        return Scaffold(
          backgroundColor: fp.background,
          appBar: (isMobile && safeIndex == 0)
              ? null
              : FinPilotAppBar(
                  title: isMobile ? 'FinPilot' : pageTitle,
                  leading: isMobile
                      ? Container(
                          padding: const EdgeInsets.all(FinPilotSpacing.s8),
                          decoration: BoxDecoration(
                            color: fp.primary,
                            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        )
                      : null,
                  onSyncTap: () {
                    if (!flags.sheetsEnabled) return;
                    final sheetsIndex = activeDestinations.indexWhere((d) => d.label == 'Sheets');
                    if (sheetsIndex != -1 && safeIndex != sheetsIndex) {
                      _onItemTapped(sheetsIndex);
                    } else if (sheetsIndex != -1) {
                      sheetsController.syncNow();
                    }
                  },
                  actions: topActions,
                ),
          body: Row(
            children: [
              if (isDesktop)
                FinPilotSidebar(
                  destinations: activeDestinations,
                  selectedIndex: safeIndex,
                  onDestinationSelected: _onItemTapped,
                  header: _SidebarBrandHeader(onTap: () => _onItemTapped(0)),
                  footer: _SidebarQuickLinks(
                    onNavigate: (route) => context.push(route),
                  ),
                )
              else if (isTablet)
                FinPilotNavigationRail(
                  destinations: activeDestinations,
                  selectedIndex: safeIndex,
                  onDestinationSelected: _onItemTapped,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: FinPilotSpacing.s12),
                    child: Container(
                      padding: const EdgeInsets.all(FinPilotSpacing.s8),
                      decoration: BoxDecoration(
                        color: fp.primary,
                        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Expanded(child: bodyContent),
            ],
          ),
          bottomNavigationBar: isMobile
              ? FinPilotBottomNavigation(
                  destinations: activeDestinations,
                  selectedIndex: safeIndex,
                  onDestinationSelected: _onItemTapped,
                )
              : null,
          floatingActionButton: (isMobile || isTablet)
              ? FloatingActionButton.extended(
                  onPressed: () => context.push('/add-expense'),
                  backgroundColor: fp.primary,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add'),
                )
              : null,
        );
      },
    );
  }
}

class _SidebarBrandHeader extends StatelessWidget {
  final VoidCallback onTap;

  const _SidebarBrandHeader({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(FinPilotSpacing.s20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: fp.border)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(FinPilotSpacing.s8),
              decoration: BoxDecoration(
                color: fp.primary,
                borderRadius: BorderRadius.circular(FinPilotSpacing.radiusMd),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            FinPilotSpacing.gap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FinPilot 2.0',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinPilotTypography.title(fp.textPrimary),
                  ),
                  Text(
                    'Quantum Finance',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FinPilotTypography.caption(fp.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarQuickLinks extends StatelessWidget {
  final ValueChanged<String> onNavigate;

  const _SidebarQuickLinks({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    const links = [
      ('AI Insights', Icons.auto_awesome_rounded, '/ai-insights'),
      ('Savings Goals', Icons.savings_outlined, '/savings-goals'),
      ('Recurring', Icons.repeat_rounded, '/recurring'),
      ('Categories', Icons.category_outlined, '/categories'),
      ('Plans', Icons.workspace_premium_outlined, '/pricing'),
    ];

    return Container(
      padding: const EdgeInsets.all(FinPilotSpacing.s12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: fp.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FinPilotSpacing.s8,
              vertical: FinPilotSpacing.s4,
            ),
            child: Text(
              'MORE TOOLS',
              style: FinPilotTypography.caption(fp.textMuted).copyWith(
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final item in links)
            InkWell(
              onTap: () => onNavigate(item.$3),
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinPilotSpacing.s8,
                  vertical: FinPilotSpacing.s8,
                ),
                child: Row(
                  children: [
                    Icon(item.$2, size: 17, color: fp.textSecondary),
                    FinPilotSpacing.gap12,
                    Expanded(
                      child: Text(
                        item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
