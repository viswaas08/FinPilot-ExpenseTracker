import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';

enum SyncStatus {
  synced,
  pending,
  synchronizing,
  offline,
  conflict,
  failed,
}

class SyncStatusState {
  final SyncStatus status;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String? errorMessage;

  const SyncStatusState({
    this.status = SyncStatus.synced,
    this.pendingCount = 0,
    this.lastSyncedAt,
    this.errorMessage,
  });

  SyncStatusState copyWith({
    SyncStatus? status,
    int? pendingCount,
    DateTime? lastSyncedAt,
    String? errorMessage,
  }) {
    return SyncStatusState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      errorMessage: errorMessage,
    );
  }
}

class SyncStatusNotifier extends StateNotifier<SyncStatusState> {
  final FirebaseService _firebaseService;

  SyncStatusNotifier(this._firebaseService)
      : super(
          SyncStatusState(
            status: _firebaseService.isInitialized ? SyncStatus.synced : SyncStatus.offline,
            lastSyncedAt: _firebaseService.isInitialized ? DateTime.now() : null,
          ),
        );

  void markSynchronizing() {
    state = state.copyWith(status: SyncStatus.synchronizing, errorMessage: null);
  }

  void markSynced() {
    state = SyncStatusState(
      status: _firebaseService.isInitialized ? SyncStatus.synced : SyncStatus.offline,
      pendingCount: 0,
      lastSyncedAt: DateTime.now(),
    );
  }

  void markPending([int delta = 1]) {
    state = state.copyWith(
      status: SyncStatus.pending,
      pendingCount: state.pendingCount + delta,
    );
  }

  void markOffline() {
    state = state.copyWith(status: SyncStatus.offline);
  }

  void markConflict([String? message]) {
    state = state.copyWith(
      status: SyncStatus.conflict,
      errorMessage: message ?? 'Sync conflict detected',
    );
  }

  void markFailed([String? message]) {
    state = state.copyWith(
      status: SyncStatus.failed,
      errorMessage: message ?? 'Synchronization failed',
    );
  }
}

final syncStatusProvider = StateNotifierProvider<SyncStatusNotifier, SyncStatusState>((ref) {
  final firebase = ref.watch(firebaseServiceProvider);
  return SyncStatusNotifier(firebase);
});
