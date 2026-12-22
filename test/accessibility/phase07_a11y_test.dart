import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/theme/app_tokens.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:couple_app/features/pair_sync/pair_sync_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<TestHarness> _seededHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
  );
  await h.controller.addGratitude('Спасибо за тёплый вечер');
  await h.controller.saveImportantDate(
    title: 'Годовщина знакомства',
    localDate: DateTime(2026, 5, 12),
    reminderDaysBefore: 3,
  );
  return h;
}

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('home due reminder meets contrast in ${mode.name} theme', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await _seededHarness();
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const HomeScreen(),
        size: const Size(390, 2600),
        themeMode: mode,
      );
      await tester.pumpAndSettle();

      expect(find.text('Напоминание о дате'), findsOneWidget);
      final colors = mode == ThemeMode.light ? AppColors.light : AppColors.dark;
      final label = tester.widget<Text>(find.text('Напоминание о дате'));
      final ratio = AppGradients.contrastRatio(
        label.style!.color!,
        colors.surfaceTinted,
      );
      expect(ratio, greaterThanOrEqualTo(4.5));

      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pair sync success message meets contrast in ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness(
        pairingSecret: testPairingSecret(),
        now: DateTime(2026, 5, 10, 10),
      );
      addTearDown(h.dispose);
      await pumpScreen(
        tester,
        h,
        const PairSyncScreen(),
        size: const Size(390, 3200),
        themeMode: mode,
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('backup-password-field')),
        'strong-password-1',
      );
      final createButton = find.byKey(const ValueKey('backup-create-button'));
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final messageFinder = find.byKey(const ValueKey('backup-message'));
      expect(messageFinder, findsOneWidget);
      final colors = mode == ThemeMode.light ? AppColors.light : AppColors.dark;
      final message = tester.widget<Text>(messageFinder);
      final ratio = AppGradients.contrastRatio(
        message.style!.color!,
        colors.surfaceElevated,
      );
      expect(ratio, greaterThanOrEqualTo(4.5));

      await _expectGuidelines(tester);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
