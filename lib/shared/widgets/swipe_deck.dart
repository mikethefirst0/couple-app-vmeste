import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';

/// One card of a [SwipeDeck].
///
/// [back] is the partner answer or comparison side. Pass `null` while the
/// partner answer must stay hidden (for example until the user answers).
class SwipeDeckItem {
  const SwipeDeckItem({
    required this.id,
    required this.front,
    this.back,
    this.semanticLabel,
  });

  final String id;
  final Widget front;
  final Widget? back;
  final String? semanticLabel;
}

enum SwipeDirection { left, right }

/// Lets buttons commit a swipe with the same spring as a gesture.
class SwipeDeckController {
  _SwipeDeckState? _state;

  bool get isAttached => _state != null;

  Future<void> swipe(SwipeDirection direction) async {
    await _state?._commitSwipe(direction == SwipeDirection.right ? 1 : -1, 0);
  }
}

/// Swipeable card deck with three visible layers and a 3D answer flip
/// (BLUEPRINT 5.4).
///
/// Cards behind the top card are scaled 0.95 / 0.90 and offset 12 / 24 dp.
/// Dragging tilts the top card proportionally (up to 12 degrees). Releasing
/// past [commitThreshold] or with a fling faster than
/// [flingVelocityThreshold] animates the card away through the
/// [Motion.spatialDefault] spring, passing the real gesture velocity into the
/// spring. A tap flips the card to [SwipeDeckItem.back] with a perspective
/// 3D rotation (`Matrix4.rotationY` + perspective `0.001`), replaced by a
/// cross-fade under reduce motion.
///
/// The deck keeps its own current index. Give the widget a new key to restart
/// a finished deck.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    super.key,
    required this.items,
    this.onSwiped,
    this.onSwipedDirection,
    this.controller,
    this.onRevealed,
    this.emptyBuilder,
    this.commitThreshold = 96,
    this.flingVelocityThreshold = 700,
  });

  final List<SwipeDeckItem> items;
  final ValueChanged<SwipeDeckItem>? onSwiped;
  final void Function(SwipeDeckItem item, SwipeDirection direction)?
  onSwipedDirection;
  final SwipeDeckController? controller;
  final ValueChanged<SwipeDeckItem>? onRevealed;
  final WidgetBuilder? emptyBuilder;
  final double commitThreshold;
  final double flingVelocityThreshold;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck> with TickerProviderStateMixin {
  late final MotionSpringController _drag;
  int _index = 0;
  bool _revealed = false;
  bool _thresholdHapticFired = false;
  bool _animatingOut = false;
  double _dragX = 0;
  double _deckWidth = 320;

  SwipeDeckItem? get _currentItem =>
      _index >= 0 && _index < widget.items.length ? widget.items[_index] : null;

  @override
  void initState() {
    super.initState();
    _drag = MotionSpringController(vsync: this, motion: Motion.spatialDefault);
    widget.controller?._state = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drag.reduced = Motion.isReduced(context);
  }

  @override
  void didUpdateWidget(covariant SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._state == this) {
        oldWidget.controller?._state = null;
      }
      widget.controller?._state = this;
    }
    if (_index > widget.items.length) {
      _index = widget.items.length;
      _revealed = false;
    }
    if (oldWidget.items.isEmpty && widget.items.isNotEmpty) {
      _index = 0;
      _revealed = false;
      _dragX = 0;
      _drag.jumpTo(0);
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _drag.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_animatingOut) return;
    _drag.jumpTo(_dragX);
    _thresholdHapticFired = _dragX.abs() >= widget.commitThreshold;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_animatingOut) return;
    final limit = _deckWidth > 0 ? _deckWidth : 320.0;
    _dragX = (_dragX + details.delta.dx).clamp(-limit, limit);
    _drag.jumpTo(_dragX);
    final pastThreshold = _dragX.abs() >= widget.commitThreshold;
    if (pastThreshold && !_thresholdHapticFired) {
      _thresholdHapticFired = true;
      MotionHaptics.mediumImpact();
    } else if (!pastThreshold && _thresholdHapticFired) {
      _thresholdHapticFired = false;
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_animatingOut) return;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final pastThreshold = _dragX.abs() >= widget.commitThreshold;
    final isFling = velocity.abs() >= widget.flingVelocityThreshold;
    if (!pastThreshold && !isFling) {
      _snapBack(velocity);
      return;
    }
    final direction = pastThreshold ? _dragX.sign : velocity.sign;
    if (direction == 0) {
      _snapBack(velocity);
      return;
    }
    _commitSwipe(direction, velocity);
  }

  void _onPanCancel() {
    if (_animatingOut) return;
    _snapBack(0);
  }

  void _snapBack(double velocity) {
    _dragX = 0;
    _thresholdHapticFired = false;
    _drag.animateTo(0, velocity: velocity);
  }

  Future<void> _commitSwipe(double direction, double velocity) async {
    final item = _currentItem;
    if (item == null || _animatingOut) return;
    _animatingOut = true;
    final width = _deckWidth > 0 ? _deckWidth : 320.0;
    final target = direction * width * 1.25;
    _dragX = target;
    await _drag.animateTo(target, velocity: velocity);
    if (!mounted) return;
    _animatingOut = false;
    _dragX = 0;
    _drag.jumpTo(0);
    setState(() {
      _index++;
      _revealed = false;
      _thresholdHapticFired = false;
    });
    widget.onSwiped?.call(item);
    widget.onSwipedDirection?.call(
      item,
      direction > 0 ? SwipeDirection.right : SwipeDirection.left,
    );
  }

  void _toggleReveal() {
    final item = _currentItem;
    if (item?.back == null || _animatingOut) return;
    final next = !_revealed;
    setState(() => _revealed = next);
    if (next) widget.onRevealed?.call(item!);
  }

  @override
  Widget build(BuildContext context) {
    final item = _currentItem;
    if (item == null) {
      return widget.emptyBuilder?.call(context) ?? const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth) _deckWidth = constraints.maxWidth;
        final remaining = widget.items.length - _index;
        final backgroundChildren = <Widget>[];
        for (var depth = math.min(2, remaining - 1); depth >= 1; depth--) {
          final behind = widget.items[_index + depth];
          backgroundChildren.add(
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Transform.translate(
                    offset: Offset(0, 12.0 * depth),
                    child: Transform.scale(
                      scale: 1.0 - 0.05 * depth,
                      child: _DeckSurface(child: behind.front),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final hasBack = item.back != null;
        final topCard = Semantics(
          container: true,
          label:
              item.semanticLabel ??
              'Карточка ${_index + 1} из ${widget.items.length}',
          button: hasBack,
          onTap: hasBack ? _toggleReveal : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: hasBack ? _toggleReveal : null,
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            onPanCancel: _onPanCancel,
            child: _FlipCard(
              key: ValueKey(item.id),
              front: item.front,
              back: item.back,
              revealed: _revealed,
            ),
          ),
        );

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            ...backgroundChildren,
            AnimatedBuilder(
              animation: _drag,
              builder: (context, child) {
                final width = _deckWidth > 0 ? _deckWidth : 320.0;
                final dx = _drag.value;
                final normalized = (dx / width).clamp(-1.0, 1.0);
                final angle = normalized * 12 * math.pi / 180;
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: Transform.rotate(angle: angle, child: child),
                );
              },
              child: topCard,
            ),
          ],
        );
      },
    );
  }
}

class _DeckSurface extends StatelessWidget {
  const _DeckSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surfaceElevated,
      elevation: 2,
      shadowColor: const Color(0x33141012),
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: child,
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.revealed,
  });

  final Widget front;
  final Widget? back;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final backWidget = back ?? front;
    if (Motion.isReduced(context)) {
      return AnimatedSwitcher(
        duration: Motion.fastFade,
        switchInCurve: Motion.effectsCurve,
        switchOutCurve: Motion.effectsInCurve,
        child: KeyedSubtree(
          key: ValueKey<bool>(revealed),
          child: _DeckSurface(child: revealed ? backWidget : front),
        ),
      );
    }

    return Motion.spring(
      context: context,
      value: revealed ? 1 : 0,
      motion: Motion.effectsDefault,
      builder: (context, rawT) {
        final t = rawT.clamp(0.0, 1.0);
        final showBack = t >= 0.5;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(math.pi * t);
        final face = showBack
            ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(math.pi),
                child: _DeckSurface(child: backWidget),
              )
            : _DeckSurface(child: front);
        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: face,
        );
      },
    );
  }
}
