import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/theme/app_theme.dart';
import 'package:couple_app/shared/widgets/battery_gauge.dart';
import 'package:couple_app/shared/widgets/empty_state.dart';
import 'package:couple_app/shared/widgets/gradient_card.dart';
import 'package:couple_app/shared/widgets/growth_tree.dart';
import 'package:couple_app/shared/widgets/ring_timer.dart';
import 'package:couple_app/shared/widgets/swipe_deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({
  required Widget child,
  bool reduceMotion = false,
  double textScale = 1.0,
  Size size = const Size(390, 844),
}) {
  final theme = AppTheme.light();
  return MaterialApp(
    theme: theme,
    debugShowCheckedModeBanner: false,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('design system widgets accessibility', () {
    testWidgets('gradient card meets contrast and tap target guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          child: GradientCard(
            semanticLabel: 'Открыть карточку',
            onTap: () {},
            child: const Column(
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
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('battery gauge has semantics and tap target', (tester) async {
      final semantics = tester.ensureSemantics();
      double value = 0.4;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _app(
            child: BatteryGauge(
              value: value,
              onChanged: (v) => setState(() => value = v),
              label: 'Батарейка дня',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Батарейка дня'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('ring timer has semantics and tap target', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          child: RingTimer.preset(
            preset: RingTimerPreset.hug,
            autoStart: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp(r'Таймер:')), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('swipe deck exposes card semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          child: SizedBox(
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
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp(r'Карточка 1 из 2')), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('growth tree and empty state have semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GrowthTreeView(stage: GrowthStage.tree),
              const SizedBox(height: 16),
              EmptyState(
                title: 'Пока тихо',
                message: 'Начните с маленького тёплого жеста.',
                actionLabel: 'Добавить благодарность',
                onAction: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Дерево тепла'), findsOneWidget);
      expect(find.bySemanticsLabel('Тёплая иллюстрация'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  });

  group('reduce motion and 200% text scale', () {
    testWidgets('widgets render at 200% text scale without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _app(
          textScale: 2.0,
          size: const Size(320, 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GradientCard(
                child: Text('Тёплое притяжение\nМаленький шаг к близости'),
              ),
              const SizedBox(height: 16),
              const BatteryGauge(value: 0.65, label: 'Батарейка дня'),
              const SizedBox(height: 16),
              RingTimer.preset(preset: RingTimerPreset.kiss),
              const SizedBox(height: 16),
              const GrowthTreeView(stage: GrowthStage.blossomingGarden),
              const SizedBox(height: 16),
              EmptyState(
                title: 'Пока тихо',
                message: 'Начните с маленького тёплого жеста.',
                actionLabel: 'Добавить благодарность',
                onAction: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'reduce motion renders targets instantly and has no stuck tickers',
      (tester) async {
        tester.view.physicalSize = const Size(390, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        bool revealed = false;
        double battery = 0.2;
        GrowthStage stage = GrowthStage.sprout;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return _app(
                reduceMotion: true,
                size: const Size(390, 1200),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 220,
                      child: SwipeDeck(
                        items: [
                          SwipeDeckItem(
                            id: '1',
                            front: const Text('Вопрос'),
                            back: const Text('Ответ партнёра'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() => revealed = !revealed),
                      child: const Text('toggle'),
                    ),
                    BatteryGauge(
                      value: battery,
                      onChanged: (v) => setState(() => battery = v),
                      label: 'Батарейка дня',
                    ),
                    const SizedBox(height: 8),
                    RingTimer.preset(
                      preset: RingTimerPreset.kiss,
                      autoStart: true,
                    ),
                    const SizedBox(height: 8),
                    GrowthTreeView(stage: stage),
                    FilledButton(
                      onPressed: () =>
                          setState(() => stage = GrowthStage.lanternTree),
                      child: const Text('grow'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
        await tester
            .pump(); // no settle needed; reduced motion should be instant
        expect(tester.takeException(), isNull);

        // Toggle swipe reveal via tap on card (has back)
        await tester.tap(find.text('Вопрос'));
        await tester.pump();
        expect(find.text('Ответ партнёра'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Change battery - should jump without animation issues
        await tester.tap(find.byType(BatteryGauge));
        await tester.pump();
        expect(tester.takeException(), isNull);

        // Advance growth stage - confetti skipped under reduce motion
        await tester.tap(find.text('grow'));
        await tester.pump();
        expect(find.text('Дерево с фонариками'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Let timer run a bit; it should still work but without pulse.
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('motion facade reports reduced motion from MediaQuery', (
      tester,
    ) async {
      late bool reduced;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                reduced = Motion.isReduced(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(reduced, isTrue);
    });
  });
}
