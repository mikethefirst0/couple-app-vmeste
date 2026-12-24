import 'dart:io';

import 'package:couple_app/core/dates/date_ideas.dart';
import 'package:couple_app/features/date_ideas/date_ideas_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
}

void main() {
  final ideas = DateIdeaItem.parseList(File(dateIdeasAsset).readAsStringSync());

  Future<TestHarness> withMatch() async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await h.dependencies.repository.createDateMatch(
      id: 'match-a11y',
      authorDeviceId: 'me-1',
      ideaId: ideas.first.id,
      matchedAtUtc: h.clock.current.toUtc(),
    );
    await h.controller.refresh();
    return h;
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('date ideas screen a11y guidelines ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await withMatch();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        DateIdeasScreen(ideas: ideas),
        size: const Size(390, 1600),
        themeMode: mode,
      );
      await _expectGuidelines(tester);
      await tester.tap(find.textContaining('Совпадения'));
      await tester.pump();
      await _expectGuidelines(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    });

    testWidgets('home with sos and quick actions a11y ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      await pumpScreen(tester, h, const HomeScreen(), themeMode: mode);
      await _expectGuidelines(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    });
  }

  testWidgets('date ideas at 200% text scale has no overflow', (tester) async {
    final h = await withMatch();
    addTearDown(h.dispose);
    await pumpScreen(tester, h, DateIdeasScreen(ideas: ideas), textScale: 2.0);
    expect(tester.takeException(), isNull);
    final scroll = find.byKey(const ValueKey('date-ideas-scroll'));
    for (var i = 0; i < 20; i++) {
      await tester.drag(scroll, const Offset(0, -400));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('date ideas disableAnimations leaves no running tickers', (
    tester,
  ) async {
    final h = await withMatch();
    addTearDown(h.dispose);
    await pumpScreen(tester, h, DateIdeasScreen(ideas: ideas));
    await tester.tap(find.textContaining('Совпадения'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byKey(const ValueKey('match-badge')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
