import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_tokens.dart';
import 'growth_tree.dart';

/// "Дерево тепла": shared progress of warm steps, shown on the Pair tab.
class WarmthTreeCard extends StatelessWidget {
  const WarmthTreeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Card(
      key: const ValueKey('home-warmth-card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Дерево тепла',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Оно растёт от тёплых моментов и никогда не увядает за пропуски.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: GrowthTreeView(
                stage: controller.growthStage,
                size: const Size(210, 210),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Тёплых шагов: ${controller.warmthPoints}',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (controller.nextWarmthGoal != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'До следующей стадии осталось '
                '${controller.nextWarmthGoal! - controller.warmthPoints}.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
