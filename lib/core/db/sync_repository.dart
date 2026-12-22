import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../sync/sync_models.dart';
import 'app_database.dart';

/// Local-first storage for every synchronisable entity.
///
/// Maps drift rows to [SyncRecord] and back. All timestamps are normalised to
/// UTC; `visibility` is stored as the enum name (`shared` / `private`).
class SyncRepository {
  SyncRepository(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  static const int _maxIdLength = 128;
  static const int _maxGratitudeLength = 280;
  static const int _maxReactionLength = 280;
  static const int _maxQuestionIdLength = 128;
  static const int _maxAnswerLength = 300;
  static const int _maxNoteLength = 280;
  static const int _maxTitleLength = 60;
  static const int _maxReminderDaysBefore = 365;

  Future<List<SyncRecord>> allRecords({bool includePrivate = true}) async {
    final records = <SyncRecord>[
      ...(await _db.select(_db.gratitudeEntries).get()).map(_mapGratitude),
      ...(await _db.select(_db.loveMapAnswers).get()).map(_mapLoveMap),
      ...(await _db.select(_db.batteryLogs).get()).map(_mapBattery),
      ...(await _db.select(_db.importantDates).get()).map(_mapImportantDate),
    ];
    final filtered = includePrivate
        ? records
        : records.where((record) => !record.isPrivate).toList(growable: false);
    filtered.sort((a, b) {
      final byType = a.entityType.compareTo(b.entityType);
      return byType != 0 ? byType : a.id.compareTo(b.id);
    });
    return filtered;
  }

  Future<SyncRecord?> find(String entityType, String id) async {
    switch (entityType) {
      case SyncEntityTypes.gratitude:
        final row = await (_db.select(
          _db.gratitudeEntries,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapGratitude(row);
      case SyncEntityTypes.loveMap:
        final row = await (_db.select(
          _db.loveMapAnswers,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapLoveMap(row);
      case SyncEntityTypes.battery:
        final row = await (_db.select(
          _db.batteryLogs,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapBattery(row);
      case SyncEntityTypes.importantDate:
        final row = await (_db.select(
          _db.importantDates,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapImportantDate(row);
      default:
        throw InvalidSyncRecordException('Unknown entityType: $entityType');
    }
  }

  Future<void> write(SyncRecord record) async {
    _validateCommonFields(record);
    final updatedAt = record.updatedAtUtc.toUtc();
    final deletedAt = record.deletedAtUtc?.toUtc();
    final visibility = record.visibility.name;

    switch (record.entityType) {
      case SyncEntityTypes.gratitude:
        await _db
            .into(_db.gratitudeEntries)
            .insertOnConflictUpdate(
              GratitudeEntriesCompanion.insert(
                id: record.id,
                authorId: record.authorId,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                visibility: Value(visibility),
                schemaVersion: Value(record.schemaVersion),
                body: _requiredBoundedString(
                  record.data,
                  'text',
                  _maxGratitudeLength,
                ),
                partnerReaction: Value(
                  _optionalBoundedString(
                    record.data,
                    'reaction',
                    _maxReactionLength,
                  ),
                ),
                createdAtUtc: _requiredDate(record.data, 'createdAtUtc'),
              ),
            );
      case SyncEntityTypes.loveMap:
        await _db
            .into(_db.loveMapAnswers)
            .insertOnConflictUpdate(
              LoveMapAnswersCompanion.insert(
                id: record.id,
                authorId: record.authorId,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                visibility: Value(visibility),
                schemaVersion: Value(record.schemaVersion),
                questionId: _requiredBoundedString(
                  record.data,
                  'questionId',
                  _maxQuestionIdLength,
                ),
                answer: _requiredBoundedString(
                  record.data,
                  'answer',
                  _maxAnswerLength,
                ),
                createdAtUtc: _requiredDate(record.data, 'createdAtUtc'),
              ),
            );
      case SyncEntityTypes.battery:
        await _db
            .into(_db.batteryLogs)
            .insertOnConflictUpdate(
              BatteryLogsCompanion.insert(
                id: record.id,
                authorId: record.authorId,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                visibility: Value(visibility),
                schemaVersion: Value(record.schemaVersion),
                level: _requiredIntInRange(record.data, 'level', 0, 100),
                note: Value(
                  _optionalBoundedString(record.data, 'note', _maxNoteLength),
                ),
                loggedAtUtc: _requiredDate(record.data, 'loggedAtUtc'),
              ),
            );
      case SyncEntityTypes.importantDate:
        final dateUtc = _requiredDate(record.data, 'dateUtc');
        if (dateUtc.year < 1900 || dateUtc.year > 2200) {
          throw const InvalidSyncRecordException(
            'Date is outside the supported range',
          );
        }
        final reminder = _optionalInt(record.data, 'reminderDaysBefore') ?? 0;
        if (reminder < -1 || reminder > _maxReminderDaysBefore) {
          throw const InvalidSyncRecordException(
            'Invalid "reminderDaysBefore"',
          );
        }
        await _db
            .into(_db.importantDates)
            .insertOnConflictUpdate(
              ImportantDatesCompanion.insert(
                id: record.id,
                authorId: record.authorId,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                visibility: Value(visibility),
                schemaVersion: Value(record.schemaVersion),
                title: _requiredBoundedString(
                  record.data,
                  'title',
                  _maxTitleLength,
                ),
                dateUtc: dateUtc,
                reminderDaysBefore: Value(reminder),
                createdAtUtc: _requiredDate(record.data, 'createdAtUtc'),
              ),
            );
      default:
        throw InvalidSyncRecordException(
          'Unknown entityType: ${record.entityType}',
        );
    }
  }

  Future<SyncRecord?> softDelete({
    required String entityType,
    required String id,
    required String authorId,
    DateTime? at,
  }) async {
    final local = await find(entityType, id);
    if (local == null) return null;
    final timestamp = (at ?? _now()).toUtc();
    final tombstone = SyncRecord(
      entityType: local.entityType,
      id: local.id,
      authorId: authorId,
      updatedAtUtc: timestamp,
      deletedAtUtc: timestamp,
      visibility: local.visibility,
      schemaVersion: local.schemaVersion,
      data: local.data,
    );
    await write(tombstone);
    return tombstone;
  }

  Future<SyncRecord> createGratitude({
    required String authorId,
    required String text,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    String? reaction,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.gratitude,
      id: id ?? _uuid.v4(),
      authorId: authorId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'text': text,
        'reaction': reaction,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createLoveMapAnswer({
    required String authorId,
    required String questionId,
    required String answer,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.loveMap,
      id: id ?? _uuid.v4(),
      authorId: authorId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'questionId': questionId,
        'answer': answer,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createBatteryLog({
    required String authorId,
    required int level,
    String? note,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    DateTime? at,
  }) async {
    if (level < 0 || level > 100) {
      throw ArgumentError.value(level, 'level', 'Must be between 0 and 100');
    }
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.battery,
      id: id ?? _uuid.v4(),
      authorId: authorId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'level': level,
        'note': note,
        'loggedAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createImportantDate({
    required String authorId,
    required String title,
    required DateTime dateUtc,
    int reminderDaysBefore = 0,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.importantDate,
      id: id ?? _uuid.v4(),
      authorId: authorId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'title': title,
        'dateUtc': dateUtc.toUtc().toIso8601String(),
        'reminderDaysBefore': reminderDaysBefore,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  /// Projection used for the non-punitive warmth tree: one point per unique
  /// live shared entity id. Editing or re-importing never adds points.
  Future<int> warmthPoints() async {
    final records = await allRecords(includePrivate: false);
    final counted = <String>{};
    for (final record in records) {
      if (record.isDeleted) continue;
      counted.add('${record.entityType}:${record.id}');
    }
    return counted.length;
  }

  SyncRecord _mapGratitude(GratitudeEntry row) {
    return SyncRecord(
      entityType: SyncEntityTypes.gratitude,
      id: row.id,
      authorId: row.authorId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseVisibility(row.visibility),
      schemaVersion: row.schemaVersion,
      data: {
        'text': row.body,
        'reaction': row.partnerReaction,
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapLoveMap(LoveMapAnswer row) {
    return SyncRecord(
      entityType: SyncEntityTypes.loveMap,
      id: row.id,
      authorId: row.authorId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseVisibility(row.visibility),
      schemaVersion: row.schemaVersion,
      data: {
        'questionId': row.questionId,
        'answer': row.answer,
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapBattery(BatteryLog row) {
    return SyncRecord(
      entityType: SyncEntityTypes.battery,
      id: row.id,
      authorId: row.authorId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseVisibility(row.visibility),
      schemaVersion: row.schemaVersion,
      data: {
        'level': row.level,
        'note': row.note,
        'loggedAtUtc': row.loggedAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapImportantDate(ImportantDate row) {
    return SyncRecord(
      entityType: SyncEntityTypes.importantDate,
      id: row.id,
      authorId: row.authorId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseVisibility(row.visibility),
      schemaVersion: row.schemaVersion,
      data: {
        'title': row.title,
        'dateUtc': row.dateUtc.toUtc().toIso8601String(),
        'reminderDaysBefore': row.reminderDaysBefore,
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  RecordVisibility _parseVisibility(String raw) {
    return raw == RecordVisibility.private.name
        ? RecordVisibility.private
        : RecordVisibility.shared;
  }

  void _validateCommonFields(SyncRecord record) {
    if (!SyncEntityTypes.all.contains(record.entityType)) {
      throw InvalidSyncRecordException(
        'Unknown entityType: ${record.entityType}',
      );
    }
    if (record.id.isEmpty || record.id.length > _maxIdLength) {
      throw const InvalidSyncRecordException('Invalid "id"');
    }
    if (record.authorId.isEmpty || record.authorId.length > _maxIdLength) {
      throw const InvalidSyncRecordException('Invalid "authorId"');
    }
    if (record.schemaVersion < 1) {
      throw const InvalidSyncRecordException('Invalid "schemaVersion"');
    }
  }

  String _requiredBoundedString(
    Map<String, Object?> data,
    String key,
    int maxLength,
  ) {
    final value = _requiredString(data, key);
    if (value.trim().isEmpty || value.length > maxLength) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return value;
  }

  String? _optionalBoundedString(
    Map<String, Object?> data,
    String key,
    int maxLength,
  ) {
    final value = _optionalString(data, key);
    if (value != null && value.length > maxLength) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return value;
  }

  int _requiredIntInRange(
    Map<String, Object?> data,
    String key,
    int min,
    int max,
  ) {
    final value = _requiredInt(data, key);
    if (value < min || value > max) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return value;
  }

  String _requiredString(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is! String) {
      throw InvalidSyncRecordException('Missing or invalid "$key"');
    }
    return value;
  }

  String? _optionalString(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is! String) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return value;
  }

  int _requiredInt(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is! int) {
      throw InvalidSyncRecordException('Missing or invalid "$key"');
    }
    return value;
  }

  int? _optionalInt(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is! int) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return value;
  }

  DateTime _requiredDate(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is! String) {
      throw InvalidSyncRecordException('Missing or invalid "$key"');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return parsed.toUtc();
  }
}
