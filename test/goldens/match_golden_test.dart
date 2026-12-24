import 'package:couple_app/core/dates/date_ideas.dart';
import 'package:couple_app/features/date_ideas/date_ideas_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

const _idea = DateIdeaItem(
  id: 'idea-001',
  title: 'Ужин при свечах дома',
  description: 'Приготовьте вместе простое блюдо и выключите верхний свет.',
  category: 'home',
  costTier: 1,
  durationMin: 90,
  format: 'inPerson',
);

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('date match card ${mode.name} golden', (tester) async {
      final h = await createHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: MatchRevealCard(
              idea: _idea,
              planned: true,
              onSchedule: () {},
            ),
          ),
        ),
        size: const Size(390, 420),
        themeMode: mode,
      );
      await expectLater(
        find.byType(MatchRevealCard),
        matchesGoldenFile('${mode.name}/date_match_card.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
