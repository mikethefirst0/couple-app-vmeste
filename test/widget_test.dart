import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('spring moves and reverses without resetting', (tester) async {
    await tester.pumpWidget(const MyApp(home: MotionSpikeScreen()));
    await tester.pumpAndSettle();
    final tree = find.byIcon(Icons.park_rounded);
    final initialSize = tester.getRect(tree).width;
    await tester.tap(find.text('Проверить пружину'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getRect(tree).width, greaterThan(initialSize));
    await tester.tap(find.text('Проверить пружину'));
    await tester.pumpAndSettle();
    expect(tester.getRect(tree).width, closeTo(initialSize, 0.01));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('background silences tickers and unmount disposes animations', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const MyApp(home: MotionSpikeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить пружину'));
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    final context = tester.element(find.byType(MotionSpikeScreen));
    expect(TickerMode.valuesOf(context).enabled, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(TickerMode.valuesOf(context).enabled, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(TickerMode.valuesOf(context).enabled, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  test('motion physics match blueprint', () {
    expect(Motion.spatialFast.damping, 0.65);
    expect(Motion.spatialFast.stiffness, 800);
    expect(Motion.spatialDefault.damping, 0.78);
    expect(Motion.spatialDefault.stiffness, 380);
    expect(Motion.spatialSlow.damping, 0.85);
    expect(Motion.spatialSlow.stiffness, 200);
    expect(Motion.effectsFast.damping, 1);
    expect(Motion.effectsFast.stiffness, 3800);
    expect(Motion.effectsDefault.damping, 1);
    expect(Motion.effectsDefault.stiffness, 1600);
  });
}
