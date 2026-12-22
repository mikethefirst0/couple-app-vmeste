import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// Five non-punitive growth stages of the "Дерево тепла" (BLUEPRINT 5.4).
enum GrowthStage {
  sprout('Росток'),
  sapling('Саженец'),
  tree('Дерево'),
  blossomingGarden('Цветущий сад'),
  lanternTree('Дерево с фонариками');

  const GrowthStage(this.label);

  final String label;
}

/// Vector growth tree with a smooth milestone morph and up to 25 confetti
/// particles (BLUEPRINT 5.4).
///
/// Stage changes animate through [Motion.spatialDefault]; confetti is a
/// finite [Motion.confettiDuration] effect that is skipped entirely under
/// reduce motion. The painter is isolated in a [RepaintBoundary] and no
/// infinite ticker is used, so the widget settles after each milestone.
class GrowthTreeView extends StatefulWidget {
  const GrowthTreeView({
    super.key,
    required this.stage,
    this.size = const Size(220, 220),
    this.showLabel = true,
  });

  final GrowthStage stage;
  final Size size;
  final bool showLabel;

  @override
  State<GrowthTreeView> createState() => _GrowthTreeViewState();
}

class _GrowthTreeViewState extends State<GrowthTreeView>
    with TickerProviderStateMixin {
  late final MotionSpringController _growth;
  late final MotionSpringController _confetti;
  late double _stageTarget;

  @override
  void initState() {
    super.initState();
    _stageTarget = widget.stage.index.toDouble();
    _growth = MotionSpringController(
      vsync: this,
      motion: Motion.spatialDefault,
      initialValue: _stageTarget,
    );
    // 1.0 means "no confetti in flight".
    _confetti = MotionSpringController(
      vsync: this,
      motion: Motion.effectsDefault,
      initialValue: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = Motion.isReduced(context);
    _growth.reduced = reduced;
    _confetti.reduced = reduced;
  }

  @override
  void didUpdateWidget(covariant GrowthTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stage == oldWidget.stage) return;
    final next = widget.stage.index.toDouble();
    _stageTarget = next;
    unawaited(_growth.animateTo(_stageTarget));
    if (widget.stage.index > oldWidget.stage.index) {
      unawaited(MotionHaptics.heavyImpact());
      if (!_growth.reduced) {
        _confetti.jumpTo(0);
        unawaited(_confetti.animateTo(1));
      }
    }
  }

  @override
  void dispose() {
    _growth.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Semantics(
      container: true,
      image: true,
      label: 'Дерево тепла',
      value: widget.stage.label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size.width,
            height: widget.size.height,
            child: AnimatedBuilder(
              animation: Listenable.merge([_growth, _confetti]),
              builder: (context, _) {
                final confetti = _confetti.value.clamp(0.0, 1.0);
                return RepaintBoundary(
                  child: CustomPaint(
                    size: widget.size,
                    painter: _GrowthTreePainter(
                      growth: _growth.value.clamp(0.0, 4.0),
                      confetti: confetti,
                      showConfetti: confetti < 0.999,
                      colors: colors,
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.showLabel) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.stage.label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GrowthTreePainter extends CustomPainter {
  const _GrowthTreePainter({
    required this.growth,
    required this.confetti,
    required this.showConfetti,
    required this.colors,
  });

  final double growth;
  final double confetti;
  final bool showConfetti;
  final AppColors colors;

  static const int _maxConfetti = 25;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final unit = size.shortestSide / 220;
    final centerX = size.width / 2;
    final groundY = size.height * 0.86;

    // Soft ground.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, groundY + 8 * unit),
        width: size.width * 0.58,
        height: 18 * unit,
      ),
      Paint()..color = colors.surfaceTinted,
    );

    final t = growth.clamp(0.0, 4.0);
    final trunkHeight = (16 + t * 16) * unit;
    final trunkWidth = (3.4 + t * 0.75) * unit;
    final trunkTop = Offset(centerX, groundY - trunkHeight);
    final trunkPaint = Paint()
      ..color = Color.lerp(colors.onSurfaceVariant, colors.accentWarm, 0.35)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = trunkWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(centerX, groundY), trunkTop, trunkPaint);

    final sproutFade = (1 - (t / 0.9)).clamp(0.0, 1.0);
    if (sproutFade > 0) {
      final leafPaint = Paint()
        ..color = colors.accentCalm.withValues(alpha: sproutFade);
      final leafSize = (12 + 4 * t) * unit;
      final leftLeaf = Path()
        ..moveTo(trunkTop.dx, trunkTop.dy)
        ..quadraticBezierTo(
          trunkTop.dx - leafSize,
          trunkTop.dy - leafSize * 0.9,
          trunkTop.dx - leafSize * 0.2,
          trunkTop.dy - leafSize * 1.4,
        )
        ..close();
      final rightLeaf = Path()
        ..moveTo(trunkTop.dx, trunkTop.dy)
        ..quadraticBezierTo(
          trunkTop.dx + leafSize,
          trunkTop.dy - leafSize * 0.9,
          trunkTop.dx + leafSize * 0.2,
          trunkTop.dy - leafSize * 1.4,
        )
        ..close();
      canvas
        ..drawPath(leftLeaf, leafPaint)
        ..drawPath(rightLeaf, leafPaint);
    }

    final canopyFactor = ((t - 0.7) / 1.1).clamp(0.0, 1.0);
    if (canopyFactor > 0) {
      final extra = t > 2 ? (t - 2) * 1.6 * unit : 0.0;
      final radius = (14 + 16 * canopyFactor) * unit + extra;
      final canopyCenter = Offset(centerX, trunkTop.dy - radius * 0.55);
      final canopyPaint = Paint()..color = colors.accentCalm;
      final canopyHighlight = Paint()
        ..color = Color.lerp(colors.accentCalm, Colors.white, 0.12)!;
      canvas
        ..drawCircle(canopyCenter, radius, canopyPaint)
        ..drawCircle(
          Offset(
            canopyCenter.dx - radius * 0.62,
            canopyCenter.dy + radius * 0.32,
          ),
          radius * 0.72,
          canopyPaint,
        )
        ..drawCircle(
          Offset(
            canopyCenter.dx + radius * 0.62,
            canopyCenter.dy + radius * 0.32,
          ),
          radius * 0.72,
          canopyPaint,
        )
        ..drawCircle(
          Offset(
            canopyCenter.dx - radius * 0.28,
            canopyCenter.dy - radius * 0.34,
          ),
          radius * 0.55,
          canopyHighlight,
        );

      if (t >= 1.5) {
        final branchPaint = Paint()
          ..color = trunkPaint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = trunkWidth * 0.45
          ..strokeCap = StrokeCap.round;
        canvas
          ..drawLine(
            Offset(centerX, trunkTop.dy + trunkHeight * 0.35),
            Offset(centerX - radius * 0.72, trunkTop.dy + trunkHeight * 0.18),
            branchPaint,
          )
          ..drawLine(
            Offset(centerX, trunkTop.dy + trunkHeight * 0.25),
            Offset(centerX + radius * 0.72, trunkTop.dy + trunkHeight * 0.05),
            branchPaint,
          );
      }

      final blossomAlpha = ((t - 2.55) / 0.45).clamp(0.0, 1.0);
      if (blossomAlpha > 0) {
        _paintBlossoms(canvas, canopyCenter, radius, blossomAlpha, unit);
      }

      final lanternAlpha = ((t - 3.45) / 0.55).clamp(0.0, 1.0);
      if (lanternAlpha > 0) {
        _paintLanterns(canvas, canopyCenter, radius, lanternAlpha, unit);
      }
    }

    if (showConfetti && confetti > 0 && confetti < 1) {
      _paintConfetti(canvas, size, unit);
    }
  }

  void _paintBlossoms(
    Canvas canvas,
    Offset canopyCenter,
    double radius,
    double alpha,
    double unit,
  ) {
    final petalPaint = Paint()
      ..color = Color.lerp(
        colors.accentWarm,
        Colors.white,
        0.45,
      )!.withValues(alpha: alpha);
    final centerPaint = Paint()
      ..color = colors.accentGlow.withValues(alpha: alpha);
    const petals = 6;
    for (var i = 0; i < petals; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / petals;
      final center = Offset(
        canopyCenter.dx + math.cos(angle) * radius * 0.58,
        canopyCenter.dy + math.sin(angle) * radius * 0.58,
      );
      for (var petal = 0; petal < 5; petal++) {
        final petalAngle = petal * 2 * math.pi / 5;
        canvas.drawCircle(
          center +
              Offset(
                math.cos(petalAngle) * 3.2 * unit,
                math.sin(petalAngle) * 3.2 * unit,
              ),
          2.4 * unit,
          petalPaint,
        );
      }
      canvas.drawCircle(center, 1.8 * unit, centerPaint);
    }
  }

  void _paintLanterns(
    Canvas canvas,
    Offset canopyCenter,
    double radius,
    double alpha,
    double unit,
  ) {
    final glowPaint = Paint()
      ..color = colors.accentGlow.withValues(alpha: 0.22 * alpha);
    final lanternPaint = Paint()
      ..color = colors.accentGlow.withValues(alpha: alpha);
    final lightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85 * alpha);
    final stringPaint = Paint()
      ..color = colors.onSurfaceVariant.withValues(alpha: 0.6 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9 * unit;
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi * 0.9 + i * math.pi * 0.45;
      final anchor = Offset(
        canopyCenter.dx + math.cos(angle) * radius * 0.86,
        canopyCenter.dy + math.sin(angle) * radius * 0.62,
      );
      final lantern = anchor + Offset(0, 13 * unit);
      canvas
        ..drawLine(anchor, lantern, stringPaint)
        ..drawCircle(lantern, 7 * unit, glowPaint)
        ..drawCircle(lantern, 3.4 * unit, lanternPaint)
        ..drawCircle(
          lantern + Offset(-0.9 * unit, -0.9 * unit),
          1.1 * unit,
          lightPaint,
        );
    }
  }

  void _paintConfetti(Canvas canvas, Size size, double unit) {
    final origin = Offset(size.width * 0.5, size.height * 0.46);
    final palette = [
      colors.accentWarm,
      colors.accentGlow,
      colors.accentCalm,
      Color.lerp(colors.accentWarm, Colors.white, 0.35)!,
    ];
    for (var i = 0; i < _maxConfetti; i++) {
      final angle = i * 2 * math.pi / _maxConfetti;
      final speed = (34 + (i % 5) * 9) * unit;
      final travel = confetti;
      final position =
          origin +
          Offset(
            math.cos(angle) * speed * travel,
            math.sin(angle) * speed * travel + 52 * unit * travel * travel,
          );
      final alpha = (1 - confetti).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = palette[i % palette.length].withValues(alpha: alpha);
      canvas.drawCircle(position, (1.6 + (i % 3) * 0.7) * unit, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrowthTreePainter oldDelegate) {
    return oldDelegate.growth != growth ||
        oldDelegate.confetti != confetti ||
        oldDelegate.showConfetti != showConfetti ||
        oldDelegate.colors != colors;
  }
}
