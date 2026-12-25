import 'package:couple_app/core/tools/repair_phrases.dart';
import 'package:couple_app/core/tools/tools_controller.dart';
import 'package:couple_app/features/tools/repair_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  test('repair phrases cover six categories', () {
    expect(repairCategories, hasLength(6));
    expect(allRepairPhrases.length, greaterThan(30));
    expect(repairPhraseFor(3, categoryId: 'stop'), isNotEmpty);
  });

  test(
    'custom items: private by default, shared when asked, deletable',
    () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      final c = h.controller;
      await c.addCustomItem(CustomKinds.feeling, 'вдохновлённая');
      await c.addCustomItem(CustomKinds.fairPlay, 'Выгул собаки', shared: true);
      await c.addCustomItem(
        CustomKinds.loveMap,
        'Парфюм',
        extra: 'секрет',
        shared: false,
      );
      expect(c.customItems(CustomKinds.feeling).single.text, 'вдохновлённая');
      final exported = await h.dependencies.repository.exportableRecords();
      final text = exported.map((r) => r.data.toString()).join();
      expect(text.contains('вдохновлённая'), isFalse);
      expect(text.contains('секрет'), isFalse);
      expect(text.contains('Выгул собаки'), isTrue);
      await c.deleteCustomItem(c.customItems(CustomKinds.feeling).single);
      expect(c.customItems(CustomKinds.feeling), isEmpty);
      await h.dispose();
    },
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('repair screen ${mode.name} a11y textScale 2', (tester) async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        h,
        const RepairPhrasesScreen(),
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
