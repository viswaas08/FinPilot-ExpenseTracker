import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_ui.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/sync/outbox_repository.dart';
import 'package:expense_tracker/core/sync/sync_engine.dart';
import 'package:expense_tracker/core/sync/sync_operation.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';
import 'package:expense_tracker/core/utils/date_formatter.dart';
import 'package:expense_tracker/firebase_options.dart';

class SyncDiagnosticsScreen extends ConsumerStatefulWidget {
  const SyncDiagnosticsScreen({super.key});

  @override
  ConsumerState<SyncDiagnosticsScreen> createState() => _SyncDiagnosticsScreenState();
}

class _SyncDiagnosticsScreenState extends ConsumerState<SyncDiagnosticsScreen> {
  bool _isFlushing = false;

  Future<void> _flushNow() async {
    setState(() => _isFlushing = true);
    await ref.read(syncEngineProvider).flushOutbox();
    if (mounted) {
      setState(() => _isFlushing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    final firebaseService = ref.watch(firebaseServiceProvider);
    final syncState = ref.watch(syncStatusProvider);
    final outbox = ref.watch(outboxRepositoryProvider);

    final fbUser = firebaseService.isInitialized ? FirebaseAuth.instance.currentUser : null;
    final uid = fbUser?.uid;
    final pendingOps = outbox.getPendingOperations(uid: uid);
    final failedCount = pendingOps
        .where((op) => op.remoteStatus == SyncRecordStatus.failed)
        .length;
    final logs = outbox.getLogs().reversed.toList();

    String projectId = 'Unavailable';
    try {
      projectId = DefaultFirebaseOptions.currentPlatform.projectId;
    } catch (_) {}

    return Scaffold(
      backgroundColor: fp.background,
      appBar: FinPilotAppBar(
        title: 'Sync Diagnostics',
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: fp.textPrimary),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinPilotCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Synchronization Health',
                            style: FinPilotTypography.title(fp.textPrimary),
                          ),
                        ),
                        const SyncStatusIndicator(compact: false),
                      ],
                    ),
                    FinPilotSpacing.gap16,
                    _DiagRow(label: 'Platform', value: kIsWeb ? 'Web' : defaultTargetPlatform.name),
                    FinPilotSpacing.gap8,
                    _DiagRow(label: 'Firebase Project ID', value: projectId),
                    FinPilotSpacing.gap8,
                    _DiagRow(
                      label: 'Firebase Initialized',
                      value: firebaseService.isInitialized ? 'Yes' : 'No (Offline Mode)',
                    ),
                    FinPilotSpacing.gap8,
                    _DiagRow(
                      label: 'Authenticated UID',
                      value: uid ?? 'Not signed in',
                    ),
                    FinPilotSpacing.gap8,
                    _DiagRow(label: 'Pending Operations', value: '${pendingOps.length}'),
                    FinPilotSpacing.gap8,
                    _DiagRow(label: 'Failed Operations', value: '$failedCount'),
                    FinPilotSpacing.gap8,
                    _DiagRow(
                      label: 'Last Successful Sync',
                      value: syncState.lastSyncedAt != null
                          ? DateFormatter.formatFull(syncState.lastSyncedAt!)
                          : 'Not synced yet',
                    ),
                    if (syncState.errorMessage != null) ...[
                      FinPilotSpacing.gap12,
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(FinPilotSpacing.s12),
                        decoration: BoxDecoration(
                          color: fp.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                          border: Border.all(color: fp.error.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'Last Error: ${syncState.errorMessage}',
                          style: FinPilotTypography.caption(fp.error),
                        ),
                      ),
                    ],
                    FinPilotSpacing.gap20,
                    FinPilotButton(
                      label: _isFlushing ? 'Synchronizing...' : 'Flush Pending Sync',
                      icon: Icons.sync_rounded,
                      isLoading: _isFlushing,
                      onPressed: _flushNow,
                    ),
                  ],
                ),
              ),
              FinPilotSpacing.gap24,
              Text('Recent Sync Operations (${logs.length})',
                  style: FinPilotTypography.heading3(fp.textPrimary)),
              FinPilotSpacing.gap12,
              if (logs.isEmpty)
                const FinPilotEmptyState(
                  icon: Icons.cloud_done_outlined,
                  title: 'No sync logs recorded yet',
                  message: 'Create or update a financial record to inspect operation telemetry.',
                )
              else
                Column(
                  children: logs.take(25).map((log) {
                    final remote = log['remoteStatus']?.toString() ?? 'unknown';
                    final err = log['errorCode']?.toString();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: FinPilotSpacing.s8),
                      child: FinPilotCard(
                        padding: FinPilotSpacing.compactCardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${log['recordType']} • ${log['recordId']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: FinPilotTypography.label(fp.textPrimary),
                                  ),
                                ),
                                Text(
                                  remote.toUpperCase(),
                                  style: FinPilotTypography.caption(
                                    remote == 'synced'
                                        ? fp.success
                                        : (remote == 'failed' ? fp.error : fp.warning),
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            FinPilotSpacing.gap4,
                            Text(
                              'Platform: ${log['platform']} • Attempts: ${log['attemptCount']} • Op: ${log['operationId']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FinPilotTypography.caption(fp.textSecondary),
                            ),
                            if (err != null && err.isNotEmpty) ...[
                              FinPilotSpacing.gap4,
                              Text(
                                'Error: $err',
                                style: FinPilotTypography.caption(fp.error),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              FinPilotSpacing.gap32,
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagRow extends StatelessWidget {
  final String label;
  final String value;

  const _DiagRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 160,
          child: Text(label, style: FinPilotTypography.label(fp.textSecondary)),
        ),
        Expanded(
          child: Text(value, style: FinPilotTypography.bodySmall(fp.textPrimary)),
        ),
      ],
    );
  }
}
