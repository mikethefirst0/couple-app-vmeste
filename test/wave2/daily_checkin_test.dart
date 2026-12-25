import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/preferences/app_preferences.dart';
import 'package:couple_app/core/rewards/growth_stage.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/features/check_in/check_in_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

double _iconScale(WidgetTester tester, IconData icon) {
  final transform = tester.widget<Transform>(
    find
        .ancestor(of: find.byIcon(icon), matching: find.byType(Transform))
        .first,
  );
  return transform.transform.getMaxScaleOnAxis();
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('daily check-in controller', () {
    test('saves one record per author and day and edits it in place', () async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      final c = h.controller;

      expect(c.ownCheckInToday, isNull);
      await c.saveCheckIn(
        moodScore: 3,
        energyScore: 2,
        note: '  первый день  ',
        shareWithPartner: false,
      );
      final first = c.ownCheckInToday!;
      expect(first.day, '2026-05-10');
      expect(first.moodScore, 3);
      expect(first.energyScore, 2);
      expect(first.note, 'первый день');
      expect(first.isPrivate, isTrue);
      expect(first.isShared, isFalse);

      h.clock.current = h.clock.current.add(const Duration(minutes: 5));
      await c.saveCheckIn(
        moodScore: 5,
        energyScore: 4,
        note: 'уточнила запись',
        shareWithPartner: false,
      );
      final second = c.ownCheckInToday!;
      expect(second.id, first.id);
      expect(second.moodScore, 5);
      expect(second.energyScore, 4);
      expect(second.note, 'уточнила запись');
      expect(c.checkIns, hasLength(1));

      final stored = (await h.dependencies.repository.allRecords(
        includePrivate: true,
      )).where((record) => record.entityType == SyncEntityTypes.checkIn);
      expect(stored, hasLength(1));
    });

    test('validates scores and note length', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;

      await expectLater(
        c.saveCheckIn(moodScore: 0, energyScore: 3, shareWithPartner: false),
        throwsArgumentError,
      );
      await expectLater(
        c.saveCheckIn(moodScore: 3, energyScore: 6, shareWithPartner: false),
        throwsArgumentError,
      );
      await expectLater(
        c.saveCheckIn(
          moodScore: 3,
          energyScore: 3,
          note: 'а' * 281,
          shareWithPartner: false,
        ),
        throwsArgumentError,
      );

      await c.saveCheckIn(
        moodScore: 1,
        energyScore: 1,
        note: 'а' * 280,
        shareWithPartner: false,
      );
      expect(c.ownCheckInToday!.note, hasLength(280));
    });

    test(
      'private check-in is excluded from export until shared and hides again',
      () async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(seed: 11),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        final c = h.controller;

        await c.saveCheckIn(
          moodScore: 4,
          energyScore: 3,
          note: 'секретная заметка',
          shareWithPartner: false,
        );
        final privateId = c.ownCheckInToday!.id;
        expect(
          (await h.dependencies.repository.exportableRecords()).where(
            (record) => record.entityType == SyncEntityTypes.checkIn,
          ),
          isEmpty,
        );

        await c.saveCheckIn(
          moodScore: 4,
          energyScore: 3,
          note: 'секретная заметка',
          shareWithPartner: true,
        );
        final shared = c.ownCheckInToday!;
        expect(shared.id, privateId);
        expect(shared.isShared, isTrue);
        expect(shared.isPrivate, isFalse);
        final exported = (await h.dependencies.repository.exportableRecords())
            .where((record) => record.entityType == SyncEntityTypes.checkIn)
            .toList();
        expect(exported, hasLength(1));
        expect(exported.single.id, privateId);
        expect(exported.single.isPrivate, isFalse);

        // Turning the switch off keeps the same record but makes it private.
        await c.saveCheckIn(
          moodScore: 4,
          energyScore: 3,
          note: 'снова только моё',
          shareWithPartner: false,
        );
        final hidden = c.ownCheckInToday!;
        expect(hidden.id, privateId);
        expect(hidden.isPrivate, isTrue);
        expect(hidden.isShared, isFalse);
        expect(
          (await h.dependencies.repository.exportableRecords()).where(
            (record) => record.entityType == SyncEntityTypes.checkIn,
          ),
          isEmpty,
        );
      },
    );

    test(
      'warmth counts a check-in once per day and never penalises misses',
      () async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        final c = h.controller;

        expect(c.warmthPoints, 0);
        await c.saveCheckIn(
          moodScore: 4,
          energyScore: 3,
          shareWithPartner: true,
        );
        expect(c.warmthPoints, 1);

        // Editing the same day again does not farm extra warmth points.
        h.clock.current = h.clock.current.add(const Duration(hours: 2));
        await c.saveCheckIn(
          moodScore: 5,
          energyScore: 5,
          note: 'вечером стало теплее',
          shareWithPartner: true,
        );
        expect(c.warmthPoints, 1);

        // A missed day subtracts nothing and does not reset the tree.
        h.clock.current = DateTime(2026, 5, 11, 12);
        expect(c.ownCheckInToday, isNull);
        expect(c.warmthPoints, 1);

        h.clock.current = DateTime(2026, 5, 12, 9);
        await c.saveCheckIn(
          moodScore: 3,
          energyScore: 3,
          shareWithPartner: true,
        );
        expect(c.warmthPoints, 2);
        expect(c.growthStage, stageForWarmthPoints(2));
        expect(c.checkIns, hasLength(2));

        // A private check-in stays local and does not enter the shared tree.
        h.clock.current = DateTime(2026, 5, 13, 9);
        await c.saveCheckIn(
          moodScore: 2,
          energyScore: 2,
          shareWithPartner: false,
        );
        expect(c.ownCheckInToday, isNotNull);
        expect(c.warmthPoints, 2);
      },
    );

    test('partner check-in is visible only after shared and synced', () async {
      final me = await createHarness(
        pairingSecret: testPairingSecret(
          memberId: 'me-1',
          displayName: 'Аня',
          partnerMemberId: 'partner-1',
          partnerDisplayName: 'Миша',
          seed: 21,
        ),
        memberId: 'me-1',
        name: 'Аня',
        now: DateTime(2026, 5, 10, 10),
      );
      final partner = await createHarness(
        pairingSecret: testPairingSecret(
          memberId: 'partner-1',
          displayName: 'Миша',
          partnerMemberId: 'me-1',
          partnerDisplayName: 'Аня',
          seed: 21,
        ),
        memberId: 'partner-1',
        name: 'Миша',
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(me.dispose);
      addTearDown(partner.dispose);

      await partner.controller.saveCheckIn(
        moodScore: 2,
        energyScore: 2,
        note: 'тайная заметка',
        shareWithPartner: false,
      );
      final privatePackage = await partner.controller.exportEncryptedPackage();
      await me.controller.importEncryptedPackageBytes(privatePackage);
      expect(me.controller.partnerCheckInToday, isNull);
      expect(me.controller.warmthPoints, 0);

      await partner.controller.saveCheckIn(
        moodScore: 4,
        energyScore: 3,
        note: 'открытая заметка',
        shareWithPartner: true,
      );
      final sharedPackage = await partner.controller.exportEncryptedPackage();
      await me.controller.importEncryptedPackageBytes(sharedPackage);
      final partnerToday = me.controller.partnerCheckInToday;
      expect(partnerToday, isNotNull);
      expect(partnerToday!.authorId, 'partner-1');
      expect(partnerToday.moodScore, 4);
      expect(partnerToday.energyScore, 3);
      expect(partnerToday.note, 'открытая заметка');
      expect(partnerToday.isShared, isTrue);
      expect(me.controller.warmthPoints, 1);

      // Re-importing the same package is idempotent.
      await me.controller.importEncryptedPackageBytes(sharedPackage);
      expect(me.controller.partnerCheckInToday!.moodScore, 4);
      expect(me.controller.warmthPoints, 1);
      expect(me.controller.checkIns, hasLength(1));

      // Both partners see today's check-ins on their own devices.
      await me.controller.saveCheckIn(
        moodScore: 5,
        energyScore: 4,
        shareWithPartner: true,
      );
      expect(me.controller.ownCheckInToday!.moodScore, 5);
      expect(me.controller.partnerCheckInToday!.moodScore, 4);
      expect(me.controller.warmthPoints, 2);
    });
  });

  group('daily check-in screens', () {
    testWidgets(
      'home opens check-in in one tap, saves shared check-in and shows soft '
      'indicators without numbers',
      (tester) async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        await pumpCoupleApp(tester, h);

        expect(find.byKey(const ValueKey('home-checkin-card')), findsOneWidget);
        expect(find.text('Вы сегодня'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('home-open-checkin')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('home-open-checkin')));
        await tester.pumpAndSettle();
        expect(find.byType(CheckInScreen), findsOneWidget);

        await tester.tap(find.byIcon(Icons.sentiment_satisfied_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.battery_2_bar_rounded));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('check-in-note-field')),
          'Тёплый день вместе',
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('check-in-share-switch')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byKey(const ValueKey('check-in-share-switch')),
            matching: find.byType(Switch),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('check-in-save-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('check-in-save-button')));
        await tester.pumpAndSettle();

        final saved = h.controller.ownCheckInToday!;
        expect(saved.moodScore, 4);
        expect(saved.energyScore, 2);
        expect(saved.note, 'Тёплый день вместе');
        expect(saved.isShared, isTrue);
        expect(h.controller.warmthPoints, 1);

        await tester.tap(find.byKey(const ValueKey('check-in-back')));
        await tester.pumpAndSettle();
        expect(find.byType(CheckInScreen), findsNothing);
        expect(find.byKey(const ValueKey('home-checkin-own')), findsOneWidget);
        expect(
          find.text('Мягкие ориентиры на сегодня — без оценок и сравнений.'),
          findsOneWidget,
        );
        expect(find.text('Настроение: тепло'), findsNothing);
        expect(find.textContaining('лучше'), findsNothing);
        expect(find.text('4'), findsNothing);
        expect(find.text('2'), findsNothing);

        // Reopening restores the same record; saving edits it in place.
        await tester.ensureVisible(
          find.byKey(const ValueKey('home-open-checkin')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('home-open-checkin')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextField>(
                find.byKey(const ValueKey('check-in-note-field')),
              )
              .controller!
              .text,
          'Тёплый день вместе',
        );
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(const ValueKey('check-in-share-switch')),
              )
              .value,
          isTrue,
        );
        await tester.ensureVisible(
          find.byIcon(Icons.sentiment_very_satisfied_rounded),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.sentiment_very_satisfied_rounded));
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(
          tester.element(find.byKey(const ValueKey('check-in-save-button'))),
        ).removeCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('check-in-save-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('check-in-save-button')));
        await tester.pumpAndSettle();
        expect(h.controller.ownCheckInToday!.id, saved.id);
        expect(h.controller.ownCheckInToday!.moodScore, 5);
        expect(h.controller.checkIns, hasLength(1));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
      },
    );

    testWidgets(
      'uses spatial scale and effects tokens when animations are on',
      (tester) async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(),
          preferences: const AppPreferences(animationsEnabled: true),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        await pumpScreen(
          tester,
          h,
          const CheckInScreen(),
          size: const Size(390, 1200),
          reduceMotion: false,
        );
        await tester.pumpAndSettle();

        final card = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('check-in-card')),
        );
        expect(card.duration, Motion.cardEffectDuration);
        expect(card.duration, const Duration(milliseconds: 240));
        expect(card.curve, Motion.effectsEmphasizedDecelerate);
        expect(
          _iconScale(tester, Icons.sentiment_satisfied_rounded),
          closeTo(1.0, 0.01),
        );

        await tester.tap(find.byIcon(Icons.sentiment_satisfied_rounded));
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        await tester.pumpAndSettle();
        expect(
          _iconScale(tester, Icons.sentiment_satisfied_rounded),
          closeTo(1.12, 0.01),
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('check-in-save-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('check-in-save-button')));
        await tester.pump();
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        expect(Motion.saveGlowDuration, const Duration(milliseconds: 600));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'reduce motion makes mood selection instant without scale or glow ticker',
      (tester) async {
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

        final card = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('check-in-card')),
        );
        expect(card.duration, Duration.zero);

        await tester.tap(find.byIcon(Icons.sentiment_satisfied_rounded));
        await tester.pump();
        expect(
          _iconScale(tester, Icons.sentiment_satisfied_rounded),
          closeTo(1.0, 0.01),
        );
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
      },
    );

    testWidgets('home shows partner shared check-in softly after exchange', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      await h.controller.saveCheckIn(
        moodScore: 4,
        energyScore: 3,
        shareWithPartner: true,
      );
      await h.dependencies.repository.saveCheckIn(
        authorDeviceId: 'partner-1',
        day: '2026-05-10',
        moodScore: 2,
        energyScore: 5,
        note: 'От партнёра',
        sharedAtUtc: h.clock.current.toUtc(),
        at: h.clock.current.toUtc(),
      );
      await h.controller.refresh();
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 1500),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-checkin-own')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-checkin-partner')),
        findsOneWidget,
      );
      expect(find.text('Миша'), findsWidgets);
      // Home uses soft words for semantics, not numeric scores or rankings.
      expect(find.bySemanticsLabel('Настроение: тепло'), findsOneWidget);
      expect(find.bySemanticsLabel('Настроение: грустно'), findsOneWidget);
      expect(find.textContaining('лучше'), findsNothing);
      expect(find.text('4'), findsNothing);
      expect(find.text('5'), findsNothing);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
