import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/app_scope.dart';
import '../../app/view_models.dart';
import '../../core/dates/date_math.dart';
import '../../core/motion/motion.dart';
import '../../core/reminders/local_reminder_scheduler.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/tool_tile.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/empty_state.dart';

/// Important dates list with yearly countdowns, local reminders and CRUD.
class ImportantDatesScreen extends StatefulWidget {
  const ImportantDatesScreen({super.key});

  @override
  State<ImportantDatesScreen> createState() => _ImportantDatesScreenState();
}

class _ImportantDatesScreenState extends State<ImportantDatesScreen> {
  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: Motion.snackDuration),
      );
  }

  Future<void> _openEditor([ImportantDateItem? existing]) async {
    final controller = AppScope.of(context);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) =>
          _DateEditorSheet(controller: controller, existing: existing),
    );
    if (!mounted || saved != true) return;
    _showMessage(existing == null ? 'Дата добавлена' : 'Дата обновлена');
  }

  Future<void> _delete(ImportantDateItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Удалить дату?'),
        content: Text(
          '«${item.title}» исчезнет из списка важных дат и напоминаний.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            key: const ValueKey('date-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await AppScope.of(context).deleteImportantDate(item.id);
      if (!mounted) return;
      _showMessage('Дата удалена');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Не удалось удалить дату');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final dates = controller.importantDates;
    final reminders = <PlannedReminder>[
      ...controller.dueReminders,
      ...controller.upcomingReminders,
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const ValueKey('dates-list'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          const ToolValueBanner('Ни одной забытой годовщины и дня рождения.'),
          Text(
            'Важные даты',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Дни рождения, годовщины и другие даты. Отсчёт повторяется каждый '
            'год, а напоминания учитывают ваш часовой пояс.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (reminders.isNotEmpty) ...[
            Card(
              key: const ValueKey('dates-reminders-card'),
              color: colors.surfaceTinted,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Напоминания',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final reminder in reminders)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reminder.title,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${formatLocalDateTime(reminder.reminderAtLocal)} · '
                              '${formatCountdownDays(reminder.daysUntilOccurrence)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (dates.isEmpty)
            Card(
              key: const ValueKey('dates-empty'),
              child: EmptyState(
                title: 'Пока нет важных дат',
                message:
                    'Добавьте первую дату — приложение заранее напомнит о ней.',
                actionLabel: 'Добавить дату',
                onAction: _openEditor,
              ),
            )
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('dates-add-button'),
                onPressed: _openEditor,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Добавить дату'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final date in dates)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  key: ValueKey('date-card-${date.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          date.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${formatCalendarDate(date.dateUtc)} · '
                          '${formatCountdownDays(controller.daysUntilImportantDate(date))}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(
                              date.reminderDaysBefore < 0
                                  ? Icons.notifications_off_outlined
                                  : Icons.notifications_active_outlined,
                              size: 16,
                              color: colors.onSurfaceVariant,
                            ),
                            Text(
                              formatReminderOffset(date.reminderDaysBefore),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xxs,
                          runSpacing: AppSpacing.xxs,
                          children: [
                            TextButton.icon(
                              key: ValueKey('date-edit-${date.id}'),
                              onPressed: () => _openEditor(date),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                              label: const Text('Изменить'),
                            ),
                            TextButton.icon(
                              key: ValueKey('date-delete-${date.id}'),
                              onPressed: () => _delete(date),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Удалить'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _DateEditorSheet extends StatefulWidget {
  const _DateEditorSheet({required this.controller, this.existing});

  final AppController controller;
  final ImportantDateItem? existing;

  @override
  State<_DateEditorSheet> createState() => _DateEditorSheetState();
}

class _DateEditorSheetState extends State<_DateEditorSheet> {
  static const List<int> _presetReminders = [-1, 0, 1, 3, 7];

  late final TextEditingController _titleController;
  late DateTime _date;
  late int _reminderDaysBefore;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    final nowLocal = widget.controller.now.toLocal();
    if (existing != null) {
      final parts = DateMath.calendarParts(existing.dateUtc);
      _date = DateTime(parts.year, parts.month, parts.day);
      _reminderDaysBefore = existing.reminderDaysBefore;
    } else {
      final base = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
      _date = base.add(const Duration(days: 7));
      _reminderDaysBefore = 0;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final nowLocal = widget.controller.now.toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(nowLocal.year + 30, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Введите название даты.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.saveImportantDate(
        id: widget.existing?.id,
        title: title,
        localDate: _date,
        reminderDaysBefore: _reminderDaysBefore,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ArgumentError
            ? '${error.message}'
            : 'Не удалось сохранить дату. Попробуйте ещё раз.';
      });
    }
  }

  List<int> get _reminderOptions {
    final options = [..._presetReminders];
    if (!options.contains(_reminderDaysBefore)) {
      options.add(_reminderDaysBefore);
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isEditing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Изменить дату' : 'Новая важная дата',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey('date-title-field'),
                controller: _titleController,
                maxLength: 60,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'Название даты',
                  hintText: 'Например, годовщина знакомства',
                  errorText: _error,
                  filled: true,
                  fillColor: colors.surfaceBase,
                  border: OutlineInputBorder(borderRadius: AppRadii.cardBorder),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Дата (повторяется каждый год)',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton.icon(
                key: const ValueKey('date-picker-button'),
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded),
                label: Text(formatLocalDate(_date)),
              ),
              const SizedBox(height: AppSpacing.md),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Напомнить заранее',
                  filled: true,
                  fillColor: colors.surfaceBase,
                  border: OutlineInputBorder(borderRadius: AppRadii.cardBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    key: const ValueKey('date-reminder-dropdown'),
                    value: _reminderDaysBefore,
                    isExpanded: true,
                    itemHeight: null,
                    items: [
                      for (final option in _reminderOptions)
                        DropdownMenuItem<int>(
                          value: option,
                          child: Text(
                            formatReminderOffset(option),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _reminderDaysBefore = value);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const ValueKey('date-editor-save'),
                onPressed: _saving ? null : _save,
                child: Text(
                  isEditing ? 'Сохранить изменения' : 'Сохранить дату',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
