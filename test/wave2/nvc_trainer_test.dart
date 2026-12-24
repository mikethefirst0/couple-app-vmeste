import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/nvc/nvc_soft_check.dart';
import 'package:couple_app/core/preferences/app_preferences.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/features/nvc/nvc_trainer_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<TestHarness> _sentFromPartner({
  required DateTime now,
  required String pairId,
  required int seed,
}) async {
  final partner = await createHarness(
    pairingSecret: testPairingSecret(
      pairId: pairId,
      memberId: 'partner-1',
      displayName: 'Миша',
      partnerMemberId: 'me-1',
      partnerDisplayName: 'Аня',
      seed: seed,
    ),
    memberId: 'partner-1',
    name: 'Миша',
    now: now,
  );
  addTearDown(partner.dispose);
  final id = await partner.controller.saveNvcDraft(
    observation: 'Вчера вечером сообщение осталось без ответа до утра',
    feeling: 'Мне стало тревожно',
    need: 'Мне важно чувствовать связь',
    request: 'Напиши, пожалуйста, если планы изменились',
    step: 3,
  );
  await partner.controller.sendNvcDraft(id);
  return partner;
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('NVC trainer privacy and sending', () {
    test(
      'draft stays private until explicit send and keeps one editable row',
      () async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        final c = h.controller;

        expect(c.activeNvcDraft, isNull);
        final id = await c.saveNvcDraft(
          observation: 'Вчера вечером сообщение осталось без ответа',
          feeling: 'Мне стало тревожно',
          need: 'Мне важно чувствовать связь',
          request: '',
          step: 2,
        );
        final draft = c.activeNvcDraft!;
        expect(draft.id, id);
        expect(draft.step, 2);
        expect(draft.isPrivate, isTrue);
        expect(draft.isSent, isFalse);
        expect(draft.sentAtUtc, isNull);
        expect(
          (await h.dependencies.repository.exportableRecords()).where(
            (record) => record.entityType == SyncEntityTypes.nvcDraft,
          ),
          isEmpty,
        );
        expect(SyncEntityTypes.isExportableRecord(draft.record), isFalse);

        // Re-saving edits the same private draft.
        h.clock.current = h.clock.current.add(const Duration(minutes: 3));
        final sameId = await c.saveNvcDraft(
          id: id,
          observation: 'Вчера вечером сообщение осталось без ответа',
          feeling: 'Мне стало тревожно',
          need: 'Мне важно чувствовать связь',
          request: 'Напиши, пожалуйста, если планы изменились',
          step: 3,
        );
        expect(sameId, id);
        expect(c.ownNvcDrafts, hasLength(1));
        expect(c.activeNvcDraft!.step, 3);
        expect(c.activeNvcDraft!.isPrivate, isTrue);
        expect(
          (await h.dependencies.repository.exportableRecords()).where(
            (record) => record.entityType == SyncEntityTypes.nvcDraft,
          ),
          isEmpty,
        );

        await c.sendNvcDraft(id);
        final sent = c.sentNvcDrafts.single;
        expect(sent.id, id);
        expect(sent.isSent, isTrue);
        expect(sent.isPrivate, isFalse);
        expect(sent.sentAtUtc, isNotNull);
        expect(c.activeNvcDraft, isNull);
        final exported = (await h.dependencies.repository.exportableRecords())
            .where((record) => record.entityType == SyncEntityTypes.nvcDraft)
            .toList();
        expect(exported, hasLength(1));
        expect(exported.single.id, id);
        expect(exported.single.isPrivate, isFalse);

        // A new draft after sending gets a new id while the sent copy remains.
        final nextId = await c.saveNvcDraft(
          observation: 'Новое наблюдение',
          feeling: 'Спокойно',
          need: 'Ясность',
          request: 'Давай обсудим вечером',
          step: 0,
        );
        expect(nextId, isNot(id));
        expect(c.sentNvcDrafts, hasLength(1));
      },
    );

    test('send requires all four steps and rejects invalid input', () async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      final c = h.controller;

      await expectLater(
        c.saveNvcDraft(
          observation: 'Факт',
          feeling: 'Чувство',
          need: 'Потребность',
          request: 'Просьба',
          step: 4,
        ),
        throwsArgumentError,
      );
      await expectLater(
        c.saveNvcDraft(
          observation: 'а' * 2001,
          feeling: '',
          need: '',
          request: '',
          step: 0,
        ),
        throwsArgumentError,
      );
      final id = await c.saveNvcDraft(
        observation: 'Факт',
        feeling: '',
        need: '',
        request: '',
        step: 0,
      );
      await expectLater(c.sendNvcDraft(id), throwsArgumentError);
      expect(c.activeNvcDraft!.isPrivate, isTrue);

      // Evaluative words are a soft hint, never a blocker.
      final soft = NvcSoftCheck.analyze(
        'Ты опять никогда не слушаешь, как всегда',
      );
      expect(soft.hasWords, isTrue);
      expect(soft.words, containsAll(['ты опять', 'никогда', 'всегда']));
      await c.saveNvcDraft(
        id: id,
        observation: 'Ты опять не ответил',
        feeling: 'Мне тревожно',
        need: 'Мне важна связь',
        request: 'Напиши, когда сможешь',
        step: 3,
      );
      await c.sendNvcDraft(id);
      expect(c.sentNvcDrafts.single.observation, 'Ты опять не ответил');
    });

    test(
      'partner receives a read-only copy only after sending and exchange',
      () async {
        final me = await createHarness(
          pairingSecret: testPairingSecret(
            memberId: 'me-1',
            displayName: 'Аня',
            partnerMemberId: 'partner-1',
            partnerDisplayName: 'Миша',
            seed: 31,
          ),
          memberId: 'me-1',
          name: 'Аня',
          now: DateTime(2026, 5, 10, 10),
        );
        final partner = await _sentFromPartner(
          now: DateTime(2026, 5, 10, 10),
          pairId: 'pair-1',
          seed: 31,
        );
        addTearDown(me.dispose);

        // Unsent draft first: no leak into an exported package.
        final privateId = await partner.controller.saveNvcDraft(
          observation: 'Приватный черновик',
          feeling: 'Тревога',
          need: 'Покой',
          request: 'Позвони вечером',
          step: 3,
        );
        final privatePackage = await partner.controller
            .exportEncryptedPackage();
        await me.controller.importEncryptedPackageBytes(privatePackage);
        expect(
          me.controller.partnerNvcDrafts.where(
            (item) => item.observation == 'Приватный черновик',
          ),
          isEmpty,
        );

        // Already sent message from partner reaches the pair as read-only copy.
        await me.controller.importEncryptedPackageBytes(
          await partner.controller.exportEncryptedPackage(),
        );
        final received = me.controller.partnerNvcDrafts.single;
        expect(received.authorId, 'partner-1');
        expect(received.observation, contains('без ответа'));
        expect(received.feeling, 'Мне стало тревожно');
        expect(received.need, 'Мне важно чувствовать связь');
        expect(received.request, contains('планы изменились'));
        expect(received.isPrivate, isFalse);
        expect(received.isSent, isTrue);
        // The receiver has no own draft and cannot mutate the partner's copy.
        expect(me.controller.ownNvcDrafts, isEmpty);
        await expectLater(
          me.controller.saveNvcDraft(
            id: received.id,
            observation: 'Попытка изменить',
            feeling: 'x',
            need: 'y',
            request: 'z',
            step: 3,
          ),
          throwsStateError,
        );
        await expectLater(
          me.controller.sendNvcDraft(received.id),
          throwsStateError,
        );
        expect(
          me.controller.partnerNvcDrafts.single.observation,
          received.observation,
        );

        // Sender still keeps the sent copy and the private draft never leaks.
        final partnerSent = partner.controller.sentNvcDrafts.firstWhere(
          (item) => item.observation.contains('без ответа'),
        );
        expect(partnerSenderHasDraft(partner, partnerSent.id), isTrue);
        expect(partner.controller.activeNvcDraft!.id, privateId);
      },
    );
  });

  group('NVC trainer screen', () {
    testWidgets(
      'four steps, soft hints without blocking, private draft and send away',
      (tester) async {
        final h = await createHarness(
          pairingSecret: testPairingSecret(),
          now: DateTime(2026, 5, 10, 10),
        );
        addTearDown(h.dispose);
        await pumpScreen(
          tester,
          h,
          const NvcTrainerScreen(),
          size: const Size(390, 1500),
          reduceMotion: true,
        );
        await tester.pumpAndSettle();

        expect(find.text('Наблюдение'), findsWidgets);
        expect(find.byKey(const ValueKey('nvc-example-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('nvc-progress')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('nvc-observation-field')),
          findsOneWidget,
        );

        // Evaluative words show a soft hint and never block moving on.
        await tester.enterText(
          find.byKey(const ValueKey('nvc-observation-field')),
          'Вчера вечером ты опять не ответил',
        );
        await tester.pump();
        expect(find.byKey(const ValueKey('nvc-soft-hint')), findsOneWidget);
        expect(
          find.textContaining('слова-оценки', findRichText: true),
          findsOneWidget,
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pumpAndSettle();
        expect(find.text('Чувство'), findsWidgets);
        expect(find.byKey(const ValueKey('nvc-example-1')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('nvc-feeling-field')),
          'Мне стало тревожно',
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pumpAndSettle();
        expect(find.text('Потребность'), findsWidgets);
        expect(find.byKey(const ValueKey('nvc-example-2')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('nvc-need-field')),
          'Мне важно чувствовать связь',
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pumpAndSettle();
        expect(find.text('Просьба'), findsWidgets);
        expect(find.byKey(const ValueKey('nvc-example-3')), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('nvc-request-field')),
          'Напиши, пожалуйста, если планы изменились',
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-save-draft-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-save-draft-button')));
        await tester.pumpAndSettle();

        final draft = h.controller.activeNvcDraft!;
        expect(draft.step, 3);
        expect(draft.observation, 'Вчера вечером ты опять не ответил');
        expect(draft.feeling, 'Мне стало тревожно');
        expect(draft.need, 'Мне важно чувствовать связь');
        expect(draft.request, 'Напиши, пожалуйста, если планы изменились');
        expect(draft.isPrivate, isTrue);
        expect(
          (await h.dependencies.repository.exportableRecords()).where(
            (record) => record.entityType == SyncEntityTypes.nvcDraft,
          ),
          isEmpty,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-send-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('nvc-send-button')));
        await tester.pumpAndSettle();

        final sent = h.controller.sentNvcDrafts.single;
        expect(sent.id, draft.id);
        expect(sent.isSent, isTrue);
        expect(h.controller.activeNvcDraft, isNull);
        expect(find.textContaining('Отправлено партнёру'), findsOneWidget);
        expect(
          find.byKey(ValueKey('nvc-sent-card-${sent.id}')),
          findsOneWidget,
        );
        expect(find.textContaining('Ваши отправленные'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('partner message is shown as a read-only card', (tester) async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(
          memberId: 'me-1',
          displayName: 'Аня',
          partnerMemberId: 'partner-1',
          partnerDisplayName: 'Миша',
          seed: 41,
        ),
        memberId: 'me-1',
        name: 'Аня',
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      final partner = await _sentFromPartner(
        now: DateTime(2026, 5, 10, 10),
        pairId: 'pair-1',
        seed: 41,
      );
      await h.controller.importEncryptedPackageBytes(
        await partner.controller.exportEncryptedPackage(),
      );
      final received = h.controller.partnerNvcDrafts.single;

      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(390, 1800),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();

      final card = find.byKey(ValueKey('nvc-partner-card-${received.id}'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('Только для чтения')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.byType(TextField)),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('без ответа')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('планы изменились'),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets(
      'spatial shared-axis step transition and effects send-away use Motion',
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
          const NvcTrainerScreen(),
          size: const Size(390, 1500),
          reduceMotion: false,
        );
        await tester.pumpAndSettle();
        expect(Motion.sharedAxisOffset, 24);
        expect(Motion.sendAwayDuration, const Duration(milliseconds: 300));

        await tester.enterText(
          find.byKey(const ValueKey('nvc-observation-field')),
          'Факт без оценки',
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        final moving = tester.widget<Transform>(
          find.byKey(const ValueKey('motion-axis-current-nvc-step-1')),
        );
        final dx = moving.transform.getTranslation().x;
        expect(dx, greaterThan(0));
        expect(dx, lessThanOrEqualTo(Motion.sharedAxisOffset + 0.001));
        await tester.pumpAndSettle();
        final settled = tester.widget<Transform>(
          find.byKey(const ValueKey('motion-axis-current-nvc-step-1')),
        );
        expect(settled.transform.getTranslation().x, closeTo(0, 0.001));

        await tester.enterText(
          find.byKey(const ValueKey('nvc-feeling-field')),
          'Тепло',
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('nvc-need-field')),
          'Связь',
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-next-button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('nvc-request-field')),
          'Напиши вечером',
        );
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('nvc-send-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('nvc-send-button')));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        final slide = tester.widget<Transform>(
          find.byKey(const ValueKey('nvc-send-slide')),
        );
        expect(slide.transform.getTranslation().x, lessThan(0));
        await tester.pumpAndSettle();
        expect(h.controller.sentNvcDrafts, hasLength(1));
        expect(find.textContaining('Отправлено партнёру'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('reduce motion cross-fades steps and skips send-away ticker', (
      tester,
    ) async {
      final h = await createHarness(
        pairingSecret: testPairingSecret(
          memberId: 'me-1',
          partnerMemberId: 'partner-1',
          seed: 51,
        ),
        preferences: const AppPreferences(animationsEnabled: false),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const NvcTrainerScreen(),
        size: const Size(390, 1500),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();

      final switcher = tester.widget<AnimatedSwitcher>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('nvc-step-title')),
              matching: find.byType(AnimatedSwitcher),
            )
            .first,
      );
      expect(switcher.duration, Motion.fastFade);
      expect(Motion.fastFade, const Duration(milliseconds: 120));
      expect(
        Motion.isReduced(tester.element(find.byType(NvcTrainerScreen))),
        isTrue,
      );

      await tester.enterText(
        find.byKey(const ValueKey('nvc-observation-field')),
        'Спокойный факт',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pumpAndSettle();
      expect(find.text('Чувство'), findsWidgets);

      await tester.enterText(
        find.byKey(const ValueKey('nvc-feeling-field')),
        'Спокойно',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('nvc-need-field')),
        'Ясность',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nvc-next-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('nvc-request-field')),
        'Напиши вечером',
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(const ValueKey('nvc-send-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nvc-send-button')));
      await tester.pumpAndSettle();

      expect(h.controller.sentNvcDrafts, hasLength(1));
      expect(find.textContaining('Отправлено партнёру'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Helper used by tests to assert the sent record is kept at the author.
bool partnerSenderHasDraft(TestHarness partner, String id) {
  return partner.controller.sentNvcDrafts.any((item) => item.id == id);
}
