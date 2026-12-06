// Preferensi tampilan, pengingat, dan data streak harian.

/// Preferensi tampilan & pengingat belajar.
class AppSettings {
  final String themeMode; // 'system' | 'light' | 'dark'
  final double fontScale; // 0.9 - 1.4
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  const AppSettings({
    this.themeMode = 'system',
    this.fontScale = 1.0,
    this.reminderEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 30,
  });

  AppSettings copyWith({
    String? themeMode,
    double? fontScale,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        fontScale: fontScale ?? this.fontScale,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'fontScale': fontScale,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        themeMode: (j['themeMode'] ?? 'system') as String,
        fontScale: (j['fontScale'] as num?)?.toDouble() ?? 1.0,
        reminderEnabled: (j['reminderEnabled'] ?? false) as bool,
        reminderHour: (j['reminderHour'] as num?)?.toInt() ?? 19,
        reminderMinute: (j['reminderMinute'] as num?)?.toInt() ?? 30,
      );
}

/// Data harian untuk streak dan grafik aktivitas.
class StreakData {
  final int count;
  final String lastDay; // format yyyy-mm-dd, '' bila belum pernah
  final List<String> studyDays; // hari-hari aktif (yyyy-mm-dd)
  final Map<String, int> activity; // yyyy-mm-dd -> jumlah aktivitas belajar

  const StreakData({
    this.count = 0,
    this.lastDay = '',
    this.studyDays = const [],
    this.activity = const {},
  });

  StreakData copyWith({
    int? count,
    String? lastDay,
    List<String>? studyDays,
    Map<String, int>? activity,
  }) =>
      StreakData(
        count: count ?? this.count,
        lastDay: lastDay ?? this.lastDay,
        studyDays: studyDays ?? this.studyDays,
        activity: activity ?? this.activity,
      );

  Map<String, dynamic> toJson() => {
        'count': count,
        'lastDay': lastDay,
        'studyDays': studyDays,
        'activity': activity,
      };

  factory StreakData.fromJson(Map<String, dynamic> j) => StreakData(
        count: (j['count'] as num?)?.toInt() ?? 0,
        lastDay: (j['lastDay'] ?? '') as String,
        studyDays: ((j['studyDays'] as List?) ?? const []).cast<String>(),
        activity: (((j['activity'] as Map?) ?? const {}) as Map)
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
      );
}
