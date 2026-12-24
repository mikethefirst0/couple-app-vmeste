import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/couple_methods.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';

/// Library of book methods with evidence labels and the weekly A.R.E. check.
class MethodsLibraryScreen extends StatelessWidget {
  const MethodsLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Методики из книг')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          const AreCheckCard(),
          for (final (i, book) in methodBooks.indexed)
            Motion.entrance(
              context,
              i + 1,
              ToolSection(
                title: book.title,
                accent: _bookAccent(context, i),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.author,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      book.note,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: book.url));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ссылка на источник скопирована'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.link_rounded),
                        label: const Text('Скопировать источник'),
                      ),
                    ),
                    for (final m in book.methods) _MethodTile(method: m),
                  ],
                ),
              ),
            ),
          Text(
            methodsDisclaimer,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Color _bookAccent(BuildContext context, int i) {
    final c = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return [c.accentWarm, scheme.primary, c.accentCalm, scheme.tertiary][i % 4];
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({required this.method});

  final CoupleMethod method;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExpansionTile(
      key: ValueKey('method-${method.id}'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(method.title),
      subtitle: Text(
        method.evidence.label,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      children: [
        Text(method.summary),
        const SizedBox(height: AppSpacing.xs),
        for (final (i, s) in method.steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text('${i + 1}. $s'),
          ),
        if (method.caution != null)
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: AppRadii.buttonBorder,
            ),
            child: Text(
              method.caution!,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
      ],
    );
  }
}

/// Weekly «Доступен? Отзывчив? Вовлечён?» check with a peak-end finish.
class AreCheckCard extends StatefulWidget {
  const AreCheckCard({super.key});

  @override
  State<AreCheckCard> createState() => _AreCheckCardState();
}

class _AreCheckCardState extends State<AreCheckCard> {
  final List<int> _values = [3, 3, 3];
  bool _done = false;

  static const _labels = [
    'Партнёр доступен мне',
    'Откликается на мои чувства',
    'Вовлечён, я ему важна',
  ];

  Future<void> _save() async {
    final c = AppScope.read(context);
    await c.saveAre(_values[0], _values[1], _values[2]);
    MotionHaptics.mediumImpact();
    if (mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final controller = AppScope.of(context);
    final weak = lowestAre(controller.areThisWeek());
    return ToolSection(
      title: 'Неделя: A.R.E.-проверка',
      accent: c.accentWarm,
      child: AnimatedSwitcher(
        duration: Motion.effectiveDuration(context, Motion.cardEffectDuration),
        child: _done
            ? Column(
                key: const ValueKey('are-done'),
                children: [
                  Motion.scale(
                    context: context,
                    value: 1,
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 56,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Спасибо, что проверили связь.',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  if (weak != null)
                    Text(
                      'Обсудите вместе: $weak. Начните с «Мне было бы '
                      'важно…».',
                      textAlign: TextAlign.center,
                    ),
                  TextButton(
                    onPressed: () => setState(() => _done = false),
                    child: const Text('Изменить ответы'),
                  ),
                ],
              )
            : Column(
                key: const ValueKey('are-form'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    Text('${_labels[i]}: ${_values[i]} из 5'),
                    Slider(
                      key: ValueKey('are-$i'),
                      value: _values[i].toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: '${_values[i]}',
                      onChanged: (v) => setState(() => _values[i] = v.round()),
                    ),
                  ],
                  FilledButton(
                    key: const ValueKey('are-save'),
                    onPressed: _save,
                    child: const Text('Сохранить'),
                  ),
                ],
              ),
      ),
    );
  }
}
