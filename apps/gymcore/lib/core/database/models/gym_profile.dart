class GymProfile {
  final String id;
  final String name;
  final String branchName;
  final String currencyCode;
  final String? logoPath;
  final String themeMode;
  final String themePreset;
  final int gracePeriodDays;
  final int notificationsDaysBefore;
  final bool receiptEnabled;
  final bool accessEnabled;

  const GymProfile({
    required this.id,
    required this.name,
    required this.branchName,
    required this.currencyCode,
    required this.logoPath,
    required this.themeMode,
    required this.themePreset,
    required this.gracePeriodDays,
    required this.notificationsDaysBefore,
    required this.receiptEnabled,
    required this.accessEnabled,
  });

  factory GymProfile.fromMap(Map<String, Object?> map) {
    return GymProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      branchName: map['branch_name'] as String,
      currencyCode: map['currency_code'] as String,
      logoPath: map['logo_path'] as String?,
      themeMode: map['theme_mode'] as String,
      themePreset: map['theme_preset'] as String,
      gracePeriodDays: map['grace_period_days'] as int,
      notificationsDaysBefore: map['notifications_days_before'] as int,
      receiptEnabled: (map['receipt_enabled'] as int) == 1,
      accessEnabled: (map['access_enabled'] as int) == 1,
    );
  }
}
