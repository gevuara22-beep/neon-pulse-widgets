import 'dart:convert';

class CityOption {
  final String id;
  final String nameAr;
  final String nameEn;
  final double lat;
  final double lon;
  final String calcMethod;

  const CityOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.lat,
    required this.lon,
    required this.calcMethod,
  });

  static const List<CityOption> cities = [
    CityOption(
      id: 'riyadh',
      nameAr: 'الرياض',
      nameEn: 'Riyadh',
      lat: 24.7136,
      lon: 46.6753,
      calcMethod: 'umm_al_qura',
    ),
    CityOption(
      id: 'makkah',
      nameAr: 'مكة المكرمة',
      nameEn: 'Makkah',
      lat: 21.3891,
      lon: 39.8579,
      calcMethod: 'umm_al_qura',
    ),
    CityOption(
      id: 'jeddah',
      nameAr: 'جدة',
      nameEn: 'Jeddah',
      lat: 21.4858,
      lon: 39.1925,
      calcMethod: 'umm_al_qura',
    ),
    CityOption(
      id: 'madinah',
      nameAr: 'المدينة المنورة',
      nameEn: 'Madinah',
      lat: 24.5247,
      lon: 39.5692,
      calcMethod: 'umm_al_qura',
    ),
    CityOption(
      id: 'dammam',
      nameAr: 'الدمام',
      nameEn: 'Dammam',
      lat: 26.4207,
      lon: 50.0888,
      calcMethod: 'umm_al_qura',
    ),
    CityOption(
      id: 'dubai',
      nameAr: 'دبي',
      nameEn: 'Dubai',
      lat: 25.2048,
      lon: 55.2708,
      calcMethod: 'dubai',
    ),
    CityOption(
      id: 'cairo',
      nameAr: 'القاهرة',
      nameEn: 'Cairo',
      lat: 30.0444,
      lon: 31.2357,
      calcMethod: 'egyptian',
    ),
  ];

  static CityOption fromId(String? id) {
    return cities.firstWhere(
      (c) => c.id == id,
      orElse: () => cities.first,
    );
  }
}

class TaskItem {
  final String id;
  final String title;
  final bool done;

  const TaskItem({
    required this.id,
    required this.title,
    this.done = false,
  });

  TaskItem copyWith({String? title, bool? done}) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory TaskItem.fromJson(Map<String, dynamic> map) => TaskItem(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        done: map['done'] == true,
      );

  static String encodeList(List<TaskItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<TaskItem> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return defaultTasks;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(TaskItem.fromJson)
          .toList();
    } catch (_) {
      return defaultTasks;
    }
  }

  static const List<TaskItem> defaultTasks = [
    TaskItem(id: 't1', title: 'مراجعة أذكار الصباح', done: true),
    TaskItem(id: 't2', title: 'إنجاز مهام العمل الرئيسية', done: false),
    TaskItem(id: 't3', title: 'قراءة 10 صفحات قبل النوم', done: false),
  ];
}

class HabitItem {
  final String id;
  final String label;
  final int streak;
  final int target;

  const HabitItem({
    required this.id,
    required this.label,
    required this.streak,
    this.target = 30,
  });

  HabitItem copyWith({int? streak, String? label}) => HabitItem(
        id: id,
        label: label ?? this.label,
        streak: streak ?? this.streak,
        target: target,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'streak': streak,
        'target': target,
      };

  factory HabitItem.fromJson(Map<String, dynamic> map) => HabitItem(
        id: map['id']?.toString() ?? '',
        label: map['label']?.toString() ?? '',
        streak: (map['streak'] as num?)?.toInt() ?? 0,
        target: (map['target'] as num?)?.toInt() ?? 30,
      );

  static String encodeList(List<HabitItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<HabitItem> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return defaultHabits;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(HabitItem.fromJson)
          .toList();
    } catch (_) {
      return defaultHabits;
    }
  }

  static const List<HabitItem> defaultHabits = [
    HabitItem(id: 'water', label: 'ماء', streak: 7, target: 30),
    HabitItem(id: 'quran', label: 'قرآن', streak: 14, target: 30),
    HabitItem(id: 'walk', label: 'مشي', streak: 5, target: 30),
  ];
}

class WeatherData {
  final int tempC;
  final String conditionAr;
  final String iconSymbol;
  final int humidity;
  final double windKmh;
  final bool isLive;

  const WeatherData({
    required this.tempC,
    required this.conditionAr,
    required this.iconSymbol,
    this.humidity = 28,
    this.windKmh = 12,
    this.isLive = false,
  });

  static const WeatherData fallback = WeatherData(
    tempC: 23,
    conditionAr: 'سماء صافية',
    iconSymbol: '☀',
    humidity: 26,
    windKmh: 11,
    isLive: false,
  );
}

class PrayerEntry {
  final String key;
  final String nameAr;
  final DateTime time;
  final String formatted;

  const PrayerEntry({
    required this.key,
    required this.nameAr,
    required this.time,
    required this.formatted,
  });
}

class PrayerSummary {
  final List<PrayerEntry> entries;
  final int nextIndex;
  final String nextNameAr;
  final String countdownLabel;
  final double progressToNext;

  const PrayerSummary({
    required this.entries,
    required this.nextIndex,
    required this.nextNameAr,
    required this.countdownLabel,
    required this.progressToNext,
  });
}

class SystemTelemetry {
  final int batteryLevel;
  final bool isCharging;
  final int ramUsedPct;
  final double ramUsedGb;
  final double ramTotalGb;
  final int storageUsedPct;
  final double storageUsedGb;
  final double storageTotalGb;
  final String networkLabel;
  final int networkStrengthPct;
  final bool isNative;

  const SystemTelemetry({
    required this.batteryLevel,
    required this.isCharging,
    required this.ramUsedPct,
    required this.ramUsedGb,
    required this.ramTotalGb,
    required this.storageUsedPct,
    required this.storageUsedGb,
    required this.storageTotalGb,
    required this.networkLabel,
    required this.networkStrengthPct,
    this.isNative = false,
  });

  static const SystemTelemetry fallback = SystemTelemetry(
    batteryLevel: 84,
    isCharging: true,
    ramUsedPct: 58,
    ramUsedGb: 4.6,
    ramTotalGb: 8.0,
    storageUsedPct: 47,
    storageUsedGb: 60.2,
    storageTotalGb: 128.0,
    networkLabel: 'Wi-Fi 5G',
    networkStrengthPct: 90,
    isNative: false,
  );
}

class AzkarCatalog {
  static const List<String> items = [
    'سبحان الله وبحمده، سبحان الله العظيم',
    'الحمد لله حمداً كثيراً طيباً مباركاً فيه',
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد',
    'أستغفر الله العظيم وأتوب إليه',
    'اللهم صلِّ وسلم وبارك على نبينا محمد',
    'لا حول ولا قوة إلا بالله العلي العظيم',
    'حسبي الله لا إله إلا هو عليه توكلت',
  ];
}
