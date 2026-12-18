import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/config/feature_flags_provider.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:expense_tracker/features/google_sheets/presentation/controllers/google_sheets_controller.dart';

class GoogleSheetsScreen extends ConsumerStatefulWidget {
  const GoogleSheetsScreen({super.key});

  @override
  ConsumerState<GoogleSheetsScreen> createState() => _GoogleSheetsScreenState();
}

class _GoogleSheetsScreenState extends ConsumerState<GoogleSheetsScreen> {
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    final fp = context.fpColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: FinPilotTypography.bodySmall(Colors.white),
        ),
        backgroundColor: isError ? fp.error : fp.primary,
      ),
    );
  }

  void _exportLiveExpenses() {
    final expenses = ref.read(expenseControllerProvider).expenses;
    final items = expenses
        .map((e) => {
              'date': e.date.toIso8601String().split('T')[0],
              'type': e.isIncome ? 'Income' : 'Expense',
              'description': e.title,
              'category': e.category.name,
              'account': 'Main Wallet',
              'amount': e.amount,
            })
        .toList();

    final csv = ref.read(googleSheetsControllerProvider.notifier).getLiveTransactionsCsv(items);
    Clipboard.setData(ClipboardData(text: csv));
    _showSnack('${items.length} transaction(s) copied as CSV.');
  }

  void _copyPrebuiltCsv() {
    final csv = ref.read(googleSheetsControllerProvider.notifier).getPrebuiltCsvData();
    Clipboard.setData(ClipboardData(text: csv));
    _showSnack('FinPilot template CSV copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final flags = ref.watch(featureFlagsProvider);

    if (!flags.sheetsEnabled) {
      return Center(
        child: ResponsiveContainer(
          maxWidth: 560,
          child: FinPilotCard(
            padding: const EdgeInsets.all(FinPilotSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CaBankIllustrationBadge(
                  icon: Icons.lock_outline_rounded,
                  size: 132,
                ),
                FinPilotSpacing.gap20,
                Text(
                  'Google Sheets Disabled',
                  textAlign: TextAlign.center,
                  style: FinPilotTypography.heading2(fp.textPrimary),
                ),
                FinPilotSpacing.gap8,
                Text(
                  'Google Sheets sync and CSV spreadsheet exports are currently disabled by the administrator and can be enabled in the Admin Panel.',
                  textAlign: TextAlign.center,
                  style: FinPilotTypography.bodySmall(fp.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final state = ref.watch(googleSheetsControllerProvider);
    final controller = ref.read(googleSheetsControllerProvider.notifier);
    final config = state.config;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Wrap(
              spacing: FinPilotSpacing.s16,
              runSpacing: FinPilotSpacing.s12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Google Sheets Integration',
                      style: FinPilotTypography.heading2(fp.textPrimary),
                    ),
                    FinPilotSpacing.gap4,
                    Text(
                      'Connect, inspect, and export your ledger to Google Sheets.',
                      style: FinPilotTypography.bodySmall(fp.textSecondary),
                    ),
                  ],
                ),
                FinPilotButton(
                  label: state.isSyncing ? 'Syncing...' : 'Sync Now',
                  icon: Icons.sync_rounded,
                  isLoading: state.isSyncing,
                  onPressed: config.isConnected ? () => controller.syncNow() : null,
                ),
              ],
            ),
            FinPilotSpacing.gap24,

            if (state.errorMessage != null) ...[
              FinPilotErrorState(
                title: 'Synchronization Error',
                message: state.errorMessage!,
                onRetry: config.isConnected ? () => controller.syncNow() : null,
              ),
              FinPilotSpacing.gap16,
            ],

            if (state.successMessage != null) ...[
              FinPilotCard(
                borderColor: fp.success.withValues(alpha: 0.4),
                backgroundColor: fp.success.withValues(alpha: 0.08),
                padding: FinPilotSpacing.compactCardPadding,
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: fp.success, size: 20),
                    FinPilotSpacing.gap12,
                    Expanded(
                      child: Text(
                        state.successMessage!,
                        style: FinPilotTypography.bodySmall(fp.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              FinPilotSpacing.gap16,
            ],

            // Connection Status Card
            FinPilotCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        config.isConnected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                        color: config.isConnected ? fp.success : fp.textSecondary,
                        size: 22,
                      ),
                      FinPilotSpacing.gap12,
                      Expanded(
                        child: Text(
                          config.isConnected ? 'Connected' : 'Not Connected',
                          style: FinPilotTypography.title(fp.textPrimary),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FinPilotSpacing.s12,
                          vertical: FinPilotSpacing.s4,
                        ),
                        decoration: BoxDecoration(
                          color: (config.isConnected ? fp.success : fp.textMuted)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
                        ),
                        child: Text(
                          config.isConnected ? 'ACTIVE' : 'DISCONNECTED',
                          style: FinPilotTypography.caption(
                            config.isConnected ? fp.success : fp.textSecondary,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  FinPilotSpacing.gap16,
                  Divider(color: fp.border),
                  FinPilotSpacing.gap16,
                  _DetailRow(
                    label: 'Connected Account',
                    value: config.isConnected
                        ? (config.accountEmail ?? 'Linked Google Account')
                        : 'None',
                  ),
                  FinPilotSpacing.gap8,
                  _DetailRow(
                    label: 'Spreadsheet',
                    value: config.isConnected
                        ? (config.spreadsheetId ?? 'Custom Spreadsheet')
                        : 'No spreadsheet linked',
                  ),
                  FinPilotSpacing.gap8,
                  _DetailRow(
                    label: 'Last Synchronization',
                    value: config.lastSyncTime != null
                        ? DateFormatter.formatFull(config.lastSyncTime!)
                        : 'Never synced',
                  ),
                  FinPilotSpacing.gap20,
                  Wrap(
                    spacing: FinPilotSpacing.s12,
                    runSpacing: FinPilotSpacing.s12,
                    children: [
                      if (!config.isConnected)
                        FinPilotButton(
                          label: 'Connect Google Account',
                          icon: Icons.link_rounded,
                          isLoading: state.isLoading,
                          onPressed: () => controller.connectGoogleAccount(),
                        )
                      else ...[
                        FinPilotButton(
                          label: 'Open Spreadsheet',
                          icon: Icons.open_in_new_rounded,
                          variant: FinPilotButtonVariant.outline,
                          onPressed: () => controller.openConnectedSpreadsheet(),
                        ),
                        FinPilotButton(
                          label: 'Disconnect',
                          icon: Icons.link_off_rounded,
                          variant: FinPilotButtonVariant.danger,
                          onPressed: () => controller.disconnectGoogleAccount(),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            FinPilotSpacing.gap20,

            // Custom Spreadsheet URL & Export Tools
            ResponsiveGrid(
              mobileColumns: 1,
              tabletColumns: 2,
              desktopColumns: 2,
              children: [
                FinPilotCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Link Custom Spreadsheet', style: FinPilotTypography.title(fp.textPrimary)),
                      FinPilotSpacing.gap8,
                      Text(
                        'Paste a Google Sheets URL to link your own workbook.',
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotTextField(
                        controller: _urlController,
                        hintText: 'https://docs.google.com/spreadsheets/d/...',
                        prefixIcon: Icons.link_rounded,
                      ),
                      FinPilotSpacing.gap16,
                      FinPilotButton(
                        label: 'Save Spreadsheet Link',
                        variant: FinPilotButtonVariant.secondary,
                        onPressed: () {
                          final url = _urlController.text.trim();
                          if (url.isEmpty) {
                            _showSnack('Please enter a valid Google Sheets URL.', isError: true);
                            return;
                          }
                          controller.updateCustomSpreadsheetUrl(url);
                          _showSnack('Spreadsheet URL updated.');
                        },
                      ),
                    ],
                  ),
                ),
                FinPilotCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Export & Templates', style: FinPilotTypography.title(fp.textPrimary)),
                      FinPilotSpacing.gap8,
                      Text(
                        'Copy your live transactions or starter template to paste into Sheets.',
                        style: FinPilotTypography.bodySmall(fp.textSecondary),
                      ),
                      FinPilotSpacing.gap16,
                      Wrap(
                        spacing: FinPilotSpacing.s12,
                        runSpacing: FinPilotSpacing.s12,
                        children: [
                          FinPilotButton(
                            label: 'Export Live CSV',
                            icon: Icons.download_rounded,
                            onPressed: _exportLiveExpenses,
                          ),
                          FinPilotButton(
                            label: 'Copy Starter Template',
                            icon: Icons.content_copy_rounded,
                            variant: FinPilotButtonVariant.outline,
                            onPressed: _copyPrebuiltCsv,
                          ),
                          FinPilotButton(
                            label: 'New Google Sheet',
                            icon: Icons.add_box_outlined,
                            variant: FinPilotButtonVariant.ghost,
                            onPressed: () => controller.createNewSpreadsheet(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            FinPilotSpacing.gap32,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: FinPilotTypography.label(fp.textSecondary)),
        ),
        Expanded(
          child: Text(
            value,
            style: FinPilotTypography.bodySmall(fp.textPrimary),
          ),
        ),
      ],
    );
  }
}
