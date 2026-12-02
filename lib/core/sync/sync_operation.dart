import 'package:flutter/foundation.dart';

enum SyncAction { upsert, delete }

enum SyncRecordStatus { pending, syncing, synced, failed, conflict }

class SyncOperation {
  final String operationId;
  final String recordType; // e.g. 'transaction', 'budget', 'savings_goal', 'recurring', 'category', 'income'
  final String collectionName; // canonical Firestore subcollection under users/{uid}/
  final String recordId;
  final SyncAction action;
  final Map<String, dynamic> payload;
  final int version;
  final String platform;
  final String uid;
  final SyncRecordStatus localStatus;
  final SyncRecordStatus remoteStatus;
  final int attemptCount;
  final String? errorCode;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final DateTime? syncedAt;

  const SyncOperation({
    required this.operationId,
    required this.recordType,
    required this.collectionName,
    required this.recordId,
    required this.action,
    required this.payload,
    this.version = 1,
    required this.platform,
    required this.uid,
    this.localStatus = SyncRecordStatus.pending,
    this.remoteStatus = SyncRecordStatus.pending,
    this.attemptCount = 0,
    this.errorCode,
    this.errorMessage,
    required this.createdAt,
    this.lastAttemptAt,
    this.syncedAt,
  });

  static String currentPlatformLabel() {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform.name;
  }

  SyncOperation copyWith({
    SyncRecordStatus? localStatus,
    SyncRecordStatus? remoteStatus,
    int? attemptCount,
    String? errorCode,
    String? errorMessage,
    DateTime? lastAttemptAt,
    DateTime? syncedAt,
  }) {
    return SyncOperation(
      operationId: operationId,
      recordType: recordType,
      collectionName: collectionName,
      recordId: recordId,
      action: action,
      payload: payload,
      version: version,
      platform: platform,
      uid: uid,
      localStatus: localStatus ?? this.localStatus,
      remoteStatus: remoteStatus ?? this.remoteStatus,
      attemptCount: attemptCount ?? this.attemptCount,
      errorCode: errorCode,
      errorMessage: errorMessage,
      createdAt: createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'operationId': operationId,
        'recordType': recordType,
        'collectionName': collectionName,
        'recordId': recordId,
        'action': action.name,
        'payload': payload,
        'version': version,
        'platform': platform,
        'uid': uid,
        'localStatus': localStatus.name,
        'remoteStatus': remoteStatus.name,
        'attemptCount': attemptCount,
        'errorCode': errorCode,
        'errorMessage': errorMessage,
        'createdAt': createdAt.toIso8601String(),
        'lastAttemptAt': lastAttemptAt?.toIso8601String(),
        'syncedAt': syncedAt?.toIso8601String(),
      };

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    return SyncOperation(
      operationId: json['operationId'] as String? ?? '',
      recordType: json['recordType'] as String? ?? 'transaction',
      collectionName: json['collectionName'] as String? ?? 'transactions',
      recordId: json['recordId'] as String? ?? '',
      action: (json['action'] as String?) == 'delete' ? SyncAction.delete : SyncAction.upsert,
      payload: json['payload'] is Map
          ? Map<String, dynamic>.from(json['payload'] as Map)
          : <String, dynamic>{},
      version: (json['version'] as num?)?.toInt() ?? 1,
      platform: json['platform'] as String? ?? 'unknown',
      uid: json['uid'] as String? ?? '',
      localStatus: SyncRecordStatus.values.firstWhere(
        (e) => e.name == json['localStatus'],
        orElse: () => SyncRecordStatus.pending,
      ),
      remoteStatus: SyncRecordStatus.values.firstWhere(
        (e) => e.name == json['remoteStatus'],
        orElse: () => SyncRecordStatus.pending,
      ),
      attemptCount: (json['attemptCount'] as num?)?.toInt() ?? 0,
      errorCode: json['errorCode'] as String?,
      errorMessage: json['errorMessage'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      lastAttemptAt: json['lastAttemptAt'] != null
          ? DateTime.tryParse(json['lastAttemptAt'] as String)
          : null,
      syncedAt: json['syncedAt'] != null
          ? DateTime.tryParse(json['syncedAt'] as String)
          : null,
    );
  }
}
