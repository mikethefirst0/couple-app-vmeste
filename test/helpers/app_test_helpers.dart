import 'package:couple_app/app/app_controller.dart';
import 'package:couple_app/app/app_dependencies.dart';
import 'package:couple_app/app/app_scope.dart';
import 'package:couple_app/app/couple_app.dart';
import 'package:couple_app/core/motion/motion.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:couple_app/core/preferences/app_preferences.dart';
import 'package:couple_app/core/profile/profile_models.dart';
import 'package:couple_app/core/profile/profile_store.dart';
import 'package:couple_app/core/theme/app_theme.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class MutableClock {
  MutableClock(this.current);

  DateTime current;

  DateTime call() => current;
}

PairingSecret testPairingSecret({
  String pairId = 'pair-1',
  String memberId = 'me-1',
  String? displayName = 'Аня',
  String? partnerMemberId = 'partner-1',
  String? partnerDisplayName = 'Миша',
  int seed = 1,
}) {
  return PairingSecret(
    pairId: pairId,
    memberId: memberId,
    displayName: displayName,
    partnerMemberId: partnerMemberId,
    partnerDisplayName: partnerDisplayName,
    keyBytes: List.unmodifiable(
      List.generate(32, (index) => (index * 7 + seed) % 256),
    ),
  );
}

UserProfile testProfile({
  String memberId = 'me-1',
  String name = 'Аня',
  RelationshipStage stage = RelationshipStage.dating,
  DateTime? acceptedAtUtc,
}) {
  return UserProfile(
    memberId: memberId,
    name: name,
    stage: stage,
    onboardingComplete: true,
    disclaimerAccepted: true,
    disclaimerAcceptedAtUtc: acceptedAtUtc ?? DateTime.utc(2026, 5, 1),
  );
}

class TestHarness {
  TestHarness({
    required this.dependencies,
    required this.controller,
    required this.clock,
    required this.profileStore,
    required this.preferencesStore,
    required this.pairingStore,
  });

  final AppDependencies dependencies;
  final AppController controller;
  final MutableClock clock;
  final InMemoryProfileStore profileStore;
  final InMemoryAppPreferencesStore preferencesStore;
  final InMemoryPairingStore pairingStore;

  Future<void> dispose() async {
    controller.dispose();
    await dependencies.close();
  }
}

Future<TestHarness> createHarness({
  DateTime? now,
  bool onboarded = true,
  UserProfile? profile,
  PairingSecret? pairingSecret,
  AppPreferences preferences = const AppPreferences(animationsEnabled: false),
  String memberId = 'me-1',
  String name = 'Аня',
  RelationshipStage stage = RelationshipStage.dating,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final clock = MutableClock(now ?? DateTime(2026, 5, 10, 10));
  final resolvedProfile = onboarded
      ? (profile ??
            testProfile(
              memberId: memberId,
              name: name,
              stage: stage,
              acceptedAtUtc: clock.current.toUtc(),
            ))
      : profile;
  final profileStore = InMemoryProfileStore(resolvedProfile);
  final prefsStore = InMemoryAppPreferencesStore(preferences);
  final pairStore = InMemoryPairingStore(pairingSecret);
  final deps = memoryDependencies(
    executor: DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
    pairingStore: pairStore,
    profileStore: profileStore,
    preferencesStore: prefsStore,
    now: clock.call,
  );
  final controller = AppController(dependencies: deps);
  await controller.initialize();
  return TestHarness(
    dependencies: deps,
    controller: controller,
    clock: clock,
    profileStore: profileStore,
    preferencesStore: prefsStore,
    pairingStore: pairStore,
  );
}

void configureTestView(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps the full app (theme, reduce motion policy, lifecycle wrapper, routes).
Future<void> pumpCoupleApp(
  WidgetTester tester,
  TestHarness harness, {
  Size size = const Size(390, 844),
}) async {
  configureTestView(tester, size: size);
  // Tear down any previous harness tree so state (scroll, snackbars, sheets)
  // never leaks between injected controllers.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pumpWidget(CoupleApp(controller: harness.controller));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

/// Pumps a single screen inside the app theme and controller scope.
Future<void> pumpScreen(
  WidgetTester tester,
  TestHarness harness,
  Widget screen, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool reduceMotion = true,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  configureTestView(tester, size: size);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            size: size,
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: MotionLifecycle(child: child!),
        );
      },
      home: AppScope(
        controller: harness.controller,
        child: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}
