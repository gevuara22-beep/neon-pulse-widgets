import 'package:material_ui/material_ui.dart';

enum NeonThemeId {
  cyan,
  magenta,
  lime,
  amber,
}

class NeonPalette {
  final NeonThemeId id;
  final String name;
  final String key;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color panel;
  final Color panelAlt;
  final Color textPrimary;
  final Color textDim;

  const NeonPalette({
    required this.id,
    required this.name,
    required this.key,
    required this.primary,
    required this.secondary,
    this.background = const Color(0xFF060910),
    this.panel = const Color(0xFF0C1220),
    this.panelAlt = const Color(0xFF111A2E),
    this.textPrimary = const Color(0xFFE6F7FF),
    this.textDim = const Color(0xFF7D93B2),
  });

  String get primaryHex =>
      '#${primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  String get secondaryHex =>
      '#${secondary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  static const List<NeonPalette> presets = [
    NeonPalette(
      id: NeonThemeId.cyan,
      name: 'Cyan Matrix',
      key: 'cyan',
      primary: Color(0xFF00F0FF),
      secondary: Color(0xFFFF2A85),
    ),
    NeonPalette(
      id: NeonThemeId.magenta,
      name: 'Synthwave',
      key: 'magenta',
      primary: Color(0xFFFF2A85),
      secondary: Color(0xFF00F0FF),
    ),
    NeonPalette(
      id: NeonThemeId.lime,
      name: 'Acid Lime',
      key: 'lime',
      primary: Color(0xFF39FF14),
      secondary: Color(0xFF00E5FF),
    ),
    NeonPalette(
      id: NeonThemeId.amber,
      name: 'Amber CRT',
      key: 'amber',
      primary: Color(0xFFFFB800),
      secondary: Color(0xFFFF5E00),
    ),
  ];

  static NeonPalette fromKey(String? key) {
    return presets.firstWhere(
      (p) => p.key == key,
      orElse: () => presets.first,
    );
  }
}

ThemeData buildCyberTheme(NeonPalette palette) {
  final scheme = ColorScheme.dark(
    primary: palette.primary,
    secondary: palette.secondary,
    surface: palette.panel,
    onPrimary: const Color(0xFF05080F),
    onSecondary: const Color(0xFF05080F),
    onSurface: palette.textPrimary,
    outline: palette.primary.withValues(alpha: 0.35),
  );

  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    fontFamily: 'monospace',
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: palette.primary,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.panel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.primary.withValues(alpha: 0.3)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF080D17),
      indicatorColor: palette.primary.withValues(alpha: 0.16),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? palette.primary : palette.textDim,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? palette.primary : palette.textDim,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.panelAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: palette.primary.withValues(alpha: 0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: palette.primary.withValues(alpha: 0.25)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: palette.primary, width: 1.5),
      ),
    ),
  );
}

/// Chamfered Cyberpunk container with neon border and corner accent.
class CyberFrame extends StatelessWidget {
  final Widget child;
  final NeonPalette palette;
  final EdgeInsetsGeometry padding;
  final bool showGlow;
  final VoidCallback? onTap;

  const CyberFrame({
    super.key,
    required this.child,
    required this.palette,
    this.padding = const EdgeInsets.all(14),
    this.showGlow = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.panel.withValues(alpha: 0.96),
            const Color(0xFF070B14),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: palette.primary.withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.14),
                  blurRadius: 16,
                  spreadRadius: 0,
                ),
                const BoxShadow(
                  color: Color(0x88000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 12,
            child: Container(
              width: 28,
              height: 2.5,
              decoration: BoxDecoration(
                color: palette.primary,
                boxShadow: showGlow
                    ? [
                        BoxShadow(
                          color: palette.primary.withValues(alpha: 0.8),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: content,
      );
    }
    return content;
  }
}

/// Retro segmented pixel progress bar.
class SegmentedNeonBar extends StatelessWidget {
  final double progress;
  final Color color;
  final double height;
  final int segments;

  const SegmentedNeonBar({
    super.key,
    required this.progress,
    required this.color,
    this.height = 8,
    this.segments = 18,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final active = (clamped * segments).round();
    return SizedBox(
      height: height,
      child: Row(
        children: List.generate(segments, (index) {
          final isLit = index < active;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(left: index == segments - 1 ? 0 : 2),
              decoration: BoxDecoration(
                color: isLit ? color : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(1),
                boxShadow: isLit
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 4,
                        ),
                      ]
                    : null,
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Optional subtle CRT scanline overlay.
class ScanlineOverlay extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const ScanlineOverlay({
    super.key,
    required this.enabled,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ScanlinePainter(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.14);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
