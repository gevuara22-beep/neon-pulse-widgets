import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../theme/cyber_theme.dart';

class CyberClockWidgetPreview extends StatelessWidget {
  final NeonPalette palette;
  final String clockText;
  final String hijriDate;
  final String gregDate;
  final String cityName;
  final WeatherData weather;
  final SystemTelemetry telemetry;
  final bool showGlow;

  const CyberClockWidgetPreview({
    super.key,
    required this.palette,
    required this.clockText,
    required this.hijriDate,
    required this.gregDate,
    required this.cityName,
    required this.weather,
    required this.telemetry,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return CyberFrame(
      palette: palette,
      showGlow: showGlow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: palette.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: palette.primary.withValues(alpha: 0.7),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'SYS.CLOCK // v2.0',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.4,
                            color: palette.textDim,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      clockText,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 34,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: palette.primary,
                        shadows: showGlow
                            ? [
                                Shadow(
                                  color: palette.primary.withValues(alpha: 0.5),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hijriDate,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      gregDate,
                      style: TextStyle(
                        fontSize: 11,
                        color: palette.textDim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                constraints: const BoxConstraints(minWidth: 96),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: palette.secondary.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      cityName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: palette.secondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          weather.iconSymbol,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${weather.tempC}°',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      weather.conditionAr,
                      style: TextStyle(fontSize: 10, color: palette.textDim),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'BAT',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SegmentedNeonBar(
                  progress: telemetry.batteryLevel / 100.0,
                  color: palette.primary,
                  height: 7,
                  segments: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${telemetry.batteryLevel}% ${telemetry.isCharging ? "CHG" : "DIS"}',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CyberPrayerWidgetPreview extends StatelessWidget {
  final NeonPalette palette;
  final PrayerSummary summary;
  final String zikrText;
  final int tasbeehCount;
  final VoidCallback onTasbeehTap;
  final VoidCallback onNextZikrTap;

  const CyberPrayerWidgetPreview({
    super.key,
    required this.palette,
    required this.summary,
    required this.zikrText,
    required this.tasbeehCount,
    required this.onTasbeehTap,
    required this.onNextZikrTap,
  });

  @override
  Widget build(BuildContext context) {
    return CyberFrame(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.14),
                  border: Border.all(
                    color: palette.primary.withValues(alpha: 0.65),
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'الصلاة القادمة',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: palette.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                summary.nextNameAr,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: palette.primary,
                ),
              ),
              const Spacer(),
              Text(
                summary.countdownLabel,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: palette.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedNeonBar(
            progress: summary.progressToNext,
            color: palette.primary,
            height: 6,
            segments: 22,
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(summary.entries.length, (i) {
              final e = summary.entries[i];
              final isNext = i == summary.nextIndex;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: i == 4 ? 0 : 4),
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  decoration: BoxDecoration(
                    color: isNext
                        ? palette.primary.withValues(alpha: 0.16)
                        : Colors.black.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isNext
                          ? palette.primary
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        e.nameAr,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isNext ? palette.primary : palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e.formatted,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 10,
                          color: isNext ? palette.primary : palette.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.36),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zikrText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        'العدّاد: $tasbeehCount / 33',
                        style: TextStyle(
                          fontSize: 10,
                          color: palette.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _MiniPixelBtn(
                  label: '+1',
                  palette: palette,
                  onTap: onTasbeehTap,
                ),
                const SizedBox(width: 4),
                _MiniPixelBtn(
                  label: '↻',
                  palette: palette,
                  onTap: onNextZikrTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CyberTasksWidgetPreview extends StatelessWidget {
  final NeonPalette palette;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
  final String quickNote;
  final ValueChanged<String> onToggleTask;
  final ValueChanged<String> onIncrementHabit;

  const CyberTasksWidgetPreview({
    super.key,
    required this.palette,
    required this.tasks,
    required this.habits,
    required this.quickNote,
    required this.onToggleTask,
    required this.onIncrementHabit,
  });

  @override
  Widget build(BuildContext context) {
    final doneCount = tasks.where((t) => t.done).length;
    final pct = tasks.isEmpty ? 0.0 : doneCount / tasks.length;

    return CyberFrame(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '[TASKS & HABITS]',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: palette.primary,
                ),
              ),
              const Spacer(),
              Text(
                '$doneCount/${tasks.length} مكتمل',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: palette.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SegmentedNeonBar(
            progress: pct,
            color: palette.secondary,
            height: 6,
            segments: 18,
          ),
          const SizedBox(height: 8),
          ...tasks.take(3).map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () => onToggleTask(t.id),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: t.done
                                  ? palette.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: t.done
                                    ? palette.primary
                                    : palette.primary.withValues(alpha: 0.5),
                              ),
                            ),
                            child: t.done
                                ? const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Color(0xFF05080F),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                decoration: t.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: t.done
                                    ? palette.textDim
                                    : palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: habits
                      .take(3)
                      .map(
                        (h) => _MiniPixelBtn(
                          label: '${h.label} 🔥${h.streak}',
                          palette: palette,
                          onTap: () => onIncrementHabit(h.id),
                        ),
                      )
                      .toList(),
                ),
              ),
              if (quickNote.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ملاحظة: $quickNote',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: palette.textDim),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class CyberSystemWidgetPreview extends StatelessWidget {
  final NeonPalette palette;
  final SystemTelemetry telemetry;
  final VoidCallback onRefreshTap;

  const CyberSystemWidgetPreview({
    super.key,
    required this.palette,
    required this.telemetry,
    required this.onRefreshTap,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CyberFrame(
        palette: palette,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '>_ SYS.TELEMETRY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: palette.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                _MiniPixelBtn(
                  label: 'POLL ↻',
                  palette: palette,
                  onTap: onRefreshTap,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricBlock(
                    label: 'BAT',
                    value: '${telemetry.batteryLevel}%',
                    progress: telemetry.batteryLevel / 100.0,
                    color: palette.primary,
                    dim: palette.textDim,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricBlock(
                    label: 'RAM',
                    value: '${telemetry.ramUsedPct}%',
                    progress: telemetry.ramUsedPct / 100.0,
                    color: palette.secondary,
                    dim: palette.textDim,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricBlock(
                    label: 'DISK',
                    value: '${telemetry.storageUsedPct}%',
                    progress: telemetry.storageUsedPct / 100.0,
                    color: palette.primary,
                    dim: palette.textDim,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricBlock(
                    label: 'NET',
                    value: telemetry.networkLabel,
                    progress: telemetry.networkStrengthPct / 100.0,
                    color: palette.secondary,
                    dim: palette.textDim,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;
  final Color dim;

  const _MetricBlock({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
    required this.dim,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: dim)),
            Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SegmentedNeonBar(
          progress: progress,
          color: color,
          height: 6,
          segments: 12,
        ),
      ],
    );
  }
}

class _MiniPixelBtn extends StatelessWidget {
  final String label;
  final NeonPalette palette;
  final VoidCallback onTap;

  const _MiniPixelBtn({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: palette.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: palette.primary.withValues(alpha: 0.45)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: palette.primary,
          ),
        ),
      ),
    );
  }
}
