import 'package:couple_app/features/dates/important_dates_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

void main() {
  testWidgets('system back on a secondary tab returns to Home', (tester) async {
    final h = await createHarness(
      pairingSecret: testPairingSecret(),
      now: DateTime(2026, 5, 10, 10),
    );
    addTearDown(h.dispose);
    await pumpCoupleApp(tester, h, size: const Size(390, 844));

    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.text('Даты'));
    await tester.pumpAndSettle();
    expect(find.byType(ImportantDatesScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ImportantDatesScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
