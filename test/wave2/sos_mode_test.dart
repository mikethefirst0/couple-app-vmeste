import 'dart:convert';
import 'dart:io';

import 'package:couple_app/core/sos/sos_models.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/features/sos/not_therapy_screen.dart';
import 'package:couple_app/features/sos/sos_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  group('sos timer', () {
    test('sos timer is derived from endsAtUtc', () async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      final session = await h.controller.startSosSession();
      expect(
        session.endsAtUtc.difference(session.startedAtUtc),
        sosPauseDuration,
      );
      h.clock.current = h.clock.current.add(const Duration(minutes: 5));
      expect(
        h.controller.activeSosSession!.remainingAt(h.controller.now),
        const Duration(minutes: 15),
      );
      // Starting again while running is idempotent.
      final again = await h.controller.startSosSession();
      expect(again.id, session.id);
      h.clock.current = h.clock.current.add(const Duration(minutes: 16));
      expect(h.controller.activeSosSession, isNull);
    });

    testWidgets('sos timer restores after background', (tester) async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await h.controller.startSosSession();
      await pumpScreen(tester, h, const SosScreen());
      expect(find.text('20:00'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      h.clock.current = h.clock.current.add(const Duration(minutes: 7));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('13:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('sos start button begins a pause and finish returns softly', (
      tester,
    ) async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await pumpScreen(tester, h, const SosScreen());
      await tester.tap(find.byKey(const ValueKey('sos-start')));
      await tester.pump();
      await tester.pump();
      expect(h.controller.isSosActive, isTrue);
      expect(find.byKey(const ValueKey('sos-remaining')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('sos-finish')));
      await tester.tap(find.byKey(const ValueKey('sos-finish')));
      await tester.pump();
      await tester.pump();
      expect(h.controller.isSosActive, isFalse);
      expect(find.text('Вернуться к разговору'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('sos timer expiry on screen records completion', (
      tester,
    ) async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await h.controller.startSosSession();
      await pumpScreen(tester, h, const SosScreen());
      await tester.pump(const Duration(seconds: 1));
      h.clock.current = h.clock.current.add(const Duration(minutes: 21));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(h.controller.isSosActive, isFalse);
      expect(h.controller.sosSessions.single.isCompleted, isTrue);
      expect(find.byKey(const ValueKey('sos-return')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('sos reduce motion shows static text countdown', (
      tester,
    ) async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await h.controller.startSosSession();
      await pumpScreen(tester, h, const SosScreen(), reduceMotion: true);
      expect(find.text('вдох 4, выдох 6'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('sos breathing cycle is inhale 4 s and exhale 6 s', () {
      expect(SosBreathState.at(Duration.zero).phase, SosBreathPhase.inhale);
      expect(
        SosBreathState.at(const Duration(milliseconds: 3999)).phase,
        SosBreathPhase.inhale,
      );
      expect(
        SosBreathState.at(const Duration(seconds: 4)).phase,
        SosBreathPhase.exhale,
      );
      expect(
        SosBreathState.at(const Duration(milliseconds: 9999)).phase,
        SosBreathPhase.exhale,
      );
      expect(
        SosBreathState.at(const Duration(seconds: 10)).phase,
        SosBreathPhase.inhale,
      );
      expect(SosBreathState.at(Duration.zero).expansion, closeTo(0, 1e-9));
      expect(
        SosBreathState.at(const Duration(seconds: 4)).expansion,
        closeTo(1, 1e-9),
      );
    });

    test('sos has at least 12 unique repair phrases', () {
      expect(sosRepairPhrases.length, greaterThanOrEqualTo(12));
      expect(sosRepairPhrases.toSet().length, sosRepairPhrases.length);
    });

    test('sos session never leaves the device', () async {
      final h = await createHarness(
        now: DateTime.utc(2026, 5, 10, 10),
        pairingSecret: testPairingSecret(),
      );
      addTearDown(h.dispose);
      final session = await h.controller.startSosSession();
      await h.controller.completeSosSession(session.id);
      final exported = await h.dependencies.repository.exportableRecords();
      expect(
        exported.where((r) => r.entityType == SyncEntityTypes.sosSession),
        isEmpty,
      );
    });
  });

  group('help contacts', () {
    test('contacts file exists, is not empty and has verifiedAt', () {
      final raw = File('assets/help/contacts.json').readAsStringSync();
      final decoded = jsonDecode(raw) as List<dynamic>;
      expect(decoded, isNotEmpty);
      for (final entry in decoded.cast<Map<String, dynamic>>()) {
        for (final key in ['region', 'name', 'phone', 'hours', 'verifiedAt']) {
          expect(entry[key], isA<String>(), reason: key);
          expect((entry[key] as String).trim(), isNotEmpty, reason: key);
        }
      }
      final contacts = HelpContact.parseList(raw);
      final verified = contacts.where((c) => c.isVerified).toList();
      expect(verified.map((c) => c.phone), ['112']);
    });

    testWidgets('not therapy screen shows only verified contacts', (
      tester,
    ) async {
      final h = await createHarness();
      addTearDown(h.dispose);
      await pumpScreen(tester, h, const NotTherapyScreen());
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('help-contact-112')), findsOneWidget);
      expect(find.textContaining('TODO_OWNER_VERIFY'), findsNothing);
      expect(
        find.byKey(const ValueKey('help-contacts-pending')),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
