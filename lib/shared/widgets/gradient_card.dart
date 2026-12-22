import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// Warm gradient card with an automatic contrast scrim (BLUEPRINT 5.4).
///
/// The scrim is computed from the gradient stops so that white foreground
/// content always keeps at least 4.5:1 contrast. A tappable card springs to
/// `scale: 0.97` with [Motion.spatialFast] and optionally participates in a
/// [Hero] transition.
class GradientCard extends StatefulWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.gradient = AppGradients.hero,
    this.contrastColors,
    this.scrim,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.card,
    this.onTap,
    this.heroTag,
    this.semanticLabel,
    this.minHeight,
  });

  final Widget child;
  final Gradient gradient;

  /// Stops used to compute the automatic scrim. Defaults to the colors of a
  /// [LinearGradient], otherwise the hero gradient stops.
  final List<Color>? contrastColors;

  /// Optional scrim override. By default the scrim is computed automatically.
  final Color? scrim;

  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Object? heroTag;
  final String? semanticLabel;
  final double? minHeight;

  @override
  State<GradientCard> createState() => _GradientCardState();
}

class _GradientCardState extends State<GradientCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stops =
        widget.contrastColors ??
        (widget.gradient is LinearGradient
            ? (widget.gradient as LinearGradient).colors
            : AppGradients.hero.colors);
    final scrim = widget.scrim ?? AppGradients.contrastScrimFor(stops);
    final textStyle =
        theme.textTheme.bodyLarge?.copyWith(color: Colors.white) ??
        const TextStyle(color: Colors.white);

    Widget card = RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: widget.gradient),
              ),
            ),
            Positioned.fill(child: ColoredBox(color: scrim)),
            Padding(
              padding: widget.padding,
              child: DefaultTextStyle(
                style: textStyle,
                child: IconTheme(
                  data: const IconThemeData(color: Colors.white),
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    card = Motion.scale(
      context: context,
      value: _pressed ? 0.97 : 1,
      motion: Motion.spatialFast,
      child: card,
    );

    if (widget.heroTag != null) {
      card = Hero(tag: widget.heroTag!, child: card);
    }

    if (widget.onTap != null) {
      final onTap = widget.onTap!;
      card = GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: onTap,
        child: card,
      );
      card = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 48,
          minHeight: widget.minHeight ?? 48,
        ),
        child: card,
      );
      if (widget.semanticLabel != null) {
        card = Semantics(
          container: true,
          button: true,
          label: widget.semanticLabel,
          onTap: onTap,
          excludeSemantics: true,
          child: card,
        );
      } else {
        card = MergeSemantics(
          child: Semantics(button: true, onTap: onTap, child: card),
        );
      }
    } else if (widget.semanticLabel != null) {
      card = Semantics(
        container: true,
        label: widget.semanticLabel,
        child: card,
      );
    }

    return card;
  }
}
