import 'package:couple_app/core/tools/tools_controller.dart';
import 'package:couple_app/features/home/today_wants_card.dart';
import 'package:couple_app/features/tools/tools_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<void> _a11yCheck(
  WidgetTester tester,
  Widget screen,
  ThemeMode mode,
) async {
  final h = await createHarness(pairingSecret: testPairingSecret());
  final handle = tester.ensureSemantics();
  await pumpScreen(tester, h, screen, themeMode: mode, textScale: 2.0);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  handle.dispose();
  await tester.pumpWidget(const SizedBox.shrink());
  await h.dispose();
}

void main() {
  group('today wants', () {
    test('saved wants are mine, not partner', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await h.controller.saveTodayWants({'Обнимашки', 'Прогулка вдвоём'});
      expect(h.controller.todayWants(mine: true), {
        'Обнимашки',
        'Прогулка вдвоём',
      });
      expect(h.controller.todayWants(mine: false), isEmpty);
    });

    test('wants reset on a new day', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await h.controller.saveTodayWants({'Обнимашки'});
      h.clock.current = h.clock.current.add(const Duration(days: 1));
      expect(h.controller.todayWants(mine: true), isEmpty);
    });

    test('partner wants arrive after sync', () async {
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
      );
      addTearDown(me.dispose);
      addTearDown(partner.dispose);
      await partner.controller.saveTodayWants({'Тишина и покой'});
      final pkg = await partner.controller.exportEncryptedPackage();
      await me.controller.importEncryptedPackageBytes(pkg);
      expect(me.controller.todayWants(mine: false), {'Тишина и покой'});
      expect(me.controller.todayWants(mine: true), isEmpty);
    });

    test('wants are shared (exported)', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await h.controller.saveTodayWants({'Обнимашки'});
      final exported = await h.dependencies.repository.exportableRecords();
      expect(exported.any((r) => r.id.startsWith('wants-')), isTrue);
    });
  });

  group('TodayWantsCard', () {
    testWidgets('tap toggles a want on and off', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      await pumpScreen(
        tester,
        h,
        const SingleChildScrollView(child: TodayWantsCard()),
      );
      final chip = find.byKey(const ValueKey('want-Обнимашки'));
      await tester.tap(chip);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(h.controller.todayWants(mine: true), contains('Обнимашки'));

      await tester.tap(chip);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(h.controller.todayWants(mine: true), isNot(contains('Обнимашки')));
      await tester.pumpWidget(const SizedBox.shrink());
      await h.dispose();
    });

    testWidgets('partner wants line appears after sync', (tester) async {
      late TestHarness me;
      late TestHarness partner;
      await tester.runAsync(() async {
        me = await createHarness(
          pairingSecret: testPairingSecret(
            memberId: 'me-1',
            displayName: 'Аня',
            partnerMemberId: 'partner-1',
            partnerDisplayName: 'Миша',
            seed: 21,
          ),
          memberId: 'me-1',
          name: 'Аня',
        );
        partner = await createHarness(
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
        await partner.controller.saveTodayWants({'Отдохнуть'});
        final pkg = await partner.controller.exportEncryptedPackage();
        await me.controller.importEncryptedPackageBytes(pkg);
      });
      await pumpScreen(
        tester,
        me,
        const SingleChildScrollView(child: TodayWantsCard()),
      );
      await tester.pumpAndSettle();
      final line = find.byKey(const ValueKey('wants-partner'));
      expect(line, findsOneWidget);
      expect(tester.widget<Text>(line).data, contains('Отдохнуть'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        await me.dispose();
        await partner.dispose();
      });
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('card ${mode.name} a11y + textScale 2', (tester) async {
        await _a11yCheck(
          tester,
          const SingleChildScrollView(child: TodayWantsCard()),
          mode,
        );
      });
    }
  });

  group('PartnerPreferenceBoard', () {
    const full = {
      'favoriteFlowers': 'пионы',
      'allergies': 'орехи',
      'drinks': 'раф',
    };

    testWidgets('shows likes as tiles and avoid items separately', (
      tester,
    ) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      await pumpScreen(
        tester,
        h,
        const SingleChildScrollView(
          child: PartnerPreferenceBoard(partner: full),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('пионы'), findsOneWidget);
      expect(find.text('раф'), findsOneWidget);
      expect(find.byKey(const ValueKey('partner-avoid')), findsOneWidget);
      expect(find.textContaining('орехи'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('partner-avoid')),
          matching: find.textContaining('орехи'),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await h.dispose();
    });

    testWidgets('no avoid card without avoid fields', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      await pumpScreen(
        tester,
        h,
        const SingleChildScrollView(
          child: PartnerPreferenceBoard(partner: {'drinks': 'чай'}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('partner-avoid')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await h.dispose();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('board ${mode.name} a11y + textScale 2', (tester) async {
        await _a11yCheck(
          tester,
          const SingleChildScrollView(
            child: PartnerPreferenceBoard(partner: full),
          ),
          mode,
        );
      });
    }
  });
}
