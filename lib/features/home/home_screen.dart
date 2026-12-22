import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/battery_gauge.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/gradient_card.dart';
import '../../shared/widgets/growth_tree.dart';
import 'ambient_header.dart';

/// Main "Сегодня" screen: ambient header, warmth tree, battery of the day,
/// quick gratitude input, nearest important date and reminders.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _gratitudeController = TextEditingController();
  final FocusNode _gratitudeFocus = FocusNode();
  bool _privateGratitude = false;
  bool _savingGratitude = false;
  double? _batteryDraft;
  String? _gratitudeError;

  @override
  void dispose() {
    _gratitudeController.dispose();
    _gratitudeFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  Future<void> _submitGratitude() async {
    if (_savingGratitude) return;
    final text = _gratitudeController.text.trim();
    if (text.isEmpty) {
      setState(() => _gratitudeError = 'Напишите пару слов благодарности.');
      return;
    }
    setState(() {
      _savingGratitude = true;
      _gratitudeError = null;
    });
    try {
      await AppScope.of(context)
          .addGratitude(text, isPrivate: _privateGratitude);
      if (!mounted) return;
      _gratitudeController.clear();
      setState(() {
        _savingGratitude = false;
        _privateGratitude = false;
      });
      _showMessage('Благодарность сохранена');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _savingGratitude = false;
        _gratitudeError = error is ArgumentError
            ? '${error.message}'
            : 'Не удалось сохранить запись. Попробуйте ещё раз.';
      });
    }
  }

  Future<void> _saveBattery(double fraction) async {
    setState(() => _batteryDraft = fraction);
    try {
      await AppScope.of(context).saveBatteryLevel((fraction * 100).round());
      if (!mounted) return;
      setState(() => _batteryDraft = null);
    } catch (_) {
      if (!mounted) return;
      setState(() => _batteryDraft = null);
      _showMessage('Не удалось сохранить батарейку дня');
    }
  }

  void _openJournal() {
    Navigator.of(context).pushNamed(AppRoutes.gratitudes);
  }

  void _openDates() {
    Navigator.of(context).pushNamed(AppRoutes.dates);
  }

  void _openSync() {
    Navigator.of(context).pushNamed(AppRoutes.sync);
  }

  void _focusGratitude() {
    _gratitudeFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final nowLocal = controller.now.toLocal();
    final timeOfDay = AmbientTimeOfDay.at(nowLocal);
    final ownFraction = (_batteryDraft ?? controller.ownBatteryLevel / 100)
        .clamp(0.0, 1.0);
    final partnerBattery = controller.partnerLatestBattery;
    final nearest = controller.nearestImportantDate;
    final gratitudes = controller.gratitudes;
    final dueReminders = controller.dueReminders;

    final children = <Widget>[];
    var entranceIndex = 0;

    void addBlock(Widget child, {bool animate = true}) {
      children.add(
        animate ? Motion.entrance(context, entranceIndex++, child) : child,
      );
    }

    final name = controller.profile?.name.trim();
    final headerTitle = (name == null || name.isEmpty)
        ? 'Тёплое место для вас двоих'
        : 'Здравствуйте, $name';
    final headerSubtitle =
        'Маленькие шаги навстречу друг другу важнее больших рывков.';
    final partnerStatus = controller.isPaired
        ? 'Вы рядом с ${controller.partnerLabel}'
        : 'Пока без пары — пригласите партнёра, когда будете готовы';

    addBlock(
      AmbientHeader(
        key: const ValueKey('home-ambient-header'),
        timeOfDay: timeOfDay,
        batteryLevel: ownFraction,
        title: headerTitle,
        subtitle: headerSubtitle,
        status: partnerStatus,
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));
    entranceIndex++;

    if (!controller.isPaired) {
      addBlock(
        Card(
          key: const ValueKey('home-unpaired-banner'),
          color: colors.surfaceTinted,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Пригласите партнёра',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Пара создаётся по QR-коду или коду для LDR. Общий ключ '
                  'шифрования останется только на ваших устройствах.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  key: const ValueKey('home-pair-button'),
                  onPressed: _openSync,
                  child: const Text('Сопрячь пару'),
                ),
              ],
            ),
          ),
        ),
      );
      children.add(const SizedBox(height: AppSpacing.md));
    }

    if (dueReminders.isNotEmpty) {
      final due = dueReminders.first;
      addBlock(
        Card(
          key: const ValueKey('home-due-reminder'),
          color: colors.surfaceTinted,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Напоминание о дате',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  due.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${formatCountdownDays(due.daysUntilOccurrence)} · '
                  '${formatLocalDate(due.occurrenceLocal)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => controller.dismissReminder(due.key),
                    child: const Text('Понятно, спасибо'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      children.add(const SizedBox(height: AppSpacing.md));
    }

    // Warmth tree.
    addBlock(
      Card(
        key: const ValueKey('home-warmth-card'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Дерево тепла',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Оно растёт от тёплых моментов и никогда не увядает за пропуски.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: GrowthTreeView(
                  stage: controller.growthStage,
                  size: const Size(210, 210),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Тёплых шагов: ${controller.warmthPoints}',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (controller.nextWarmthGoal != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'До следующей стадии осталось '
                  '${controller.nextWarmthGoal! - controller.warmthPoints}.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));

    // Battery of the day.
    addBlock(
      Card(
        key: const ValueKey('home-battery-card'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Батарейка дня',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Отметьте, сколько у вас сегодня сил. Это бережный ориентир, '
                'а не оценка.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.md,
                children: [
                  BatteryGauge(
                    key: const ValueKey('own-battery-gauge'),
                    value: ownFraction,
                    label: 'Батарейка дня',
                    onChanged: (value) {
                      setState(() => _batteryDraft = value);
                    },
                    onChangeEnd: _saveBattery,
                  ),
                  if (controller.isPaired && partnerBattery != null)
                    BatteryGauge(
                      key: const ValueKey('partner-battery-gauge'),
                      value: partnerBattery.fraction,
                      size: const Size(112, 168),
                      label: 'Батарейка партнёра',
                    ),
                ],
              ),
              if (controller.isPaired && partnerBattery == null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${controller.partnerLabel} ещё не отметил(а) батарейку сегодня.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));

    // Quick gratitude.
    addBlock(
      Card(
        key: const ValueKey('home-gratitude-card'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Быстрая благодарность',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const ValueKey('home-gratitude-field'),
                controller: _gratitudeController,
                focusNode: _gratitudeFocus,
                maxLength: 280,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                onChanged: (_) {
                  if (_gratitudeError != null) {
                    setState(() => _gratitudeError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'За что вы благодарны?',
                  hintText: 'Например, за тёплое сообщение утром',
                  errorText: _gratitudeError,
                  filled: true,
                  fillColor: colors.surfaceBase,
                  border: OutlineInputBorder(borderRadius: AppRadii.cardBorder),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              SwitchListTile(
                key: const ValueKey('home-gratitude-private'),
                value: _privateGratitude,
                onChanged: (value) {
                  setState(() => _privateGratitude = value);
                },
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Только для меня',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Приватная запись не попадёт в общий пакет синхронизации.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                key: const ValueKey('home-gratitude-submit'),
                onPressed: _savingGratitude ? null : _submitGratitude,
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('Сохранить благодарность'),
              ),
            ],
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));

    // Gratitude feed preview or empty state.
    if (gratitudes.isEmpty) {
      addBlock(
        Card(
          key: const ValueKey('home-empty-feed'),
          child: EmptyState(
            title: 'Лента пока пустая',
            message: 'Начните с одного маленького тёплого слова друг другу.',
            actionLabel: 'Написать первую благодарность',
            onAction: _focusGratitude,
          ),
        ),
      );
    } else {
      addBlock(
        Column(
          key: const ValueKey('home-feed-preview'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Text(
                  'Последние благодарности',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  key: const ValueKey('home-open-journal'),
                  onPressed: _openJournal,
                  child: const Text('Весь дневник'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final item in gratitudes.take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.text,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              controller.isMine(item.authorId)
                                  ? 'Вы'
                                  : controller.partnerLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (item.isPrivate)
                              Wrap(
                                spacing: 4,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 14,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  Text(
                                    'Только для меня',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    children.add(const SizedBox(height: AppSpacing.md));

    // Nearest important date.
    if (nearest != null) {
      final date = nearest.date;
      addBlock(
        GradientCard(
          key: const ValueKey('home-nearest-date'),
          gradient: AppGradients.reward,
          onTap: _openDates,
          semanticLabel:
              'Ближайшая важная дата: ${date.title}, '
              '${formatCountdownDays(nearest.daysUntil)}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.event_rounded, color: Colors.white),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Ближайшая дата',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                date.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${formatCalendarDate(date.dateUtc)} · '
                '${formatCountdownDays(nearest.daysUntil)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      addBlock(
        Card(
          key: const ValueKey('home-no-date'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Важные даты',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Добавьте день рождения, годовщину или другую важную дату — '
                  'приложение напомнит о ней заранее.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const ValueKey('home-add-date'),
                  onPressed: _openDates,
                  icon: const Icon(Icons.event_available_rounded),
                  label: const Text('Добавить дату'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    children.add(const SizedBox(height: AppSpacing.xl));

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const ValueKey('home-scroll'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
