import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'models/app_models.dart';
import 'screens/home_studio_screen.dart';
import 'screens/prayer_azkar_screen.dart';
import 'screens/system_screen.dart';
import 'screens/tasks_habits_screen.dart';
import 'services/widget_sync_service.dart';
import 'theme/cyber_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NeonPulseApp());
}

class NeonPulseApp extends StatefulWidget {
  const NeonPulseApp({super.key});

  @override
  State<NeonPulseApp> createState() => _NeonPulseAppState();
}

class _NeonPulseAppState extends State<NeonPulseApp>
    with WidgetsBindingObserver {
  final WidgetSyncService _sync = WidgetSyncService();

  int _selectedTab = 0;
  bool _isLoading = true;
  bool _isSyncing = false;

  NeonPalette _palette = NeonPalette.presets.first;
  CityOption _city = CityOption.cities.first;
  bool _scanlines = true;
  bool _use12h = false;
  int _hijriOffset = 0;
  String _quickNote = 'شرب 8 أكواب ماء اليوم';
  int _zikrIndex = 0;
  int _tasbeehCount = 0;
  List<TaskItem> _tasks = List.of(TaskItem.defaultTasks);
  List<HabitItem> _habits = List.of(HabitItem.defaultHabits);
  WeatherData _weather = WeatherData.fallback;
  SystemTelemetry _telemetry = SystemTelemetry.fallback;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reloadFromNativeAndSync();
    }
  }

  Future<void> _bootstrap() async {
    final loaded = await _sync.loadLocalState();
    final telemetry = await _sync.fetchTelemetry();
    if (!mounted) return;
    setState(() {
      _palette = NeonPalette.fromKey(loaded['themeKey'] as String?);
      _city = CityOption.fromId(loaded['cityId'] as String?);
      _scanlines = loaded['scanlines'] as bool? ?? true;
      _use12h = loaded['use12h'] as bool? ?? false;
      _hijriOffset = loaded['hijriOffset'] as int? ?? 0;
      _quickNote = loaded['quickNote'] as String? ?? _quickNote;
      _zikrIndex = loaded['zikrIndex'] as int? ?? 0;
      _tasbeehCount = loaded['tasbeehCount'] as int? ?? 0;
      _tasks = loaded['tasks'] as List<TaskItem>;
      _habits = loaded['habits'] as List<HabitItem>;
      _weather = loaded['weather'] as WeatherData;
      _telemetry = telemetry;
      _isLoading = false;
    });

    await _syncNow();
    _refreshWeather();
  }

  Future<void> _reloadFromNativeAndSync() async {
    final loaded = await _sync.loadLocalState();
    final telemetry = await _sync.fetchTelemetry();
    if (!mounted) return;
    setState(() {
      _zikrIndex = loaded['zikrIndex'] as int? ?? _zikrIndex;
      _tasbeehCount = loaded['tasbeehCount'] as int? ?? _tasbeehCount;
      _tasks = loaded['tasks'] as List<TaskItem>;
      _telemetry = telemetry;
    });
  }

  Future<void> _persistAndSync() async {
    await _sync.saveLocalState(
      themeKey: _palette.key,
      cityId: _city.id,
      scanlines: _scanlines,
      use12h: _use12h,
      hijriOffset: _hijriOffset,
      quickNote: _quickNote,
      zikrIndex: _zikrIndex,
      tasbeehCount: _tasbeehCount,
      tasks: _tasks,
      habits: _habits,
      weather: _weather,
    );
    await _syncNow();
  }

  Future<void> _syncNow({bool showSpinner = false}) async {
    if (showSpinner && mounted) setState(() => _isSyncing = true);
    final prayers = _sync.computePrayerTimes(_city, DateTime.now());
    await _sync.syncAllWidgets(
      palette: _palette,
      city: _city,
      scanlines: _scanlines,
      use12h: _use12h,
      hijriOffset: _hijriOffset,
      weather: _weather,
      prayers: prayers,
      zikrIndex: _zikrIndex,
      tasbeehCount: _tasbeehCount,
      tasks: _tasks,
      habits: _habits,
      quickNote: _quickNote,
      telemetry: _telemetry,
    );
    if (showSpinner && mounted) {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _refreshWeather() async {
    final fresh = await _sync.fetchWeather(_city, _weather);
    if (!mounted) return;
    setState(() => _weather = fresh);
    await _persistAndSync();
  }

  Future<void> _refreshTelemetry() async {
    final fresh = await _sync.fetchTelemetry();
    if (!mounted) return;
    setState(() => _telemetry = fresh);
    await _syncNow();
  }

  void _showMessage(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _palette.panelAlt,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final prayers = _sync.computePrayerTimes(_city, _now);
    final clockText = _sync.formatClockTime(_now, use12h: _use12h);
    final hijriDate = _sync.formatHijriDate(_now, _hijriOffset);
    final gregDate = _sync.formatGregorianDate(_now);
    final zikrText = AzkarCatalog.items[_zikrIndex % AzkarCatalog.items.length];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NeonPulse Widgets',
      theme: buildCyberTheme(_palette),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ScanlineOverlay(
            enabled: _scanlines,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: Builder(
        builder: (context) {
          final pages = [
            HomeStudioScreen(
              palette: _palette,
              scanlines: _scanlines,
              use12h: _use12h,
              isSyncing: _isSyncing,
              clockText: clockText,
              hijriDate: hijriDate,
              gregDate: gregDate,
              city: _city,
              weather: _weather,
              prayerSummary: prayers,
              zikrText: zikrText,
              tasbeehCount: _tasbeehCount,
              tasks: _tasks,
              habits: _habits,
              quickNote: _quickNote,
              telemetry: _telemetry,
              onThemeChanged: (key) {
                setState(() => _palette = NeonPalette.fromKey(key));
                _persistAndSync();
              },
              onScanlinesChanged: (val) {
                setState(() => _scanlines = val);
                _persistAndSync();
              },
              onUse12hChanged: (val) {
                setState(() => _use12h = val);
                _persistAndSync();
              },
              onSyncAll: () async {
                await _refreshTelemetry();
                await _refreshWeather();
                await _syncNow(showSpinner: true);
                if (context.mounted) {
                  _showMessage(context, 'تم تحديث ومزامنة جميع الويدجتات الأربعة ⚡');
                }
              },
              onPinWidget: (provider) async {
                final ok = await _sync.pinWidgetToHomeScreen(provider);
                if (context.mounted) {
                  _showMessage(
                    context,
                    ok
                        ? 'تم إرسال طلب إضافة الويدجت للشاشة الرئيسية'
                        : 'اضغط مطولاً على الشاشة الرئيسية لإضافة الويدجت يدوياً',
                  );
                }
              },
              onTasbeehTap: () {
                setState(() {
                  _tasbeehCount = _tasbeehCount >= 33 ? 1 : _tasbeehCount + 1;
                });
                _persistAndSync();
              },
              onNextZikrTap: () {
                setState(() {
                  _zikrIndex = (_zikrIndex + 1) % AzkarCatalog.items.length;
                  _tasbeehCount = 0;
                });
                _persistAndSync();
              },
              onToggleTask: (id) {
                setState(() {
                  _tasks = _tasks
                      .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
                      .toList();
                });
                _persistAndSync();
              },
              onIncrementHabit: (id) {
                setState(() {
                  _habits = _habits
                      .map((h) => h.id == id ? h.copyWith(streak: h.streak + 1) : h)
                      .toList();
                });
                _persistAndSync();
              },
              onRefreshTelemetry: _refreshTelemetry,
            ),
            PrayerAzkarScreen(
              palette: _palette,
              city: _city,
              hijriOffset: _hijriOffset,
              hijriDate: hijriDate,
              summary: prayers,
              weather: _weather,
              zikrIndex: _zikrIndex,
              tasbeehCount: _tasbeehCount,
              onCityChanged: (cityId) {
                setState(() => _city = CityOption.fromId(cityId));
                _refreshWeather();
                _persistAndSync();
              },
              onHijriOffsetChanged: (offset) {
                setState(() => _hijriOffset = offset);
                _persistAndSync();
              },
              onTasbeehTap: () {
                setState(() {
                  _tasbeehCount = _tasbeehCount >= 33 ? 1 : _tasbeehCount + 1;
                });
                _persistAndSync();
              },
              onResetTasbeeh: () {
                setState(() => _tasbeehCount = 0);
                _persistAndSync();
              },
              onNextZikr: () {
                setState(() {
                  _zikrIndex = (_zikrIndex + 1) % AzkarCatalog.items.length;
                  _tasbeehCount = 0;
                });
                _persistAndSync();
              },
              onRefreshWeather: () async {
                await _refreshWeather();
                if (context.mounted) {
                  _showMessage(context, 'تم تحديث الطقس لمدينة ${_city.nameAr}');
                }
              },
            ),
            TasksHabitsScreen(
              palette: _palette,
              tasks: _tasks,
              habits: _habits,
              quickNote: _quickNote,
              onAddTask: (title) {
                setState(() {
                  _tasks = [
                    TaskItem(
                      id: 't_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                    ),
                    ..._tasks,
                  ];
                });
                _persistAndSync();
              },
              onToggleTask: (id) {
                setState(() {
                  _tasks = _tasks
                      .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
                      .toList();
                });
                _persistAndSync();
              },
              onDeleteTask: (id) {
                setState(() => _tasks = _tasks.where((t) => t.id != id).toList());
                _persistAndSync();
              },
              onIncrementHabit: (id) {
                setState(() {
                  _habits = _habits
                      .map((h) => h.id == id ? h.copyWith(streak: h.streak + 1) : h)
                      .toList();
                });
                _persistAndSync();
              },
              onResetHabit: (id) {
                setState(() {
                  _habits = _habits
                      .map((h) => h.id == id ? h.copyWith(streak: 0) : h)
                      .toList();
                });
                _persistAndSync();
              },
              onSaveNote: (note) {
                setState(() => _quickNote = note);
                _persistAndSync();
                _showMessage(context, 'تم حفظ ومزامنة الملاحظة السريعة');
              },
            ),
            SystemScreen(
              palette: _palette,
              telemetry: _telemetry,
              onRefresh: _refreshTelemetry,
              onSyncAll: () async {
                await _refreshTelemetry();
                await _syncNow(showSpinner: true);
                if (context.mounted) {
                  _showMessage(context, 'تم تحديث بيانات النظام على الويدجتات');
                }
              },
              onPinWidget: (provider) async {
                final ok = await _sync.pinWidgetToHomeScreen(provider);
                if (context.mounted) {
                  _showMessage(
                    context,
                    ok
                        ? 'تم إرسال طلب التثبيت'
                        : 'اضغط مطولاً على الشاشة الرئيسية لإضافة الويدجت',
                  );
                }
              },
            ),
          ];

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _palette.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _palette.primary.withValues(alpha: 0.75),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'NEONPULSE // WIDGETS',
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Center(
                    child: Text(
                      _city.nameAr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _palette.secondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: _palette.primary),
                  )
                : IndexedStack(
                    index: _selectedTab,
                    children: pages,
                  ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.widgets_outlined),
                  selectedIcon: Icon(Icons.widgets),
                  label: 'الاستوديو',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mosque_outlined),
                  selectedIcon: Icon(Icons.mosque),
                  label: 'الصلاة',
                ),
                NavigationDestination(
                  icon: Icon(Icons.check_box_outlined),
                  selectedIcon: Icon(Icons.check_box),
                  label: 'المهام',
                ),
                NavigationDestination(
                  icon: Icon(Icons.memory_outlined),
                  selectedIcon: Icon(Icons.memory),
                  label: 'النظام',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
