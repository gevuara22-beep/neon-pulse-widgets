import 'package:material_ui/material_ui.dart';
import '../models/app_models.dart';
import '../services/widget_sync_service.dart';
import '../theme/cyber_theme.dart';

class SystemScreen extends StatelessWidget {
  final NeonPalette palette;
  final SystemTelemetry telemetry;
  final VoidCallback onRefresh;
  final VoidCallback onSyncAll;
  final ValueChanged<String> onPinWidget;

  const SystemScreen({
    super.key,
    required this.palette,
    required this.telemetry,
    required this.onRefresh,
    required this.onSyncAll,
    required this.onPinWidget,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        CyberFrame(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    '>_ SYSTEM TELEMETRY',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (telemetry.isNative
                              ? const Color(0xFF39FF14)
                              : palette.secondary)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: telemetry.isNative
                            ? const Color(0xFF39FF14)
                            : palette.secondary,
                      ),
                    ),
                    child: Text(
                      telemetry.isNative ? 'LIVE NATIVE' : 'SIMULATED',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: telemetry.isNative
                            ? const Color(0xFF39FF14)
                            : palette.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _TelemetryRow(
                label: 'البطارية (Battery)',
                detail: telemetry.isCharging ? 'جاري الشحن' : 'تفريغ',
                valueText: '${telemetry.batteryLevel}%',
                progress: telemetry.batteryLevel / 100.0,
                color: palette.primary,
                dim: palette.textDim,
              ),
              const SizedBox(height: 14),
              _TelemetryRow(
                label: 'الذاكرة العشوائية (RAM)',
                detail:
                    '${telemetry.ramUsedGb.toStringAsFixed(1)} / ${telemetry.ramTotalGb.toStringAsFixed(1)} GB',
                valueText: '${telemetry.ramUsedPct}%',
                progress: telemetry.ramUsedPct / 100.0,
                color: palette.secondary,
                dim: palette.textDim,
              ),
              const SizedBox(height: 14),
              _TelemetryRow(
                label: 'مساحة التخزين (Storage)',
                detail:
                    '${telemetry.storageUsedGb.toStringAsFixed(1)} / ${telemetry.storageTotalGb.toStringAsFixed(1)} GB',
                valueText: '${telemetry.storageUsedPct}%',
                progress: telemetry.storageUsedPct / 100.0,
                color: palette.primary,
                dim: palette.textDim,
              ),
              const SizedBox(height: 14),
              _TelemetryRow(
                label: 'الشبكة (Network)',
                detail: telemetry.networkLabel,
                valueText: '${telemetry.networkStrengthPct}%',
                progress: telemetry.networkStrengthPct / 100.0,
                color: palette.secondary,
                dim: palette.textDim,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('قراءة جديدة'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.primary,
                        side: BorderSide(color: palette.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onSyncAll,
                      icon: const Icon(Icons.sync, size: 16),
                      label: const Text('تحديث الويدجتات'),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: const Color(0xFF05080F),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CyberFrame(
          palette: palette,
          showGlow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إضافة الويدجتات للشاشة الرئيسية',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'يمكنك الضغط على زر التثبيت أدناه أو الضغط مطولاً على شاشة أندرويد الرئيسية ← الويدجتات ← NeonPulse Widgets.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: palette.textDim,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PinChip(
                    label: 'الساعة والطقس',
                    palette: palette,
                    onTap: () => onPinWidget(WidgetSyncService.clockProvider),
                  ),
                  _PinChip(
                    label: 'الصلاة والأذكار',
                    palette: palette,
                    onTap: () => onPinWidget(WidgetSyncService.prayerProvider),
                  ),
                  _PinChip(
                    label: 'المهام والعادات',
                    palette: palette,
                    onTap: () => onPinWidget(WidgetSyncService.tasksProvider),
                  ),
                  _PinChip(
                    label: 'مراقبة النظام',
                    palette: palette,
                    onTap: () => onPinWidget(WidgetSyncService.systemProvider),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  final String label;
  final String detail;
  final String valueText;
  final double progress;
  final Color color;
  final Color dim;

  const _TelemetryRow({
    required this.label,
    required this.detail,
    required this.valueText,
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
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(detail, style: TextStyle(fontSize: 11, color: dim)),
            const SizedBox(width: 8),
            Text(
              valueText,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SegmentedNeonBar(
          progress: progress,
          color: color,
          height: 8,
          segments: 20,
        ),
      ],
    );
  }
}

class _PinChip extends StatelessWidget {
  final String label;
  final NeonPalette palette;
  final VoidCallback onTap;

  const _PinChip({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(Icons.add_to_home_screen, size: 16, color: palette.primary),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
      side: BorderSide(color: palette.primary.withValues(alpha: 0.45)),
    );
  }
}
