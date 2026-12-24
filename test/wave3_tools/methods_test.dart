import 'package:couple_app/core/tools/couple_methods.dart';
import 'package:couple_app/core/tools/tools_controller.dart';
import 'package:couple_app/features/tools/methods_screen.dart';
import 'package:couple_app/features/tools/tools_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  test('every book has a source url and evidence-tagged methods', () {
    final ids = <String>{};
    for (final b in methodBooks) {
      expect(b.url, startsWith('https://'));
      expect(b.methods, isNotEmpty);
      for (final m in b.methods) {
        expect(ids.add(m.id), isTrue, reason: m.id);
        expect(m.steps, isNotEmpty);
      }
    }
    expect(
      methodBooks.map((b) => b.id),
      containsAll(['eft', 'robinson', 'passion', 'marsvenus']),
    );
  });

  test('lowestAre picks weakest dimension', () {
    expect(lowestAre(arePayload('w', 5, 2, 4)), 'отзывчивость');
    expect(lowestAre({'accessible': 'x'}), isNull);
  });

  test('A.R.E. answers are private and never exported', () async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await h.controller.saveAre(4, 1, 3);
    expect(lowestAre(h.controller.areThisWeek()), 'отзывчивость');
    final exported = await h.dependencies.repository.exportableRecords();
    expect(exported.any((r) => r.id.startsWith('are-')), isFalse);
    await h.dispose();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final entry in {
      'methods': const MethodsLibraryScreen(),
      'hub': const ToolsHubScreen(),
    }.entries) {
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

  testWidgets('A.R.E. save shows peak-end finish', (tester) async {
    final h = await createHarness(pairingSecret: testPairingSecret());
    await pumpScreen(tester, h, const MethodsLibraryScreen());
    await tester.ensureVisible(find.byKey(const ValueKey('are-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('are-save')));
    await tester.pumpAndSettle();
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
