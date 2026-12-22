String _two(int value) => value.toString().padLeft(2, '0');

String formatCalendarDate(DateTime storedUtc) {
  final utc = storedUtc.toUtc();
  return '${_two(utc.day)}.${_two(utc.month)}.${utc.year}';
}

String formatLocalDate(DateTime local) {
  return '${_two(local.day)}.${_two(local.month)}.${local.year}';
}

String formatLocalDateTime(DateTime local) {
  return '${formatLocalDate(local)} ${_two(local.hour)}:${_two(local.minute)}';
}

String formatLocalTime(DateTime local) =>
    '${_two(local.hour)}:${_two(local.minute)}';

String formatCountdownDays(int days) {
  if (days <= 0) return 'Сегодня';
  if (days == 1) return 'Завтра';
  return 'Через $days ${daysWord(days)}';
}

String daysWord(int days) {
  final mod10 = days % 10;
  final mod100 = days % 100;
  if (mod10 == 1 && mod100 != 11) return 'день';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'дня';
  }
  return 'дней';
}

String formatReminderOffset(int daysBefore) {
  if (daysBefore < 0) return 'Без напоминания';
  if (daysBefore == 0) return 'В день даты';
  return 'За $daysBefore ${daysWord(daysBefore)}';
}
