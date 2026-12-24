import 'package:couple_app/core/theme/app_tokens.dart';
import 'package:couple_app/features/sos/not_therapy_screen.dart';
import 'package:couple_app/features/sos/sos_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
}

void main() {
  test('sos surfaces keep 4.5:1 text contrast in both themes', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      expect(
        AppGradients.contrastRatio(colors.onSurface, colors.sosSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        AppGradients.contrastRatio(colors.onSurfaceVariant, colors.sosSurface),
        greaterThanOrEqualTo(4.5),
      );
      final fg = sosForegroundOn(colors.sosAccent, colors);
      expect(
        AppGradients.contrastRatio(fg, colors.sosAccent),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('sos screen a11y guidelines ${mode.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
      addTearDown(h.dispose);
      await pumpScreen(tester, h, const SosScreen(), themeMode: mode);
      await _expectGuidelines(tester);
      await h.controller.startSosSession();
      await tester.pump();
      await _expectGuidelines(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    });

    testWidgets('not therapy screen a11y guidelines ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final h = await createHarness();
      addTearDown(h.dispose);
      await pumpScreen(tester, h, const NotTherapyScreen(), themeMode: mode);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await _expectGuidelines(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
    });
  }

  testWidgets('sos screen at 200% text scale has no overflow', (tester) async {
    final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
    addTearDown(h.dispose);
    await h.controller.startSosSession();
    await pumpScreen(tester, h, const SosScreen(), textScale: 2.0);
    expect(tester.takeException(), isNull);
    final scroll = find.byKey(const ValueKey('sos-scroll'));
    for (var i = 0; i < 30; i++) {
      await tester.drag(scroll, const Offset(0, -400));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sos disableAnimations leaves no running tickers', (
    tester,
  ) async {
    final h = await createHarness(now: DateTime.utc(2026, 5, 10, 10));
    addTearDown(h.dispose);
    await h.controller.startSosSession();
    await pumpScreen(tester, h, const SosScreen(), reduceMotion: true);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
