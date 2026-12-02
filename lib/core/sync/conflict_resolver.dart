enum ConflictDecision {
  applyRemote,
  keepLocalPending,
  conflictDetected,
}

class ConflictResolutionResult {
  final ConflictDecision decision;
  final int resolvedVersion;
  final String? reason;

  const ConflictResolutionResult({
    required this.decision,
    required this.resolvedVersion,
    this.reason,
  });
}

/// Version-aware conflict resolver for financial records.
/// Never blindly overwrites an un-synced local mutation when remote diverged.
abstract class ConflictResolver {
  static ConflictResolutionResult resolve({
    required int localVersion,
    required int remoteVersion,
    required bool hasPendingLocalMutation,
    bool remoteDeleted = false,
  }) {
    if (hasPendingLocalMutation) {
      if (remoteVersion > localVersion) {
        return ConflictResolutionResult(
          decision: ConflictDecision.conflictDetected,
          resolvedVersion: remoteVersion + 1,
          reason:
              'Remote version ($remoteVersion) advanced while local edit (v$localVersion) was pending.',
        );
      }
      return ConflictResolutionResult(
        decision: ConflictDecision.keepLocalPending,
        resolvedVersion: localVersion,
      );
    }

    if (remoteDeleted || remoteVersion >= localVersion) {
      return ConflictResolutionResult(
        decision: ConflictDecision.applyRemote,
        resolvedVersion: remoteVersion,
      );
    }

    return ConflictResolutionResult(
      decision: ConflictDecision.keepLocalPending,
      resolvedVersion: localVersion,
    );
  }
}
