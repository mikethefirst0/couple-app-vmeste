import 'package:couple_app/features/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<TestHarness> _homeHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
  );
  await h.controller.addGratitude('Спасибо за тёплый вечер');
  h.clock.current = h.clock.current.add(const Duration(minutes: 1));
  await h.controller.addGratitude('Только моя заметка', isPrivate: true);
  await h.controller.saveBatteryLevel(72);
  await h.controller.saveImportantDate(
    title: 'Годовщина знакомства',
    localDate: DateTime(2026, 5, 12),
    reminderDaysBefore: 0,
  );
  return h;
}

void main() {
  testWidgets('home screen light golden', (tester) async {
    final h = await _homeHarness();
    addTearDown(h.dispose);
    await pumpScreen(
      tester,
      h,
      const HomeScreen(),
      size: const Size(390, 2200),
      themeMode: ThemeMode.light,
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('light/home_screen.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('home screen dark golden', (tester) async {
    final h = await _homeHarness();
    addTearDown(h.dispose);
    await pumpScreen(
      tester,
      h,
      const HomeScreen(),
      size: const Size(390, 2200),
      themeMode: ThemeMode.dark,
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('dark/home_screen.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
