import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:motor/motor.dart' as motor;

/// Shared motion policy. Package-owned controllers are disposed by their widgets.
abstract final class Motion {
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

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

  static Widget scale({
    required BuildContext context,
    required double value,
    required Widget child,
  }) {
    // Removing the builder also disposes any running spring on reduced motion.
    if (isReduced(context)) return Transform.scale(scale: value, child: child);
    return motor.SingleMotionBuilder(
      motion: spatialDefault,
      value: value,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: child,
    );
  }

  static Widget entrance(BuildContext context, int index, Widget child) {
    if (isReduced(context) || index < 0 || index >= 6) return child;
    return child.animate().fadeIn(
      delay: Duration(milliseconds: index * 40),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }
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
