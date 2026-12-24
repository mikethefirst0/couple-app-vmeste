import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:motor/motor.dart' as motor;

/// Shared motion policy. Package-owned controllers are disposed by their widgets.
///
/// Spatial tokens (springs with bounce) animate position, size and layout.
/// Effects tokens (damping 1.0, no bounce) animate opacity, color and state
/// layers. Raw `Duration(...)` / `Curves.*` are not allowed in widgets: use
/// the tokens centralized here.
abstract final class Motion {
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Stagger step for entrance animations (BLUEPRINT 5.3).
  static const Duration staggerStep = Duration(milliseconds: 40);
  static const Duration entranceDuration = Duration(milliseconds: 240);
  static const int maxStaggeredItems = 6;

  /// Fast cross-fade used instead of spatial motion under reduce motion.
  static const Duration fastFade = Duration(milliseconds: 120);

  /// 3D flip of the partner answer card.
  static const Duration flipDuration = Duration(milliseconds: 420);

  /// Finite celebration confetti for a new tree stage.
  static const Duration confettiDuration = Duration(milliseconds: 900);

  /// Ambient header drift loop period (breathing, non-jarring pace).
  static const Duration ambientPeriod = Duration(seconds: 12);

  /// Short inline confirmation hold duration (no framework default hardcode).
  static const Duration snackDuration = Duration(seconds: 3);

  /// Check-in card background tint transition (BLUEPRINT_WAVE2 section 3):
  /// effects only, 240 ms, emphasizedDecelerate, no overshoot.
  static const Duration cardEffectDuration = Duration(milliseconds: 240);

  /// Soft warm halo flash after saving a check-in (BLUEPRINT_WAVE2 section 3).
  /// SOS background transition to `sosSurface` (Effects, no bounce).
  static const Duration sosSurfaceDuration = Duration(milliseconds: 600);

  /// Match halves converge (Spatial slow feel) and glow duration.
  static const Duration matchRevealDuration = Duration(milliseconds: 700);

  static const Duration saveGlowDuration = Duration(milliseconds: 600);

  /// NVC step shared-axis slide distance in logical pixels
  /// (BLUEPRINT_WAVE2 section 4).
  static const double sharedAxisOffset = 24;

  /// Effects-only fade/slide when a sent NVC card leaves the editor
  /// (BLUEPRINT_WAVE2 section 4).
  static const Duration sendAwayDuration = Duration(milliseconds: 300);

  /// Curves for non-spatial effects. Effects never overshoot.
  static const Curve effectsCurve = Curves.easeOut;
  static const Curve effectsInCurve = Curves.easeIn;

