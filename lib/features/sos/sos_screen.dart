import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/sos/sos_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/repair_phrases.dart';
import '../../shared/widgets/tool_tile.dart';
import 'not_therapy_screen.dart';

/// Readable foreground for a filled surface, chosen by WCAG contrast.
Color sosForegroundOn(Color background, AppColors colors) {
  const candidates = [Color(0xFF10201A), Color(0xFFFFFFFF)];
  var best = colors.onSurface;
  var bestRatio = AppGradients.contrastRatio(best, background);
  for (final candidate in candidates) {
    final ratio = AppGradients.contrastRatio(candidate, background);
    if (ratio > bestRatio) {
      best = candidate;
      bestRatio = ratio;
    }
  }
  return best;
}

/// Saturation 0.55 colour matrix (luminance-preserving, Rec. 709 weights).
const List<double> sosMutedMatrix = <double>[
  0.6457,
  0.3218,
  0.0325,
  0,
  0,
  0.0957,
  0.8718,
  0.0325,
  0,
  0,
  0.0957,
  0.3218,
  0.6025,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

/// SOS pause (BLUEPRINT_WAVE2 section 5): a calm 20-minute break.
///
/// The countdown is derived from the persisted `endsAtUtc`, never from ticks,
/// so it restores correctly after the app returns from the background. The
/// breathing circle follows a sine radius with 4 s inhale / 6 s exhale; under
/// reduce motion it is a static circle with a text countdown.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key, this.autoStart = false});

  /// When opened from Home the pause starts in one tap.
  final bool autoStart;

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _breath;
  Timer? _clockTimer;
  bool _started = false;
  bool _finishedByUser = false;
  SosBreathPhase? _lastPhase;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _breath = AnimationController(vsync: this, duration: sosBreathCycle);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.autoStart) {
        scheduleMicrotask(_start);
      }
      _startClock();
    }
    _syncBreathAnimation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _breath.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = state == AppLifecycleState.resumed;
    if (visible == _foreground) return;
    _foreground = visible;
    if (visible) {
      // Recompute from endsAtUtc: time spent in background is accounted for.
      _startClock();
      if (mounted) setState(() {});
    } else {
      _clockTimer?.cancel();
      _clockTimer = null;
    }
    _syncBreathAnimation();
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _onTick() {
    if (!mounted) return;
    final controller = AppScope.read(context);
    final session = controller.activeSosSession;
    if (session == null && _lastPhase != null) {
      // Pause expired while on screen: record completion (W2-D-06).
      _lastPhase = null;
      final expired = controller.sosSessions.where((s) => !s.isCompleted);
      for (final item in expired) {
        unawaited(controller.completeSosSession(item.id));
      }
    }
    if (session != null) {
      final phase = SosBreathState.at(session.elapsedAt(controller.now)).phase;
      if (_lastPhase != null && _lastPhase != phase) {
        // One soft pulse per phase change; muted by the haptics setting.
        unawaited(MotionHaptics.selectionClick());
      }
      _lastPhase = phase;
    }
    setState(() {});
    _syncBreathAnimation();
  }

  void _syncBreathAnimation() {
    if (!mounted) return;
    final reduced = Motion.isReduced(context);
    final active = AppScope.read(context).activeSosSession != null;
    if (!reduced && active && _foreground) {
      if (!_breath.isAnimating) unawaited(_breath.repeat());
    } else if (_breath.isAnimating) {
      _breath.stop();
    }
  }

  Future<void> _start() async {
    if (!mounted) return;
    final controller = AppScope.read(context);
    await controller.startSosSession();
    _finishedByUser = false;
    if (mounted) {
      setState(() {});
      _syncBreathAnimation();
    }
  }

  Future<void> _finish(SosSessionItem session) async {
    await AppScope.read(context).completeSosSession(session.id);
    if (!mounted) return;
    setState(() => _finishedByUser = true);
    _syncBreathAnimation();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  Future<void> _sharePartnerMessage() async {
    try {
      await SharePlus.instance.share(ShareParams(text: sosPartnerMessage));
    } catch (_) {
      await Clipboard.setData(const ClipboardData(text: sosPartnerMessage));
      _showMessage('Сообщение скопировано — отправьте его, когда захотите.');
    }
  }

  Future<void> _copyPhrase(String phrase) async {
    await Clipboard.setData(ClipboardData(text: phrase));
    unawaited(MotionHaptics.selectionClick());
    _showMessage('Фраза скопирована');
  }

  Future<void> _sharePhrase(String phrase) async {
    try {
      await SharePlus.instance.share(ShareParams(text: phrase));
    } catch (_) {
      await _copyPhrase(phrase);
    }
  }

  void _openNotTherapy() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotTherapyScreen()));
  }

  void _close() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final session = controller.activeSosSession;
    final now = controller.now;
    final canPop = Navigator.of(context).canPop();

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(begin: colors.surfaceBase, end: colors.sosSurface),
      duration: Motion.effectiveDuration(context, Motion.sosSurfaceDuration),
      curve: Motion.effectsCurve,
      builder: (context, background, child) {
        return Scaffold(
          key: const ValueKey('sos-screen'),
          backgroundColor: background ?? colors.sosSurface,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            leading: canPop
                ? IconButton(
                    key: const ValueKey('sos-back'),
                    onPressed: _close,
                    tooltip: 'Назад',
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                : null,
            title: const Text('Пауза', overflow: TextOverflow.ellipsis),
          ),
          // Muted interface (W2-D-01): desaturate everything on the SOS
          // surface so no bright accent competes with the breathing circle.
          body: ColorFiltered(
            colorFilter: const ColorFilter.matrix(sosMutedMatrix),
            child: child,
          ),
        );
      },
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const ValueKey('sos-scroll'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ToolValueBanner(
                'Остановить ссору, пока не сказано лишнее.',
              ),
              AffirmationCard(
                phrase: repairPhraseFor(
                  AppScope.of(context).now.minute,
                  categoryId: 'calm',
                ),
              ),
              if (session == null)
                _finishedByUser || controller.sosSessions.isNotEmpty
                    ? _ReturnCard(onRestart: _start, onClose: _close)
                    : _StartCard(onStart: _start)
              else ...[
                Text(
                  'Можно ничего не решать прямо сейчас. Просто дышите вместе '
                  'с кругом.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _BreathingView(
                  animation: _breath,
                  session: session,
                  now: now,
                  clock: () => AppScope.read(context).now,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  key: const ValueKey('sos-stop'),
                  onPressed: () => _finish(session),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Остановить паузу'),
                ),
                const SizedBox(height: AppSpacing.lg),
                _PrimaryCalmButton(
                  key: const ValueKey('sos-message-partner'),
                  icon: Icons.send_rounded,
                  label: 'Сообщить партнёру о паузе',
                  onPressed: _sharePartnerMessage,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '«$sosPartnerMessage» — отправлять не обязательно.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  key: const ValueKey('sos-finish'),
                  onPressed: () => _finish(session),
                  icon: const Icon(Icons.forum_outlined),
                  label: const Text('Вернуться к разговору'),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              _RepairPhrases(onCopy: _copyPhrase, onShare: _sharePhrase),
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                key: const ValueKey('sos-not-therapy'),
                onPressed: _openNotTherapy,
                icon: const Icon(Icons.info_outline_rounded),
                label: const Text('Это не терапия'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Когда спор накаляется, телу нужно около 20 минут, чтобы успокоиться. '
          'Это не побег, а забота о разговоре.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: AppSpacing.lg),
        _PrimaryCalmButton(
          key: const ValueKey('sos-start'),
          icon: Icons.self_improvement_rounded,
          label: 'Мне нужна пауза',
          large: true,
          onPressed: onStart,
        ),
      ],
    );
  }
}

