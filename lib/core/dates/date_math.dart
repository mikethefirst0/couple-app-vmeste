import 'dart:math' as math;

/// Calendar helpers for important dates.
///
/// Calendar dates are stored as UTC noon on the chosen calendar day
/// (`DateTime.utc(year, month, day, 12)`), so the calendar day is stable across
/// device time zones. Countdowns use local calendar days, while reminders are
/// planned in the device's local time zone.
abstract final class DateMath {
  static const int reminderHour = 9;

  /// Stores a local calendar date as UTC noon without time-zone drift.
  static DateTime storeCalendarDate(DateTime localDate) {
    return DateTime.utc(localDate.year, localDate.month, localDate.day, 12);
  }

  static int daysInMonth(int year, int month) {
    final firstNext = DateTime.utc(year, month + 1, 1);
    return firstNext.subtract(const Duration(days: 1)).day;
  }

  static int clampDay(int year, int month, int day) {
    final maxDay = daysInMonth(year, month);
    return math.min(math.max(day, 1), maxDay);
  }

  static ({int year, int month, int day}) calendarParts(DateTime storedUtc) {
    final utc = storedUtc.toUtc();
    return (year: utc.year, month: utc.month, day: utc.day);
  }

  static DateTime localDateOnly(DateTime moment) {
    final local = moment.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Local calendar day key used by daily check-ins (`yyyy-MM-dd`).
  static String localDayKey(DateTime moment) {
    final local = moment.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static int daysBetweenLocalDates(DateTime fromLocal, DateTime toLocal) {
    final from = DateTime.utc(fromLocal.year, fromLocal.month, fromLocal.day);
    final to = DateTime.utc(toLocal.year, toLocal.month, toLocal.day);
    return to.difference(from).inDays;
  }

  /// Next yearly occurrence (local midnight) of a stored calendar date.
  static DateTime nextOccurrenceLocal({
    required int month,
    required int day,
    required DateTime nowLocal,
  }) {
    final today = localDateOnly(nowLocal);
    var candidate = _occurrence(today.year, month, day);
    if (candidate.isBefore(today)) {
      candidate = _occurrence(today.year + 1, month, day);
    }
    return candidate;
  }

  static int daysUntil({
    required int month,
    required int day,
    required DateTime nowLocal,
  }) {
    return daysBetweenLocalDates(
      localDateOnly(nowLocal),
      nextOccurrenceLocal(month: month, day: day, nowLocal: nowLocal),
    );
  }

  static DateTime _occurrence(int year, int month, int day) {
    return DateTime(year, month, clampDay(year, month, day));
  }
}
