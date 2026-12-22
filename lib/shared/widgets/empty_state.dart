import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Warm empty state with a vector illustration and exactly one primary action
/// (BLUEPRINT 5.4).
///
/// The API only accepts one [actionLabel] / [onAction] pair, so screens cannot
/// accidentally show competing calls to action. The illustration is painted
/// inside a [RepaintBoundary] and wraps without overflow at 200% text scale.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    required this.actionLabel,
    required this.onAction,
    this.illustrationSize = 132,
  });

  final String title;
  final String? message;
  final String actionLabel;
  final VoidCallback onAction;
  final double illustrationSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Semantics(
                  image: true,
                  label: 'Тёплая иллюстрация',
                  child: SizedBox(
                    width: illustrationSize,
                    height: illustrationSize,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _EmptyStateIllustrationPainter(colors: colors),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStateIllustrationPainter extends CustomPainter {
  const _EmptyStateIllustrationPainter({required this.colors});

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final unit = size.shortestSide / 132;

    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, 8 * unit),
        width: size.width * 0.82,
        height: size.height * 0.7,
      ),
      Paint()..color = colors.surfaceTinted,
    );
    canvas.drawCircle(
      center + Offset(0, 4 * unit),
      size.shortestSide * 0.29,
      Paint()..color = colors.accentGlow.withValues(alpha: 0.16),
    );

    // A soft terracotta heart above a sage sprout.
    final heartCenter = center + Offset(0, -8 * unit);
    final heartSize = 19 * unit;
    final heart = Path()
      ..moveTo(heartCenter.dx, heartCenter.dy + heartSize * 0.82)
      ..cubicTo(
        heartCenter.dx - heartSize * 1.7,
        heartCenter.dy - heartSize * 0.15,
        heartCenter.dx - heartSize * 0.65,
        heartCenter.dy - heartSize * 1.15,
        heartCenter.dx,
        heartCenter.dy - heartSize * 0.38,
      )
      ..cubicTo(
        heartCenter.dx + heartSize * 0.65,
        heartCenter.dy - heartSize * 1.15,
        heartCenter.dx + heartSize * 1.7,
        heartCenter.dy - heartSize * 0.15,
        heartCenter.dx,
        heartCenter.dy + heartSize * 0.82,
      )
      ..close();
    canvas.drawPath(
      heart,
      Paint()..color = colors.accentWarm.withValues(alpha: 0.92),
    );

    final stemPaint = Paint()
      ..color = colors.accentCalm
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * unit
      ..strokeCap = StrokeCap.round;
    final stemTop = center + Offset(0, 28 * unit);
    canvas.drawLine(center + Offset(0, 46 * unit), stemTop, stemPaint);

    final leafPaint = Paint()..color = colors.accentCalm;
    final leafSize = 13 * unit;
    final leftLeaf = Path()
      ..moveTo(stemTop.dx, stemTop.dy)
      ..quadraticBezierTo(
        stemTop.dx - leafSize,
        stemTop.dy - leafSize * 0.8,
        stemTop.dx - leafSize * 0.15,
        stemTop.dy - leafSize * 1.2,
      )
      ..close();
    final rightLeaf = Path()
      ..moveTo(stemTop.dx, stemTop.dy)
      ..quadraticBezierTo(
        stemTop.dx + leafSize,
        stemTop.dy - leafSize * 0.6,
        stemTop.dx + leafSize * 0.2,
        stemTop.dy - leafSize * 1.05,
      )
      ..close();
    canvas
      ..drawPath(leftLeaf, leafPaint)
      ..drawPath(rightLeaf, leafPaint);

    final sparklePaint = Paint()
      ..color = colors.accentGlow.withValues(alpha: 0.9)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0 * unit;
    for (final offset in [
      Offset(-36 * unit, -30 * unit),
      Offset(34 * unit, 6 * unit),
      Offset(-30 * unit, 18 * unit),
    ]) {
      final point = center + offset;
      final angle = math.atan2(offset.dy, offset.dx);
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        point - direction * 3 * unit,
        point + direction * 3 * unit,
        sparklePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmptyStateIllustrationPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
