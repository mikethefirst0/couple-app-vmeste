import 'package:couple_app/core/tools/couple_methods.dart';
import 'package:couple_app/core/tools/tools_controller.dart';
import 'package:couple_app/features/tools/methods_screen.dart';
import 'package:couple_app/features/tools/tools_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  test('every tool has benefit, action, steps and a source url', () {
    final ids = <String>{};
    for (final t in coupleTools) {
      expect(ids.add(t.id), isTrue, reason: t.id);
      expect(t.benefit, isNotEmpty);
      expect(t.action, isNotEmpty);
      expect(t.steps, isNotEmpty);
      expect(t.source.url, startsWith('https://'));
    }
    final adult = coupleTools.where((t) => t.adult).map((t) => t.id);
    expect(
      adult,
      containsAll([
        'rob-spoon-tune',
        'rob-electric',
        'sex-gas-brake',
        'sex-responsive',
        'sex-sensate',
        'sex-her-first',
        'sex-yes-no-maybe',
      ]),
    );
    expect(
      coupleTools.where((t) => t.adult).every((t) => t.caution != null),
      isTrue,
    );
  });

  test('lowestAre picks weakest dimension', () {
    expect(lowestAre(arePayload('w', 5, 2, 4)), 'отзывчивость');
    expect(lowestAre({'accessible': 'x'}), isNull);
  });

  test('A.R.E. answers and 18+ flag are private', () async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await h.controller.saveAre(4, 1, 3);
    await h.controller.confirmAdult();
    expect(h.controller.adultConfirmed, isTrue);
    expect(lowestAre(h.controller.areThisWeek()), 'отзывчивость');
    final exported = await h.dependencies.repository.exportableRecords();
    expect(
      exported.any((r) => r.id.startsWith('are-') || r.id.startsWith('adult-')),
      isFalse,
    );
    await h.dispose();
  });

  final screens = <String, Widget>{
    'hub': const ToolsHubScreen(),
    'tool-cycle': const CoupleToolScreen(toolId: 'eft-cycle'),
    'tool-are': const CoupleToolScreen(toolId: 'eft-are'),
    'adult-gate': const AdultToolsScreen(),
  };
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} ${mode.name} a11y textScale 2', (tester) async {
        final h = await createHarness(pairingSecret: testPairingSecret());
        final handle = tester.ensureSemantics();
        await pumpScreen(
          tester,
          h,
          entry.value,
          themeMode: mode,
          textScale: 2.0,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await h.dispose();
      });
    }
  }

  testWidgets('one button starts guided steps and ends on a finish screen', (
    tester,
  ) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const CoupleToolScreen(toolId: 'mv-pause'));
    expect(find.byKey(const ValueKey('tool-action')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tool-action')));
    await tester.pumpAndSettle();
    final steps = coupleToolById('mv-pause')!.steps.length;
    for (var i = 0; i < steps; i++) {
      expect(find.byKey(ValueKey('tool-step-$i')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tool-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('tool-done')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await h.dispose();
  });

  test('novelty and play tools exist and are not adult', () {
    for (final id in [
      'play-novel-7',
      'play-game-night',
      'play-art-date',
      'play-new-place',
    ]) {
      final t = coupleToolById(id);
      expect(t, isNotNull, reason: id);
      expect(t!.adult, isFalse);
    }
  });

  testWidgets('hub shows novelty section and opens the tool', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const ToolsHubScreen());
    final tile = find.byKey(const ValueKey('tool-play-novel-7'));
    await tester.scrollUntilVisible(tile, 200);
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('7 минут нового'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    await h.dispose();
  });

  test('money tools exist, are not adult and cite Dew 2012', () {
    for (final id in ['money-date', 'money-personal', 'money-values']) {
      final t = coupleToolById(id)!;
      expect(t.adult, isFalse);
      expect(t.source.url, 'https://doi.org/10.1111/j.1741-3729.2012.00715.x');
    }
  });

  testWidgets('hub shows money section and opens the tool', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const ToolsHubScreen());
    final tile = find.byKey(const ValueKey('tool-money-date'));
    await tester.scrollUntilVisible(tile, 200);
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Денежное свидание'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    await h.dispose();
  });

  testWidgets('18+ tools hidden until confirmed', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const AdultToolsScreen());
    expect(find.byKey(const ValueKey('tool-rob-electric')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('adult-confirm')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tool-rob-electric')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await h.dispose();
  });

  testWidgets('A.R.E. save shows peak-end finish', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const CoupleToolScreen(toolId: 'eft-are'));
    await tester.tap(find.byKey(const ValueKey('tool-action')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('are-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('are-save')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('are-done'), skipOffstage: false),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await h.dispose();
  });
}
