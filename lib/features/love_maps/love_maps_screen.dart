import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/swipe_deck.dart';
import 'love_map_questions.dart';

/// "Карта любви": a swipe deck of questions with answer comparison behind a
/// 3D flip. The partner's answer is only exposed once the user has answered.
class LoveMapsScreen extends StatefulWidget {
  const LoveMapsScreen({super.key});

  @override
  State<LoveMapsScreen> createState() => _LoveMapsScreenState();
}

class _LoveMapsScreenState extends State<LoveMapsScreen> {
  int _round = 0;

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  Future<void> _openAnswer(LoveMapQuestion question, String? initial) async {
    final controller = AppScope.of(context);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _AnswerSheet(
        question: question,
        initialAnswer: initial ?? '',
        onSave: (answer) => controller.saveLoveMapAnswer(question.id, answer),
      ),
    );
    if (!mounted || saved != true) return;
    _showMessage('Ответ сохранён');
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final deckHeight = (360 + (textScale - 1).clamp(0.0, 1.3) * 195).clamp(
      340.0,
      screenHeight * 0.64,
    );

    final items = <SwipeDeckItem>[];
    for (var index = 0; index < loveMapQuestions.length; index++) {
      final question = loveMapQuestions[index];
      final own = controller.latestLoveMapAnswer(question.id, mine: true);
      final partner = own == null
          ? null
          : controller.latestLoveMapAnswer(question.id, mine: false);

      items.add(
        SwipeDeckItem(
          id: question.id,
          semanticLabel:
              'Вопрос ${index + 1} из ${loveMapQuestions.length}: '
              '${question.text}',
          front: _QuestionFace(
            index: index,
            total: loveMapQuestions.length,
            question: question,
            ownAnswer: own?.answer,
            hasPartnerAnswer: partner != null,
            colors: colors,
            onAnswer: () => _openAnswer(question, own?.answer),
          ),
          back: own == null
              ? null
              : _ComparisonFace(
                  question: question,
                  ownAnswer: own.answer,
                  partnerAnswer: partner?.answer,
                  partnerLabel: controller.partnerLabel,
                  colors: colors,
                  onAnswer: () => _openAnswer(question, own.answer),
                ),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const ValueKey('love-maps-list'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Motion.entrance(
            context,
            0,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Карта любви',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Отвечайте на вопросы по одному. Свайп убирает карточку, '
                  'нажатие переворачивает её и показывает ответы пары.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Motion.entrance(
            context,
            1,
            SizedBox(
              height: deckHeight,
              child: SwipeDeck(
                key: ValueKey('love-deck-$_round'),
                items: items,
                emptyBuilder: (context) => Card(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      key: const ValueKey('love-maps-finished'),
                      title: 'Колода пройдена',
                      message:
                          'Вы прошли все вопросы этой колоды. Можно вернуться '
                          'к ним в любой момент — ответы сохраняются.',
                      actionLabel: 'Пройти заново',
                      onAction: () => setState(() => _round++),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionFace extends StatelessWidget {
  const _QuestionFace({
    required this.index,
    required this.total,
    required this.question,
    required this.ownAnswer,
    required this.hasPartnerAnswer,
    required this.colors,
    required this.onAnswer,
  });

  final int index;
  final int total;
  final LoveMapQuestion question;
  final String? ownAnswer;
  final bool hasPartnerAnswer;
  final AppColors colors;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final own = ownAnswer?.trim();
    final hasOwn = own != null && own.isNotEmpty;
    return SingleChildScrollView(
      key: ValueKey('love-question-${question.id}'),
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.explore_rounded, size: 18, color: colors.accentWarm),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Вопрос ${index + 1} из $total',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            question.text,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            question.hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (hasOwn) ...[
            Text(
              'Ваш ответ',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              own,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              hasPartnerAnswer
                  ? 'Нажмите на карточку, чтобы сравнить ответы.'
                  : 'Ответ партнёра появится здесь, когда он или она ответит.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ] else
            Text(
              'Сначала ответьте сами — после этого откроется сравнение с '
              'ответом партнёра.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: ValueKey('love-answer-${question.id}'),
            onPressed: onAnswer,
            icon: Icon(hasOwn ? Icons.edit_rounded : Icons.favorite_rounded),
            label: Text(hasOwn ? 'Изменить ответ' : 'Ответить'),
          ),
        ],
      ),
    );
  }
}

class _ComparisonFace extends StatelessWidget {
  const _ComparisonFace({
    required this.question,
    required this.ownAnswer,
    required this.partnerAnswer,
    required this.partnerLabel,
    required this.colors,
    required this.onAnswer,
  });

  final LoveMapQuestion question;
  final String ownAnswer;
  final String? partnerAnswer;
  final String partnerLabel;
  final AppColors colors;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final partner = partnerAnswer?.trim();
    final hasPartner = partner != null && partner.isNotEmpty;
    return SingleChildScrollView(
      key: ValueKey('love-comparison-${question.id}'),
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            question.text,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _AnswerBlock(
            label: 'Вы',
            text: ownAnswer,
            accent: colors.accentWarm,
            colors: colors,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (hasPartner)
            _AnswerBlock(
              label: partnerLabel,
              text: partner,
              accent: colors.accentCalm,
              colors: colors,
            )
          else
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceTinted,
                borderRadius: AppRadii.buttonBorder,
              ),
              child: Text(
                '$partnerLabel ещё не ответил(а) на этот вопрос. '
                'Ваш ответ сохранён.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: ValueKey('love-edit-${question.id}'),
            onPressed: onAnswer,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Изменить мой ответ'),
          ),
        ],
      ),
    );
  }
}

class _AnswerBlock extends StatelessWidget {
  const _AnswerBlock({
    required this.label,
    required this.text,
    required this.accent,
    required this.colors,
  });

  final String label;
  final String text;
  final Color accent;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurface,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerSheet extends StatefulWidget {
  const _AnswerSheet({
    required this.question,
    required this.initialAnswer,
    required this.onSave,
  });

  final LoveMapQuestion question;
  final String initialAnswer;
  final Future<void> Function(String answer) onSave;

  @override
  State<_AnswerSheet> createState() => _AnswerSheetState();
}

class _AnswerSheetState extends State<_AnswerSheet> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAnswer);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final answer = _controller.text.trim();
    if (answer.isEmpty) {
      setState(() => _error = 'Напишите несколько слов.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(answer);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ArgumentError
            ? '${error.message}'
            : 'Не удалось сохранить ответ. Попробуйте ещё раз.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ваш ответ',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                widget.question.text,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey('love-map-answer-field'),
                controller: _controller,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                maxLength: 300,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'Ответ',
                  hintText: widget.question.hint,
                  errorText: _error,
                  filled: true,
                  fillColor: colors.surfaceBase,
                  border: OutlineInputBorder(borderRadius: AppRadii.cardBorder),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                key: const ValueKey('love-map-answer-save'),
                onPressed: _saving ? null : _save,
                child: const Text('Сохранить ответ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
