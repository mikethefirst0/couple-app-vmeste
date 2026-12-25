import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/motion/motion.dart';
import '../core/theme/app_theme.dart';
import '../features/check_in/check_in_screen.dart';
import '../features/date_ideas/date_ideas_screen.dart';
import '../features/dates/important_dates_screen.dart';
import '../features/gratitude/gratitude_journal_screen.dart';
import '../features/home/home_screen.dart';
import '../features/nvc/nvc_trainer_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/pair_sync/pair_sync_screen.dart';
import '../features/sos/not_therapy_screen.dart';
import '../features/sos/sos_screen.dart';
import 'app_controller.dart';
import 'app_dependencies.dart';
import 'app_routes.dart';
import '../features/love_maps/love_map_tab.dart';
import '../features/tools/methods_screen.dart';
import '../features/tools/repair_screen.dart';
import '../features/tools/tools_screens.dart';
import 'app_scope.dart';

/// Root widget. Accepts an injected controller/dependencies for tests; the
/// default local path uses the real database and secure storage.
class CoupleApp extends StatefulWidget {
  const CoupleApp({super.key, this.controller, this.dependencies});

  final AppController? controller;
  final AppDependencies? dependencies;

  @override
  State<CoupleApp> createState() => _CoupleAppState();
}

class _CoupleAppState extends State<CoupleApp> {
  late final AppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = AppController(
        dependencies: widget.dependencies ?? AppDependencies.local(),
      );
      _ownsController = true;
    }
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  Widget _home() {
    if (!_controller.initialized) {
      return const Scaffold(body: Center(child: Text('Загрузка…')));
    }
    if (_controller.initializationError != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Не удалось загрузить локальные данные: '
                '${_controller.initializationError}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }
    if (!_controller.isOnboardingComplete) {
      return const OnboardingScreen();
    }
    return const AppShell();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final preferences = _controller.preferences;
          return MaterialApp(
            title: 'Вместе',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: preferences.themeMode,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final reduceMotion =
                  media.disableAnimations || !preferences.animationsEnabled;
              return MediaQuery(
                data: media.copyWith(disableAnimations: reduceMotion),
                child: MotionLifecycle(child: child ?? const SizedBox.shrink()),
              );
            },
            home: _home(),
            routes: {
              AppRoutes.onboarding: (_) => const OnboardingScreen(),
              AppRoutes.home: (_) => const AppShell(initialIndex: 0),
              AppRoutes.loveMaps: (_) => const AppShell(initialIndex: 2),
              AppRoutes.dates: (_) => const ImportantDatesPage(),
              AppRoutes.sync: (_) => const AppShell(initialIndex: 3),
              AppRoutes.gratitudes: (_) => const GratitudeJournalScreen(),
              AppRoutes.checkIn: (_) => const CheckInScreen(),
              AppRoutes.nvcTrainer: (_) => const NvcTrainerScreen(),
              AppRoutes.sos: (_) => const SosScreen(),
              AppRoutes.dateIdeas: (_) => const DateIdeasScreen(),
              AppRoutes.sosStart: (_) => const SosScreen(autoStart: true),
              AppRoutes.notTherapy: (_) => const NotTherapyScreen(),
              AppRoutes.tools: (_) => const AppShell(initialIndex: 1),
              AppRoutes.toolProfile: (_) => const PartnerProfileScreen(),
              AppRoutes.toolLoveLanguages: (_) => const LoveLanguagesScreen(),
              AppRoutes.toolNvcVocab: (_) => const NvcVocabularyScreen(),
              AppRoutes.toolFairPlay: (_) => const FairPlayScreen(),
              AppRoutes.toolAdult: (_) => const AdultToolsScreen(),
              AppRoutes.toolRepair: (_) => const RepairPhrasesScreen(),
            },
          );
        },
      ),
    );
  }
}

/// Four-tab shell: Сегодня, Инструменты, Карта, Пара.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, 3);
  }

  void _select(int next) {
    if (_index == next) return;
    unawaited(MotionHaptics.selectionClick());
    setState(() => _index = next);
  }

  Widget _screen() {
    switch (_index) {
      case 1:
        return const ToolsHubScreen();
      case 2:
        return const LoveMapTab();
      case 3:
        return const PairSyncScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFirstRoute = ModalRoute.of(context)?.isFirst ?? true;
    return PopScope(
      // On the root route, system Back from a secondary tab returns to Home
      // instead of closing the app. Pushed tab routes still pop normally.
      canPop: !isFirstRoute || _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_index != 0) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        body: _screen(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.wb_sunny_outlined),
              selectedIcon: Icon(Icons.wb_sunny_rounded),
              label: 'Сегодня',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome_rounded),
              label: 'Инструменты',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Карта',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_outline_rounded),
              selectedIcon: Icon(Icons.favorite_rounded),
              label: 'Пара',
            ),
          ],
        ),
      ),
    );
  }
}

/// «Важные даты» as a pushed tool page.
class ImportantDatesPage extends StatelessWidget {
  const ImportantDatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Важные даты')),
      body: const ImportantDatesScreen(),
    );
  }
}
