import 'package:couple_app/core/theme/app_theme.dart';
import 'package:couple_app/shared/widgets/battery_gauge.dart';
import 'package:couple_app/shared/widgets/empty_state.dart';
import 'package:couple_app/shared/widgets/gradient_card.dart';
import 'package:couple_app/shared/widgets/growth_tree.dart';
import 'package:couple_app/shared/widgets/ring_timer.dart';
import 'package:couple_app/shared/widgets/swipe_deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(
  ThemeData theme,
  Widget child, {
  Size size = const Size(400, 600),
}) {
  return MaterialApp(
    theme: theme,
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('goldens light', () {
    final theme = AppTheme.light();

    testWidgets('gradient card', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 280));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const SizedBox(
            width: 360,
            child: GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Тёплое притяжение',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text('Маленький шаг к близости уже много значит.'),
                ],
              ),
            ),
          ),
          size: const Size(420, 260),
        ),
      );
      await expectLater(
        find.byType(GradientCard),
        matchesGoldenFile('light/gradient_card.png'),
      );
    });

    testWidgets('battery gauge', (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 360));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const BatteryGauge(value: 0.72, label: 'Батарейка дня'),
          size: const Size(280, 340),
        ),
      );
      await expectLater(
        find.byType(BatteryGauge),
        matchesGoldenFile('light/battery_gauge.png'),
      );
    });

    testWidgets('ring timer', (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 340));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          RingTimer.preset(preset: RingTimerPreset.hug, autoStart: false),
          size: const Size(280, 320),
        ),
      );
      await expectLater(
        find.byType(RingTimer),
        matchesGoldenFile('light/ring_timer.png'),
      );
    });

    testWidgets('growth tree', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 360));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const GrowthTreeView(stage: GrowthStage.tree),
          size: const Size(320, 340),
        ),
      );
      await expectLater(
        find.byType(GrowthTreeView),
        matchesGoldenFile('light/growth_tree.png'),
      );
    });

    testWidgets('empty state', (tester) async {
      await tester.binding.setSurfaceSize(const Size(380, 460));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          EmptyState(
            title: 'Пока тихо',
            message: 'Начните с маленького тёплого жеста.',
            actionLabel: 'Добавить благодарность',
            onAction: () {},
          ),
          size: const Size(380, 440),
        ),
      );
      await expectLater(
        find.byType(EmptyState),
        matchesGoldenFile('light/empty_state.png'),
      );
    });

    testWidgets('swipe deck', (tester) async {
      await tester.binding.setSurfaceSize(const Size(380, 380));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          SizedBox(
            width: 320,
            height: 280,
            child: SwipeDeck(
              items: const [
                SwipeDeckItem(
                  id: '1',
                  front: Text('Что помогло тебе почувствовать поддержку?'),
                  back: Text('Когда ты спросил(а), как прошёл мой день.'),
                ),
                SwipeDeckItem(
                  id: '2',
                  front: Text('Какой момент сегодня был тёплым?'),
                ),
                SwipeDeckItem(
                  id: '3',
                  front: Text('За что хочется сказать спасибо?'),
                ),
              ],
            ),
          ),
          size: const Size(380, 360),
        ),
      );
      await expectLater(
        find.byType(SwipeDeck),
        matchesGoldenFile('light/swipe_deck.png'),
      );
    });
  });

  group('goldens dark', () {
    final theme = AppTheme.dark();

    testWidgets('gradient card', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 280));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const SizedBox(
            width: 360,
            child: GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Тёплое притяжение',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text('Маленький шаг к близости уже много значит.'),
                ],
              ),
            ),
          ),
          size: const Size(420, 260),
        ),
      );
      await expectLater(
        find.byType(GradientCard),
        matchesGoldenFile('dark/gradient_card.png'),
      );
    });

    testWidgets('battery gauge', (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 360));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const BatteryGauge(value: 0.25, label: 'Батарейка дня'),
          size: const Size(280, 340),
        ),
      );
      await expectLater(
        find.byType(BatteryGauge),
        matchesGoldenFile('dark/battery_gauge.png'),
      );
    });

    testWidgets('growth tree', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 360));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          const GrowthTreeView(stage: GrowthStage.lanternTree),
          size: const Size(320, 340),
        ),
      );
      await expectLater(
        find.byType(GrowthTreeView),
        matchesGoldenFile('dark/growth_tree.png'),
      );
    });

    testWidgets('empty state', (tester) async {
      await tester.binding.setSurfaceSize(const Size(380, 460));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _wrap(
          theme,
          EmptyState(
            title: 'Пока тихо',
            message: 'Начните с маленького тёплого жеста.',
            actionLabel: 'Добавить благодарность',
            onAction: () {},
          ),
          size: const Size(380, 440),
        ),
      );
      await expectLater(
        find.byType(EmptyState),
        matchesGoldenFile('dark/empty_state.png'),
      );
    });
  });
}
