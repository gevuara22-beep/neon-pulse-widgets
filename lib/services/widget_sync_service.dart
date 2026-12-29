import 'dart:convert';
import 'package:adhan/adhan.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';
import '../theme/cyber_theme.dart';

class WidgetSyncService {
  static const String androidPackage = 'com.neonpulse.neon_pulse_widgets';
  static const String clockProvider = 'CyberClockWidgetProvider';
  static const String prayerProvider = 'CyberPrayerWidgetProvider';
  static const String tasksProvider = 'CyberTasksWidgetProvider';
  static const String systemProvider = 'CyberSystemWidgetProvider';

  static const MethodChannel _telemetryChannel =
      MethodChannel('com.neonpulse.widgets/telemetry');

  static const List<String> _arabicWeekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الثاني',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _gregorianMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  Future<Map<String, dynamic>> loadLocalState() async {
    final prefs = await SharedPreferences.getInstance();
    // Pick up any native widget edits (tasbeeh / zikr / task toggles)
    int? nativeTasbeeh;
    int? nativeZikrIdx;
    String? nativeTasksJson;
    try {
      nativeTasbeeh = await HomeWidget.getWidgetData<int>('tasbeeh_count');
      nativeZikrIdx = await HomeWidget.getWidgetData<int>('zikr_index');
      nativeTasksJson = await HomeWidget.getWidgetData<String>('tasks_json');
    } catch (_) {}

    final themeKey = prefs.getString('theme_key') ?? 'cyan';
    final cityId = prefs.getString('city_id') ?? 'riyadh';
    final scanlines = prefs.getBool('scanlines_enabled') ?? true;
    final use12h = prefs.getBool('use_12h') ?? false;
    final hijriOffset = prefs.getInt('hijri_offset') ?? 0;
    final quickNote = prefs.getString('quick_note') ?? 'شرب 8 أكواب ماء اليوم';
    final zikrIndex = nativeZikrIdx ?? prefs.getInt('zikr_index') ?? 0;
    final tasbeehCount = nativeTasbeeh ?? prefs.getInt('tasbeeh_count') ?? 0;
    final tasks = TaskItem.decodeList(
      nativeTasksJson ?? prefs.getString('tasks_json'),
    );
    final habits = HabitItem.decodeList(prefs.getString('habits_json'));

    final cachedTemp = prefs.getInt('weather_temp');
    final cachedCond = prefs.getString('weather_cond');
    final cachedIcon = prefs.getString('weather_icon');
    final weather = (cachedTemp != null && cachedCond != null)
        ? WeatherData(
            tempC: cachedTemp,
            conditionAr: cachedCond,
            iconSymbol: cachedIcon ?? '☀',
            humidity: prefs.getInt('weather_humidity') ?? 26,
            windKmh: prefs.getDouble('weather_wind') ?? 11,
            isLive: false,
          )
        : WeatherData.fallback;

