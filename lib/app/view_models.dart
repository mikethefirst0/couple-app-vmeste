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

DateTime? _optionalDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toUtc();
  }
  return null;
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

/// Daily check-in projection (BLUEPRINT_WAVE2 section 3).
///
/// Mood and note stay private until the record is explicitly shared. The
/// projection exposes the scores for the check-in screen and soft indicators,
/// while Home never renders numeric scores or comparisons.
class CheckInItem {
  const CheckInItem({
    required this.record,
    required this.day,
    required this.moodScore,
    required this.energyScore,
    required this.note,
    required this.sharedAtUtc,
    required this.createdAtUtc,
  });

  final SyncRecord record;
  final String day;
  final int moodScore;
  final int energyScore;
  final String? note;
  final DateTime? sharedAtUtc;
  final DateTime createdAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;
  DateTime get updatedAtUtc => record.updatedAtUtc;
  bool get isPrivate => record.isPrivate;

  /// Visible to the partner only when marked shared and shared with a stamp.
  bool get isShared => !record.isPrivate && sharedAtUtc != null;

  factory CheckInItem.fromRecord(SyncRecord record) {
    return CheckInItem(
      record: record,
      day: _stringOr(record.data['day']),
      moodScore: _intOr(record.data['moodScore'], 3).clamp(1, 5),
      energyScore: _intOr(record.data['energyScore'], 3).clamp(1, 5),
      note: _optionalString(record.data['note']),
      sharedAtUtc: _optionalDate(record.data['sharedAtUtc']),
      createdAtUtc: _dateOr(record.data['createdAtUtc'], record.updatedAtUtc),
    );
  }
}

/// NVC trainer draft/message projection (BLUEPRINT_WAVE2 section 4).
///
/// Drafts stay private until `sentAtUtc` is set. Received messages are
/// read-only copies authored by the partner.
class NvcDraftItem {
  const NvcDraftItem({
    required this.record,
    required this.observation,
    required this.feeling,
    required this.need,
    required this.request,
    required this.step,
    required this.sentAtUtc,
    required this.createdAtUtc,
  });

  final SyncRecord record;
  final String observation;
  final String feeling;
  final String need;
  final String request;
  final int step;
  final DateTime? sentAtUtc;
  final DateTime createdAtUtc;

  String get id => record.id;
  String get authorId => record.authorId;
  DateTime get updatedAtUtc => record.updatedAtUtc;
  bool get isPrivate => record.isPrivate;
  bool get isSent => sentAtUtc != null && !record.isPrivate;

  factory NvcDraftItem.fromRecord(SyncRecord record) {
    return NvcDraftItem(
      record: record,
      observation: _stringOr(record.data['observation']),
      feeling: _stringOr(record.data['feeling']),
      need: _stringOr(record.data['need']),
      request: _stringOr(record.data['request']),
      step: _intOr(record.data['step'], 0).clamp(0, 3),
      sentAtUtc: _optionalDate(record.data['sentAtUtc']),
      createdAtUtc: _dateOr(record.data['createdAtUtc'], record.updatedAtUtc),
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

/// Mutual date like (only shared matches are visible to the partner).
class DateMatchItem {
  const DateMatchItem({
    required this.id,
    required this.ideaId,
    required this.matchedAtUtc,
  });

  final String id;
  final String ideaId;
  final DateTime matchedAtUtc;
}
