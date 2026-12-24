import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/theme/app_tokens.dart';
import 'package:couple_app/features/nvc/nvc_trainer_screen.dart';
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

Future<TestHarness> _nvcHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(
      memberId: 'me-1',
      displayName: 'Аня',
      partnerMemberId: 'partner-1',
      partnerDisplayName: 'Миша',
      seed: 61,
    ),
    memberId: 'me-1',
    name: 'Аня',
    now: DateTime(2026, 5, 10, 10),
  );
  // Active private draft with an evaluative word so the soft hint renders.
  await h.controller.saveNvcDraft(
    observation: 'Ты всегда отвечаешь так поздно',
    feeling: 'Мне тревожно',
    need: 'Мне важна связь',
    request: 'Напиши, когда сможешь',
    step: 0,
  );
  // Own sent copy kept at the author.
  final ownSent = await h.dependencies.repository.createNvcDraft(
    authorDeviceId: 'me-1',
    observation: 'Вчера мы хорошо поговорили',
    feeling: 'Тепло',
    need: 'Близость',
    request: 'Давай повторим вечером',
    step: 3,
    at: h.clock.current.toUtc(),
  );
  await h.dependencies.repository.sendNvcDraft(
    ownSent.id,
    at: h.clock.current.toUtc(),
  );
  // Shared copy authored by the partner.
  final partnerSent = await h.dependencies.repository.createNvcDraft(
    authorDeviceId: 'partner-1',
    observation: 'Утром я был занят',
    feeling: 'Усталость',
    need: 'Немного тишины',
    request: 'Дай мне полчаса после работы',
    step: 3,
    at: h.clock.current.toUtc(),
  );
  await h.dependencies.repository.sendNvcDraft(
    partnerSent.id,
    at: h.clock.current.toUtc(),
  );
  await h.controller.refresh();
  return h;
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('NVC trainer accessibility', () {
    testWidgets('light theme meets contrast and tap target guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await _nvcHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(390, 2400),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nvc-soft-hint')), findsOneWidget);
      expect(
        find.byKey(
          ValueKey(
            'nvc-partner-card-${h.controller.partnerNvcDrafts.single.id}',
          ),
        ),
        findsOneWidget,
      );
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('dark theme meets contrast and tap target guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await _nvcHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(390, 2400),
        reduceMotion: true,
        themeMode: ThemeMode.dark,
      );
      await tester.pumpAndSettle();
      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('200% text scale does not overflow on any trainer content', (
      tester,
    ) async {
      final h = await _nvcHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(320, 800),
        textScale: 2,
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _scrollThrough(
        tester,
        find.byKey(const ValueKey('nvc-trainer-scroll')),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('reduce motion uses fast cross-fade and leaves no tickers', (
      tester,
    ) async {
      final h = await _nvcHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(390, 2400),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(Motion.fastFade, const Duration(milliseconds: 120));
      expect(Motion.sendAwayDuration, const Duration(milliseconds: 300));
      expect(
        Motion.isReduced(tester.element(find.byType(NvcTrainerScreen))),
        isTrue,
      );
      final switcher = tester.widget<AnimatedSwitcher>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('nvc-step-title')),
              matching: find.byType(AnimatedSwitcher),
            )
            .first,
      );
      expect(switcher.duration, Motion.fastFade);
      await tester.ensureVisible(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pumpAndSettle();
      expect(find.text('Чувство'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });

    test('NVC tokens meet contrast on tinted surfaces in both themes', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(
          AppGradients.contrastRatio(colors.onSurface, colors.surfaceTinted),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppGradients.contrastRatio(
            colors.onSurfaceVariant,
            colors.surfaceTinted,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppGradients.contrastRatio(colors.onSurface, colors.checkinWarm),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });
}