    return {
      'themeKey': themeKey,
      'cityId': cityId,
      'scanlines': scanlines,
      'use12h': use12h,
      'hijriOffset': hijriOffset,
      'quickNote': quickNote,
      'zikrIndex': zikrIndex % AzkarCatalog.items.length,
      'tasbeehCount': tasbeehCount,
      'tasks': tasks,
      'habits': habits,
      'weather': weather,
    };
  }

  Future<void> saveLocalState({
    required String themeKey,
    required String cityId,
    required bool scanlines,
    required bool use12h,
    required int hijriOffset,
    required String quickNote,
    required int zikrIndex,
    required int tasbeehCount,
    required List<TaskItem> tasks,
    required List<HabitItem> habits,
    required WeatherData weather,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_key', themeKey);
    await prefs.setString('city_id', cityId);
    await prefs.setBool('scanlines_enabled', scanlines);
    await prefs.setBool('use_12h', use12h);
    await prefs.setInt('hijri_offset', hijriOffset);
    await prefs.setString('quick_note', quickNote);
    await prefs.setInt('zikr_index', zikrIndex);
    await prefs.setInt('tasbeeh_count', tasbeehCount);
    await prefs.setString('tasks_json', TaskItem.encodeList(tasks));
    await prefs.setString('habits_json', HabitItem.encodeList(habits));
    await prefs.setInt('weather_temp', weather.tempC);
    await prefs.setString('weather_cond', weather.conditionAr);
    await prefs.setString('weather_icon', weather.iconSymbol);
    await prefs.setInt('weather_humidity', weather.humidity);
    await prefs.setDouble('weather_wind', weather.windKmh);
  }

  String formatHijriDate(DateTime now, int offsetDays) {
    final adjusted = now.add(Duration(days: offsetDays));
    final h = HijriCalendar.fromDate(adjusted);
    final weekday = _arabicWeekdays[adjusted.weekday - 1];
    final monthName = _hijriMonths[(h.hMonth - 1).clamp(0, 11)];
    return '$weekday، ${h.hDay} $monthName ${h.hYear} هـ';
  }

  String formatGregorianDate(DateTime now) {
    final monthName = _gregorianMonths[(now.month - 1).clamp(0, 11)];
    return '${now.day} $monthName ${now.year}';
  }

  String formatClockTime(DateTime time, {bool use12h = false}) {
    var hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    if (use12h) {
      final period = hour >= 12 ? 'م' : 'ص';
      hour = hour % 12;
      if (hour == 0) hour = 12;
      return '${hour.toString().padLeft(2, '0')}:$minute $period';
    }
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  PrayerSummary computePrayerTimes(CityOption city, DateTime now) {
    final coordinates = Coordinates(city.lat, city.lon);
    final CalculationParameters params = switch (city.calcMethod) {
      'dubai' => CalculationMethod.dubai.getParameters(),
      'egyptian' => CalculationMethod.egyptian.getParameters(),
      _ => CalculationMethod.umm_al_qura.getParameters(),
    };
    params.madhab = Madhab.shafi;

    final prayerTimes = PrayerTimes.today(coordinates, params);
    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    final entries = [
      PrayerEntry(
        key: 'fajr',
        nameAr: 'الفجر',
        time: prayerTimes.fajr,
        formatted: fmt(prayerTimes.fajr),
      ),
      PrayerEntry(
        key: 'dhuhr',
        nameAr: 'الظهر',
        time: prayerTimes.dhuhr,
        formatted: fmt(prayerTimes.dhuhr),
      ),
      PrayerEntry(
        key: 'asr',
        nameAr: 'العصر',
        time: prayerTimes.asr,
        formatted: fmt(prayerTimes.asr),
      ),
      PrayerEntry(
        key: 'maghrib',
        nameAr: 'المغرب',
        time: prayerTimes.maghrib,
        formatted: fmt(prayerTimes.maghrib),
      ),
      PrayerEntry(
        key: 'isha',
        nameAr: 'العشاء',
        time: prayerTimes.isha,
        formatted: fmt(prayerTimes.isha),
      ),
    ];

    int nextIndex = entries.indexWhere((e) => e.time.isAfter(now));
    DateTime nextTime;
    DateTime prevTime;

    if (nextIndex == -1) {
      nextIndex = 0;
      nextTime = entries[0].time.add(const Duration(days: 1));
      prevTime = entries.last.time;
    } else {
      nextTime = entries[nextIndex].time;
      prevTime = nextIndex == 0
          ? entries.last.time.subtract(const Duration(days: 1))
          : entries[nextIndex - 1].time;
    }

    final remaining = nextTime.difference(now);
    final totalSpan = nextTime.difference(prevTime).inSeconds.clamp(1, 86400);
    final elapsed = now.difference(prevTime).inSeconds.clamp(0, totalSpan);
    final progress = elapsed / totalSpan;

    final h = remaining.inHours.toString().padLeft(2, '0');
    final m = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final s = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return PrayerSummary(
      entries: entries,
      nextIndex: nextIndex,
      nextNameAr: entries[nextIndex].nameAr,
      countdownLabel: '-$h:$m:$s',
      progressToNext: progress,
    );
  }

  Future<WeatherData> fetchWeather(CityOption city, WeatherData fallback) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${city.lat}&longitude=${city.lon}'
        '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return fallback;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>?;
      if (current == null) return fallback;
      final temp = (current['temperature_2m'] as num?)?.round() ?? fallback.tempC;
      final code = (current['weather_code'] as num?)?.toInt() ?? 0;
      final humidity =
          (current['relative_humidity_2m'] as num?)?.round() ?? 26;
      final wind = (current['wind_speed_10m'] as num?)?.toDouble() ?? 11;
      final mapped = _mapWmoCode(code);

      return WeatherData(
        tempC: temp,
        conditionAr: mapped.$1,
        iconSymbol: mapped.$2,
        humidity: humidity,
        windKmh: wind,
        isLive: true,
      );
    } catch (_) {
      return fallback;
    }
  }

  (String, String) _mapWmoCode(int code) {
    if (code == 0) return ('سماء صافية', '☀');
    if (code <= 3) return ('غائم جزئياً', '⛅');
    if (code <= 48) return ('ضبابي', '🌫');
    if (code <= 67) return ('ممطر', '🌧');
    if (code <= 77) return ('بارد / ثلجي', '❄');
    if (code <= 82) return ('زخات مطر', '🌦');
    if (code >= 95) return ('عاصف', '⛈');
    return ('معتدل', '🌤');
  }

  Future<SystemTelemetry> fetchTelemetry() async {
    try {
      final map = await _telemetryChannel
          .invokeMapMethod<String, dynamic>('getSystemTelemetry');
      if (map == null) return SystemTelemetry.fallback;
      return SystemTelemetry(
        batteryLevel: (map['batteryLevel'] as num?)?.toInt() ?? 84,
        isCharging: map['isCharging'] == true,
        ramUsedPct: (map['ramUsedPct'] as num?)?.toInt() ?? 58,
        ramUsedGb: (map['ramUsedGb'] as num?)?.toDouble() ?? 4.6,
        ramTotalGb: (map['ramTotalGb'] as num?)?.toDouble() ?? 8.0,
        storageUsedPct: (map['storageUsedPct'] as num?)?.toInt() ?? 47,
        storageUsedGb: (map['storageUsedGb'] as num?)?.toDouble() ?? 60.2,
        storageTotalGb: (map['storageTotalGb'] as num?)?.toDouble() ?? 128.0,
        networkLabel: map['networkLabel']?.toString() ?? 'Wi-Fi',
        networkStrengthPct: (map['networkStrengthPct'] as num?)?.toInt() ?? 88,
        isNative: true,
      );
    } catch (_) {
      return SystemTelemetry.fallback;
    }
  }

  Future<void> syncAllWidgets({
    required NeonPalette palette,
    required CityOption city,
    required bool scanlines,
    required bool use12h,
    required int hijriOffset,
    required WeatherData weather,
    required PrayerSummary prayers,
    required int zikrIndex,
    required int tasbeehCount,
    required List<TaskItem> tasks,
    required List<HabitItem> habits,
    required String quickNote,
    required SystemTelemetry telemetry,
  }) async {
    final now = DateTime.now();
    try {
      // Shared theme keys
      await HomeWidget.saveWidgetData<String>('theme_key', palette.key);
      await HomeWidget.saveWidgetData<String>(
        'theme_primary_hex',
        palette.primaryHex,
      );
      await HomeWidget.saveWidgetData<String>(
        'theme_secondary_hex',
        palette.secondaryHex,
      );
      await HomeWidget.saveWidgetData<bool>('scanlines_enabled', scanlines);

      // Clock + Weather + Hijri
      await HomeWidget.saveWidgetData<bool>('use_12h', use12h);
      await HomeWidget.saveWidgetData<String>(
        'hijri_date',
        formatHijriDate(now, hijriOffset),
      );
      await HomeWidget.saveWidgetData<String>(
        'greg_date',
        formatGregorianDate(now),
      );
      await HomeWidget.saveWidgetData<String>('weather_city', city.nameAr);
      await HomeWidget.saveWidgetData<int>('weather_temp', weather.tempC);
      await HomeWidget.saveWidgetData<String>(
        'weather_cond',
        weather.conditionAr,
      );
      await HomeWidget.saveWidgetData<String>(
        'weather_icon',
        weather.iconSymbol,
      );

      // Prayer & Azkar
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_name',
        prayers.nextNameAr,
      );
      await HomeWidget.saveWidgetData<String>(
        'next_prayer_countdown',
        prayers.countdownLabel,
      );
      await HomeWidget.saveWidgetData<int>(
        'next_prayer_progress',
        (prayers.progressToNext * 100).round(),
      );
      await HomeWidget.saveWidgetData<int>('next_prayer_index', prayers.nextIndex);
      for (int i = 0; i < prayers.entries.length; i++) {
        await HomeWidget.saveWidgetData<String>(
          'prayer_${i}_name',
          prayers.entries[i].nameAr,
        );
        await HomeWidget.saveWidgetData<String>(
          'prayer_${i}_time',
          prayers.entries[i].formatted,
        );
      }
      final safeIdx = zikrIndex % AzkarCatalog.items.length;
      await HomeWidget.saveWidgetData<int>('zikr_index', safeIdx);
      await HomeWidget.saveWidgetData<String>(
        'zikr_text',
        AzkarCatalog.items[safeIdx],
      );
      await HomeWidget.saveWidgetData<int>('tasbeeh_count', tasbeehCount);

      // Tasks, Habits & Quick Note
      await HomeWidget.saveWidgetData<String>(
        'tasks_json',
        TaskItem.encodeList(tasks),
      );
      final doneCount = tasks.where((t) => t.done).length;
      await HomeWidget.saveWidgetData<String>(
        'tasks_progress_label',
        '$doneCount/${tasks.length} مكتمل',
      );
      await HomeWidget.saveWidgetData<int>(
        'tasks_progress_pct',
        tasks.isEmpty ? 0 : ((doneCount / tasks.length) * 100).round(),
      );
      await HomeWidget.saveWidgetData<String>('quick_note', quickNote);

      final habitsSummary =
          habits.take(3).map((h) => '${h.label} 🔥${h.streak}').join('  •  ');
      await HomeWidget.saveWidgetData<String>('habits_summary', habitsSummary);

      // System Telemetry snapshot
      await HomeWidget.saveWidgetData<int>('bat_pct', telemetry.batteryLevel);
      await HomeWidget.saveWidgetData<bool>('bat_charging', telemetry.isCharging);
      await HomeWidget.saveWidgetData<int>('ram_pct', telemetry.ramUsedPct);
      await HomeWidget.saveWidgetData<int>('disk_pct', telemetry.storageUsedPct);
      await HomeWidget.saveWidgetData<String>('net_label', telemetry.networkLabel);
      await HomeWidget.saveWidgetData<int>(
        'net_pct',
        telemetry.networkStrengthPct,
      );

      // Trigger refresh on all 4 native Android AppWidgetProviders
      await Future.wait([
        HomeWidget.updateWidget(
          name: clockProvider,
          qualifiedAndroidName: '$androidPackage.$clockProvider',
        ),
        HomeWidget.updateWidget(
          name: prayerProvider,
          qualifiedAndroidName: '$androidPackage.$prayerProvider',
        ),
        HomeWidget.updateWidget(
          name: tasksProvider,
          qualifiedAndroidName: '$androidPackage.$tasksProvider',
        ),
        HomeWidget.updateWidget(
          name: systemProvider,
          qualifiedAndroidName: '$androidPackage.$systemProvider',
        ),
      ]);
    } catch (_) {
      // Safe fallback when running in widget tests or non-Android previews.
    }
  }

  Future<bool> pinWidgetToHomeScreen(String providerClassName) async {
    try {
      await HomeWidget.requestPinWidget(
        name: providerClassName,
        qualifiedAndroidName: '$androidPackage.$providerClassName',
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
