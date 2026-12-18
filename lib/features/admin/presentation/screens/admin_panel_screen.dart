import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/config/feature_flags_provider.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/theme/theme_provider.dart';
import 'package:expense_tracker/features/auth/presentation/controllers/auth_controller.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';

class _AdminUserSummary {
  final String uid;
  final String email;
  final String displayName;

  const _AdminUserSummary({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen> {
  bool _isLoadingMetrics = true;
  int _totalUsers = 0;
  int _totalTransactions = 0;
  String? _metricsNote;
  List<_AdminUserSummary> _users = const [];

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    setState(() {
      _isLoadingMetrics = true;
      _metricsNote = null;
    });

    final fb = ref.read(firebaseServiceProvider);
    final localTxCount = ref.read(expenseControllerProvider).expenses.length;

    if (!fb.isInitialized) {
      if (!mounted) return;
      setState(() {
        _totalUsers = 1;
        _totalTransactions = localTxCount;
        _metricsNote = 'Firebase offline — showing local device metrics.';
        _isLoadingMetrics = false;
      });
      return;
    }

    try {
      final usersSnap = await FirebaseFirestore.instance.collection('users').limit(100).get();
      final parsedUsers = usersSnap.docs.map((doc) {
        final data = doc.data();
        return _AdminUserSummary(
          uid: doc.id,
          email: (data['email'] as String?) ?? 'No email',
          displayName: (data['displayName'] as String?) ?? 'FinPilot User',
        );
      }).toList();

      int txCount = localTxCount;
      try {
        final txAgg = await FirebaseFirestore.instance.collectionGroup('transactions').count().get();
        txCount = txAgg.count ?? localTxCount;
      } catch (_) {
        // Fallback to local count if collectionGroup index/rules restrict admin read
      }

      if (!mounted) return;
      setState(() {
        _totalUsers = parsedUsers.isNotEmpty ? parsedUsers.length : 1;
        _totalTransactions = txCount;
        _users = parsedUsers;
        _isLoadingMetrics = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _totalUsers = 1;
        _totalTransactions = localTxCount;
        _metricsNote = 'Cloud user directory requires Firestore admin read rules; showing local metrics.';
        _isLoadingMetrics = false;
      });
    }
  }

  Future<void> _handleSignOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final flags = ref.watch(featureFlagsProvider);
    final flagsNotifier = ref.read(featureFlagsProvider.notifier);

    return CaBankHeaderScaffold(
      title: 'FinPilot Admin Panel',
      headerHeight: 112,
      actions: [
        IconButton(
          tooltip: 'Refresh metrics',
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _loadMetrics,
        ),
        IconButton(
          tooltip: 'Toggle Theme',
          icon: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            color: Colors.white,
          ),
          onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
        ),
        IconButton(
          tooltip: 'Sign Out',
          icon: const Icon(Icons.logout_rounded, color: Colors.white),
          onPressed: _handleSignOut,
        ),
      ],
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ResponsiveContainer(
          maxWidth: 1120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Admin Hero Banner
              FinPilotCard(
                padding: FinPilotSpacing.cardPadding,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(FinPilotSpacing.s12),
                      decoration: BoxDecoration(
                        color: fp.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.admin_panel_settings_rounded, color: fp.primary, size: 28),
                    ),
                    FinPilotSpacing.gap16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Administrator Console',
                            style: FinPilotTypography.heading3(fp.textPrimary),
                          ),
                          FinPilotSpacing.gap4,
                          Text(
                            'Monitor registered users, system health, and control feature rollouts across Web & Android.',
                            style: FinPilotTypography.bodySmall(fp.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              FinPilotSpacing.gap20,

              if (_metricsNote != null) ...[
                FinPilotCard(
                  padding: FinPilotSpacing.compactCardPadding,
                  borderColor: fp.warning.withValues(alpha: 0.4),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: fp.warning, size: 18),
                      FinPilotSpacing.gap8,
                      Expanded(
                        child: Text(
                          _metricsNote!,
                          style: FinPilotTypography.caption(fp.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                FinPilotSpacing.gap16,
              ],

              // Monitoring KPI Grid
              ResponsiveGrid(
                mobileColumns: 2,
                tabletColumns: 2,
                desktopColumns: 4,
                children: [
                  FinancialMetricCard(
                    label: 'Registered Users',
                    amount: _totalUsers.toDouble(),
                    customValue: _isLoadingMetrics ? '...' : '$_totalUsers',
                    icon: Icons.people_outline_rounded,
                    accentColor: fp.primary,
                    subtitle: 'Active FinPilot accounts',
                  ),
                  FinancialMetricCard(
                    label: 'Transactions',
                    amount: _totalTransactions.toDouble(),
                    customValue: _isLoadingMetrics ? '...' : '$_totalTransactions',
                    icon: Icons.receipt_long_outlined,
                    accentColor: fp.secondaryAccent,
                    subtitle: 'Tracked ledger records',
                  ),
                  FinancialMetricCard(
                    label: 'Google Sheets',
                    amount: 0,
                    customValue: flags.sheetsEnabled ? 'ENABLED' : 'DISABLED',
                    icon: Icons.table_chart_outlined,
                    accentColor: flags.sheetsEnabled ? fp.success : fp.error,
                    subtitle: 'Admin-controlled sync',
                  ),
                  FinancialMetricCard(
                    label: 'Data Exports',
                    amount: 0,
                    customValue: flags.exportsEnabled ? 'ENABLED' : 'DISABLED',
                    icon: Icons.file_download_outlined,
                    accentColor: flags.exportsEnabled ? fp.success : fp.error,
                    subtitle: 'CSV / JSON export gate',
                  ),
                ],
              ),
              FinPilotSpacing.gap24,

              // Feature Flags Management
              Text(
                'Feature Controls',
                style: FinPilotTypography.heading3(fp.textPrimary),
              ),
              FinPilotSpacing.gap4,
              Text(
                'Enable or disable modules across the application in real time.',
                style: FinPilotTypography.bodySmall(fp.textSecondary),
              ),
              FinPilotSpacing.gap12,
              FinPilotCard(
                padding: FinPilotSpacing.cardPadding,
                child: Column(
                  children: [
                    _FeatureToggleRow(
                      icon: Icons.table_chart_rounded,
                      title: 'Google Sheets Integration',
                      subtitle: 'Allow users to connect spreadsheets and sync transactions',
                      value: flags.sheetsEnabled,
                      onChanged: (val) => flagsNotifier.updateFlags(
                        flags.copyWith(sheetsEnabled: val),
                      ),
                    ),
                    Divider(height: 24, color: fp.border),
                    _FeatureToggleRow(
                      icon: Icons.file_download_rounded,
                      title: 'Backup & Data Exports',
                      subtitle: 'Allow users to back up and export JSON / CSV financial data',
                      value: flags.exportsEnabled,
                      onChanged: (val) => flagsNotifier.updateFlags(
                        flags.copyWith(exportsEnabled: val),
                      ),
                    ),
                    Divider(height: 24, color: fp.border),
                    _FeatureToggleRow(
                      icon: Icons.auto_awesome_rounded,
                      title: 'AI Financial Insights',
                      subtitle: 'Enable Gemini AI financial health scores & chat assistant',
                      value: flags.aiInsightsEnabled,
                      onChanged: (val) => flagsNotifier.updateFlags(
                        flags.copyWith(aiInsightsEnabled: val),
                      ),
                    ),
                    Divider(height: 24, color: fp.border),
                    _FeatureToggleRow(
                      icon: Icons.pie_chart_rounded,
                      title: 'Monthly Budgets Module',
                      subtitle: 'Enable monthly category limits and spending alerts',
                      value: flags.budgetsEnabled,
                      onChanged: (val) => flagsNotifier.updateFlags(
                        flags.copyWith(budgetsEnabled: val),
                      ),
                    ),
                  ],
                ),
              ),
              FinPilotSpacing.gap24,

              // User Directory
              Text(
                'User Directory',
                style: FinPilotTypography.heading3(fp.textPrimary),
              ),
              FinPilotSpacing.gap12,
              if (_isLoadingMetrics)
                const FinPilotLoadingState(itemCount: 2)
              else if (_users.isEmpty)
                FinPilotEmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No cloud user profiles visible',
                  message: 'User profiles appear here when Firestore user records are synced.',
                  actionLabel: 'Refresh',
                  onAction: _loadMetrics,
                )
              else
                FinPilotCard(
                  padding: FinPilotSpacing.compactCardPadding,
                  child: Column(
                    children: [
                      for (int i = 0; i < _users.length; i++) ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: fp.primary.withValues(alpha: 0.12),
                            child: Text(
                              _users[i].displayName.isNotEmpty
                                  ? _users[i].displayName[0].toUpperCase()
                                  : 'U',
                              style: FinPilotTypography.label(fp.primary),
                            ),
                          ),
                          title: Text(
                            _users[i].displayName,
                            style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${_users[i].email} • ${_users[i].uid}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FinPilotTypography.caption(fp.textSecondary),
                          ),
                        ),
                        if (i < _users.length - 1) Divider(color: fp.border, height: 1),
                      ],
                    ],
                  ),
                ),

              FinPilotSpacing.gap24,
              FinPilotCard(
                padding: FinPilotSpacing.compactCardPadding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Platform: ${kIsWeb ? 'Flutter Web' : 'Native Android'} • Project: expense-tracker-f9567',
                      style: FinPilotTypography.caption(fp.textSecondary),
                    ),
                    FinPilotButton(
                      label: 'Sign Out',
                      icon: Icons.logout_rounded,
                      variant: FinPilotButtonVariant.danger,
                      onPressed: _handleSignOut,
                    ),
                  ],
                ),
              ),
              FinPilotSpacing.gap32,
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FeatureToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(FinPilotSpacing.s8),
          decoration: BoxDecoration(
            color: fp.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: fp.primary, size: 20),
        ),
        FinPilotSpacing.gap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: FinPilotTypography.title(fp.textPrimary).copyWith(fontSize: 15)),
              Text(subtitle, style: FinPilotTypography.caption(fp.textSecondary)),
            ],
          ),
        ),
        Switch(
          value: value,
          activeTrackColor: fp.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