  /// Material 3 emphasizedDecelerate curve used by effects-only transitions.
  static const Curve effectsEmphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Returns [Duration.zero] under reduce motion so target states render
  /// immediately without starting a ticker.
  static Duration effectiveDuration(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;

  static final spatialFast =
      const motor.MaterialSpringMotion.expressiveSpatialFast().copyWith(
        damping: 0.65,
        stiffness: 800,
      );
  static final spatialDefault =
      const motor.MaterialSpringMotion.expressiveSpatialDefault().copyWith(
        damping: 0.78,
        stiffness: 380,
      );
  static final spatialSlow =
      const motor.MaterialSpringMotion.expressiveSpatialSlow().copyWith(
        damping: 0.85,
        stiffness: 200,
      );
  static const effectsFast = motor.MaterialSpringMotion.expressiveEffectsFast();
  static const effectsDefault =
      motor.MaterialSpringMotion.expressiveEffectsDefault();

  /// Spring-scales [child] towards [value] with [motion] (spatial by default).
  ///
  /// Under reduce motion the target is rendered immediately with no ticker.
  static Widget scale({
    required BuildContext context,
    required double value,
    required Widget child,
    motor.Motion? motion,
  }) {
    // Removing the builder also disposes any running spring on reduced motion.
    if (isReduced(context)) return Transform.scale(scale: value, child: child);
    return motor.SingleMotionBuilder(
      motion: motion ?? spatialDefault,
      value: value,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: child,
    );
  }

  /// Builds a value-driven spring animation through the Motion facade.
  ///
  /// Under reduce motion only the target value is built, without a ticker.
  static Widget spring({
    required BuildContext context,
    required double value,
    required motor.Motion motion,
    required Widget Function(BuildContext context, double value) builder,
  }) {
    if (isReduced(context)) return builder(context, value);
    return motor.SingleMotionBuilder(
      motion: motion,
      value: value,
      builder: (context, animated, _) => builder(context, animated),
    );
  }

  /// Declarative entrance fade with a capped stagger, disabled on reduce
  /// motion or beyond the first six visible items.
  static Widget entrance(BuildContext context, int index, Widget child) {
    if (isReduced(context) || index < 0 || index >= maxStaggeredItems) {
      return child;
    }
    return child.animate().fadeIn(
      delay: staggerStep * index,
      duration: entranceDuration,
      curve: effectsCurve,
    );
  }
}

/// Imperative spring controller for interruptible gestures (SwipeDeck,
/// BatteryGauge, GrowthTreeView).
///
/// Wraps the Motor controller so gesture velocity can be passed directly into
/// the spring and so reduce motion jumps to the target without starting a
/// ticker. The owner must call [dispose] from its state.
class MotionSpringController extends ChangeNotifier {
  MotionSpringController({
    required TickerProvider vsync,
    required motor.Motion motion,
    double initialValue = 0,
    bool reduced = false,
  }) {
    _reduced = reduced;
    _target = initialValue;
    _controller = motor.MotionController<double>(
      motion: motion,
      vsync: vsync,
      converter: const motor.SingleMotionConverter(),
      initialValue: initialValue,
      velocityTracking: motor.VelocityTracking.off(),
    )..addListener(_handleTick);
  }

  late final motor.MotionController<double> _controller;
  late bool _reduced;
  bool _disposed = false;
  late double _target;

  double get value => _controller.value;
  double get velocity => _controller.velocity;
  bool get isAnimating => _controller.isAnimating;

  /// When true (reduce motion), animations jump straight to the target.
  bool get reduced => _reduced;

  set reduced(bool value) {
    if (_reduced == value) return;
    _reduced = value;
    if (value && !_disposed) {
      _controller.stop(canceled: true);
      _controller.value = _target;
    }
  }

  void _handleTick() {
    if (!_disposed) notifyListeners();
  }

  /// Stops any animation and jumps to [value] (used while dragging).
  void jumpTo(double value) {
    if (_disposed) return;
    _target = value;
    _controller.stop(canceled: true);
    _controller.value = value;
  }

  /// Animates to [target]. Pass [velocity] in units per second to keep the
  /// momentum of a fling gesture.
  Future<void> animateTo(double target, {double? velocity}) async {
    if (_disposed) return;
    _target = target;
    if (_reduced) {
      _controller.stop(canceled: true);
      _controller.value = target;
      return;
    }
    try {
      await _controller.animateTo(target, withVelocity: velocity);
    } on TickerCanceled {
      // A newer gesture, target or dispose interrupted the spring.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller.removeListener(_handleTick);
    _controller.dispose();
    super.dispose();
  }
}

/// Shared-axis step transition between NVC trainer steps
/// (BLUEPRINT_WAVE2 section 4).
///
/// Spatial mode slides the outgoing and incoming content by
/// [Motion.sharedAxisOffset] horizontally with a fade driven by
/// [Motion.spatialDefault]. Under reduce motion it falls back to a
/// [Motion.fastFade] cross-fade instead of a spatial spring.
class MotionSharedAxisSwitcher extends StatefulWidget {
  const MotionSharedAxisSwitcher({
    super.key,
    required this.transitionKey,
    required this.direction,
    required this.child,
  });

  final Object transitionKey;
  final int direction;
  final Widget child;

