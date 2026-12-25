import 'dart:convert';

import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/profile/profile_models.dart';
import 'package:couple_app/features/dates/important_dates_screen.dart';
import 'package:couple_app/features/gratitude/gratitude_journal_screen.dart';
import 'package:couple_app/features/love_maps/love_map_questions.dart';
import 'package:couple_app/features/love_maps/love_maps_screen.dart';
import 'package:couple_app/features/pair_sync/pair_sync_screen.dart';
import 'package:couple_app/features/pairing/pairing_qr_view.dart';
import 'package:couple_app/shared/widgets/swipe_deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

/// Deterministic horizontal pan over the deck (tester.drag sends too few
/// move events to pass the pan slop before ending).
Future<void> _swipeLeft(WidgetTester tester, Finder deck) async {
  final gesture = await tester.startGesture(tester.getCenter(deck));
  await tester.pump();
  await gesture.moveBy(const Offset(-50, 0));
  await tester.pump();
  await gesture.moveBy(const Offset(-160, 0));
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  testWidgets(
    'onboarding validates name, saves stage and requires disclaimer',
    (tester) async {
      final h = await createHarness(onboarded: false);
      addTearDown(h.dispose);
      await pumpCoupleApp(tester, h);

      expect(find.text('Как к вам обращаться?'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      await tester.pump();
      expect(find.text('Введите имя (от 2 до 40 символов).'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name-field')),
        'Аня',
      );
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('На каком вы этапе?'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('onboarding-stage-married')),
      );
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('Важно знать'), findsOneWidget);

      final nextBeforeConsent = tester.widget<FilledButton>(
        find.byKey(const ValueKey('onboarding-next')),
      );
      expect(nextBeforeConsent.onPressed, isNull);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('onboarding-consent')),
      );
      await _tapVisible(tester, find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();

      expect(h.controller.isOnboardingComplete, isTrue);
      expect(h.controller.profile?.name, 'Аня');
      expect(h.controller.profile?.stage, RelationshipStage.married);
      expect(h.controller.profile?.disclaimerAccepted, isTrue);
      expect(find.byKey(const ValueKey('home-ambient-header')), findsNothing);
      // Warmth tree moved to «Пара»; Home starts with daily needs.
      expect(find.text('Чего я хочу сегодня'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('home shows only daily items: warmth, battery, gratitude', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    addTearDown(h.dispose);
    final c = h.controller;
    await c.addGratitude('Спасибо за кофе');
    h.clock.current = h.clock.current.add(const Duration(minutes: 1));
    await c.addGratitude('Только моё', isPrivate: true);
    await c.saveBatteryLevel(80);
    await c.saveImportantDate(
      title: 'Годовщина',
      localDate: DateTime(2026, 5, 12),
      reminderDaysBefore: 0,
    );
    await pumpCoupleApp(tester, h);

    // Greeting header removed: the thought of the day comes first.
    expect(find.text('Доброе утро'), findsNothing);
    expect(find.byKey(const ValueKey('home-affirmation')), findsOneWidget);
    // Warmth tree moved to the «Пара» tab; Home shows today's wants.
    expect(find.text('Тёплых шагов: 3'), findsNothing);
    expect(find.byKey(const ValueKey('home-wants')), findsOneWidget);
    expect(find.byKey(const ValueKey('own-battery-gauge')), findsOneWidget);
    expect(find.text('Спасибо за кофе'), findsOneWidget);
    // Dates moved to the «Инструменты» tab; Home keeps daily actions only.
    expect(find.text('Годовщина'), findsNothing);

    h.clock.current = h.clock.current.add(const Duration(minutes: 5));
    await tester.ensureVisible(
      find.byKey(const ValueKey('home-gratitude-field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('home-gratitude-field')),
      'За тёплое сообщение',
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('home-gratitude-submit')),
    );
    await tester.pumpAndSettle();

    expect(c.gratitudes.any((g) => g.text == 'За тёплое сообщение'), isTrue);
    expect(find.text('За тёплое сообщение'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets(
    'unpaired home has no pairing banner; pairing lives in the Пара tab',
    (tester) async {
      final h = await createHarness(onboarded: true);
      addTearDown(h.dispose);
      await pumpCoupleApp(tester, h);

      expect(find.byKey(const ValueKey('home-unpaired-banner')), findsNothing);
      expect(find.byKey(const ValueKey('home-pair-button')), findsNothing);
      expect(find.text('Лента пока пустая'), findsOneWidget);

      await _tapVisible(tester, find.text('Написать первую благодарность'));
      await tester.pump();
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('home-gratitude-field')),
      );
      expect(field.focusNode?.hasFocus, isTrue);

      await tester.tap(find.text('Пара'));
      await tester.pumpAndSettle();
      expect(find.text('Сопряжение пары'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('home due reminder can be dismissed', (tester) async {
    final h = await createHarness(
      pairingSecret: testPairingSecret(),
      now: DateTime(2026, 5, 10, 10),
    );
    addTearDown(h.dispose);
    await h.controller.saveImportantDate(
      title: 'День рождения мамы',
      localDate: DateTime(2026, 5, 12),
      reminderDaysBefore: 3,
    );
    await pumpCoupleApp(tester, h);
    expect(find.byKey(const ValueKey('home-due-reminder')), findsOneWidget);
    expect(find.text('День рождения мамы'), findsWidgets);
    await tester.ensureVisible(find.text('Понятно, спасибо'));
    await tester.tap(find.text('Понятно, спасибо'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-due-reminder')), findsNothing);
    expect(h.controller.dueReminders, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('gratitude journal filters, reacts and deletes entries', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    addTearDown(h.dispose);
    final c = h.controller;
    await c.addGratitude('Моя общая');
    await c.addGratitude('Моя личная', isPrivate: true);
    await h.dependencies.repository.createGratitude(
      authorId: 'partner-1',
      text: 'От Миши',
      at: h.clock.current.toUtc(),
    );
    await c.refresh();
    await pumpScreen(tester, h, const GratitudeJournalScreen());

    expect(find.text('Моя общая'), findsOneWidget);
    expect(find.text('Моя личная'), findsOneWidget);
    expect(find.text('От Миши'), findsOneWidget);

    await _tapVisible(tester, find.text('Партнёра'));
    await tester.pumpAndSettle();
    expect(find.text('Моя общая'), findsNothing);
    expect(find.text('Моя личная'), findsNothing);
    expect(find.text('От Миши'), findsOneWidget);

    await _tapVisible(tester, find.text('Мои'));
    await tester.pumpAndSettle();
    expect(find.text('Моя общая'), findsOneWidget);
    expect(find.text('Моя личная'), findsOneWidget);
    expect(find.text('От Миши'), findsNothing);

    await _tapVisible(tester, find.text('Все'));
    await tester.pumpAndSettle();
    expect(find.text('От Миши'), findsOneWidget);

    final sharedId = c.gratitudes.firstWhere((g) => g.text == 'Моя общая').id;
    await _tapVisible(
      tester,
      find.byKey(ValueKey('gratitude-reaction-$sharedId')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Тёплый отклик'), findsOneWidget);
    expect(c.gratitudes.firstWhere((g) => g.id == sharedId).reaction, 'heart');

    await _tapVisible(
      tester,
      find.byKey(ValueKey('gratitude-reaction-$sharedId')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Тёплый отклик'), findsNothing);

    final privateId = c.gratitudes.firstWhere((g) => g.text == 'Моя личная').id;
    await _tapVisible(
      tester,
      find.byKey(ValueKey('gratitude-delete-$privateId')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Моя личная'), findsNothing);
    expect(c.gratitudes, hasLength(2));
    await _drain(tester);
  });

  testWidgets('love maps hide partner answer until own answer and flip', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    addTearDown(h.dispose);
    await h.dependencies.repository.createLoveMapAnswer(
      authorId: 'partner-1',
      questionId: 'lm-01',
      answer: 'Секретный ответ партнёра',
      at: h.clock.current.toUtc(),
    );
    await h.controller.refresh();
    await pumpScreen(tester, h, const LoveMapsScreen());

    final firstQuestion = loveMapQuestions.first;
    expect(find.text(firstQuestion.text), findsOneWidget);
    expect(find.text('Секретный ответ партнёра'), findsNothing);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('love-answer-${firstQuestion.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('love-map-answer-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('love-map-answer-field')),
      'Мой тёплый ответ',
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('love-map-answer-save')),
    );
    await tester.pumpAndSettle();

    expect(
      h.controller.latestLoveMapAnswer('lm-01', mine: true)?.answer,
      'Мой тёплый ответ',
    );
    expect(find.text('Мой тёплый ответ'), findsOneWidget);
    expect(find.text('Секретный ответ партнёра'), findsNothing);

    await tester.tap(find.text(firstQuestion.text));
    await tester.pumpAndSettle();
    expect(find.text('Секретный ответ партнёра'), findsOneWidget);
    expect(find.text('Мой тёплый ответ'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('love maps finished deck can be restarted', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    addTearDown(h.dispose);
    await pumpScreen(tester, h, const LoveMapsScreen());

    for (var i = 0; i < loveMapQuestions.length; i++) {
      await _swipeLeft(tester, find.byType(SwipeDeck));
    }
    expect(find.text('Колода пройдена'), findsOneWidget);
    await _tapVisible(tester, find.text('Пройти заново'));
    await tester.pumpAndSettle();
    expect(find.text(loveMapQuestions.first.text), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('important dates can be added, edited and deleted', (
    tester,
  ) async {
    final h = await createHarness(
      pairingSecret: testPairingSecret(),
      now: DateTime(2026, 5, 10, 10),
    );
    addTearDown(h.dispose);
    await pumpScreen(tester, h, const ImportantDatesScreen());

    expect(find.text('Пока нет важных дат'), findsOneWidget);
    await _tapVisible(tester, find.text('Добавить дату'));
    await tester.pumpAndSettle();
    expect(find.text('Новая важная дата'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('date-title-field')),
      'Годовщина',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('date-editor-save')));
    await tester.pumpAndSettle();

    final created = h.controller.importantDates.single;
    expect(created.title, 'Годовщина');
    expect(find.byKey(ValueKey('date-card-${created.id}')), findsOneWidget);
    expect(find.text('Годовщина'), findsWidgets);

    await _tapVisible(tester, find.byKey(ValueKey('date-edit-${created.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Изменить дату'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('date-title-field')),
      'Наша годовщина',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('date-editor-save')));
    await tester.pumpAndSettle();
    expect(h.controller.importantDates.single.id, created.id);
    expect(h.controller.importantDates.single.title, 'Наша годовщина');
    expect(find.text('Наша годовщина'), findsWidgets);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('date-delete-${created.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Удалить дату?'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('date-delete-confirm')),
    );
    await tester.pumpAndSettle();
    expect(h.controller.importantDates, isEmpty);
    expect(find.text('Пока нет важных дат'), findsOneWidget);
    final tombstone = await h.dependencies.repository.find(
      'importantDate',
      created.id,
    );
    expect(tombstone?.isDeleted, isTrue);
    await _drain(tester);
  });

  testWidgets('pairing requires consent and accepts a pasted LDR code', (
    tester,
  ) async {
    final inviter = await createHarness(onboarded: true, name: 'Аня');
    final joiner = await createHarness(onboarded: true, name: 'Миша');
    addTearDown(inviter.dispose);
    addTearDown(joiner.dispose);

    await pumpScreen(tester, inviter, const PairSyncScreen());
    final disabled = tester.widget<FilledButton>(
      find.byKey(const ValueKey('pairing-create-button')),
    );
    expect(disabled.onPressed, isNull);

    await _tapVisible(tester, find.byKey(const ValueKey('pairing-consent')));
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('pairing-create-button')),
    );
    await tester.pumpAndSettle();

    expect(inviter.controller.pendingInvitation, isNotNull);
    expect(find.byType(PairingQrView), findsOneWidget);
    expect(find.text('Копировать код'), findsOneWidget);
    final code = inviter.controller.pendingInvitation!.encode();

    await pumpScreen(tester, joiner, const PairSyncScreen());
    await tester.ensureVisible(
      find.byKey(const ValueKey('pairing-code-input')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('pairing-code-input')),
      code,
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('pairing-accept-button')),
    );
    await tester.pumpAndSettle();

    expect(joiner.controller.isPaired, isTrue);
    expect(joiner.controller.partnerLabel, 'Аня');
    expect(find.text('Пара соединена'), findsWidgets);
    expect(find.textContaining('Вы вместе с Аня'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('sync export prepares a package and import reports results', (
    tester,
  ) async {
    final source = await createHarness(
      pairingSecret: testPairingSecret(seed: 21),
    );
    final target = await createHarness(
      pairingSecret: testPairingSecret(
        memberId: 'partner-1',
        displayName: 'Миша',
        partnerMemberId: 'me-1',
        partnerDisplayName: 'Аня',
        seed: 21,
      ),
      memberId: 'partner-1',
      name: 'Миша',
    );
    final wrongKey = await createHarness(
      pairingSecret: testPairingSecret(
        memberId: 'partner-1',
        displayName: 'Миша',
        partnerMemberId: 'me-1',
        partnerDisplayName: 'Аня',
        seed: 22,
      ),
      memberId: 'partner-1',
      name: 'Миша',
    );
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    addTearDown(wrongKey.dispose);

    await source.controller.addGratitude('Из первого устройства');
    await wrongKey.controller.addGratitude('Чужой ключ');
    final wrongPackage = base64Encode(
      await wrongKey.controller.exportEncryptedPackage(),
    );

    await pumpScreen(tester, source, const PairSyncScreen());
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('sync-prepare-button')),
    );
    await tester.pumpAndSettle();
    final packageFinder = find.byKey(const ValueKey('sync-outgoing-package'));
    expect(packageFinder, findsOneWidget);
    final package = tester.widget<SelectableText>(packageFinder).data!;
    expect(package, isNotEmpty);
    expect(package, isNot(contains('Из первого устройства')));

    await pumpScreen(tester, target, const PairSyncScreen());
    await tester.ensureVisible(find.byKey(const ValueKey('sync-import-field')));
    await tester.enterText(
      find.byKey(const ValueKey('sync-import-field')),
      package,
    );
    await _tapVisible(tester, find.byKey(const ValueKey('sync-import-button')));
    await tester.pumpAndSettle();
    expect(
      target.controller.gratitudes.any(
        (g) => g.text == 'Из первого устройства',
      ),
      isTrue,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('sync-import-report')))
          .data,
      contains('Добавлено: 1'),
    );

    // A package encrypted with another pair key must surface a clear error.
    await tester.ensureVisible(find.byKey(const ValueKey('sync-import-field')));
    await tester.enterText(
      find.byKey(const ValueKey('sync-import-field')),
      wrongPackage,
    );
    await _tapVisible(tester, find.byKey(const ValueKey('sync-import-button')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('sync-error'))).data,
      contains('неверный ключ'),
    );

    await tester.ensureVisible(find.byKey(const ValueKey('sync-import-field')));
    await tester.enterText(
      find.byKey(const ValueKey('sync-import-field')),
      'not-a-package',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('sync-import-button')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('sync-error'))).data,
      contains('повреждён'),
    );
    await _drain(tester);
  });

  testWidgets('sync without a key shows a hard error instead of plaintext', (
    tester,
  ) async {
    final h = await createHarness(onboarded: true);
    addTearDown(h.dispose);
    await pumpScreen(tester, h, const PairSyncScreen());

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('sync-prepare-button')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('sync-error'))).data,
      contains('Ключ шифрования пары ещё не создан'),
    );
    expect(find.byKey(const ValueKey('sync-outgoing-package')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('settings switches and theme dropdown update preferences', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    addTearDown(h.dispose);
    await pumpScreen(tester, h, const PairSyncScreen());

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings-animations-switch')),
    );
    await tester.pumpAndSettle();
    expect(h.controller.preferences.animationsEnabled, isTrue);
    expect((await h.preferencesStore.read()).animationsEnabled, isTrue);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('settings-haptics-switch')),
    );
    await tester.pumpAndSettle();
    expect(h.controller.preferences.hapticsEnabled, isFalse);
    expect(MotionHaptics.enabled, isFalse);
    expect((await h.preferencesStore.read()).hapticsEnabled, isFalse);

    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-theme-dropdown')),
    );
    await tester.tap(find.byKey(const ValueKey('settings-theme-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тёмная').last);
    await tester.pumpAndSettle();
    expect(h.controller.preferences.themeMode, ThemeMode.dark);
    expect((await h.preferencesStore.read()).themeMode, ThemeMode.dark);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('personal backup creates and restores encrypted output', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret(seed: 31));
    addTearDown(h.dispose);
    await h.controller.addGratitude('Тёплая запись');
    await h.controller.addGratitude('Секрет', isPrivate: true);
    await pumpScreen(tester, h, const PairSyncScreen());

    await tester.ensureVisible(
      find.byKey(const ValueKey('backup-password-field')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('backup-password-field')),
      'strong-password-1',
    );
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('backup-create-button')),
    );
    await tester.pumpAndSettle();

    final outputFinder = find.byKey(const ValueKey('backup-output'));
    expect(outputFinder, findsOneWidget);
    final backup = tester.widget<SelectableText>(outputFinder).data!;
    expect(backup, isNotEmpty);
    expect(backup, isNot(contains('Тёплая запись')));
    expect(backup, isNot(contains('Секрет')));

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('backup-restore-button')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('backup-message'))).data,
      contains('Бэкап восстановлен'),
    );
    await _drain(tester);
  });
}
