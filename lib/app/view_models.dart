import '../core/sync/sync_models.dart';

DateTime _dateOr(Object? value, DateTime fallback) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toUtc();
  }
  return fallback.toUtc();
}

String? _optionalString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
}

String _stringOr(Object? value) => value is String ? value : '';

int _intOr(Object? value, int fallback) => value is int ? value : fallback;

class GratitudeItem {
  const GratitudeItem({
    required this.record,
    required this.text,
    required this.reaction,
    required this.createdAtUtc,
  });

  final SyncRecord record;
  final String text;
  final String? reaction;
  final DateTime createdAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;
  bool get isPrivate => record.isPrivate;

  factory GratitudeItem.fromRecord(SyncRecord record) {
    return GratitudeItem(
      record: record,
      text: _stringOr(record.data['text']),
      reaction: _optionalString(record.data['reaction']),
      createdAtUtc: _dateOr(record.data['createdAtUtc'], record.updatedAtUtc),
    );
  }
}

class LoveMapAnswerItem {
  const LoveMapAnswerItem({
    required this.record,
    required this.questionId,
    required this.answer,
    required this.createdAtUtc,
  });

  final SyncRecord record;
  final String questionId;
  final String answer;
  final DateTime createdAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;
  DateTime get updatedAtUtc => record.updatedAtUtc;

  factory LoveMapAnswerItem.fromRecord(SyncRecord record) {
    return LoveMapAnswerItem(
      record: record,
      questionId: _stringOr(record.data['questionId']),
      answer: _stringOr(record.data['answer']),
      createdAtUtc: _dateOr(record.data['createdAtUtc'], record.updatedAtUtc),
    );
  }
}

class BatteryLogItem {
  const BatteryLogItem({
    required this.record,
    required this.level,
    required this.note,
    required this.loggedAtUtc,
  });

  final SyncRecord record;
  final int level;
  final String? note;
  final DateTime loggedAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;
  double get fraction => (level.clamp(0, 100)) / 100.0;

  factory BatteryLogItem.fromRecord(SyncRecord record) {
    return BatteryLogItem(
      record: record,
      level: _intOr(record.data['level'], 50).clamp(0, 100),
      note: _optionalString(record.data['note']),
      loggedAtUtc: _dateOr(record.data['loggedAtUtc'], record.updatedAtUtc),
    );
  }
}

class ImportantDateItem {
  const ImportantDateItem({
    required this.record,
    required this.title,
    required this.dateUtc,
    required this.reminderDaysBefore,
    required this.createdAtUtc,
  });

  final SyncRecord record;
  final String title;
  final DateTime dateUtc;
  final int reminderDaysBefore;
  final DateTime createdAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;

  factory ImportantDateItem.fromRecord(SyncRecord record) {
    return ImportantDateItem(
      record: record,
      title: _stringOr(record.data['title']),
      dateUtc: _dateOr(record.data['dateUtc'], record.updatedAtUtc),
      reminderDaysBefore: _intOr(record.data['reminderDaysBefore'], 0),
      createdAtUtc: _dateOr(record.data['createdAtUtc'], record.updatedAtUtc),
    );
  }
}
