import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/tool_tile.dart';

/// Daily couple check-in (BLUEPRINT_WAVE2 section 3).
///
/// One record per author and day. Mood and note stay private until the
/// "Поделиться с партнёром" switch is on when saving. Selecting a mood segment
/// uses the Spatial spring, card tint changes use an Effects transition and a
/// successful save flashes a soft warm halo with a selection-click haptic.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _noteController = TextEditingController();
  late final AnimationController _glowController;
  int _mood = 3;
  int _energy = 3;
  bool _shareWithPartner = false;
  bool _saving = false;
  bool _didLoad = false;
  String? _error;

  static const List<_ScaleOption> _moodOptions = [
    _ScaleOption(
      icon: Icons.sentiment_very_dissatisfied_rounded,
      label: 'Тяжело',
    ),
    _ScaleOption(icon: Icons.sentiment_dissatisfied_rounded, label: 'Грустно'),
    _ScaleOption(icon: Icons.sentiment_neutral_rounded, label: 'Спокойно'),
    _ScaleOption(icon: Icons.sentiment_satisfied_rounded, label: 'Тепло'),
    _ScaleOption(
      icon: Icons.sentiment_very_satisfied_rounded,
      label: 'Радостно',
    ),
  ];

  static const List<_ScaleOption> _energyOptions = [
    _ScaleOption(icon: Icons.battery_1_bar_rounded, label: 'На исходе'),
    _ScaleOption(icon: Icons.battery_2_bar_rounded, label: 'Мало'),
    _ScaleOption(icon: Icons.battery_3_bar_rounded, label: 'Средне'),
    _ScaleOption(icon: Icons.battery_4_bar_rounded, label: 'Много'),
    _ScaleOption(icon: Icons.battery_5_bar_rounded, label: 'Полно сил'),
  ];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: Motion.saveGlowDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) return;
    _didLoad = true;
    final existing = AppScope.of(context).ownCheckInToday;
    if (existing != null) {
      _mood = existing.moodScore;
      _energy = existing.energyScore;
      _noteController.text = existing.note ?? '';
      _shareWithPartner = existing.isShared;
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _goHome() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.home);
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  void _selectMood(int value) {
    if (value < 1 || value > 5) return;
    if (_mood != value) {
      unawaited(MotionHaptics.selectionClick());
      setState(() => _mood = value);
    }
  }

  void _selectEnergy(int value) {
    if (value < 1 || value > 5) return;
    if (_energy != value) {
      unawaited(MotionHaptics.selectionClick());
      setState(() => _energy = value);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final controller = AppScope.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await controller.saveCheckIn(
        moodScore: _mood,
        energyScore: _energy,
        note: _noteController.text,
        shareWithPartner: _shareWithPartner,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      unawaited(MotionHaptics.selectionClick());
      if (!Motion.isReduced(context)) {
        _glowController.forward(from: 0);
      }
      _showMessage(
        _shareWithPartner
            ? 'Чек-ин сохранён. После обмена пакетом партнёр увидит ваши мягкие индикаторы.'
            : 'Чек-ин сохранён только для вас.',
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is ArgumentError
          ? '${error.message}'
          : 'Не удалось сохранить чек-ин. Попробуйте ещё раз.';
      setState(() {
        _saving = false;
        _error = message;
      });
      _showMessage(message);
    }
  }

  Color _cardColor(AppColors colors) {
    final warmth = ((_mood - 1) / 4).clamp(0.0, 1.0);
    return Color.lerp(
      colors.surfaceElevated,
      colors.checkinWarm,
      0.35 + 0.65 * warmth,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final existing = controller.ownCheckInToday;
    final cardColor = _cardColor(colors);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('check-in-back'),
          onPressed: _goHome,
          tooltip: 'Назад',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Ежедневный чек-ин', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const ValueKey('check-in-scroll'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ToolValueBanner('За минуту партнёр знает, как вы сегодня.'),
              Text(
                'Три мягких шага, чтобы услышать себя. Пропуск дня — не ошибка, '
                'а просто день.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AnimatedContainer(
                key: const ValueKey('check-in-card'),
                duration: Motion.effectiveDuration(
                  context,
                  Motion.cardEffectDuration,
                ),
                curve: Motion.effectsEmphasizedDecelerate,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: AppRadii.cardBorder,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (existing != null) ...[
                      Text(
                        'Вы уже отмечались сегодня — можно мягко уточнить '
                        'запись.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    _ScaleSelector(
                      key: const ValueKey('check-in-mood-selector'),
                      title: 'Настроение',
                      options: _moodOptions,
                      selectedIndex: _mood,
                      activeColor: colors.accentWarm,
                      onSelected: _selectMood,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ScaleSelector(
                      key: const ValueKey('check-in-energy-selector'),
                      title: 'Энергия',
                      options: _energyOptions,
                      selectedIndex: _energy,
                      activeColor: colors.accentCalm,
                      onSelected: _selectEnergy,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      key: const ValueKey('check-in-note-field'),
                      controller: _noteController,
                      maxLength: 280,
                      minLines: 2,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      onChanged: (_) {
                        if (_error != null) {
                          setState(() => _error = null);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Заметка (необязательно)',
                        hintText: 'Пара слов о дне — если хочется',
                        filled: true,
                        fillColor: colors.surfaceBase,
                        border: OutlineInputBorder(
                          borderRadius: AppRadii.cardBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Material(
                      type: MaterialType.transparency,
                      child: SwitchListTile(
                        key: const ValueKey('check-in-share-switch'),
                        value: _shareWithPartner,
                        onChanged: (value) {
                          setState(() => _shareWithPartner = value);
                        },
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Поделиться с партнёром',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          _shareWithPartner
                              ? 'После обмена пакетом партнёр увидит настроение, '
                                    'энергию и заметку.'
                              : 'Пока запись остаётся только у вас и не попадает '
                                    'в общий пакет.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          key: const ValueKey('check-in-error'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AnimatedBuilder(
                      animation: _glowController,
                      builder: (context, child) {
                        final value = _glowController.value;
                        final intensity = value <= 0 || value >= 1
                            ? 0.0
                            : math.sin(
                                math.pi *
                                    Motion.effectsEmphasizedDecelerate
                                        .transform(value),
                              );
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.pillBorder,
                            boxShadow: intensity <= 0
                                ? const []
                                : [
                                    BoxShadow(
                                      color: colors.matchGlow.withValues(
                                        alpha: 0.55 * intensity,
                                      ),
                                      blurRadius: 24 * intensity,
                                      spreadRadius: 2 * intensity,
                                    ),
                                  ],
                          ),
                          child: child,
                        );
                      },
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const ValueKey('check-in-save-button'),
                          onPressed: _saving ? null : _save,
                          icon: const Icon(Icons.check_circle_rounded),
                          label: Text(
                            _saving ? 'Сохраняем…' : 'Сохранить чек-ин',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaleOption {
  const _ScaleOption({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Five soft divisions with a spring-driven thumb and a 1.0 -> 1.12 scale on
/// the selected icon (BLUEPRINT_WAVE2 section 3).
class _ScaleSelector extends StatelessWidget {
  const _ScaleSelector({
    super.key,
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.activeColor,
    required this.onSelected,
  });

  final String title;
  final List<_ScaleOption> options;
  final int selectedIndex;
  final Color activeColor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final reduced = Motion.isReduced(context);
    final safeIndex = selectedIndex < 1
        ? 1
        : (selectedIndex > options.length ? options.length : selectedIndex);
    final selected = options[safeIndex - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              selected.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = constraints.maxWidth / options.length;
            final thumbWidth = cellWidth > 8 ? cellWidth - 8 : cellWidth;
            return SizedBox(
              height: 56,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: Motion.spring(
                        context: context,
                        value: (selectedIndex - 1).toDouble(),
                        motion: Motion.spatialDefault,
                        builder: (context, animated) {
                          return Transform.translate(
                            offset: Offset(animated * cellWidth + 4, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: thumbWidth,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: activeColor.withValues(alpha: 0.2),
                                  borderRadius: AppRadii.pillBorder,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < options.length; i++)
                        _buildSegment(
                          context: context,
                          index: i + 1,
                          option: options[i],
                          isSelected: selectedIndex == i + 1,
                          scale: reduced
                              ? 1.0
                              : (selectedIndex == i + 1 ? 1.12 : 1.0),
                          colors: colors,
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSegment({
    required BuildContext context,
    required int index,
    required _ScaleOption option,
    required bool isSelected,
    required double scale,
    required AppColors colors,
  }) {
    void handleTap() => onSelected(index);
    final semanticLabel = '$title: ${option.label.toLowerCase()}';
    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        selected: isSelected,
        label: semanticLabel,
        onTap: handleTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: handleTap,
          child: SizedBox(
            height: 56,
            child: Center(
              child: Motion.scale(
                context: context,
                value: scale,
                motion: Motion.spatialDefault,
                child: Icon(
                  option.icon,
                  size: 26,
                  color: isSelected
                      ? colors.onSurface
                      : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
