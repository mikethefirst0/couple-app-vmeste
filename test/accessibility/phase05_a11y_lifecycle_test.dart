import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/preferences/app_preferences.dart';
import 'package:couple_app/features/dates/important_dates_screen.dart';
import 'package:couple_app/features/gratitude/gratitude_journal_screen.dart';
import 'package:couple_app/features/home/home_screen.dart';
import 'package:couple_app/features/love_maps/love_maps_screen.dart';
import 'package:couple_app/features/onboarding/onboarding_screen.dart';
import 'package:couple_app/features/pair_sync/pair_sync_screen.dart';
import 'package:couple_app/shared/widgets/ring_timer.dart';
import 'package:couple_app/features/home/ambient_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_test_helpers.dart';

class _ScreenCase {
  const _ScreenCase({
    required this.name,
    required this.build,
    required this.size,
    this.onboarded = true,
  });

  final String name;
  final Widget Function() build;
  final Size size;
  final bool onboarded;
}

Future<TestHarness> _seededHarness({bool animationsEnabled = false}) async {
  final h = await createHarness(
    pairingSecret: testPairingSecret(),
    now: DateTime(2026, 5, 10, 10),
    preferences: AppPreferences(animationsEnabled: animationsEnabled),
  );
  await h.controller.addGratitude('Спасибо за тёплый вечер');
  await h.controller.addGratitude('Только моя заметка', isPrivate: true);
  await h.controller.saveBatteryLevel(70);
  await h.controller.saveImportantDate(
    title: 'Годовщина знакомства',
    localDate: DateTime(2026, 5, 12),
    reminderDaysBefore: 3,
  );
  await h.controller.saveLoveMapAnswer('lm-01', 'Мой тёплый ответ');
  return h;
}

void main() {
  tearDown(() {
    MotionHaptics.enabled = true;
  });

  group('disableAnimations across all Wave 1 screens', () {
    final screens = <_ScreenCase>[
      _ScreenCase(
        name: 'onboarding',
        build: () => const OnboardingScreen(),
        size: const Size(390, 1800),
        onboarded: false,
      ),
      _ScreenCase(
        name: 'home',
        build: () => const HomeScreen(),
        size: const Size(390, 2400),
      ),
      _ScreenCase(
        name: 'love maps',
        build: () => const LoveMapsScreen(),
        size: const Size(390, 1600),
      ),
      _ScreenCase(
        name: 'gratitude journal',
        build: () => const GratitudeJournalScreen(),
        size: const Size(390, 1600),
      ),
      _ScreenCase(
        name: 'important dates',
        build: () => const ImportantDatesScreen(),
        size: const Size(390, 1800),
      ),
      _ScreenCase(
        name: 'pair sync',
        build: () => const PairSyncScreen(),
        size: const Size(390, 3200),
      ),
    ];

    for (final screen in screens) {
      testWidgets('${screen.name} renders statically and leaves no tickers', (
        tester,
      ) async {
        final h = screen.onboarded
            ? await _seededHarness()
            : await createHarness(onboarded: false);
        addTearDown(h.dispose);
        await pumpScreen(
          tester,
          h,
          screen.build(),
          size: screen.size,
          reduceMotion: true,
        );
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(Scaffold).first);
        expect(Motion.isReduced(context), isTrue);
        expect(tester.takeException(), isNull);

        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
      });
    }
  });

  group('ticker lifecycle', () {
    testWidgets(
      'home ambient ticker stops in background, resumes and is disposed',
      (tester) async {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        addTearDown(() {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
        });
        final h = await _seededHarness(animationsEnabled: true);
        addTearDown(h.dispose);

        // The greeting header left Home; its ticker contract is checked on
        // the widget itself inside the app-wide MotionLifecycle.
        configureTestView(tester, size: const Size(390, 900));
        await tester.pumpWidget(
          MaterialApp(
            home: MotionLifecycle(
              child: Scaffold(
                body: AmbientHeader(
                  key: const ValueKey('home-ambient-header'),
                  timeOfDay: AmbientTimeOfDay.at(h.clock.current),
                  batteryLevel: 0.6,
                  title: 'Тест',
                  subtitle: 'Тест',
                  status: 'Тест',
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));

        expect(
          find.byKey(const ValueKey('home-ambient-header')),
          findsOneWidget,
        );
        final homeContext = tester.element(find.byType(AmbientHeader));
        expect(Motion.isReduced(homeContext), isFalse);
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();
        expect(TickerMode.valuesOf(homeContext).enabled, isFalse);
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.binding.transientCallbackCount, 0);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        await tester.pump();
        expect(TickerMode.valuesOf(homeContext).enabled, isFalse);
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.binding.transientCallbackCount, 0);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        expect(TickerMode.valuesOf(homeContext).enabled, isFalse);
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.binding.transientCallbackCount, 0);

        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(TickerMode.valuesOf(homeContext).enabled, isTrue);
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ring timer disposes its AnimationController on unmount', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RingTimer.preset(
                preset: RingTimerPreset.kiss,
                autoStart: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