class _ReturnCard extends StatelessWidget {
  const _ReturnCard({required this.onRestart, required this.onClose});

  final VoidCallback onRestart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        key: const ValueKey('sos-return'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.spa_rounded, size: 56, color: colors.sosAccent),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Вернуться к разговору',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Когда будете готовы, начните с тёплой фразы. Если нужно ещё '
            'время — это нормально.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const ValueKey('sos-restart'),
            onPressed: onRestart,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Ещё одна пауза'),
          ),
        ],
      ),
    );
  }
}

class _PrimaryCalmButton extends StatelessWidget {
  const _PrimaryCalmButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.large = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final foreground = sosForegroundOn(colors.sosAccent, colors);
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: colors.sosAccent,
        foregroundColor: foreground,
        minimumSize: Size.fromHeight(large ? 72 : 56),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        textStyle: large
            ? Theme.of(context).textTheme.titleLarge
            : Theme.of(context).textTheme.titleMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      icon: Icon(icon, size: large ? 32 : 24),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}

class _BreathingView extends StatelessWidget {
  const _BreathingView({
    required this.animation,
    required this.session,
    required this.now,
    required this.clock,
  });

  final Animation<double> animation;
  final SosSessionItem session;
  final DateTime now;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final reduced = Motion.isReduced(context);
    final remaining = session.remainingAt(now);
    final remainingText = formatSosRemaining(remaining);
    final progress = remaining.inMilliseconds / sosPauseDuration.inMilliseconds;

