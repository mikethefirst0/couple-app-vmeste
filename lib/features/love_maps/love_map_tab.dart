import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../tools/tools_screens.dart';
import 'love_maps_screen.dart';

/// «Карта» tab: Gottman questions plus the «Карта любви» about the partner
/// (delivery addresses, flowers, food, books, music).
class LoveMapTab extends StatefulWidget {
  const LoveMapTab({super.key});

  @override
  State<LoveMapTab> createState() => _LoveMapTabState();
}

class _LoveMapTabState extends State<LoveMapTab> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const _LoveMapIntro(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                key: const ValueKey('love-map-sections'),
                segments: const [
                  ButtonSegment(
                    value: 0,
                    icon: Icon(Icons.quiz_outlined),
                    label: Text('Узнаём друг друга'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: Icon(Icons.card_giftcard_rounded),
                    label: Text('Что радует'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (s) => setState(() => _section = s.first),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              0,
            ),
            child: Text(
              _section == 0
                  ? 'Вопросы-игра: отвечайте по очереди и открывайте новое о партнёре.'
                  : 'Шпаргалка о партнёре: адреса, цветы, еда, подарки — под рукой, когда нужно порадовать.',
              key: const ValueKey('love-map-section-hint'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.of(context).onSurfaceVariant),
            ),
          ),
          Expanded(
            child: _section == 0
                ? const LoveMapsScreen()
                : const PartnerProfileScreen(embedded: true),
          ),
        ],
      ),
    );
  }
}

class _LoveMapIntro extends StatelessWidget {
  const _LoveMapIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Card(
        key: const ValueKey('love-map-intro'),
        color: colors.surfaceTinted,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.map_rounded, color: colors.onSurface),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Карта любви — как хорошо вы знаете друг друга',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Мечты, страхи, вкусы и мелочи партнёра. По Готтману, '
                      'чем подробнее эта карта, тем легче пара переживает '
                      'стресс и ссоры.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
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
