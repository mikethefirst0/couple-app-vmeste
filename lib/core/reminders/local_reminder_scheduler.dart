import '../dates/date_math.dart';

/// A date prepared for display and reminder planning.
class ReminderDate {
  const ReminderDate({
    required this.id,
    required this.title,
    required this.dateUtc,
    required this.reminderDaysBefore,
  });

  final String id;
  final String title;
  final DateTime dateUtc;
  final int reminderDaysBefore;

  /// Notification payload opening the important dates screen.
  String get deepLink => 'coupleapp://open/dates';
}

/// A local-time reminder computed from an important date.
class PlannedReminder {
  const PlannedReminder({
    required this.dateId,
    required this.title,
    required this.reminderAtLocal,
    required this.occurrenceLocal,
    required this.daysUntilOccurrence,
    required this.reminderDaysBefore,
  });

  final String dateId;
  final String title;
  final DateTime reminderAtLocal;
  final DateTime occurrenceLocal;
  final int daysUntilOccurrence;
  final int reminderDaysBefore;

  /// Notification payload opening the important dates screen.
  String get deepLink => 'coupleapp://open/dates';

  bool isDueAt(DateTime nowLocal) {
    final occurrenceEnd = occurrenceLocal.add(const Duration(days: 1));
    return !reminderAtLocal.isAfter(nowLocal) &&
        nowLocal.isBefore(occurrenceEnd);
  }

  String get key =>
      '$dateId:${occurrenceLocal.year}-${occurrenceLocal.month}-${occurrenceLocal.day}:$reminderDaysBefore';
}

/// Time-zone-aware local reminder planner.
///
/// Reminders are always planned for [DateMath.reminderHour] in the device's
/// local time zone on the chosen calendar day minus [ReminderDate.reminderDaysBefore].
/// Recurring dates roll over to the next year once the date has passed.
class LocalReminderScheduler {
  const LocalReminderScheduler({
    this.reminderHour = DateMath.reminderHour,
    this.reminderMinute = 0,
  });

  final int reminderHour;
  final int reminderMinute;

  List<PlannedReminder> planUpcoming({
    required Iterable<ReminderDate> dates,
    required DateTime now,
  }) {
    final nowLocal = now.toLocal();
    final planned = <PlannedReminder>[];
    for (final date in dates) {
      if (date.reminderDaysBefore < 0) continue;
      final parts = DateMath.calendarParts(date.dateUtc);
      final occurrence = DateMath.nextOccurrenceLocal(
        month: parts.month,
        day: parts.day,
        nowLocal: nowLocal,
      );
      final reminderAtLocal = DateTime(
        occurrence.year,
        occurrence.month,
        occurrence.day - date.reminderDaysBefore,
        reminderHour,
        reminderMinute,
      );
      final daysUntilOccurrence = DateMath.daysBetweenLocalDates(
        nowLocal,
        occurrence,
      );
      final occurrenceEnd = occurrence.add(const Duration(days: 1));
      final passed = !nowLocal.isBefore(occurrenceEnd);
      if (passed) continue;
      planned.add(
        PlannedReminder(
          dateId: date.id,
          title: date.title,
          reminderAtLocal: reminderAtLocal,
          occurrenceLocal: occurrence,
          daysUntilOccurrence: daysUntilOccurrence,
          reminderDaysBefore: date.reminderDaysBefore,
        ),
      );
    }
    planned.sort((a, b) => a.reminderAtLocal.compareTo(b.reminderAtLocal));
    return planned;
  }

  /// Upcoming reminders that are strictly in the future.
  List<PlannedReminder> upcoming({
    required Iterable<ReminderDate> dates,
    required DateTime now,
  }) {
    final nowLocal = now.toLocal();
    return planUpcoming(dates: dates, now: now)
        .where((reminder) => reminder.reminderAtLocal.isAfter(nowLocal))
        .toList(growable: false);
  }

  /// Reminders whose local reminder time has arrived and whose date is still
  /// today or in the future.
  List<PlannedReminder> due({
    required Iterable<ReminderDate> dates,
    required DateTime now,
  }) {
    final nowLocal = now.toLocal();
    return planUpcoming(
      dates: dates,
      now: now,
    ).where((reminder) => reminder.isDueAt(nowLocal)).toList(growable: false);
  }
}