    Widget circle(SosBreathState? breath) {
      return SizedBox.square(
        dimension: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: const Size.square(240),
                painter: SosBreathPainter(
                  expansion: breath?.expansion ?? 0.6,
                  progress: progress.clamp(0.0, 1.0),
                  circleColor: colors.sosAccent,
                  trackColor: colors.onSurface.withValues(alpha: 0.12),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    remainingText,
                    key: const ValueKey('sos-remaining'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final phaseText = reduced
        ? 'вдох 4, выдох 6'
        : null; // Animated label is built from the live breath state.

    return Semantics(
      container: true,
      label: 'Пауза 20 минут, осталось $remainingText',
      hint: 'Дыхание: вдох 4 секунды, выдох 6 секунд',
      child: Column(
        children: [
          if (reduced)
            ExcludeSemantics(child: circle(null))
          else
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, _) =>
                    circle(SosBreathState.at(session.elapsedAt(clock()))),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          ExcludeSemantics(
            child: reduced
                ? Text(
                    phaseText!,
                    key: const ValueKey('sos-breath-label'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurface,
                    ),
                  )
                : AnimatedBuilder(
                    animation: animation,
                    builder: (context, _) {
                      final breath = SosBreathState.at(
                        session.elapsedAt(clock()),
                      );
                      return Text(
                        '${breath.phase.label} · ${breath.secondsLeftInPhase}',
                        key: const ValueKey('sos-breath-label'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Breathing circle with a soft remaining-time ring. Always painted inside a
/// [RepaintBoundary] by its owner.
class SosBreathPainter extends CustomPainter {
  const SosBreathPainter({
    required this.expansion,
    required this.progress,
    required this.circleColor,
    required this.trackColor,
  });

  final double expansion;
  final double progress;
  final Color circleColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final maxRadius = math.min(size.width, size.height) / 2;
    const stroke = 6.0;
    final ringRadius = maxRadius - stroke;

    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress > 0.0001) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = circleColor
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke,
      );
    }

    final minR = ringRadius * 0.42;
    final maxR = ringRadius * 0.86;
    final r = minR + (maxR - minR) * expansion.clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            circleColor.withValues(alpha: 0.10),
            circleColor.withValues(alpha: 0.32),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = circleColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant SosBreathPainter oldDelegate) =>
      oldDelegate.expansion != expansion ||
      oldDelegate.progress != progress ||
      oldDelegate.circleColor != circleColor ||
      oldDelegate.trackColor != trackColor;
}

class _RepairPhrases extends StatelessWidget {
  const _RepairPhrases({required this.onCopy, required this.onShare});

  final ValueChanged<String> onCopy;
  final ValueChanged<String> onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Фразы-ремонты',
          style: theme.textTheme.titleMedium?.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < sosRepairPhrases.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Material(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadii.button),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      key: ValueKey('sos-phrase-$i'),
                      borderRadius: BorderRadius.circular(AppRadii.button),
                      onTap: () => onCopy(sosRepairPhrases[i]),
                      child: Semantics(
                        button: true,
                        hint: 'Нажмите, чтобы скопировать',
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                sosRepairPhrases[i],
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey('sos-phrase-share-$i'),
                    tooltip: 'Отправить фразу',
                    onPressed: () => onShare(sosRepairPhrases[i]),
                    icon: Icon(
                      Icons.ios_share_rounded,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
