import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../app/view_models.dart';
import '../../core/motion/motion.dart';
import '../../core/nvc/nvc_soft_check.dart';
import '../../core/theme/app_tokens.dart';

class _NvcStepDefinition {
  const _NvcStepDefinition({
    required this.title,
    required this.question,
    required this.description,
    required this.fieldLabel,
    required this.example,
    required this.fieldKey,
  });

  final String title;
  final String question;
  final String description;
  final String fieldLabel;
  final String example;
  final String fieldKey;
}

const List<_NvcStepDefinition> _nvcSteps = [
  _NvcStepDefinition(
    title: 'Наблюдение',
    question: 'Что произошло?',
    description:
        'Опишите факт, который можно было бы заметить на камере или '
        'услышать, — без оценок и обобщений.',
    fieldLabel: 'Наблюдение',
    example: 'Например: «Вчера вечером сообщение осталось без ответа до утра».',
    fieldKey: 'nvc-observation-field',
  ),
  _NvcStepDefinition(
    title: 'Чувство',
    question: 'Что вы почувствовали?',
    description:
        'Назовите своё чувство бережно к себе — без обвинений в сторону '
        'партнёра.',
    fieldLabel: 'Чувство',
    example: 'Например: «Мне стало тревожно и одиноко».',
    fieldKey: 'nvc-feeling-field',
  ),
  _NvcStepDefinition(
    title: 'Потребность',
    question: 'Что вам важно?',
    description:
        'Сформулируйте ценность или потребность, которая стоит за чувством.',
    fieldLabel: 'Потребность',
    example:
        'Например: «Мне важно чувствовать связь и понимать, что происходит».',
    fieldKey: 'nvc-need-field',
  ),
  _NvcStepDefinition(
    title: 'Просьба',
    question: 'О чём вы просите?',
    description:
        'Просьба конкретная и выполнимая. Партнёр может согласиться, '
        'отказаться или предложить своё — это нормально.',
    fieldLabel: 'Просьба',
    example:
        'Например: «Не мог бы ты вечером написать, если планы изменились?»',
    fieldKey: 'nvc-request-field',
  ),
];

/// Four-step Nonviolent Communication trainer (BLUEPRINT_WAVE2 section 4).
///
/// One step per screen with a four-segment progress arc, example hints and a
/// soft, non-blocking hint for evaluative words. Drafts stay private until the
/// explicit "Отправить партнёру" action. There are no points and no timers.
class NvcTrainerScreen extends StatefulWidget {
  const NvcTrainerScreen({super.key});

  @override
  State<NvcTrainerScreen> createState() => _NvcTrainerScreenState();
}

