import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/thoughts/thought_of_day.dart';
import '../../core/theme/app_tokens.dart';

/// "Мысль дня" card on Home: static asset, deterministic per pair and date.
class ThoughtOfDayCard extends StatefulWidget {
  const ThoughtOfDayCard({
    super.key,
    required this.localDate,
    required this.seed,
  });

  final DateTime localDate;
  final int seed;

  @override
  State<ThoughtOfDayCard> createState() => _ThoughtOfDayCardState();
}

class _ThoughtOfDayCardState extends State<ThoughtOfDayCard> {
  Future<List<Thought>>? _thoughts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _thoughts ??= DefaultAssetBundle.of(context)
        .loadString(thoughtsAsset)
        .then(Thought.parseList);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Thought>>(
      future: _thoughts,
      builder: (context, snapshot) {
        final thoughts = snapshot.data;
        final Widget child;
        if (thoughts == null || thoughts.isEmpty) {
          child = const SizedBox.shrink(key: ValueKey('thought-empty'));
        } else {
          child = _ThoughtBody(
            key: const ValueKey('thought-loaded'),
            thought: thoughtFor(thoughts, widget.localDate, widget.seed),
          );
        }
        return AnimatedSwitcher(
          duration: Motion.effectiveDuration(
            context,
            Motion.cardEffectDuration,
          ),
          switchInCurve: Motion.effectsEmphasizedDecelerate,
          child: child,
        );
      },
    );
  }
}

class _ThoughtBody extends StatelessWidget {
  const _ThoughtBody({super.key, required this.thought});

  final Thought thought;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Card(
      key: const ValueKey('home-thought-card'),
      color: colors.surfaceElevated,
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.surfaceElevated, colors.surfaceTinted],
          ),
        ),
        child: Semantics(
          container: true,
          label: 'Мысль дня: ${thought.text} — ${thought.source}',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.format_quote_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Мысль дня',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  thought.text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  thought.source,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '© Российское Библейское общество',
                  key: const ValueKey('thought-copyright'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
