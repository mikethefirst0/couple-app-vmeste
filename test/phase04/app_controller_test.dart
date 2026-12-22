import 'package:couple_app/app/app_controller.dart';
import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/profile/profile_models.dart';
import 'package:couple_app/core/sync/personal_backup.dart';
import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('onboarding', () {
    test('requires valid name and explicit disclaimer consent', () async {
      final h = await createHarness(onboarded: false);
      addTearDown(h.dispose);
      final controller = h.controller;
      expect(controller.isOnboardingComplete, isFalse);

      await expectLater(
        controller.completeOnboarding(
          name: 'А',
          stage: RelationshipStage.dating,
          acceptedDisclaimer: true,
        ),
        throwsArgumentError,
      );
      await expectLater(
        controller.completeOnboarding(
          name: 'Аня',
          stage: RelationshipStage.dating,
          acceptedDisclaimer: false,
        ),
        throwsStateError,
      );
      expect(controller.isOnboardingComplete, isFalse);

      await controller.completeOnboarding(
        name: ' Аня ',
        stage: RelationshipStage.married,
        acceptedDisclaimer: true,
      );
      expect(controller.isOnboardingComplete, isTrue);
      final saved = await h.profileStore.read();
      expect(saved?.name, 'Аня');
      expect(saved?.stage, RelationshipStage.married);
      expect(saved?.disclaimerAccepted, isTrue);
      expect(saved?.disclaimerAcceptedAtUtc, isNotNull);
    });
  });

  group('gratitudes, warmth points and single-channel sync', () {
    test('private records are excluded from the couple package', () async {
      final secret = testPairingSecret(seed: 2);
      final first = await createHarness(pairingSecret: secret, name: 'Аня');
      final second = await createHarness(
        pairingSecret: testPairingSecret(
          memberId: 'partner-1',
          displayName: 'Миша',
          partnerMemberId: 'me-1',
          partnerDisplayName: 'Аня',
          seed: 2,
        ),
        memberId: 'partner-1',
        name: 'Миша',
      );
      addTearDown(first.dispose);
      addTearDown(second.dispose);

      final c1 = first.controller;
      await c1.addGratitude('Спасибо за тёплый вечер');
      await c1.addGratitude('Только моя заметка', isPrivate: true);
      await c1.addGratitude('Ещё одно спасибо');
      expect(c1.gratitudes, hasLength(3));
      expect(c1.warmthPoints, 2);

      final shared = c1.gratitudes.firstWhere(
        (item) => item.text == 'Спасибо за тёплый вечер',
      );
      await c1.setGratitudeReaction(shared.id, 'heart');
      final reacted = c1.gratitudes.firstWhere((item) => item.id == shared.id);
      expect(reacted.reaction, 'heart');
      expect(c1.warmthPoints, 2, reason: 'editing must not farm points');

      final bytes = await c1.exportEncryptedPackage();
      final report = await second.controller.importEncryptedPackageBytes(bytes);
      expect(report.added, 2);
      expect(report.skippedPrivate, 0);
      final received = second.controller.gratitudes;
      expect(received, hasLength(2));
      expect(
        received.map((item) => item.text),
        isNot(contains('Только моя заметка')),
      );
      expect(received.any((item) => item.isPrivate), isFalse);
      expect(second.controller.warmthPoints, 2);

      final repeated = await second.controller.importEncryptedPackageBytes(
        bytes,
      );
      expect(repeated.added, 0);
      expect(repeated.updated, 0);
      expect(repeated.skipped, 2);
      expect(second.controller.gratitudes, hasLength(2));
      expect(second.controller.warmthPoints, 2);
    });

    test('filters separate mine, partner and private entries', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;
      await c.addGratitude('Моя общая');
      await c.addGratitude('Моя личная', isPrivate: true);
      await h.dependencies.repository.createGratitude(
        authorId: 'partner-1',
        text: 'От партнёра',
        at: h.clock.current.toUtc(),
      );
      await c.refresh();

      expect(c.gratitudesFor(GratitudeFilter.all), hasLength(3));
      expect(c.gratitudesFor(GratitudeFilter.mine), hasLength(2));
      final partnerItems = c.gratitudesFor(GratitudeFilter.partner);
      expect(partnerItems, hasLength(1));
      expect(partnerItems.single.text, 'От партнёра');

      await c.deleteGratitude(c.gratitudes.first.id);
      expect(c.gratitudes, hasLength(2));
    });
  });

  group('battery of the day', () {
    test('updates today log in place and creates a new one next day', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;
      expect(c.ownBatteryToday, isNull);
      expect(c.ownBatteryLevel, 50);

      await c.saveBatteryLevel(35);
      final firstId = c.ownBatteryToday!.id;
      expect(c.ownBatteryLevel, 35);
      expect(c.warmthPoints, 1);

      await c.saveBatteryLevel(78);
      expect(c.ownBatteryToday!.id, firstId);
      expect(c.ownBatteryLevel, 78);
      expect(c.warmthPoints, 1);

      h.clock.current = h.clock.current.add(const Duration(days: 1));
      await c.saveBatteryLevel(60);
      expect(c.ownBatteryToday!.id, isNot(firstId));
      expect(c.ownBatteryLevel, 60);
      expect(c.warmthPoints, 2);
    });

    test('exposes partner battery only from shared partner logs', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;
      await h.dependencies.repository.createBatteryLog(
        authorId: 'partner-1',
        level: 64,
        at: h.clock.current.toUtc(),
      );
      await c.refresh();
      expect(c.partnerLatestBattery?.level, 64);
      expect(c.partnerLatestBattery?.fraction, closeTo(0.64, 0.0001));
    });
  });

  group('love maps', () {
    test('editing an answer reuses the same record id', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;
      await c.saveLoveMapAnswer('lm-01', 'Первый ответ');
      final firstId = c.latestLoveMapAnswer('lm-01', mine: true)!.id;
      await c.saveLoveMapAnswer('lm-01', 'Уточнённый ответ');
      final edited = c.latestLoveMapAnswer('lm-01', mine: true)!;
      expect(edited.id, firstId);
      expect(edited.answer, 'Уточнённый ответ');
      expect(c.warmthPoints, 1);

      await h.dependencies.repository.createLoveMapAnswer(
        authorId: 'partner-1',
        questionId: 'lm-01',
        answer: 'Ответ партнёра',
        at: h.clock.current.toUtc(),
      );
      await c.refresh();
      expect(
        c.latestLoveMapAnswer('lm-01', mine: false)?.answer,
        'Ответ партнёра',
      );
      expect(c.latestLoveMapAnswer('lm-02', mine: false), isNull);
    });
  });

  group('important dates and reminders', () {
    test('CRUD, yearly countdown, soft delete and local reminders', () async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      final c = h.controller;

      await c.saveImportantDate(
        title: 'Скоро',
        localDate: DateTime(2026, 5, 12),
        reminderDaysBefore: 3,
      );
      await c.saveImportantDate(
        title: 'Годовщина',
        localDate: DateTime(2026, 5, 20),
        reminderDaysBefore: 3,
      );
      expect(c.importantDates.map((d) => d.title), ['Скоро', 'Годовщина']);
      expect(c.nearestImportantDate?.date.title, 'Скоро');
      expect(c.nearestImportantDate?.daysUntil, 2);

      final upcoming = c.upcomingReminders;
      expect(upcoming, hasLength(1));
      expect(upcoming.single.title, 'Годовщина');
      expect(upcoming.single.reminderAtLocal, DateTime(2026, 5, 17, 9));
      final due = c.dueReminders;
      expect(due, hasLength(1));
      expect(due.single.title, 'Скоро');
      c.dismissReminder(due.single.key);
      expect(c.dueReminders, isEmpty);

      final target = c.importantDates.firstWhere((d) => d.title == 'Скоро');
      final originalId = target.id;
      final originalCreatedAt = target.createdAtUtc;
      await c.saveImportantDate(
        id: originalId,
        title: 'Обновлённая дата',
        localDate: DateTime(2026, 6, 1),
        reminderDaysBefore: 7,
      );
      final edited = c.importantDates.firstWhere(
        (d) => d.title == 'Обновлённая дата',
      );
      expect(edited.id, originalId);
      expect(edited.createdAtUtc, originalCreatedAt);
      expect(edited.reminderDaysBefore, 7);
      expect(c.warmthPoints, 2);

      await c.deleteImportantDate(originalId);
      expect(c.importantDates.map((d) => d.title), ['Годовщина']);
      final tombstone = await h.dependencies.repository.find(
        'importantDate',
        originalId,
      );
      expect(tombstone?.isDeleted, isTrue);
      expect(c.warmthPoints, 1);
    });

    test('stored calendar date uses UTC noon', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await h.controller.saveImportantDate(
        title: 'Новый год',
        localDate: DateTime(2027, 1, 1, 23, 30),
        reminderDaysBefore: 1,
      );
      final stored = h.controller.importantDates.single;
      expect(stored.dateUtc, DateTime.utc(2027, 1, 1, 12));
    });
  });

  group('pairing, sync auth and personal backup', () {
    test('QR invitation and acceptance create a shared secret', () async {
      final first = await createHarness(onboarded: true, name: 'Аня');
      final second = await createHarness(onboarded: true, name: 'Миша');
      addTearDown(first.dispose);
      addTearDown(second.dispose);

      final payload = await first.controller.createPairingInvitation();
      expect(first.controller.pendingInvitation, isNotNull);
      expect(first.controller.isPaired, isFalse);
      expect(payload.displayName, 'Аня');

      await expectLater(
        second.controller.acceptPairingCode('not-a-code'),
        throwsA(isA<InvalidPairingCodeException>()),
      );
      expect(second.controller.pairingError, isNotNull);

      await second.controller.acceptPairingCode(payload.encode());
      expect(second.controller.isPaired, isTrue);
      expect(second.controller.partnerLabel, 'Аня');
      expect(second.controller.pairingError, isNull);

      final secondSecret = await second.pairingStore.read();
      expect(
        secondSecret?.keyBytes,
        first.controller.pendingInvitation!.keyBytes,
      );

      await second.controller.unpair();
      expect(second.controller.isPaired, isFalse);
      expect(await second.pairingStore.read(), isNull);
    });

    test(
      'export and import hard-error without a key and on wrong key',
      () async {
        final locked = await createHarness(
          onboarded: true,
          pairingSecret: null,
        );
        addTearDown(locked.dispose);
        await expectLater(
          locked.controller.exportEncryptedPackage(),
          throwsA(isA<MissingSyncKeyException>()),
        );
        await expectLater(
          locked.controller.importPackageText('{}'),
          throwsA(isA<MissingSyncKeyException>()),
        );

        final first = await createHarness(
          pairingSecret: testPairingSecret(seed: 10),
        );
        final wrongKey = await createHarness(
          pairingSecret: testPairingSecret(seed: 11),
        );
        addTearDown(first.dispose);
        addTearDown(wrongKey.dispose);
        await first.controller.addGratitude('Тёплое слово');
        final bytes = await first.controller.exportEncryptedPackage();
        await expectLater(
          wrongKey.controller.importEncryptedPackageBytes(bytes),
          throwsA(isA<SyncAuthenticationException>()),
        );
        expect(wrongKey.controller.gratitudes, isEmpty);
      },
    );

    test(
      'personal backup includes private records and needs its own password',
      () async {
        final secret = testPairingSecret(seed: 12);
        final source = await createHarness(pairingSecret: secret, name: 'Аня');
        final target = await createHarness(
          pairingSecret: testPairingSecret(
            memberId: 'partner-1',
            displayName: 'Миша',
            partnerMemberId: 'me-1',
            partnerDisplayName: 'Аня',
            seed: 12,
          ),
          memberId: 'partner-1',
          name: 'Миша',
        );
        addTearDown(source.dispose);
        addTearDown(target.dispose);

        await source.controller.addGratitude('Общая запись');
        await source.controller.addGratitude(
          'Приватная запись',
          isPrivate: true,
        );
        await expectLater(
          source.controller.createPersonalBackup('short'),
          throwsA(isA<PersonalBackupException>()),
        );

        final backup = await source.controller.createPersonalBackup(
          'strong-password-1',
        );
        expect(backup, isNotEmpty);
        expect(backup, isNot(contains('Общая запись')));

        await expectLater(
          target.controller.restorePersonalBackup(backup, 'wrong-password-1'),
          throwsA(isA<PersonalBackupAuthenticationException>()),
        );
        final report = await target.controller.restorePersonalBackup(
          backup,
          'strong-password-1',
        );
        expect(report.added, 2);
        expect(target.controller.gratitudes, hasLength(2));
        expect(
          target.controller.gratitudes.any((item) => item.isPrivate),
          isTrue,
        );

        final repeated = await target.controller.restorePersonalBackup(
          backup,
          'strong-password-1',
        );
        expect(repeated.added, 0);
        expect(repeated.skipped, 2);
      },
    );
  });

  group('preferences', () {
    test('persist theme, animations and haptics toggles', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final c = h.controller;
      expect(c.preferences.themeMode, ThemeMode.system);
      expect(c.preferences.animationsEnabled, isFalse);
      expect(c.preferences.hapticsEnabled, isTrue);

      await c.setThemeMode(ThemeMode.dark);
      await c.setAnimationsEnabled(true);
      await c.setHapticsEnabled(false);
      final stored = await h.preferencesStore.read();
      expect(stored.themeMode, ThemeMode.dark);
      expect(stored.animationsEnabled, isTrue);
      expect(stored.hapticsEnabled, isFalse);
      expect(MotionHaptics.enabled, isFalse);
      expect(c.preferences.themeMode, ThemeMode.dark);

      await c.setHapticsEnabled(true);
      expect(MotionHaptics.enabled, isTrue);
    });
  });
}
