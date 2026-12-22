import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// Time of day used for the ambient header palette.
enum AmbientTimeOfDay {
  morning,
  day,
  evening,
  night;

  static AmbientTimeOfDay at(DateTime local) {
    final hour = local.hour;
    if (hour >= 5 && hour < 11) return AmbientTimeOfDay.morning;
    if (hour >= 11 && hour < 17) return AmbientTimeOfDay.day;
    if (hour >= 17 && hour < 22) return AmbientTimeOfDay.evening;
    return AmbientTimeOfDay.night;
  }

  String get greeting {
    switch (this) {
      case AmbientTimeOfDay.morning:
        return 'Доброе утро';
      case AmbientTimeOfDay.day:
        return 'Добрый день';
      case AmbientTimeOfDay.evening:
        return 'Добрый вечер';
      case AmbientTimeOfDay.night:
        return 'Доброй ночи';
    }
  }
}

/// Living ambient header with soft drifting colour spots (BLUEPRINT 4.2).
///
/// The painter is isolated in a [RepaintBoundary]; it is driven by a loop whose
/// period is [Motion.ambientPeriod]. With reduce motion ([Motion.isReduced]) the
/// ticker is stopped and a static frame is painted. The ticker is also muted
/// when the app leaves the foreground via [MotionLifecycle]/[TickerMode].
class AmbientHeader extends StatefulWidget {
  const AmbientHeader({
    super.key,
    required this.timeOfDay,
    required this.batteryLevel,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final AmbientTimeOfDay timeOfDay;

  /// Battery level in `0..1`, used to warm the palette.
  final double batteryLevel;
  final String title;
  final String subtitle;
  final String status;

  @override
  State<AmbientHeader> createState() => _AmbientHeaderState();
}

class _AmbientHeaderState extends State<AmbientHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  bool _reduced = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(vsync: this, duration: Motion.ambientPeriod);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = Motion.isReduced(context);
    _reduced = reduced;
    if (reduced) {
      _ambient
        ..stop()
        ..value = 0;
      _started = false;
    } else if (!_started) {
      _started = true;
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  static List<Color> _paletteFor(AmbientTimeOfDay time, double battery) {
    final warm = battery.clamp(0.0, 1.0);
    switch (time) {
      case AmbientTimeOfDay.morning:
        return [
          Color.lerp(const Color(0xFFFFD3A1), const Color(0xFFF0A97B), warm)!,
          const Color(0xFFD9A14A),
          const Color(0xFF8FB39A),
        ];
      case AmbientTimeOfDay.day:
        return [
          const Color(0xFFD66D5B),
          Color.lerp(const Color(0xFFB9A7E8), const Color(0xFF9B5DE5), warm)!,
          const Color(0xFFE4B465),
        ];
      case AmbientTimeOfDay.evening:
        return [
          const Color(0xFFE0795F),
          const Color(0xFF8A5BC9),
          const Color(0xFFE4B465),
        ];
      case AmbientTimeOfDay.night:
        return [
          const Color(0xFF6C4A7A),
          const Color(0xFF3E5E55),
          const Color(0xFFB98A4E),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _paletteFor(widget.timeOfDay, widget.batteryLevel);
    final scrim = AppGradients.contrastScrimFor([
      ...AppGradients.hero.colors,
      ...palette,
    ]);

    final painter = RepaintBoundary(
      child: _reduced
          ? CustomPaint(
              painter: _AmbientHeaderPainter(
                phase: 0,
                palette: palette,
                batteryLevel: widget.batteryLevel,
              ),
            )
          : AnimatedBuilder(
              animation: _ambient,
              builder: (context, _) => CustomPaint(
                painter: _AmbientHeaderPainter(
                  phase: _ambient.value,
                  palette: palette,
                  batteryLevel: widget.batteryLevel,
                ),
              ),
            ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.sheet),
      child: Stack(
        children: [
          Positioned.fill(child: painter),
          Positioned.fill(child: ColoredBox(color: scrim)),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.timeOfDay.greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  widget.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        widget.status,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientHeaderPainter extends CustomPainter {
  const _AmbientHeaderPainter({
    required this.phase,
    required this.palette,
    required this.batteryLevel,
  });

  final double phase;
  final List<Color> palette;
  final double batteryLevel;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD66D5B), Color(0xFF9B5DE5)],
        ).createShader(rect),
    );

    final angle = phase * 2 * math.pi;
    final unit = size.shortestSide;
    final glowStrength = 0.45 + batteryLevel.clamp(0.0, 1.0) * 0.2;

    void blob(Offset center, double radius, Color color, double alpha) {
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.55);
      canvas.drawCircle(center, radius, paint);
    }

    // Three soft spots drifting slowly on Lissajous-like paths.
    final first = Offset(
      size.width * (0.24 + 0.08 * math.cos(angle)),
      size.height * (0.34 + 0.14 * math.sin(angle)),
    );
    blob(first, unit * 0.52, palette[0], glowStrength * 0.72);

    final second = Offset(
      size.width * (0.78 + 0.09 * math.sin(angle + 1.3)),
      size.height * (0.28 + 0.12 * math.cos(angle + 0.6)),
    );
    blob(second, unit * 0.46, palette[1], glowStrength * 0.62);

    final third = Offset(
      size.width * (0.56 + 0.12 * math.cos(angle + 2.4)),
      size.height * (0.86 + 0.08 * math.sin(angle + 1.8)),
    );
    blob(third, unit * 0.48, palette[2], glowStrength * 0.55);
  }

  @override
  bool shouldRepaint(covariant _AmbientHeaderPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.batteryLevel != batteryLevel ||
        oldDelegate.palette[0] != palette[0] ||
        oldDelegate.palette[1] != palette[1] ||
        oldDelegate.palette[2] != palette[2];
  }
}
