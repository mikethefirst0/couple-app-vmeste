import 'package:couple_app/features/sos/sos_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('sos screen ${mode.name} golden', (tester) async {
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await h.controller.startSosSession();
      h.clock.current = h.clock.current.add(const Duration(minutes: 3));
      await pumpScreen(
        tester,
        h,
        const SosScreen(),
        size: const Size(390, 1400),
        themeMode: mode,
        reduceMotion: true,
      );
      await tester.pump(const Duration(milliseconds: 700));
      await expectLater(
        find.byType(SosScreen),
        matchesGoldenFile('${mode.name}/sos_screen.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
