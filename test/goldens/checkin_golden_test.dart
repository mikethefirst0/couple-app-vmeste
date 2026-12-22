import 'package:couple_app/features/check_in/check_in_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<TestHarness> _checkInHarness() async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
  );
  await h.controller.saveCheckIn(
    moodScore: 4,
    energyScore: 3,
    note: 'Тёплый вечер вместе',
    shareWithPartner: true,
  );
  return h;
}

void main() {
  testWidgets('check-in screen light golden', (tester) async {
    final h = await _checkInHarness();
    addTearDown(h.dispose);
    await pumpScreen(
      tester,
      h,
      const CheckInScreen(),
      size: const Size(390, 1100),
      themeMode: ThemeMode.light,
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CheckInScreen),
      matchesGoldenFile('light/check_in_screen.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('check-in screen dark golden', (tester) async {
    final h = await _checkInHarness();
    addTearDown(h.dispose);
    await pumpScreen(
      tester,
      h,
      const CheckInScreen(),
      size: const Size(390, 1100),
      themeMode: ThemeMode.dark,
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CheckInScreen),
      matchesGoldenFile('dark/check_in_screen.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
