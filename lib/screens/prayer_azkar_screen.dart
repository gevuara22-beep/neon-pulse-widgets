import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../theme/cyber_theme.dart';

class PrayerAzkarScreen extends StatelessWidget {
  final NeonPalette palette;
  final CityOption city;
  final int hijriOffset;
  final String hijriDate;
  final PrayerSummary summary;
  final WeatherData weather;
  final int zikrIndex;
  final int tasbeehCount;
  final ValueChanged<String> onCityChanged;
  final ValueChanged<int> onHijriOffsetChanged;
  final VoidCallback onTasbeehTap;
  final VoidCallback onResetTasbeeh;
  final VoidCallback onNextZikr;
  final VoidCallback onRefreshWeather;

  const PrayerAzkarScreen({
    super.key,
    required this.palette,
    required this.city,
    required this.hijriOffset,
    required this.hijriDate,
    required this.summary,
    required this.weather,
    required this.zikrIndex,
    required this.tasbeehCount,
    required this.onCityChanged,
    required this.onHijriOffsetChanged,
    required this.onTasbeehTap,
    required this.onResetTasbeeh,
    required this.onNextZikr,
    required this.onRefreshWeather,
  });

  @override
  Widget build(BuildContext context) {
    final zikr = AzkarCatalog.items[zikrIndex % AzkarCatalog.items.length];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // City & Hijri settings
        CyberFrame(
          palette: palette,
          showGlow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: city.id,
                      decoration: const InputDecoration(
                        labelText: 'المدينة (الصلاة والطقس)',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      dropdownColor: palette.panelAlt,
                      items: CityOption.cities
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.nameAr),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) onCityChanged(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: onRefreshWeather,
                    tooltip: 'تحديث الطقس',
                    icon: const Icon(Icons.cloud_sync),
                    style: IconButton.styleFrom(
                      foregroundColor: palette.primary,
                      side: BorderSide(
                        color: palette.primary.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hijriDate,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.primary,
                          ),
                        ),
                        Text(
                          'الطقس: ${weather.iconSymbol} ${weather.tempC}° • ${weather.conditionAr}',
                          style: TextStyle(
                            fontSize: 11,
                            color: palette.textDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('تعديل هجري', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 6),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            onHijriOffsetChanged((hijriOffset - 1).clamp(-2, 2)),
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                      ),
                      Text(
                        '$hijriOffset',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: palette.primary,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            onHijriOffsetChanged((hijriOffset + 1).clamp(-2, 2)),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Prayer schedule
        CyberFrame(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'الصلاة القادمة: ${summary.nextNameAr}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    summary.countdownLabel,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: palette.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedNeonBar(
                progress: summary.progressToNext,
                color: palette.primary,
                height: 8,
                segments: 24,
              ),
              const SizedBox(height: 12),
              ...List.generate(summary.entries.length, (i) {
                final entry = summary.entries[i];
                final active = i == summary.nextIndex;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? palette.primary.withValues(alpha: 0.14)
                        : Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active
                          ? palette.primary
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        active ? Icons.bolt : Icons.access_time,
                        size: 16,
                        color: active ? palette.primary : palette.textDim,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.nameAr,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w500,
                          color: active ? palette.primary : palette.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        entry.formatted,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: active ? palette.primary : palette.textDim,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Glowing Digital Tasbeeh
        CyberFrame(
          palette: palette,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المسبحة والأذكار المتزامنة',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: palette.secondary,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onNextZikr,
                        tooltip: 'الذكر التالي',
                        icon: const Icon(Icons.skip_next),
                        color: palette.primary,
                      ),
                      IconButton(
                        onPressed: onResetTasbeeh,
                        tooltip: 'تصفير العدّاد',
                        icon: const Icon(Icons.restart_alt),
                        color: palette.textDim,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                zikr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: onTasbeehTap,
                borderRadius: BorderRadius.circular(80),
                child: Container(
                  width: 132,
                  height: 132,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.primary.withValues(alpha: 0.12),
                    border: Border.all(color: palette.primary, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.28),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$tasbeehCount',
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: palette.primary,
                        ),
                      ),
                      Text(
                        'اضغط للتسبيح',
                        style: TextStyle(fontSize: 11, color: palette.textDim),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedNeonBar(
                progress: (tasbeehCount % 33) / 33.0,
                color: palette.secondary,
                height: 7,
                segments: 33,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
