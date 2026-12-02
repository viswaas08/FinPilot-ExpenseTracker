import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/design_system/finpilot_colors.dart';
import 'package:expense_tracker/core/design_system/finpilot_spacing.dart';
import 'package:expense_tracker/core/design_system/finpilot_typography.dart';
import 'package:expense_tracker/core/design_system/components/finpilot_cards.dart';
import 'package:expense_tracker/core/design_system/components/finpilot_inputs.dart';
import 'package:expense_tracker/core/sync/sync_status_provider.dart';

/// Global sync indicator communicating all 6 sync states clearly without
/// relying solely on color.
class SyncStatusIndicator extends ConsumerWidget {
  final bool compact;
  final VoidCallback? onTap;

  const SyncStatusIndicator({
    super.key,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fp = context.fpColors;
    final syncState = ref.watch(syncStatusProvider);

    final Color color;
    final IconData icon;
    final String label;

    switch (syncState.status) {
      case SyncStatus.synced:
        color = fp.success;
        icon = Icons.cloud_done_rounded;
        label = 'Synced';
        break;
      case SyncStatus.pending:
        color = fp.warning;
        icon = Icons.cloud_upload_rounded;
        label = syncState.pendingCount > 0
            ? 'Pending (${syncState.pendingCount})'
            : 'Pending';
        break;
      case SyncStatus.synchronizing:
        color = fp.primary;
        icon = Icons.sync_rounded;
        label = 'Syncing...';
        break;
      case SyncStatus.offline:
        color = fp.textSecondary;
        icon = Icons.cloud_off_rounded;
        label = 'Offline';
        break;
      case SyncStatus.conflict:
        color = fp.warning;
        icon = Icons.warning_amber_rounded;
        label = 'Conflict';
        break;
      case SyncStatus.failed:
        color = fp.error;
        icon = Icons.error_outline_rounded;
        label = 'Sync Failed';
        break;
    }

    return Semantics(
      label: 'Synchronization status: $label',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? FinPilotSpacing.s8 : FinPilotSpacing.s12,
            vertical: FinPilotSpacing.s4,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(FinPilotSpacing.radiusPill),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              if (!compact) ...[
                FinPilotSpacing.gap8,
                Text(
                  label,
                  style: FinPilotTypography.caption(color).copyWith(
                    fontWeight: FontWeight.w700,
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

class FinPilotEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FinPilotEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return FinPilotCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: FinPilotSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(FinPilotSpacing.s16),
                decoration: BoxDecoration(
                  color: fp.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: fp.primary),
              ),
              FinPilotSpacing.gap16,
              Text(
                title,
                textAlign: TextAlign.center,
                style: FinPilotTypography.title(fp.textPrimary),
              ),
              FinPilotSpacing.gap8,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: FinPilotTypography.bodySmall(fp.textSecondary),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                FinPilotSpacing.gap20,
                FinPilotButton(
                  label: actionLabel!,
                  icon: Icons.add_rounded,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class FinPilotLoadingState extends StatelessWidget {
  final int itemCount;

  const FinPilotLoadingState({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return Column(
      children: List.generate(itemCount, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < itemCount - 1 ? FinPilotSpacing.s12 : 0),
          child: Container(
            height: 76,
            width: double.infinity,
            decoration: BoxDecoration(
              color: fp.surface,
              borderRadius: BorderRadius.circular(FinPilotSpacing.radiusLg),
              border: Border.all(color: fp.border),
            ),
            padding: FinPilotSpacing.compactCardPadding,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: fp.elevatedSurface,
                    borderRadius: BorderRadius.circular(FinPilotSpacing.radiusSm),
                  ),
                ),
                FinPilotSpacing.gap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(height: 12, width: 140, color: fp.elevatedSurface),
                      FinPilotSpacing.gap8,
                      Container(height: 10, width: 90, color: fp.elevatedSurface),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class FinPilotErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const FinPilotErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final fp = context.fpColors;
    return FinPilotCard(
      borderColor: fp.error.withValues(alpha: 0.4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 32, color: fp.error),
          FinPilotSpacing.gap12,
          Text(title, style: FinPilotTypography.title(fp.textPrimary)),
          FinPilotSpacing.gap8,
          Text(
            message,
            textAlign: TextAlign.center,
            style: FinPilotTypography.bodySmall(fp.textSecondary),
          ),
          if (onRetry != null) ...[
            FinPilotSpacing.gap16,
            FinPilotButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              variant: FinPilotButtonVariant.outline,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
