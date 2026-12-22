import 'package:couple_app/core/dates/date_math.dart';
import 'package:couple_app/core/reminders/local_reminder_scheduler.dart';
import 'package:couple_app/core/rewards/growth_stage.dart';
import 'package:couple_app/shared/widgets/growth_tree.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateMath calendar handling', () {
    test('stores a local calendar date as UTC noon without day drift', () {
      final stored = DateMath.storeCalendarDate(DateTime(2026, 5, 10, 23, 45));
      expect(stored.isUtc, isTrue);
      expect(stored, DateTime.utc(2026, 5, 10, 12));
      final parts = DateMath.calendarParts(stored);
      expect(parts.year, 2026);
      expect(parts.month, 5);
      expect(parts.day, 10);
    });

    test('next yearly occurrence rolls over after the date passes', () {
      final now = DateTime(2026, 5, 10, 10);
      expect(DateMath.daysUntil(month: 5, day: 10, nowLocal: now), 0);
      expect(DateMath.daysUntil(month: 5, day: 12, nowLocal: now), 2);
      expect(DateMath.daysUntil(month: 5, day: 9, nowLocal: now), 364);
      final next = DateMath.nextOccurrenceLocal(
        month: 5,
        day: 9,
        nowLocal: now,
      );
      expect(next, DateTime(2027, 5, 9));
    });

    test('clamps leap day for non-leap years', () {
      final now = DateTime(2027, 2, 1, 10);
      expect(
        DateMath.nextOccurrenceLocal(month: 2, day: 29, nowLocal: now),
        DateTime(2027, 2, 28),
      );
      expect(
        DateMath.nextOccurrenceLocal(
          month: 2,
          day: 29,
          nowLocal: DateTime(2028, 1, 1, 10),
        ),
        DateTime(2028, 2, 29),
      );
    });

    test('counts days across local dates', () {
      final from = DateTime(2026, 5, 10, 23, 59);
      final to = DateTime(2026, 5, 12, 0, 1);
      expect(DateMath.daysBetweenLocalDates(from, to), 2);
    });
  });

  group('LocalReminderScheduler', () {
    test('plans a timezone-aware local reminder before the date', () {
      final scheduler = const LocalReminderScheduler();
      final date = ReminderDate(
        id: 'date-1',
        title: 'Годовщина',
        dateUtc: DateTime.utc(2026, 5, 20, 12),
        reminderDaysBefore: 3,
      );
      final now = DateTime(2026, 5, 10, 10);
      final upcoming = scheduler.upcoming(dates: [date], now: now);
      expect(upcoming, hasLength(1));
      final reminder = upcoming.single;
      expect(reminder.reminderAtLocal.isUtc, isFalse);
      expect(reminder.reminderAtLocal, DateTime(2026, 5, 17, 9));
      expect(reminder.occurrenceLocal, DateTime(2026, 5, 20));
      expect(reminder.daysUntilOccurrence, 10);
      expect(reminder.reminderDaysBefore, 3);
    });

    test('due only from reminder time until the end of the date', () {
      final scheduler = const LocalReminderScheduler();
      final date = ReminderDate(
        id: 'date-1',
        title: 'День рождения',
        dateUtc: DateTime.utc(2026, 5, 20, 12),
        reminderDaysBefore: 0,
      );
      expect(
        scheduler.due(dates: [date], now: DateTime(2026, 5, 20, 8, 59)),
        isEmpty,
      );
      expect(
        scheduler.due(dates: [date], now: DateTime(2026, 5, 20, 9)),
        hasLength(1),
      );
      expect(
        scheduler.due(dates: [date], now: DateTime(2026, 5, 20, 23, 59)),
        hasLength(1),
      );
      expect(
        scheduler.due(dates: [date], now: DateTime(2026, 5, 21, 0, 0)),
        isEmpty,
      );
    });

    test('rolls over a passed date and skips disabled reminders', () {
      final scheduler = const LocalReminderScheduler();
      final dates = [
        ReminderDate(
          id: 'passed',
          title: 'Прошлая дата',
          dateUtc: DateTime.utc(2026, 5, 1, 12),
          reminderDaysBefore: 1,
        ),
        ReminderDate(
          id: 'off',
          title: 'Без напоминания',
          dateUtc: DateTime.utc(2026, 6, 1, 12),
          reminderDaysBefore: -1,
        ),
      ];
      final upcoming = scheduler.upcoming(
        dates: dates,
        now: DateTime(2026, 5, 10, 10),
      );
      expect(upcoming, hasLength(1));
      expect(upcoming.single.dateId, 'passed');
      expect(upcoming.single.reminderAtLocal, DateTime(2027, 4, 30, 9));
    });

    test('sorts reminders chronologically', () {
      final scheduler = const LocalReminderScheduler();
      final dates = [
        ReminderDate(
          id: 'later',
          title: 'Позже',
          dateUtc: DateTime.utc(2026, 7, 1, 12),
          reminderDaysBefore: 0,
        ),
        ReminderDate(
          id: 'earlier',
          title: 'Раньше',
          dateUtc: DateTime.utc(2026, 5, 20, 12),
          reminderDaysBefore: 7,
        ),
      ];
      final upcoming = scheduler.upcoming(
        dates: dates,
        now: DateTime(2026, 5, 10, 10),
      );
      expect(upcoming.map((r) => r.dateId), ['earlier', 'later']);
    });
  });

  group('non-punitive growth stage', () {
    test('maps warmth points to monotonic stages', () {
      expect(stageForWarmthPoints(-5), GrowthStage.sprout);
      expect(stageForWarmthPoints(0), GrowthStage.sprout);
      expect(stageForWarmthPoints(3), GrowthStage.sprout);
      expect(stageForWarmthPoints(4), GrowthStage.sapling);
      expect(stageForWarmthPoints(10), GrowthStage.tree);
      expect(stageForWarmthPoints(18), GrowthStage.blossomingGarden);
      expect(stageForWarmthPoints(30), GrowthStage.lanternTree);
      expect(stageForWarmthPoints(9999), GrowthStage.lanternTree);
    });

    test('never loses progress as points grow', () {
      var previous = stageForWarmthPoints(0).index;
      for (var points = 1; points <= 45; points++) {
        final current = stageForWarmthPoints(points).index;
        expect(current, greaterThanOrEqualTo(previous));
        previous = current;
      }
      expect(nextWarmthThreshold(0), 4);
      expect(nextWarmthThreshold(4), 10);
      expect(nextWarmthThreshold(30), isNull);
    });
  });
}