class _NvcTrainerScreenState extends State<NvcTrainerScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _observationController = TextEditingController();
  final TextEditingController _feelingController = TextEditingController();
  final TextEditingController _needController = TextEditingController();
  final TextEditingController _requestController = TextEditingController();
  late final AnimationController _sendController;

  int _step = 0;
  int _direction = 1;
  String? _draftId;
  bool _didLoad = false;
  bool _sending = false;
  String? _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    _sendController = AnimationController(
      vsync: this,
      duration: Motion.sendAwayDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) return;
    _didLoad = true;
    final draft = AppScope.of(context).activeNvcDraft;
    if (draft != null) {
      _draftId = draft.id;
      _step = draft.step;
      _observationController.text = draft.observation;
      _feelingController.text = draft.feeling;
      _needController.text = draft.need;
      _requestController.text = draft.request;
    }
  }

  @override
  void dispose() {
    _sendController.dispose();
    _observationController.dispose();
    _feelingController.dispose();
    _needController.dispose();
    _requestController.dispose();
    super.dispose();
  }

  TextEditingController _controllerFor(int step) {
    switch (step) {
      case 0:
        return _observationController;
      case 1:
        return _feelingController;
      case 2:
        return _needController;
      default:
        return _requestController;
    }
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.home);
    }
  }

  void _showSnack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  String _friendlyError(Object error) {
    if (error is ArgumentError) {
      return '${error.message}';
    }
    if (error is StateError) {
      return error.message;
    }
    return 'Не удалось сохранить черновик. Попробуйте ещё раз.';
  }

  Future<String?> _saveDraft({int? stepOverride, bool announce = false}) async {
    final controller = AppScope.of(context);
    final step = stepOverride ?? _step;
    try {
      final id = await controller.saveNvcDraft(
        id: _draftId,
        observation: _observationController.text,
        feeling: _feelingController.text,
        need: _needController.text,
        request: _requestController.text,
        step: step,
      );
      _draftId = id;
      if (!mounted) return id;
      if (_error != null) setState(() => _error = null);
      if (announce) {
        _showSnack('Черновик сохранён только у вас — партнёр его не видит.');
      }
      return id;
    } catch (error) {
      if (!mounted) return null;
      setState(() => _error = _friendlyError(error));
      return null;
    }
  }

  Future<void> _goToStep(int next) async {
    if (_sending) return;
    final target = next.clamp(0, 3);
    if (target == _step) return;
    final saved = await _saveDraft(stepOverride: target);
    if (!mounted || saved == null) return;
    setState(() {
      _direction = target > _step ? 1 : -1;
      _step = target;
      _status = null;
    });
    unawaited(MotionHaptics.selectionClick());
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
      _status = null;
    });
    try {
      final id = await _saveDraft();
      if (!mounted) return;
      if (id == null) {
        setState(() => _sending = false);
        return;
      }
      await AppScope.of(context).sendNvcDraft(id);
      if (!mounted) return;
      if (!Motion.isReduced(context)) {
        await _sendController.forward(from: 0);
        if (!mounted) return;
      }
      _observationController.clear();
      _feelingController.clear();
      _needController.clear();
      _requestController.clear();
      unawaited(MotionHaptics.selectionClick());
      setState(() {
        _draftId = null;
        _step = 0;
        _direction = 1;
        _sending = false;
        _sendController.value = 0;
        _status =
            'Отправлено партнёру. У вас осталась копия, а партнёр увидит её '
            'после обмена пакетом.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendController.value = 0;
        _error = _friendlyError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final definition = _nvcSteps[_step];
    final textController = _controllerFor(_step);
    final softCheck = NvcSoftCheck.analyze(textController.text);
    final sent = controller.sentNvcDrafts;
    final received = controller.partnerNvcDrafts;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('nvc-back'),
          onPressed: _goBack,
          tooltip: 'Назад',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Тренажёр ННО', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const ValueKey('nvc-trainer-scroll'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Четыре мягких шага, чтобы выразить мысль бережно. Это '
                'тренировка навыка, а не экзамен — можно вернуться и изменить '
                'черновик.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  Text(
                    'Черновик хранится только у вас. Партнёр увидит текст '
                    'только после нажатия «Отправить партнёру» и обмена '
                    'пакетом.',
                    key: const ValueKey('nvc-privacy-note'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _NvcProgressHeader(
                key: const ValueKey('nvc-progress'),
                step: _step,
                definition: definition,
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedBuilder(
                animation: _sendController,
                builder: (context, child) {
                  final value = _sendController.value.clamp(0.0, 1.0);
                  final eased = Motion.effectsEmphasizedDecelerate.transform(
                    value,
                  );
                  return Transform.translate(
                    key: const ValueKey('nvc-send-slide'),
                    offset: Offset(-96 * eased, 0),
                    child: FadeTransition(
                      opacity: AlwaysStoppedAnimation<double>(1 - eased),
                      child: child,
                    ),
                  );
                },
                child: Card(
                  key: const ValueKey('nvc-editor-card'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MotionSharedAxisSwitcher(
                          transitionKey: 'nvc-step-$_step',
                          direction: _direction,
                          child: Column(
                            key: ValueKey('nvc-step-$_step'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                definition.question,
                                key: const ValueKey('nvc-step-title'),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                definition.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextField(
                                key: ValueKey(definition.fieldKey),
                                controller: textController,
                                minLines: 3,
                                maxLines: 6,
                                maxLength: 2000,
                                buildCounter: (
                                  context, {
                                  required currentLength,
                                  required isFocused,
                                  maxLength,
                                }) => null,
                                textInputAction: TextInputAction.newline,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: definition.fieldLabel,
                                  hintText: 'Напишите своими словами',
                                  filled: true,
                                  fillColor: colors.surfaceBase,
                                  border: OutlineInputBorder(
                                    borderRadius: AppRadii.cardBorder,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                definition.example,
                                key: ValueKey('nvc-example-$_step'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              if (softCheck.hasWords) ...[
                                const SizedBox(height: AppSpacing.sm),
                                _NvcSoftHint(
                                  key: const ValueKey('nvc-soft-hint'),
                                  result: softCheck,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              key: const ValueKey('nvc-error'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        if (_step < 3)
                          FilledButton.icon(
                            key: const ValueKey('nvc-next-button'),
                            onPressed: _sending
                                ? null
                                : () => _goToStep(_step + 1),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Далее'),
                          )
                        else
                          FilledButton.icon(
                            key: const ValueKey('nvc-send-button'),
                            onPressed: _sending ? null : _send,
                            icon: const Icon(Icons.send_rounded),
                            label: Text(
                              _sending ? 'Отправляем…' : 'Отправить партнёру',
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        OutlinedButton.icon(
                          key: const ValueKey('nvc-save-draft-button'),
                          onPressed: _sending
                              ? null
                              : () => _saveDraft(announce: true),
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Сохранить черновик'),
                        ),
                        if (_step > 0) ...[
                          const SizedBox(height: AppSpacing.xs),
                          OutlinedButton.icon(
                            key: const ValueKey('nvc-prev-button'),
                            onPressed: _sending
                                ? null
                                : () => _goToStep(_step - 1),
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Назад'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_status != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _status!,
                    key: const ValueKey('nvc-status'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (received.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'От партнёра',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Эти сообщения можно только читать.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final item in received)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: _NvcReadOnlyCard(
                      key: ValueKey('nvc-partner-card-${item.id}'),
                      item: item,
                      authorLabel: controller.partnerLabel,
                    ),
                  ),
              ],
              if (sent.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Ваши отправленные',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Копия остаётся у вас. Партнёр увидит её после обмена '
                  'пакетом.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final item in sent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: _NvcReadOnlyCard(
                      key: ValueKey('nvc-sent-card-${item.id}'),
                      item: item,
                      authorLabel: 'Вы',
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NvcProgressHeader extends StatelessWidget {
  const _NvcProgressHeader({
    super.key,
    required this.step,
    required this.definition,
  });

  final int step;
  final _NvcStepDefinition definition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      label: 'Шаг ${step + 1} из 4: ${definition.title}',
      excludeSemantics: true,
      child: Row(
        children: [
          RepaintBoundary(
            child: CustomPaint(
              size: const Size.square(56),
              painter: _NvcProgressPainter(
                step: step,
                trackColor: colors.surfaceTinted,
                activeColor: colors.accentWarm,
                doneColor: colors.accentCalm,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Шаг ${step + 1} из 4',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  definition.title,
                  key: const ValueKey('nvc-step-name'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NvcProgressPainter extends CustomPainter {
  const _NvcProgressPainter({
    required this.step,
    required this.trackColor,
    required this.activeColor,
    required this.doneColor,
  });

  final int step;
  final Color trackColor;
  final Color activeColor;
  final Color doneColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final strokeWidth = size.width * 0.13;
    final radius = math.min(size.width, size.height) / 2 - strokeWidth;
    if (radius <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const gap = 0.24;
    final sweep = (2 * math.pi - gap * 4) / 4;
    for (var i = 0; i < 4; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = i < step
            ? doneColor
            : i == step
            ? activeColor
            : trackColor;
      final start = -math.pi / 2 + i * (sweep + gap);
      canvas.drawArc(rect, start, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _NvcProgressPainter oldDelegate) {
    return oldDelegate.step != step ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.doneColor != doneColor;
  }
}

class _NvcSoftHint extends StatelessWidget {
  const _NvcSoftHint({super.key, required this.result});

  final NvcSoftCheckResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurface,
    );
    final spans = <InlineSpan>[const TextSpan(text: 'Заметили слова-оценки: ')];
    for (var i = 0; i < result.words.length; i++) {
      if (i > 0) spans.add(const TextSpan(text: ', '));
      spans.add(
        TextSpan(
          text: '«${result.words[i]}»',
          style: TextStyle(
            backgroundColor: colors.checkinWarm,
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    spans.add(TextSpan(text: '. ${result.suggestion}'));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceTinted,
        borderRadius: AppRadii.buttonBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Мягкая подсказка',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text.rich(TextSpan(style: baseStyle, children: spans)),
        ],
      ),
    );
  }
}

class _NvcReadOnlyCard extends StatelessWidget {
  const _NvcReadOnlyCard({
    super.key,
    required this.item,
    required this.authorLabel,
  });

  final NvcDraftItem item;
  final String authorLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      label: 'Сообщение от $authorLabel, только для чтения',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    authorLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  Text(
                    'Только для чтения',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              _ReadOnlyRow(label: 'Наблюдение', value: item.observation),
              _ReadOnlyRow(label: 'Чувство', value: item.feeling),
              _ReadOnlyRow(label: 'Потребность', value: item.need),
              _ReadOnlyRow(label: 'Просьба', value: item.request),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? '—' : value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
