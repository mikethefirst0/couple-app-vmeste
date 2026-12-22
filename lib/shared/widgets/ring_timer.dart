import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// Ritual timer presets from BLUEPRINT 5.4.
enum RingTimerPreset {
  kiss('Поцелуй', Duration(seconds: 6)),
  hug('Объятия', Duration(seconds: 20)),
  sos('Пауза SOS', Duration(minutes: 20));

  const RingTimerPreset(this.label, this.duration);

  final String label;
  final Duration duration;
}

/// Circular countdown timer with a rounded progress arc (BLUEPRINT 5.4).
///
/// The pulsing halo is derived from the same finite controller and is fully
/// disabled under reduce motion (`MediaQuery.disableAnimationsOf`). The
/// painter lives inside a [RepaintBoundary]; the controller is disposed with
/// the widget and muted by `TickerMode` in the background. Tap starts, pauses
/// or resumes the countdown.
class RingTimer extends StatefulWidget {
  const RingTimer({
    super.key,
    required this.duration,
    this.autoStart = false,
    this.onCompleted,
    this.label,
    this.size = 180,
    this.strokeWidth = 14,
  }) : assert(size > 0),
       assert(strokeWidth > 0);

  RingTimer.preset({
    super.key,
    required RingTimerPreset preset,
    this.autoStart = false,
    this.onCompleted,
    this.size = 180,
    this.strokeWidth = 14,
  }) : duration = preset.duration,
       label = preset.label;

  final Duration duration;
  final bool autoStart;
  final VoidCallback? onCompleted;
  final String? label;
  final double size;
  final double strokeWidth;

  @override
  State<RingTimer> createState() => _RingTimerState();
}

class _RingTimerState extends State<RingTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completedNotified = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleStatus);
    if (widget.autoStart && widget.duration > Duration.zero) {
      _completedNotified = false;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant RingTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller
        ..stop()
        ..duration = widget.duration
        ..value = 0;
      _completedNotified = false;
      if (widget.autoStart && widget.duration > Duration.zero) {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_completedNotified) {
      _completedNotified = true;
      widget.onCompleted?.call();
    }
  }

  void _toggle() {
    if (_controller.isAnimating) {
      _controller.stop();
      setState(() {});
      return;
    }
    if (_controller.value >= 1.0) {
      _controller.value = 0;
    }
    _completedNotified = false;
    _controller.forward();
    setState(() {});
  }

  String _formatRemaining(double elapsed) {
    final totalMs = widget.duration.inMilliseconds;
    if (totalMs <= 0) return '0:00';
    final remainingMs = (totalMs * (1 - elapsed)).clamp(0, totalMs).toDouble();
    final totalSeconds = (remainingMs / 1000).ceil();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final reduced = Motion.isReduced(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final elapsed = _controller.value.clamp(0.0, 1.0);
        final remaining = 1 - elapsed;
        final running = _controller.isAnimating;
        final remainingText = _formatRemaining(elapsed);
        final durationSeconds = widget.duration.inMicroseconds / 1e6;
        final pulse = running && !reduced
            ? 0.5 + 0.5 * math.sin(elapsed * durationSeconds * math.pi * 1.4)
            : 0.0;
        final label = widget.label ?? 'Обратный отсчёт';

        final visual = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size.square(widget.size),
                      painter: _RingTimerPainter(
                        remaining: remaining,
                        pulsing: running && !reduced,
                        pulse: pulse,
                        trackColor: colors.surfaceTinted,
                        arcStartColor: colors.accentWarm,
                        arcEndColor: colors.accentGlow,
                        haloColor: colors.accentGlow,
                        strokeWidth: widget.strokeWidth,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(widget.strokeWidth + 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        remainingText,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.label != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.label!,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ],
        );

        return Semantics(
          container: true,
          button: true,
          label: 'Таймер: $label',
          value: remainingText,
          hint: running
              ? 'Нажмите, чтобы приостановить'
              : 'Нажмите, чтобы запустить',
          onTap: _toggle,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _toggle,
            child: visual,
          ),
        );
      },
    );
  }
}

class _RingTimerPainter extends CustomPainter {
  const _RingTimerPainter({
    required this.remaining,
    required this.pulsing,
    required this.pulse,
    required this.trackColor,
    required this.arcStartColor,
    required this.arcEndColor,
    required this.haloColor,
    required this.strokeWidth,
  });

  final double remaining;
  final bool pulsing;
  final double pulse;
  final Color trackColor;
  final Color arcStartColor;
  final Color arcEndColor;
  final Color haloColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth;
    if (radius <= 0) return;

    final haloAlpha = pulsing ? 0.10 + 0.12 * pulse : 0.0;
    if (haloAlpha > 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = haloColor.withValues(alpha: haloAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 2.2,
      );
    }

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (remaining <= 0.0001) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [arcStartColor, arcEndColor],
      ).createShader(rect);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * remaining,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingTimerPainter oldDelegate) {
    return oldDelegate.remaining != remaining ||
        oldDelegate.pulsing != pulsing ||
        oldDelegate.pulse != pulse ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.arcStartColor != arcStartColor ||
        oldDelegate.arcEndColor != arcEndColor ||
        oldDelegate.haloColor != haloColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
