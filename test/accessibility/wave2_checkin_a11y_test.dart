import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/theme/app_tokens.dart';
import 'package:couple_app/features/check_in/check_in_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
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

Future<TestHarness> _checkInHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
  );
  await h.controller.saveCheckIn(
    moodScore: 4,
    energyScore: 3,
    note: 'Тёплый день',
    shareWithPartner: true,
  );
  await h.dependencies.repository.saveCheckIn(
    authorDeviceId: 'partner-1',
    day: '2026-05-10',
    moodScore: 5,
    energyScore: 2,
    sharedAtUtc: h.clock.current.toUtc(),
    at: h.clock.current.toUtc(),
  );
  await h.controller.refresh();
  return h;
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('wave 2 check-in tokens', () {
    test('text pairs on check-in surfaces meet 4.5:1 in both themes', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(
          AppGradients.contrastRatio(colors.onSurface, colors.checkinWarm),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppGradients.contrastRatio(
            colors.onSurfaceVariant,
            colors.checkinWarm,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppGradients.contrastRatio(colors.onSurface, colors.matchGlow),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('check-in motion tokens match section 3 table', () {
      expect(Motion.cardEffectDuration, const Duration(milliseconds: 240));
      expect(Motion.saveGlowDuration, const Duration(milliseconds: 600));
      final curved = Motion.effectsEmphasizedDecelerate.transform(1);
      expect(curved, closeTo(1.0, 0.0001));
    });
  });

  group('check-in screens meet contrast and tap target guidelines', () {
    testWidgets('check-in screen light', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _checkInHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const CheckInScreen(),
        size: const Size(390, 1200),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('check-in screen dark', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _checkInHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const CheckInScreen(),
        size: const Size(390, 1200),
        reduceMotion: true,
        themeMode: ThemeMode.dark,
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('home with shared check-ins light', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _checkInHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 2600),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-checkin-own')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-checkin-partner')),
        findsOneWidget,
      );
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('home with shared check-ins dark', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await _checkInHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 2600),
        reduceMotion: true,
        themeMode: ThemeMode.dark,
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('check-in 200% text scale with disableAnimations', () {
    testWidgets('check-in screen does not overflow', (tester) async {
      final h = await _checkInHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const CheckInScreen(),
        size: const Size(320, 800),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(
        tester,
        find.byKey(const ValueKey('check-in-scroll')),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('home with check-ins does not overflow', (tester) async {
      final h = await _checkInHarness();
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
  });

  group('check-in reduce motion leaves no active tickers', () {
    testWidgets('check-in screen renders instantly and unmounts cleanly', (
      tester,
    ) async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const CheckInScreen(),
        size: const Size(390, 1200),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(
        Motion.isReduced(tester.element(find.byType(CheckInScreen))),
        isTrue,
      );
      await tester.tap(find.byIcon(Icons.sentiment_satisfied_rounded));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(
        find.byKey(const ValueKey('check-in-save-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('check-in-save-button')));
      await tester.pumpAndSettle();
      expect(h.controller.ownCheckInToday!.moodScore, 4);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
