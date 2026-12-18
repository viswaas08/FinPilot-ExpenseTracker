import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker/core/firebase/firebase_service.dart';
import 'package:expense_tracker/core/storage/hive_service.dart';

class FeatureFlags {
  final bool sheetsEnabled;
  final bool exportsEnabled;
  final bool aiInsightsEnabled;
  final bool budgetsEnabled;

  const FeatureFlags({
    this.sheetsEnabled = false,
    this.exportsEnabled = false,
    this.aiInsightsEnabled = true,
    this.budgetsEnabled = true,
  });

  FeatureFlags copyWith({
    bool? sheetsEnabled,
    bool? exportsEnabled,
    bool? aiInsightsEnabled,
    bool? budgetsEnabled,
  }) {
    return FeatureFlags(
      sheetsEnabled: sheetsEnabled ?? this.sheetsEnabled,
      exportsEnabled: exportsEnabled ?? this.exportsEnabled,
      aiInsightsEnabled: aiInsightsEnabled ?? this.aiInsightsEnabled,
      budgetsEnabled: budgetsEnabled ?? this.budgetsEnabled,
    );
  }

  factory FeatureFlags.fromJson(Map<String, dynamic> json) {
    return FeatureFlags(
      sheetsEnabled: json['sheetsEnabled'] as bool? ?? false,
      exportsEnabled: json['exportsEnabled'] as bool? ?? false,
      aiInsightsEnabled: json['aiInsightsEnabled'] as bool? ?? true,
      budgetsEnabled: json['budgetsEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sheetsEnabled': sheetsEnabled,
      'exportsEnabled': exportsEnabled,
      'aiInsightsEnabled': aiInsightsEnabled,
      'budgetsEnabled': budgetsEnabled,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}

class FeatureFlagsNotifier extends StateNotifier<FeatureFlags> {
  final HiveService _hiveService;
  final FirebaseService _firebaseService;
  StreamSubscription? _subscription;

  FeatureFlagsNotifier(this._hiveService, this._firebaseService)
      : super(const FeatureFlags()) {
    _loadLocal();
    _watchRemote();
  }

  void _loadLocal() {
    try {
      final raw = _hiveService.getFeatureFlags();
      if (raw != null) {
        state = FeatureFlags.fromJson(raw);
      }
    } catch (_) {
      // Fallback to defaults if Hive box is not initialized in tests
    }
  }

  void _watchRemote() {
    if (!_firebaseService.isInitialized) return;
    try {
      _subscription = FirebaseFirestore.instance
          .collection('app_config')
          .doc('feature_flags')
          .snapshots()
          .listen(
        (doc) {
          if (doc.exists && doc.data() != null) {
            final updated = FeatureFlags.fromJson(doc.data()!);
            state = updated;
            try {
              _hiveService.saveFeatureFlags(updated.toJson());
            } catch (_) {}
          }
        },
        onError: (e) {
          debugPrint('FeatureFlags remote listener error: $e');
        },
      );
    } catch (e) {
      debugPrint('FeatureFlags remote watch skipped: $e');
    }
  }

  Future<void> updateFlags(FeatureFlags updated) async {
    state = updated;
    try {
      await _hiveService.saveFeatureFlags(updated.toJson());
    } catch (_) {}
    if (_firebaseService.isInitialized) {
      try {
        await FirebaseFirestore.instance
            .collection('app_config')
            .doc('feature_flags')
            .set(updated.toJson());
      } catch (e) {
        debugPrint('FeatureFlags remote save failed: $e');
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final featureFlagsProvider =
    StateNotifierProvider<FeatureFlagsNotifier, FeatureFlags>((ref) {
  final hive = ref.watch(hiveServiceProvider);
  final fb = ref.watch(firebaseServiceProvider);
  return FeatureFlagsNotifier(hive, fb);
});
