import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/couple_methods.dart';
import '../../core/tools/repair_phrases.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';

Text _muted(BuildContext context, String text, {TextAlign? align}) => Text(
  text,
  textAlign: align,
  style: Theme.of(context).textTheme.bodyMedium
      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
);

const Map<String, String> _repairCategory = {
  'eft-cycle': 'stop',
  'eft-hold-me': 'feel',
  'rob-acknowledge': 'sorry',
  'rob-right-or-loved': 'yes',
  'mv-pause': 'calm',
  'mv-listen-or-fix': 'appreciate',
  'passion-check': 'appreciate',
};

/// One-button tool: benefit on top, one big action, then guided steps.
class CoupleToolScreen extends StatefulWidget {
  const CoupleToolScreen({super.key, required this.toolId});

  final String toolId;

  @override
  State<CoupleToolScreen> createState() => _CoupleToolScreenState();
}

class _CoupleToolScreenState extends State<CoupleToolScreen> {
  int? _step; // null = intro, steps.length = finished

  @override
  Widget build(BuildContext context) {
    final tool = coupleToolById(widget.toolId)!;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final step = _step;
    Widget body;
    if (tool.id == 'eft-are' && step != null) {
      body = const AreCheckCard(key: ValueKey('tool-are'));
    } else if (step == null) {
      body = Column(
        key: const ValueKey('tool-intro'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppShadows.md(scheme.shadow),
              ),
              child: Icon(
                tool.icon,
                size: 52,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            tool.benefit,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          _muted(
            context,
            '${tool.steps.length} шага · ${tool.evidence.label}',
            align: TextAlign.center,
          ),
          if (tool.caution != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: AppRadii.buttonBorder,
              ),
              child: Text(
                tool.caution!,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 64,
            child: FilledButton.icon(
              key: const ValueKey('tool-action'),
              onPressed: () => setState(() => _step = 0),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(tool.action, style: const TextStyle(fontSize: 18)),
            ),
          ),
        ],
      );
    } else if (step < tool.steps.length) {
      body = Column(
        key: ValueKey('tool-step-$step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            value: (step + 1) / tool.steps.length,
            borderRadius: AppRadii.pillBorder,
          ),
          const SizedBox(height: AppSpacing.md),
          _muted(context, 'Шаг ${step + 1} из ${tool.steps.length}'),
          const SizedBox(height: AppSpacing.sm),
          Text(
            tool.steps[step],
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 64,
            child: FilledButton(
              key: const ValueKey('tool-next'),
              onPressed: () {
                MotionHaptics.selectionClick();
                setState(() => _step = step + 1);
              },
              child: Text(
                step == tool.steps.length - 1 ? 'Готово' : 'Сделано, дальше',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          if (step > 0)
            TextButton(
              onPressed: () => setState(() => _step = step - 1),
              child: const Text('Назад'),
            ),
        ],
      );
    } else {
      body = Column(
        key: const ValueKey('tool-done'),
        children: [
          Motion.scale(
            context: context,
            value: 1,
            child: Icon(
              Icons.celebration_rounded,
              size: 72,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Вы сделали шаг навстречу друг другу.',
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: () => setState(() => _step = null),
            child: const Text('Пройти ещё раз'),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(tool.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_repairCategory[tool.id] != null)
            AffirmationCard(
              phrase: repairPhraseFor(
                AppScope.of(context).now.day + tool.id.length,
                categoryId: _repairCategory[tool.id],
              ),
            ),
          AnimatedSwitcher(
            duration: Motion.effectiveDuration(
              context,
              Motion.cardEffectDuration,
            ),
            child: body,
          ),
          const SizedBox(height: AppSpacing.xl),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Откуда методика'),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(tool.source.title),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Align(
                alignment: Alignment.centerLeft,
                child: _muted(context, tool.source.note),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: tool.source.url));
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
              _muted(context, methodsDisclaimer),
            ],
          ),
        ],
      ),
    );
  }
}

/// 18+ gate in front of intimacy practices; confirmation is stored privately.
class AdultToolsScreen extends StatelessWidget {
  const AdultToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final confirmed = controller.adultConfirmed;
    return Scaffold(
      appBar: AppBar(title: const Text('Близость 18+')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: confirmed
            ? [
                for (final t in coupleTools.where((t) => t.adult)) ...[
                  ToolTile(
                    key: ValueKey('tool-${t.id}'),
                    icon: t.icon,
                    title: t.title,
                    subtitle: t.benefit,
                    accent: scheme.tertiary,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CoupleToolScreen(toolId: t.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _muted(
                  context,
                  'Это практики близости для взрослых пар — только по взаимному согласию.',
                ),
              ]
            : [
                Icon(
                  Icons.eighteen_up_rating_rounded,
                  size: 72,
                  color: scheme.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Раздел для взрослых',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                _muted(
                  context,
                  'Здесь телесные практики близости из книги Робинсона. Подтвердите, что вам есть 18 лет.',
                  align: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    key: const ValueKey('adult-confirm'),
                    onPressed: () => controller.confirmAdult(),
                    child: const Text('Мне есть 18 лет'),
                  ),
                ),
              ],
      ),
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
      title: 'Неделя: проверка связи',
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
                      'Обсудите вместе: $weak. Начните с «Мне было бы важно…».',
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
