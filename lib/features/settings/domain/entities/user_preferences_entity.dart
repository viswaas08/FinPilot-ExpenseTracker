class UserPreferencesEntity {
  final String currencyCode;
  final String currencySymbol;
  final String currencyName;
  final String themeMode; // 'dark', 'light', 'system'
  final bool isBiometricsEnabled;
  final String languageCode;
  final String defaultAccountType; // 'Bank Account', 'E-Wallet', 'Cash'
  final String defaultAccountName;
  final DateTime? lastBackupDate;

  const UserPreferencesEntity({
    this.currencyCode = 'INR',
    this.currencySymbol = '₹',
    this.currencyName = 'Indian Rupee',
    this.themeMode = 'light',
    this.isBiometricsEnabled = true,
    this.languageCode = 'en',
    this.defaultAccountType = 'Bank Account',
    this.defaultAccountName = 'HDFC Bank',
    this.lastBackupDate,
  });

  UserPreferencesEntity copyWith({
    String? currencyCode,
    String? currencySymbol,
    String? currencyName,
    String? themeMode,
    bool? isBiometricsEnabled,
    String? languageCode,
    String? defaultAccountType,
    String? defaultAccountName,
    DateTime? lastBackupDate,
  }) {
    return UserPreferencesEntity(
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyName: currencyName ?? this.currencyName,
      themeMode: themeMode ?? this.themeMode,
      isBiometricsEnabled: isBiometricsEnabled ?? this.isBiometricsEnabled,
      languageCode: languageCode ?? this.languageCode,
      defaultAccountType: defaultAccountType ?? this.defaultAccountType,
      defaultAccountName: defaultAccountName ?? this.defaultAccountName,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
    );
  }

  factory UserPreferencesEntity.fromJson(Map<String, dynamic> jsonInput) {
    final json = Map<String, dynamic>.from(jsonInput);
    return UserPreferencesEntity(
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      currencySymbol: json['currencySymbol'] as String? ?? '₹',
      currencyName: json['currencyName'] as String? ?? 'Indian Rupee',
      themeMode: json['themeMode'] as String? ?? 'light',
      isBiometricsEnabled: json['isBiometricsEnabled'] as bool? ?? true,
      languageCode: json['languageCode'] as String? ?? 'en',
      defaultAccountType: json['defaultAccountType'] as String? ?? 'Bank Account',
      defaultAccountName: json['defaultAccountName'] as String? ?? 'HDFC Bank',
      lastBackupDate: json['lastBackupDate'] != null
          ? DateTime.parse(json['lastBackupDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currencyCode': currencyCode,
      'currencySymbol': currencySymbol,
      'currencyName': currencyName,
      'themeMode': themeMode,
      'isBiometricsEnabled': isBiometricsEnabled,
      'languageCode': languageCode,
      'defaultAccountType': defaultAccountType,
      'defaultAccountName': defaultAccountName,
      'lastBackupDate': lastBackupDate?.toIso8601String(),
    };
  }
}
