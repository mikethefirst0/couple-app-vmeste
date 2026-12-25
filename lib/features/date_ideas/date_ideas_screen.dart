import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/app_scope.dart';
import '../../app/view_models.dart';
import '../../core/dates/date_ideas.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/tool_tile.dart';
import '../../shared/widgets/swipe_deck.dart';

/// Date generator with private swipes and HMAC matching
/// (BLUEPRINT_WAVE2 section 6).
class DateIdeasScreen extends StatefulWidget {
  const DateIdeasScreen({super.key, this.ideas});

  /// Injected catalog for tests; defaults to [dateIdeasAsset].
  final List<DateIdeaItem>? ideas;

  @override
  State<DateIdeasScreen> createState() => _DateIdeasScreenState();
}

class _DateIdeasScreenState extends State<DateIdeasScreen> {
  final SwipeDeckController _deckController = SwipeDeckController();
  Future<List<DateIdeaItem>>? _catalog;
  DateIdeaFilter _filter = const DateIdeaFilter();
  List<DateIdeaItem>? _deck;
  int _deckGeneration = 0;
  bool _showMatches = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog ??= widget.ideas != null
        ? Future.value(widget.ideas)
        : DefaultAssetBundle.of(context)
              .loadString(dateIdeasAsset)
              .then(DateIdeaItem.parseList);
  }

  /// Snapshot of unswiped ideas; the deck keeps its own index, so the list
  /// is rebuilt only when filters change or skips are reset.
  List<DateIdeaItem> _deckFor(List<DateIdeaItem> catalog) {
    final existing = _deck;
    if (existing != null) return existing;
    final verdicts = AppScope.read(context).dateSwipeVerdicts;
    final next = catalog
        .where((idea) => _filter.matches(idea))
        .where((idea) => !verdicts.containsKey(idea.id))
        .toList(growable: false);
    _deck = next;
    return next;
  }

  void _setFilter(DateIdeaFilter filter) {
    unawaited(MotionHaptics.selectionClick());
    setState(() {
      _filter = filter;
      _deck = null;
      _deckGeneration++;
    });
  }

  Future<void> _onSwiped(SwipeDeckItem item, SwipeDirection direction) async {
    await AppScope.read(context)
        .recordDateSwipe(item.id, liked: direction == SwipeDirection.right);
  }

  Future<void> _resetSkips() async {
    await AppScope.read(context).resetDateSkips();
    if (!mounted) return;
    setState(() {
      _deck = null;
      _deckGeneration++;
    });
  }

  Future<void> _schedule(DateIdeaItem idea) async {
    final controller = AppScope.read(context);
    final nowLocal = controller.now.toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: nowLocal.add(const Duration(days: 1)),
      firstDate: DateTime(nowLocal.year, nowLocal.month, nowLocal.day),
      lastDate: DateTime(nowLocal.year + 2, 12, 31),
      helpText: 'Когда устроим свидание?',
    );
    if (picked == null || !mounted) return;
    await controller.scheduleDateIdea(ideaTitle: idea.title, localDate: picked);
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Добавлено в «Важные даты»'),
          duration: Motion.snackDuration,
        ),
      );
  }

  void _close() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final matches = controller.dateMatches;
    return Scaffold(
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? IconButton(
                key: const ValueKey('date-ideas-back'),
                tooltip: 'Назад',
                onPressed: _close,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: const Text('Идеи свиданий', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<DateIdeaItem>>(
          future: _catalog,
          builder: (context, snapshot) {
            final catalog = snapshot.data;
            if (snapshot.hasError) {
              return const Center(child: Text('Не удалось загрузить идеи.'));
            }
            if (catalog == null) {
              return const Center(child: Text('Загрузка…'));
            }
            return ListView(
              key: const ValueKey('date-ideas-scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              children: [
                const ToolValueBanner(
                  'Свайпайте — совпадения покажут свидание, которого хотят оба.',
                ),
                SegmentedButton<bool>(
                  key: const ValueKey('date-ideas-mode'),
                  segments: [
                    const ButtonSegment(
                      value: false,
                      icon: Icon(Icons.style_outlined),
                      label: Text('Колода'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.favorite_outline_rounded),
                      label: Text('Совпадения (${matches.length})'),
                    ),
                  ],
                  selected: {_showMatches},
                  onSelectionChanged: (value) =>
                      setState(() => _showMatches = value.first),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_showMatches)
                  _MatchesList(
                    matches: matches,
                    catalog: catalog,
                    controller: controller,
                    onSchedule: _schedule,
                  )
                else ...[
                  _Filters(filter: _filter, onChanged: _setFilter),
                  const SizedBox(height: AppSpacing.md),
                  _buildDeck(context, _deckFor(catalog)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDeck(BuildContext context, List<DateIdeaItem> deck) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    Widget empty(BuildContext context) => Padding(
      key: const ValueKey('date-deck-empty'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            'Идеи по этим фильтрам закончились',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Лайки сохранены. Совпадения появятся после обмена пакетом с '
            'партнёром — ваши отказы он не увидит.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            key: const ValueKey('date-reset-skips'),
            onPressed: _resetSkips,
            child: const Text('Пересмотреть пропущенные'),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height:
              300 *
              (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.2),
          child: SwipeDeck(
            key: ValueKey('date-deck-$_deckGeneration'),
            controller: _deckController,
            items: [
              for (final idea in deck)
                SwipeDeckItem(
                  id: idea.id,
                  semanticLabel:
                      '${idea.title}. ${idea.description}. '
                      '${idea.categoryLabel}, ${idea.costLabel}, '
                      '${idea.durationLabel}. Вправо — нравится, '
                      'влево — пропустить',
                  front: _IdeaCardFace(idea: idea),
                ),
            ],
            onSwipedDirection: _onSwiped,
            emptyBuilder: empty,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('date-skip'),
                onPressed: () => _deckController.swipe(SwipeDirection.left),
                icon: const Icon(Icons.close_rounded),
                label: const Text('Пропустить'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('date-like'),
                onPressed: () => _deckController.swipe(SwipeDirection.right),
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('Нравится'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Свайпы видите только вы. Партнёр узнает лишь о взаимных лайках.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _IdeaCardFace extends StatelessWidget {
  const _IdeaCardFace({required this.idea});

  final DateIdeaItem idea;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            idea.categoryLabel.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            idea.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            idea.description,
            style: theme.textTheme.bodyLarge?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              _Tag(icon: Icons.payments_outlined, text: idea.costLabel),
              _Tag(icon: Icons.schedule_rounded, text: idea.durationLabel),
              _Tag(
                icon: idea.isRemoteFriendly
                    ? Icons.videocam_outlined
                    : Icons.people_outline_rounded,
                text: switch (idea.format) {
                  'remote' => 'На расстоянии',
                  'both' => 'Очно или на расстоянии',
                  _ => 'Очно',
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceTinted,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.onSurface),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.filter, required this.onChanged});

  final DateIdeaFilter filter;
  final ValueChanged<DateIdeaFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xxs,
      ),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );

    return Column(
      key: const ValueKey('date-filters'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Формат'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final format in DateFormatFilter.values)
              ChoiceChip(
                key: ValueKey('date-filter-format-${format.name}'),
                label: Text(format.label),
                selected: filter.format == format,
                onSelected: (_) => onChanged(filter.copyWith(format: format)),
              ),
          ],
        ),
        label('Бюджет'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (var tier = 0; tier < costTierLabels.length; tier++)
              ChoiceChip(
                key: ValueKey('date-filter-cost-$tier'),
                label: Text(
                  tier == costTierLabels.length - 1
                      ? 'Любой'
                      : 'До «${costTierLabels[tier].toLowerCase()}»',
                ),
                selected: filter.maxCostTier == tier,
                onSelected: (_) =>
                    onChanged(filter.copyWith(maxCostTier: tier)),
              ),
          ],
        ),
        label('Длительность'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final option in const <int?>[60, 180, null])
              ChoiceChip(
                key: ValueKey('date-filter-duration-${option ?? 'any'}'),
                label: Text(switch (option) {
                  60 => 'До часа',
                  180 => 'До 3 часов',
                  _ => 'Любая',
                }),
                selected: filter.maxDurationMin == option,
                onSelected: (_) =>
                    onChanged(filter.copyWith(maxDurationMin: () => option)),
              ),
          ],
        ),
        label('Категория'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            ChoiceChip(
              key: const ValueKey('date-filter-category-any'),
              label: const Text('Все'),
              selected: filter.category == null,
              onSelected: (_) =>
                  onChanged(filter.copyWith(category: () => null)),
            ),
            for (final entry in dateCategoryLabels.entries)
              ChoiceChip(
                key: ValueKey('date-filter-category-${entry.key}'),
                label: Text(entry.value),
                selected: filter.category == entry.key,
                onSelected: (_) =>
                    onChanged(filter.copyWith(category: () => entry.key)),
              ),
          ],
        ),
      ],
    );
  }
}

class _MatchesList extends StatelessWidget {
  const _MatchesList({
    required this.matches,
    required this.catalog,
    required this.controller,
    required this.onSchedule,
  });

  final List<DateMatchItem> matches;
  final List<DateIdeaItem> catalog;
  final AppController controller;
  final ValueChanged<DateIdeaItem> onSchedule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final byId = {for (final idea in catalog) idea.id: idea};
    final visible = [
      for (final match in matches)
        if (byId[match.ideaId] != null) (match, byId[match.ideaId]!),
    ];
    if (visible.isEmpty) {
      return Padding(
        key: const ValueKey('date-matches-empty'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          'Пока совпадений нет. Отмечайте идеи, которые нравятся, и '
          'обменяйтесь пакетом на вкладке «Пара».',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (match, idea) in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: MatchRevealCard(
              key: ValueKey('date-match-${match.ideaId}'),
              idea: idea,
              planned: controller.isDateIdeaPlanned(idea.title),
              onSchedule: () => onSchedule(idea),
            ),
          ),
      ],
    );
  }
}

/// Match card: two halves converge with the Spatial slow spring and reveal a
/// warm `matchGlow` light. No confetti, no sounds. Reduce motion renders the
/// final state with a static «Совпало» badge.
class MatchRevealCard extends StatefulWidget {
  const MatchRevealCard({
    super.key,
    required this.idea,
    required this.planned,
    required this.onSchedule,
  });

  final DateIdeaItem idea;
  final bool planned;
  final VoidCallback onSchedule;

  @override
  State<MatchRevealCard> createState() => _MatchRevealCardState();
}

class _MatchRevealCardState extends State<MatchRevealCard> {
  bool _joined = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _joined = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final reduced = Motion.isReduced(context);

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                key: const ValueKey('match-badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  'Совпало',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (widget.planned) ...[
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    'Уже запланировано',
                    key: const ValueKey('match-planned'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.idea.title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.idea.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              key: ValueKey('match-schedule-${widget.idea.id}'),
              onPressed: widget.onSchedule,
              icon: const Icon(Icons.event_available_rounded),
              label: const Text('Запланировать'),
            ),
          ),
        ],
      ),
    );

    Widget card(double t) {
      // t: 0 = halves apart, 1 = joined.
      final glow = t.clamp(0.0, 1.0);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.matchGlow,
          borderRadius: BorderRadius.circular(AppRadii.card),
          boxShadow: [
            BoxShadow(
              color: colors.matchGlow.withValues(alpha: 0.55 * glow),
              blurRadius: 24 * glow,
              spreadRadius: 2 * glow,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: content,
        ),
      );
    }

    Widget halves(double t) {
      if (t >= 0.999) return card(1);
      return LayoutBuilder(
        builder: (context, constraints) {
          final shift = constraints.maxWidth * 0.18 * (1 - t);
          final base = card(t);
          return Stack(
            children: [
              Opacity(opacity: 0, child: base),
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(-shift, 0),
                  child: ClipRect(
                    clipper: const _HalfClipper(left: true),
                    child: base,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Transform.translate(
                      offset: Offset(shift, 0),
                      child: ClipRect(
                        clipper: const _HalfClipper(left: false),
                        child: base,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    if (reduced) return card(1);
    return Motion.spring(
      context: context,
      value: _joined ? 1 : 0,
      motion: Motion.spatialSlow,
      builder: (context, value) => halves(value),
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  const _HalfClipper({required this.left});

  final bool left;

  @override
  Rect getClip(Size size) => left
      ? Rect.fromLTWH(0, 0, size.width / 2, size.height)
      : Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height);

  @override
  bool shouldReclip(covariant _HalfClipper oldClipper) =>
      oldClipper.left != left;
}