  @override
  State<MotionSharedAxisSwitcher> createState() =>
      _MotionSharedAxisSwitcherState();
}

class _MotionSharedAxisSwitcherState extends State<MotionSharedAxisSwitcher>
    with SingleTickerProviderStateMixin {
  MotionSpringController? _progress;
  late Object _currentKey;
  late Widget _currentChild;
  Widget? _previousChild;
  int _direction = 1;
  bool _initialized = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = Motion.isReduced(context);
    _reduced = reduced;
    if (!_initialized) {
      _initialized = true;
      _currentKey = widget.transitionKey;
      _currentChild = widget.child;
      _direction = widget.direction;
      _progress = MotionSpringController(
        vsync: this,
        motion: Motion.spatialDefault,
        initialValue: 1,
        reduced: reduced,
      );
    } else {
      _progress?.reduced = reduced;
    }
  }

  @override
  void didUpdateWidget(covariant MotionSharedAxisSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transitionKey != _currentKey) {
      final previous = _currentChild;
      _currentKey = widget.transitionKey;
      _currentChild = widget.child;
      _direction = widget.direction >= 0 ? 1 : -1;
      if (_reduced) {
        _previousChild = null;
        _progress?.jumpTo(1);
      } else {
        _previousChild = previous;
        final progress = _progress!;
        progress.jumpTo(0);
        unawaited(
          progress.animateTo(1).then((_) {
            if (!mounted) return;
            setState(() => _previousChild = null);
          }),
        );
      }
    } else {
      _currentChild = widget.child;
    }
  }

  @override
  void dispose() {
    _progress?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.isReduced(context)) {
      return AnimatedSwitcher(
        duration: Motion.fastFade,
        switchInCurve: Motion.effectsCurve,
        switchOutCurve: Motion.effectsInCurve,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.topCenter,
          children: [...previousChildren, ?currentChild],
        ),
        child: KeyedSubtree(
          key: ValueKey(widget.transitionKey),
          child: widget.child,
        ),
      );
    }

    final progress = _progress!;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final value = progress.value.clamp(0.0, 1.0);
        final incomingOffset =
            _direction * Motion.sharedAxisOffset * (1 - value);
        final current = Transform.translate(
          key: ValueKey('motion-axis-current-$_currentKey'),
          offset: Offset(incomingOffset, 0),
          child: FadeTransition(
            opacity: AlwaysStoppedAnimation<double>(value),
            child: _currentChild,
          ),
        );
        final previous = _previousChild;
        if (previous == null) {
          return Align(alignment: Alignment.topCenter, child: current);
        }
        final outgoingOffset = -_direction * Motion.sharedAxisOffset * value;
        final outgoing = Transform.translate(
          key: const ValueKey('motion-axis-outgoing'),
          offset: Offset(outgoingOffset, 0),
          child: FadeTransition(
            opacity: AlwaysStoppedAnimation<double>(1 - value),
            child: previous,
          ),
        );
        return Stack(
          alignment: Alignment.topCenter,
          children: [outgoing, current],
        );
      },
    );
  }
}

/// Haptic feedback gated by the user's "Без вибрации" toggle.
abstract final class MotionHaptics {
  /// Automatically disabled by the "Без вибрации" setting.
  static bool enabled = true;

  static Future<void> selectionClick() =>
      enabled ? HapticFeedback.selectionClick() : Future<void>.value();

  static Future<void> mediumImpact() =>
      enabled ? HapticFeedback.mediumImpact() : Future<void>.value();

  static Future<void> heavyImpact() =>
      enabled ? HapticFeedback.heavyImpact() : Future<void>.value();
}

/// Silences descendant tickers whenever the app leaves the foreground.
class MotionLifecycle extends StatefulWidget {
  const MotionLifecycle({required this.child, super.key});

  final Widget child;

  @override
  State<MotionLifecycle> createState() => _MotionLifecycleState();
}

class _MotionLifecycleState extends State<MotionLifecycle>
    with WidgetsBindingObserver {
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _active =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _active = state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TickerMode(enabled: _active, child: widget.child);
}
