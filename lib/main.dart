import 'package:material_ui/material_ui.dart';

import 'app/app_controller.dart';
import 'app/app_dependencies.dart';
import 'app/couple_app.dart';
import 'core/motion/motion.dart';
import 'core/theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.home, this.controller, this.dependencies});

  /// Legacy spike/preview entry point. When provided, the old MaterialApp shell
  /// wraps [home]; by default the Wave 1 local-first app is shown.
  final Widget? home;
  final AppController? controller;
  final AppDependencies? dependencies;

  @override
  Widget build(BuildContext context) {
    if (home != null) {
      return MaterialApp(
        title: 'Вместе',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) => MotionLifecycle(child: child!),
        home: home,
      );
    }
    return CoupleApp(controller: controller, dependencies: dependencies);
  }
}

class MotionSpikeScreen extends StatefulWidget {
  const MotionSpikeScreen({super.key});

  @override
  State<MotionSpikeScreen> createState() => _MotionSpikeScreenState();
}

class _MotionSpikeScreenState extends State<MotionSpikeScreen> {
  bool _expanded = false;

  void _addWarmth() {
    setState(() {
      _expanded = !_expanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Вместе'),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Motion.entrance(
              context,
              0,
              Text(
                'Маленькие шаги\nнавстречу друг другу',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700, height: 1.15),
              ),
            ),
            const SizedBox(height: 12),
            Motion.entrance(
              context,
              1,
              Text(
                'Тепло растёт из простых моментов вместе.',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 32),
            Motion.entrance(
              context,
              2,
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Дерево тепла',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Semantics(
                          label: 'Пробная пружинная анимация',
                          value: _expanded ? 'Увеличено' : 'Исходный размер',
                          child: Motion.scale(
                            context: context,
                            value: _expanded ? 1.08 : 0.9,
                            child: Container(
                              width: 148,
                              height: 148,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5EEE6),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.park_rounded,
                                size: 84,
                                color: const Color(0xFF5B8269),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Каждый добрый жест помогает ему расти.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _addWarmth,
                          icon: const Icon(Icons.favorite_rounded),
                          label: const Text('Проверить пружину'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Пружина Motor · эффекты flutter_animate',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            const Text(
              'Пробный экран фазы 01. Данные и награды не сохраняются.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
