import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';

/// Ready-made needs: one tap to tell the partner what would help today.
const List<String> kTodayWantPresets = [
  'Обнимашки',
  'Поговорить по душам',
  'Тишина и покой',
  'Помощь по дому',
  'Прогулка вдвоём',
  'Внимание без телефона',
  'Маленький сюрприз',
  'Отдохнуть',
  'Похвала и поддержка',
  'Вкусная еда',
  'Посмеяться вместе',
  'Время для себя',
];

class TodayWantsCard extends StatelessWidget {
  const TodayWantsCard({super.key});

  Future<void> _toggle(BuildContext context, String item) async {
    final c = AppScope.read(context);
    final next = {...c.todayWants(mine: true)};
    if (!next.remove(item)) next.add(item);
    await c.saveTodayWants(next);
  }

  Future<void> _addOwn(BuildContext context) async {
    final c = AppScope.read(context);
    final r = await showAddItemDialog(
      context,
      title: 'Своя потребность',
      label: 'Чего вам хочется?',
      sharedDefault: true,
    );
    if (r == null || r.text.trim().isEmpty) return;
    await c.addCustomItem(CustomKinds.want, r.text, shared: true);
    final next = {...c.todayWants(mine: true), r.text.trim()};
    await c.saveTodayWants(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final mine = c.todayWants(mine: true);
    final partner = c.todayWants(mine: false);
    final options = <String>{
      ...kTodayWantPresets,
      for (final i in c.customItems(CustomKinds.want)) i.text,
      ...mine,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Чего я хочу сегодня',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Отметьте пальцем — партнёр увидит после синхронизации.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final o in options)
                  Motion.scale(
                    context: context,
                    value: mine.contains(o) ? 1.05 : 1.0,
                    child: FilterChip(
                      key: ValueKey('want-$o'),
                      label: Text(o),
                      selected: mine.contains(o),
                      onSelected: (_) {
                        unawaited(MotionHaptics.selectionClick());
                        _toggle(context, o);
                      },
                    ),
                  ),
                ActionChip(
                  key: const ValueKey('want-add'),
                  avatar: const Icon(Icons.add_rounded),
                  label: const Text('Своё'),
                  onPressed: () => _addOwn(context),
                ),
              ],
            ),
            if (partner.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.surfaceTinted,
                  borderRadius: AppRadii.cardBorder,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${c.partnerLabel} хочет сегодня:',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      partner.join(' · '),
                      key: const ValueKey('wants-partner'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
