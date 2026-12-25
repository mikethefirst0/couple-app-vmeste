import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../app/view_models.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/tool_tile.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/empty_state.dart';

/// Gratitude journal with All / Mine / Partner filters and warm reactions.
class GratitudeJournalScreen extends StatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  State<GratitudeJournalScreen> createState() => _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState extends State<GratitudeJournalScreen> {
  GratitudeFilter _filter = GratitudeFilter.all;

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

  Future<void> _toggleReaction(GratitudeItem item) async {
    final hasReaction = item.reaction != null && item.reaction!.isNotEmpty;
    try {
      await AppScope.of(context)
          .setGratitudeReaction(item.id, hasReaction ? null : 'heart');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Не удалось обновить отклик');
    }
  }

  Future<void> _delete(GratitudeItem item) async {
    try {
      await AppScope.of(context).deleteGratitude(item.id);
      if (!mounted) return;
      _showMessage('Запись удалена');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Не удалось удалить запись');
    }
  }

  String _emptyTitle(GratitudeFilter filter) {
    switch (filter) {
      case GratitudeFilter.all:
        return 'Пока нет благодарностей';
      case GratitudeFilter.mine:
        return 'Вы ещё не писали благодарностей';
      case GratitudeFilter.partner:
        return 'У партнёра пока нет открытых записей';
    }
  }

  String _emptyMessage(GratitudeFilter filter) {
    switch (filter) {
      case GratitudeFilter.all:
        return 'Тёплые слова можно добавить на главном экране «Сегодня».';
      case GratitudeFilter.mine:
        return 'Начните с одного маленького слова — оно уже много значит.';
      case GratitudeFilter.partner:
        return 'Приватные записи партнёра остаются только у него.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final items = controller.gratitudesFor(_filter);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Дневник благодарностей',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const ValueKey('gratitude-journal-list'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            const ToolValueBanner(
              'Благодарность каждый день укрепляет тепло в паре.',
            ),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _FilterChip(
                  key: const ValueKey('gratitude-filter-all'),
                  label: 'Все',
                  selected: _filter == GratitudeFilter.all,
                  onSelected: () =>
                      setState(() => _filter = GratitudeFilter.all),
                ),
                _FilterChip(
                  key: const ValueKey('gratitude-filter-mine'),
                  label: 'Мои',
                  selected: _filter == GratitudeFilter.mine,
                  onSelected: () =>
                      setState(() => _filter = GratitudeFilter.mine),
                ),
                _FilterChip(
                  key: const ValueKey('gratitude-filter-partner'),
                  label: 'Партнёра',
                  selected: _filter == GratitudeFilter.partner,
                  onSelected: () =>
                      setState(() => _filter = GratitudeFilter.partner),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (items.isEmpty)
              Card(
                child: EmptyState(
                  key: const ValueKey('gratitude-empty-state'),
                  title: _emptyTitle(_filter),
                  message: _emptyMessage(_filter),
                  actionLabel: 'К главной',
                  onAction: _goHome,
                ),
              )
            else
              for (var index = 0; index < items.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Motion.entrance(
                    context,
                    index,
                    _GratitudeCard(
                      key: ValueKey('gratitude-${items[index].id}'),
                      item: items[index],
                      authorLabel: controller.isMine(items[index].authorId)
                          ? 'Вы'
                          : controller.partnerLabel,
                      canDelete: controller.isMine(items[index].authorId),
                      accent: theme.colorScheme.primary,
                      colors: colors,
                      onToggleReaction: () => _toggleReaction(items[index]),
                      onDelete: () => _delete(items[index]),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Фильтр: $label',
      child: Material(
        color: selected ? colors.accentWarm : colors.surfaceTinted,
        borderRadius: AppRadii.pillBorder,
        child: InkWell(
          borderRadius: AppRadii.pillBorder,
          onTap: onSelected,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? colors.onAccentWarm : colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GratitudeCard extends StatelessWidget {
  const _GratitudeCard({
    super.key,
    required this.item,
    required this.authorLabel,
    required this.canDelete,
    required this.accent,
    required this.colors,
    required this.onToggleReaction,
    required this.onDelete,
  });

  final GratitudeItem item;
  final String authorLabel;
  final bool canDelete;
  final Color accent;
  final AppColors colors;
  final VoidCallback onToggleReaction;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasReaction = item.reaction != null && item.reaction!.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurface,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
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
                Text(
                  '· ${formatLocalDateTime(item.createdAtUtc.toLocal())}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (item.isPrivate)
                  Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 15,
                        color: colors.onSurfaceVariant,
                      ),
                      Text(
                        'Только для меня',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasReaction) ...[
                  Icon(Icons.favorite_rounded, size: 18, color: accent),
                  const SizedBox(width: 2),
                  Text(
                    'Тёплый отклик',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                TextButton.icon(
                  key: ValueKey('gratitude-reaction-${item.id}'),
                  onPressed: onToggleReaction,
                  icon: Icon(
                    hasReaction
                        ? Icons.heart_broken_outlined
                        : Icons.favorite_border_rounded,
                    size: 18,
                  ),
                  label: Text(hasReaction ? 'Убрать отклик' : 'Откликнуться'),
                ),
                if (canDelete)
                  TextButton.icon(
                    key: ValueKey('gratitude-delete-${item.id}'),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Удалить'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
