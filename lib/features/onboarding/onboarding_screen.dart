import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/profile/profile_models.dart';
import '../../core/theme/app_tokens.dart';

/// Three-step consent-first onboarding: name, relationship stage and the
/// shared disclaimer + privacy step that cannot be skipped.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  int _step = 0;
  RelationshipStage _stage = RelationshipStage.dating;
  bool _acceptedDisclaimer = false;
  String? _nameError;
  String? _finishError;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      final name = _nameController.text.trim();
      if (!UserProfile.isValidName(name)) {
        setState(() => _nameError = 'Введите имя (от 2 до 40 символов).');
        return;
      }
      setState(() {
        _nameError = null;
        _step = 1;
      });
      return;
    }
    if (_step == 1) {
      setState(() => _step = 2);
      return;
    }
    _finish();
  }

  void _back() {
    if (_step == 0) return;
    setState(() {
      _finishError = null;
      _step -= 1;
    });
  }

  Future<void> _finish() async {
    if (_saving) return;
    if (!_acceptedDisclaimer) {
      setState(
        () => _finishError =
            'Подтвердите, что понимаете дисклеймер и приватность.',
      );
      return;
    }
    if (!UserProfile.isValidName(_nameController.text)) {
      setState(() {
        _finishError = null;
        _nameError = 'Введите имя (от 2 до 40 символов).';
        _step = 0;
      });
      return;
    }
    setState(() {
      _saving = true;
      _finishError = null;
    });
    try {
      final controller = AppScope.of(context);
      await controller.completeOnboarding(
        name: _nameController.text,
        stage: _stage,
        acceptedDisclaimer: _acceptedDisclaimer,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _finishError = error.toString();
      });
    }
  }

  Widget _stepContent(BuildContext context) {
    final colors = AppColors.of(context);
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Шаг 1 из 3',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Как к вам обращаться?',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Имя нужно только для тёплых подписей внутри вашего общего пространства.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              key: const ValueKey('onboarding-name-field'),
              controller: _nameController,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              onSubmitted: (_) => _next(),
              decoration: InputDecoration(
                labelText: 'Имя',
                hintText: 'Например, Аня',
                errorText: _nameError,
                filled: true,
                fillColor: colors.surfaceElevated,
                border: OutlineInputBorder(borderRadius: AppRadii.cardBorder),
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Шаг 2 из 3',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'На каком вы этапе?',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Это помогает подобрать бережные подсказки. Изменить выбор можно позже.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: RadioGroup<RelationshipStage>(
                groupValue: _stage,
                onChanged: (value) {
                  if (value != null) setState(() => _stage = value);
                },
                child: Column(
                  children: [
                    for (final stage in RelationshipStage.values)
                      RadioListTile<RelationshipStage>(
                        key: ValueKey('onboarding-stage-${stage.name}'),
                        value: stage,
                        title: Text(stage.label),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Шаг 3 из 3',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Важно знать',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Бережно о границах',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '«Вместе» — средство самопомощи и общения для пары. '
                      'Оно не заменяет психотерапию, диагностику или '
                      'экстренную помощь. Если вам тяжело, обратитесь к '
                      'специалисту или в службу поддержки.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Приватность и согласие',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Записи хранятся локально на устройстве. Общий пакет '
                      'для синхронизации шифруется ключом пары (AES-256-GCM) '
                      'и передаётся только выбранным вами способом. Приватные '
                      'записи никогда не попадают в общий пакет. Сопряжение '
                      'происходит только с вашего явного согласия.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              key: const ValueKey('onboarding-consent'),
              value: _acceptedDisclaimer,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) {
                setState(() {
                  _acceptedDisclaimer = value ?? false;
                  if (_acceptedDisclaimer) _finishError = null;
                });
              },
              title: const Text(
                'Я понимаю, что приложение не заменяет терапию, и '
                'согласен(на) на локальное хранение и шифрованную '
                'синхронизацию.',
              ),
            ),
            if (_finishError != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _finishError!,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.isReduced(context);
    final switchDuration = reduced ? Motion.fastFade : Motion.entranceDuration;
    final primaryLabel = _step == 2 ? 'Начать' : 'Далее';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedSwitcher(
                    duration: switchDuration,
                    switchInCurve: Motion.effectsCurve,
                    switchOutCurve: Motion.effectsInCurve,
                    child: KeyedSubtree(
                      key: ValueKey<int>(_step),
                      child: _stepContent(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    key: const ValueKey('onboarding-next'),
                    onPressed: (_step == 2 && (!_acceptedDisclaimer || _saving))
                        ? null
                        : _next,
                    child: Text(primaryLabel),
                  ),
                  if (_step > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: _saving ? null : _back,
                      child: const Text('Назад'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
