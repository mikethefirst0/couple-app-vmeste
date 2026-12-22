import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/features/dates/important_dates_screen.dart';
import 'package:couple_app/features/gratitude/gratitude_journal_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:couple_app/features/love_maps/love_maps_screen.dart';
import 'package:couple_app/features/onboarding/onboarding_screen.dart';
import 'package:couple_app/features/pair_sync/pair_sync_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
}

Future<void> _scrollThrough(WidgetTester tester, Finder scrollable) async {
  for (var i = 0; i < 24; i++) {
    await tester.drag(scrollable, const Offset(0, -420));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<TestHarness> _seededHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
  );
  await h.controller.addGratitude('Спасибо за тёплый вечер');
  await h.controller.addGratitude('Только моя заметка', isPrivate: true);
  await h.controller.saveBatteryLevel(70);
  await h.controller.saveImportantDate(
    title: 'Годовщина знакомства',
    localDate: DateTime(2026, 5, 12),
    reminderDaysBefore: 3,
  );
  await h.controller.saveImportantDate(
    title: 'День рождения мамы',
    localDate: DateTime(2026, 6, 20),
    reminderDaysBefore: 7,
  );
  await h.controller.saveLoveMapAnswer('lm-01', 'Мой тёплый ответ');
  return h;
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('wave 1 screens meet contrast and tap target guidelines', () {
    testWidgets('onboarding', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness(onboarded: false);
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const OnboardingScreen(),
        size: const Size(390, 1800),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);

      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name-field')),
        'Аня',
      );
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      expect(find.text('Важно знать'), findsOneWidget);
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('home with paired data', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 2600),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('gratitude journal', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await h.dependencies.repository.createGratitude(
        authorId: 'partner-1',
        text: 'От партнёра',
        at: h.clock.current.toUtc(),
      );
      await h.controller.refresh();
      await pumpScreen(
        tester,
        h,
        const GratitudeJournalScreen(),
        size: const Size(390, 1600),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('love maps', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const LoveMapsScreen(),
        size: const Size(390, 1600),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('important dates', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const ImportantDatesScreen(),
        size: const Size(390, 1800),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pair sync unpaired and paired', (tester) async {
      final semantics = tester.ensureSemantics();
      final unpaired = await createHarness(onboarded: true);
      addTearDown(unpaired.dispose);
      await pumpScreen(
        tester,
        unpaired,
        const PairSyncScreen(),
        size: const Size(390, 3200),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);

      final paired = await _seededHarness();
      addTearDown(paired.dispose);
      await pumpScreen(
        tester,
        paired,
        const PairSyncScreen(),
        size: const Size(390, 3200),
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('200% text scale with disableAnimations without overflow', () {
    testWidgets('onboarding steps 1-3', (tester) async {
      final h = await createHarness(onboarded: false);
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const OnboardingScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name-field')),
        'Аня',
      );
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      expect(tester.takeException(), isNull);
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      expect(find.text('Важно знать'), findsOneWidget);
      await _scrollThrough(tester, find.byType(SingleChildScrollView).first);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('home', (tester) async {
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(tester, find.byKey(const ValueKey('home-scroll')));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('gratitude journal', (tester) async {
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const GratitudeJournalScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(tester, find.byType(ListView));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('love maps', (tester) async {
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const LoveMapsScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(tester, find.byType(ListView));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('important dates', (tester) async {
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const ImportantDatesScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(tester, find.byType(ListView));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pair sync', (tester) async {
      final h = await createHarness(onboarded: true);
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const PairSyncScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(
        tester,
        find.byKey(const ValueKey('pair-sync-list')),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('reduce motion', () {
    testWidgets('home ambient header is static and leaves no tickers', (
      tester,
    ) async {
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 2400),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-ambient-header')), findsOneWidget);
      expect(Motion.isReduced(tester.element(find.byType(HomeScreen))), isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}
