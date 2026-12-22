import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// Liquid "Батарейка дня" gauge (BLUEPRINT 5.4).
///
/// The fill animates without bounce through [Motion.effectsDefault] and its
/// color interpolates seamlessly: terracotta below 30%, honey 30-70%, sage
/// above 70%. Tap and vertical drag change the value; crossing a 30% / 70%
/// division triggers [MotionHaptics.selectionClick]. The painter sits inside a
/// [RepaintBoundary].
class BatteryGauge extends StatefulWidget {
  const BatteryGauge({
    super.key,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.size = const Size(140, 210),
    this.label = 'Батарейка дня',
  });

  /// Current level in the `0..1` range.
  final double value;
  final ValueChanged<double>? onChanged;

  /// Called once when a tap, drag or accessibility adjustment finishes.
  final ValueChanged<double>? onChangeEnd;
  final Size size;
  final String label;

  @override
  State<BatteryGauge> createState() => _BatteryGaugeState();
}

class _BatteryGaugeState extends State<BatteryGauge>
    with SingleTickerProviderStateMixin {
  late final MotionSpringController _level;
  late double _target;
  double? _lastCommitted;

  @override
  void initState() {
    super.initState();
    _target = widget.value.clamp(0.0, 1.0);
    _level = MotionSpringController(
      vsync: this,
      motion: Motion.effectsDefault,
      initialValue: _target,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _level.reduced = Motion.isReduced(context);
  }

  @override
  void didUpdateWidget(covariant BatteryGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.value.clamp(0.0, 1.0);
    if (next != _target) {
      _target = next;
      unawaited(_level.animateTo(next));
    }
  }

  @override
  void dispose() {
    _level.dispose();
    super.dispose();
  }

  static int _zone(double value) {
    if (value < 0.3) return 0;
    if (value <= 0.7) return 1;
    return 2;
  }

  void _commit(double raw) {
    final callback = widget.onChanged;
    if (callback == null) return;
    final next = raw.clamp(0.0, 1.0);
    final previous = widget.value.clamp(0.0, 1.0);
    if ((next - previous).abs() < 0.001) return;
    if (_zone(previous) != _zone(next)) {
      unawaited(MotionHaptics.selectionClick());
    }
    _lastCommitted = next;
    callback(next);
  }

  void _finishGesture() {
    final end = widget.onChangeEnd;
    if (end == null) return;
    final value = _lastCommitted ?? widget.value.clamp(0.0, 1.0);
    _lastCommitted = null;
    end(value);
  }

  void _commitAndFinish(double raw) {
    _commit(raw);
    _finishGesture();
  }

  void _commitAtLocal(Offset local) {
    final height = widget.size.height;
    if (height <= 0) return;
    final fraction = 1 - (local.dy / height);
    _commit(fraction);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final interactive = widget.onChanged != null;
    final percent = (widget.value.clamp(0.0, 1.0) * 100).round();

    Widget gauge = SizedBox(
      width: widget.size.width,
      height: widget.size.height,
      child: AnimatedBuilder(
        animation: _level,
        builder: (context, _) {
          final level = _level.value.clamp(0.0, 1.0);
          return RepaintBoundary(
            child: CustomPaint(
              painter: _BatteryGaugePainter(
                level: level,
                liquidColor: AppGradients.gaugeColor(level, colors),
                vesselColor: colors.surfaceTinted,
                outlineColor: colors.onSurfaceVariant,
              ),
            ),
          );
        },
      ),
    );

    if (interactive) {
      gauge = GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) {
          _commitAtLocal(details.localPosition);
          _finishGesture();
        },
        onVerticalDragUpdate: (details) =>
            _commitAtLocal(details.localPosition),
        onVerticalDragEnd: (_) => _finishGesture(),
        onVerticalDragCancel: _finishGesture,
        child: gauge,
      );
    }

    final current = widget.value.clamp(0.0, 1.0);
    final increased = (current + 0.05).clamp(0.0, 1.0);
    final decreased = (current - 0.05).clamp(0.0, 1.0);

    return Semantics(
      container: true,
      slider: interactive,
      label: widget.label,
      value: '$percent%',
      increasedValue: '${(increased * 100).round()}%',
      decreasedValue: '${(decreased * 100).round()}%',
      onIncrease: interactive ? () => _commitAndFinish(increased) : null,
      onDecrease: interactive ? () => _commitAndFinish(decreased) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          gauge,
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          ExcludeSemantics(
            child: Text(
              '$percent%',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatteryGaugePainter extends CustomPainter {
  const _BatteryGaugePainter({
    required this.level,
    required this.liquidColor,
    required this.vesselColor,
    required this.outlineColor,
  });

  final double level;
  final Color liquidColor;
  final Color vesselColor;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final radius = Radius.circular(math.min(size.width, size.height) * 0.28);
    final outer = RRect.fromRectAndRadius(Offset.zero & size, radius);
    final stroke = math.max(2.0, size.width * 0.025);
    final inner = outer.deflate(stroke);
    final innerRect = inner.outerRect;

    canvas.drawRRect(outer, Paint()..color = vesselColor);

    canvas.save();
    canvas.clipRRect(inner);
    final fillTop = innerRect.bottom - innerRect.height * level;
    final waveActive = level > 0.02 && level < 0.98;
    final amplitude = waveActive
        ? math.min(4.0, innerRect.height * 0.025)
        : 0.0;
    final path = Path()
      ..moveTo(innerRect.left, innerRect.bottom)
      ..lineTo(innerRect.left, fillTop);
    const segments = 4;
    final segmentWidth = innerRect.width / segments;
    for (var i = 0; i < segments; i++) {
      final xEnd = innerRect.left + segmentWidth * (i + 1);
      final xMid = xEnd - segmentWidth / 2;
      final wave = (i.isEven ? -1.0 : 1.0) * amplitude * 2;
      path.quadraticBezierTo(xMid, fillTop + wave, xEnd, fillTop);
    }
    path
      ..lineTo(innerRect.right, innerRect.bottom)
      ..close();

    final topColor = Color.lerp(liquidColor, Colors.white, 0.18)!;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, liquidColor],
      ).createShader(innerRect);
    canvas.drawPath(path, fillPaint);

    // Two static bubbles give the liquid a soft, organic feel.
    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.22);
    if (level > 0.18) {
      canvas.drawCircle(
        Offset(
          innerRect.left + innerRect.width * 0.35,
          innerRect.bottom - innerRect.height * level * 0.55,
        ),
        math.min(innerRect.width, innerRect.height) * 0.035,
        bubblePaint,
      );
    }
    if (level > 0.45) {
      canvas.drawCircle(
        Offset(
          innerRect.left + innerRect.width * 0.62,
          innerRect.bottom - innerRect.height * level * 0.78,
        ),
        math.min(innerRect.width, innerRect.height) * 0.024,
        bubblePaint,
      );
    }
    canvas.restore();

    if (level > 0.02) {
      final surfacePaint = Paint()
        ..color = Color.lerp(liquidColor, Colors.white, 0.42)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 0.55
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(
          innerRect.left + stroke,
          fillTop.clamp(innerRect.top + stroke, innerRect.bottom - stroke),
        ),
        Offset(
          innerRect.right - stroke,
          fillTop.clamp(innerRect.top + stroke, innerRect.bottom - stroke),
        ),
        surfacePaint,
      );
    }

    canvas.drawRRect(
      outer,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    final tickPaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, stroke * 0.6)
      ..strokeCap = StrokeCap.round;
    for (final threshold in const [0.3, 0.7]) {
      final y = innerRect.bottom - innerRect.height * threshold;
      canvas.drawLine(
        Offset(innerRect.right - stroke * 4, y),
        Offset(innerRect.right - stroke * 1.5, y),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BatteryGaugePainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.liquidColor != liquidColor ||
        oldDelegate.vesselColor != vesselColor ||
        oldDelegate.outlineColor != outlineColor;
  }
}
