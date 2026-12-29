import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../services/widget_sync_service.dart';
import '../theme/cyber_theme.dart';
import '../widgets/widget_previews.dart';

class HomeStudioScreen extends StatelessWidget {
  final NeonPalette palette;
  final bool scanlines;
  final bool use12h;
  final bool isSyncing;
  final String clockText;
  final String hijriDate;
  final String gregDate;
  final CityOption city;
  final WeatherData weather;
  final PrayerSummary prayerSummary;
  final String zikrText;
  final int tasbeehCount;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
  final String quickNote;
  final SystemTelemetry telemetry;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<bool> onScanlinesChanged;
  final ValueChanged<bool> onUse12hChanged;
  final VoidCallback onSyncAll;
  final ValueChanged<String> onPinWidget;
  final VoidCallback onTasbeehTap;
  final VoidCallback onNextZikrTap;
  final ValueChanged<String> onToggleTask;
  final ValueChanged<String> onIncrementHabit;
  final VoidCallback onRefreshTelemetry;

  const HomeStudioScreen({
    super.key,
    required this.palette,
    required this.scanlines,
    required this.use12h,
    required this.isSyncing,
    required this.clockText,
    required this.hijriDate,
    required this.gregDate,
    required this.city,
    required this.weather,
    required this.prayerSummary,
    required this.zikrText,
    required this.tasbeehCount,
    required this.tasks,
    required this.habits,
    required this.quickNote,
    required this.telemetry,
    required this.onThemeChanged,
    required this.onScanlinesChanged,
    required this.onUse12hChanged,
    required this.onSyncAll,
    required this.onPinWidget,
    required this.onTasbeehTap,
    required this.onNextZikrTap,
    required this.onToggleTask,
    required this.onIncrementHabit,
    required this.onRefreshTelemetry,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Theme presets + toggles
        CyberFrame(
          palette: palette,
          showGlow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'استوديو الثيم والنيون',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: isSyncing ? null : onSyncAll,
                    icon: isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync, size: 16),
                    label: Text(isSyncing ? 'جاري التزامن' : 'تحديث الكل'),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: const Color(0xFF05080F),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: NeonPalette.presets.map((preset) {
                  final selected = preset.key == palette.key;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => onThemeChanged(preset.key),
                    avatar: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: preset.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    label: Text(
                      preset.name,
                      style: const TextStyle(fontSize: 11),
                    ),
                    selectedColor: preset.primary.withValues(alpha: 0.2),
                    side: BorderSide(
                      color: selected
                          ? preset.primary
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'خطوط CRT',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: scanlines,
                      onChanged: onScanlinesChanged,
                    ),
                  ),
                  Expanded(
                    child: SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'نظام 12 ساعة',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: use12h,
                      onChanged: onUse12hChanged,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _SectionHeader(
          title: '1. الساعة والطقس والتقويم الهجري',
          subtitle: '4×2 • CyberClockWidgetProvider',
          palette: palette,
          onPin: () => onPinWidget(WidgetSyncService.clockProvider),
        ),
        CyberClockWidgetPreview(
          palette: palette,
          clockText: clockText,
          hijriDate: hijriDate,
          gregDate: gregDate,
          cityName: city.nameAr,
          weather: weather,
          telemetry: telemetry,
        ),
        const SizedBox(height: 18),

        _SectionHeader(
          title: '2. مواقيت الصلاة والأذكار التفاعلية',
          subtitle: '4×2 • CyberPrayerWidgetProvider',
          palette: palette,
          onPin: () => onPinWidget(WidgetSyncService.prayerProvider),
        ),
        CyberPrayerWidgetPreview(
          palette: palette,
          summary: prayerSummary,
          zikrText: zikrText,
          tasbeehCount: tasbeehCount,
          onTasbeehTap: onTasbeehTap,
          onNextZikrTap: onNextZikrTap,
        ),
        const SizedBox(height: 18),

        _SectionHeader(
          title: '3. المهام اليومية والعادات والملاحظة',
          subtitle: '4×2 • CyberTasksWidgetProvider',
          palette: palette,
          onPin: () => onPinWidget(WidgetSyncService.tasksProvider),
        ),
        CyberTasksWidgetPreview(
          palette: palette,
          tasks: tasks,
          habits: habits,
          quickNote: quickNote,
          onToggleTask: onToggleTask,
          onIncrementHabit: onIncrementHabit,
        ),
        const SizedBox(height: 18),

        _SectionHeader(
          title: '4. مراقبة أداء الجهاز (تليمتري)',
          subtitle: '4×2 • CyberSystemWidgetProvider',
          palette: palette,
          onPin: () => onPinWidget(WidgetSyncService.systemProvider),
        ),
        CyberSystemWidgetPreview(
          palette: palette,
          telemetry: telemetry,
          onRefreshTap: onRefreshTelemetry,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final NeonPalette palette;
  final VoidCallback onPin;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.palette,
    required this.onPin,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 10, color: palette.textDim),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onPin,
            icon: const Icon(Icons.add_to_home_screen, size: 15),
            label: const Text('تثبيت'),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.primary,
              side: BorderSide(color: palette.primary.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
