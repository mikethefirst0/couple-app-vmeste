import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import 'thought_of_day_card.dart';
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

  void _openCheckIn() {
    Navigator.of(context).pushNamed(AppRoutes.checkIn);
  }

  void _openSos() {
    final active = AppScope.read(context).isSosActive;
    Navigator.of(context)
        .pushNamed(active ? AppRoutes.sos : AppRoutes.sosStart);
  }

  void _openNvc() {
    Navigator.of(context).pushNamed(AppRoutes.nvcTrainer);
  }

  void _openDateIdeas() {
    Navigator.of(context).pushNamed(AppRoutes.dateIdeas);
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
    final ownCheckIn = controller.ownCheckInToday;
    final partnerCheckIn = controller.partnerCheckInToday;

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

    addBlock(
      _SosPinnedButton(
        key: const ValueKey('home-sos-button'),
        active: controller.isSosActive,
        onPressed: _openSos,
      ),
    );
    children.add(const SizedBox(height: AppSpacing.sm));
    addBlock(
      _QuickActionsRow(
        key: const ValueKey('home-quick-actions'),
        onCheckIn: _openCheckIn,
        onNvc: _openNvc,
        onDateIdea: _openDateIdeas,
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));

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

    // SOS mutes in-app notifications (BLUEPRINT_WAVE2 section 5).
    if (dueReminders.isNotEmpty && !controller.isSosActive) {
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

    addBlock(
      ThoughtOfDayCard(localDate: nowLocal, seed: controller.thoughtSeed),
    );
    children.add(const SizedBox(height: AppSpacing.md));

    // "Вы сегодня" daily check-in summary, without numbers or comparisons.
    addBlock(
      Card(
        key: const ValueKey('home-checkin-card'),
        color: colors.checkinWarm,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Вы сегодня',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              if (ownCheckIn == null) ...[
                Text(
                  'Как вы? Отметьте настроение и энергию — это займёт пару '
                  'секунд.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.icon(
                  key: const ValueKey('home-open-checkin'),
                  onPressed: _openCheckIn,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Отметить чек-ин'),
                ),
              ] else ...[
                Text(
                  'Мягкие ориентиры на сегодня — без оценок и сравнений.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _CheckInSoftIndicators(
                  key: const ValueKey('home-checkin-own'),
                  title: 'Вы',
                  moodScore: ownCheckIn.moodScore,
                  energyScore: ownCheckIn.energyScore,
                  colors: colors,
                  theme: theme,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  ownCheckIn.isShared
                      ? 'Вы поделились записью — после обмена пакетом '
                            'партнёр увидит эти индикаторы.'
                      : 'Запись пока видна только вам. Поделиться можно в '
                            'любой момент.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (controller.isPaired) ...[
                  const SizedBox(height: AppSpacing.sm),
                  if (partnerCheckIn != null)
                    _CheckInSoftIndicators(
                      key: const ValueKey('home-checkin-partner'),
                      title: controller.partnerLabel,
                      moodScore: partnerCheckIn.moodScore,
                      energyScore: partnerCheckIn.energyScore,
                      colors: colors,
                      theme: theme,
                    )
                  else
                    Text(
                      '${controller.partnerLabel} ещё не поделился(ась) '
                      'сегодня — это нормально.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const ValueKey('home-open-checkin'),
                  onPressed: _openCheckIn,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Изменить чек-ин'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    children.add(const SizedBox(height: AppSpacing.md));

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

String _moodWord(int score) {
  switch (score) {
    case 1:
      return 'тяжело';
    case 2:
      return 'грустно';
    case 3:
      return 'спокойно';
    case 4:
      return 'тепло';
    case 5:
      return 'радостно';
    default:
      return 'спокойно';
  }
}

String _energyWord(int score) {
  switch (score) {
    case 1:
      return 'на исходе';
    case 2:
      return 'мало сил';
    case 3:
      return 'средне сил';
    case 4:
      return 'много сил';
    case 5:
      return 'полно сил';
    default:
      return 'средне сил';
  }
}

/// Two soft indicators (mood and energy) without numeric scores.
class _CheckInSoftIndicators extends StatelessWidget {
  const _CheckInSoftIndicators({
    super.key,
    required this.title,
    required this.moodScore,
    required this.energyScore,
    required this.colors,
    required this.theme,
  });

  final String title;
  final int moodScore;
  final int energyScore;
  final AppColors colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _SoftIndicator(
              label: 'Настроение',
              valueLabel: _moodWord(moodScore),
              value: moodScore,
              color: colors.accentWarm,
              labelColor: colors.onSurface,
            ),
            _SoftIndicator(
              label: 'Энергия',
              valueLabel: _energyWord(energyScore),
              value: energyScore,
              color: colors.accentCalm,
              labelColor: colors.onSurface,
            ),
          ],
        ),
      ],
    );
  }
}

class _SoftIndicator extends StatelessWidget {
  const _SoftIndicator({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.color,
    required this.labelColor,
  });

  final String label;
  final String valueLabel;
  final int value;
  final Color color;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = value.clamp(1, 5);
    return Semantics(
      container: true,
      label: '$label: $valueLabel',
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Padding(
                  padding: EdgeInsets.only(right: i == 5 ? 0 : 4),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= clamped
                          ? color
                          : color.withValues(alpha: 0.25),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pinned SOS entry: calm sage, contrast-safe, never alarm red.
class _SosPinnedButton extends StatelessWidget {
  const _SosPinnedButton({
    super.key,
    required this.active,
    required this.onPressed,
  });

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final background = colors.sosSurface;
    final foreground = colors.onSurface;
    return Semantics(
      button: true,
      label: active ? 'Пауза идёт — открыть' : 'Мне нужна пауза',
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: colors.sosAccent, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.self_improvement_rounded,
                    color: foreground,
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          active ? 'Пауза идёт' : 'Мне нужна пауза',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: foreground,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Text(
                          '20 минут, чтобы успокоиться',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick actions row (BLUEPRINT_WAVE2 section 8).
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    super.key,
    required this.onCheckIn,
    required this.onNvc,
    required this.onDateIdea,
  });

  final VoidCallback onCheckIn;
  final VoidCallback onNvc;
  final VoidCallback onDateIdea;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        ActionChip(
          key: const ValueKey('home-quick-checkin'),
          avatar: const Icon(Icons.wb_twilight_rounded),
          label: const Text('Чек-ин'),
          onPressed: onCheckIn,
        ),
        ActionChip(
          key: const ValueKey('home-quick-nvc'),
          avatar: const Icon(Icons.record_voice_over_outlined),
          label: const Text('ННО'),
          onPressed: onNvc,
        ),
        ActionChip(
          key: const ValueKey('home-quick-date-idea'),
          avatar: const Icon(Icons.local_florist_outlined),
          label: const Text('Идея свидания'),
          onPressed: onDateIdea,
        ),
        ActionChip(
          key: const ValueKey('home-quick-tools'),
          avatar: const Icon(Icons.apps_rounded),
          label: const Text('Все инструменты'),
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.tools),
        ),
      ],
    );
  }
}
