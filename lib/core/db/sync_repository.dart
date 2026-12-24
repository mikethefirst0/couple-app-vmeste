import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../sync/sync_models.dart';
import 'app_database.dart';

/// Local-first storage for every synchronisable entity.
///
/// Maps drift rows to [SyncRecord] and back. All timestamps are normalised to
/// UTC; Wave 1 tables store `visibility` as the enum name (`shared` /
/// `private`), Wave 2 tables store the equivalent `isPrivate` flag.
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
  static const int _maxIdeaTitleLength = 120;
  static const int _maxCategoryLength = 60;
  static const int _maxDraftTextLength = 2000;
  static const int _maxVerdictLength = 16;
  static const int _maxReminderDaysBefore = 365;
  static const int _maxIdeaDurationMinutes = 1440;
  static const int _maxCheckInDayLength = 10;
  static const int _maxToolPayloadLength = 16000;
  static final RegExp _dayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  Future<List<SyncRecord>> allRecords({bool includePrivate = true}) async {
    final records = <SyncRecord>[
      ...(await _db.select(_db.gratitudeEntries).get()).map(_mapGratitude),
      ...(await _db.select(_db.loveMapAnswers).get()).map(_mapLoveMap),
      ...(await _db.select(_db.batteryLogs).get()).map(_mapBattery),
      ...(await _db.select(_db.importantDates).get()).map(_mapImportantDate),
      ...(await _db.select(_db.checkIns).get()).map(_mapCheckIn),
      ...(await _db.select(_db.nvcDrafts).get()).map(_mapNvcDraft),
      ...(await _db.select(_db.dateIdeas).get()).map(_mapDateIdea),
      ...(await _db.select(_db.dateSwipes).get()).map(_mapDateSwipe),
      ...(await _db.select(_db.dateMatches).get()).map(_mapDateMatch),
      ...(await _db.select(_db.sosSessions).get()).map(_mapSosSession),
      ...(await _db.select(_db.toolEntries).get()).map(_mapToolEntry),
    ];
    final filtered = includePrivate
        ? records
        : records
              .where(
                (record) =>
                    !record.isPrivate &&
                    SyncEntityTypes.isExportableRecord(record),
              )
              .toList(growable: false);
    filtered.sort(_compareRecords);
    return filtered;
  }

  /// Returns only records that may enter the encrypted pair package.
  ///
  /// `DateSwipes` and `SosSessions` are excluded at query level: those tables
  /// are never selected here at all. Unsent `NvcDrafts`, unshared `CheckIns`
  /// and built-in `DateIdeas` are filtered in their queries as well.
  Future<List<SyncRecord>> exportableRecords() async {
    final records = <SyncRecord>[
      ...(await _db.select(_db.gratitudeEntries).get()).map(_mapGratitude),
      ...(await _db.select(_db.loveMapAnswers).get()).map(_mapLoveMap),
      ...(await _db.select(_db.batteryLogs).get()).map(_mapBattery),
      ...(await _db.select(_db.importantDates).get()).map(_mapImportantDate),
      ...(await (_db.select(
        _db.checkIns,
      )..where((table) => table.sharedAtUtc.isNotNull())).get()).map(
        _mapCheckIn,
      ),
      ...(await (_db.select(
        _db.nvcDrafts,
      )..where((table) => table.sentAtUtc.isNotNull())).get()).map(
        _mapNvcDraft,
      ),
      ...(await (_db.select(
        _db.dateIdeas,
      )..where((table) => table.isCustom.equals(true))).get()).map(
        _mapDateIdea,
      ),
      ...(await _db.select(_db.dateMatches).get()).map(_mapDateMatch),
      ...(await (_db.select(
        _db.toolEntries,
      )..where((table) => table.isPrivate.equals(false))).get()).map(
        _mapToolEntry,
      ),
    ];
    final filtered = records
        .where(
          (record) =>
              !record.isPrivate && SyncEntityTypes.isExportableRecord(record),
        )
        .toList(growable: false);
    filtered.sort(_compareRecords);
    return filtered;
  }

  int _compareRecords(SyncRecord a, SyncRecord b) {
    final byType = a.entityType.compareTo(b.entityType);
    return byType != 0 ? byType : a.id.compareTo(b.id);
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
      case SyncEntityTypes.checkIn:
        final row = await (_db.select(
          _db.checkIns,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapCheckIn(row);
      case SyncEntityTypes.nvcDraft:
        final row = await (_db.select(
          _db.nvcDrafts,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapNvcDraft(row);
      case SyncEntityTypes.dateIdea:
        final row = await (_db.select(
          _db.dateIdeas,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapDateIdea(row);
      case SyncEntityTypes.dateSwipe:
        final row = await (_db.select(
          _db.dateSwipes,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapDateSwipe(row);
      case SyncEntityTypes.dateMatch:
        final row = await (_db.select(
          _db.dateMatches,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapDateMatch(row);
      case SyncEntityTypes.sosSession:
        final row = await (_db.select(
          _db.sosSessions,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapSosSession(row);
      case SyncEntityTypes.toolEntry:
        final row = await (_db.select(
          _db.toolEntries,
        )..where((table) => table.id.equals(id))).getSingleOrNull();
        return row == null ? null : _mapToolEntry(row);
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
      case SyncEntityTypes.checkIn:
        final day = _requiredString(record.data, 'day');
        if (!_isValidDay(day)) {
          throw const InvalidSyncRecordException('Invalid "day"');
        }
        final sharedAtUtc = _optionalDate(record.data, 'sharedAtUtc');
        // Mood and note stay private until explicitly shared.
        final isPrivate = sharedAtUtc == null ? true : record.isPrivate;
        await _db
            .into(_db.checkIns)
            .insertOnConflictUpdate(
              CheckInsCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: Value(isPrivate),
                schemaVersion: Value(record.schemaVersion),
                day: day,
                moodScore: _requiredIntInRange(record.data, 'moodScore', 1, 5),
                energyScore: _requiredIntInRange(
                  record.data,
                  'energyScore',
                  1,
                  5,
                ),
                note: Value(
                  _optionalBoundedString(record.data, 'note', _maxNoteLength),
                ),
                sharedAtUtc: Value(sharedAtUtc),
              ),
            );
      case SyncEntityTypes.nvcDraft:
        final sentAtUtc = _optionalDate(record.data, 'sentAtUtc');
        final step = _optionalInt(record.data, 'step') ?? 0;
        if (step < 0 || step > 3) {
          throw const InvalidSyncRecordException('Invalid "step"');
        }
        // Drafts are private until `sentAtUtc` is set.
        final isPrivate = sentAtUtc == null ? true : record.isPrivate;
        await _db
            .into(_db.nvcDrafts)
            .insertOnConflictUpdate(
              NvcDraftsCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: Value(isPrivate),
                schemaVersion: Value(record.schemaVersion),
                observation: Value(
                  _optionalBoundedString(
                        record.data,
                        'observation',
                        _maxDraftTextLength,
                      ) ??
                      '',
                ),
                feeling: Value(
                  _optionalBoundedString(
                        record.data,
                        'feeling',
                        _maxDraftTextLength,
                      ) ??
                      '',
                ),
                need: Value(
                  _optionalBoundedString(
                        record.data,
                        'need',
                        _maxDraftTextLength,
                      ) ??
                      '',
                ),
                request: Value(
                  _optionalBoundedString(
                        record.data,
                        'request',
                        _maxDraftTextLength,
                      ) ??
                      '',
                ),
                step: Value(step),
                sentAtUtc: Value(sentAtUtc),
              ),
            );
      case SyncEntityTypes.dateIdea:
        final isCustom = _optionalBool(record.data, 'isCustom') ?? false;
        await _db
            .into(_db.dateIdeas)
            .insertOnConflictUpdate(
              DateIdeasCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: Value(record.isPrivate),
                schemaVersion: Value(record.schemaVersion),
                title: _requiredBoundedString(
                  record.data,
                  'title',
                  _maxIdeaTitleLength,
                ),
                category: _requiredBoundedString(
                  record.data,
                  'category',
                  _maxCategoryLength,
                ),
                costTier: Value(
                  _requiredIntInRange(record.data, 'costTier', 0, 3),
                ),
                durationMin: _requiredIntInRange(
                  record.data,
                  'durationMin',
                  0,
                  _maxIdeaDurationMinutes,
                ),
                isCustom: Value(isCustom),
              ),
            );
      case SyncEntityTypes.dateSwipe:
        final verdict = _requiredBoundedString(
          record.data,
          'verdict',
          _maxVerdictLength,
        );
        if (verdict != 'like' && verdict != 'skip') {
          throw const InvalidSyncRecordException('Invalid "verdict"');
        }
        // Swipes are always private and never exported.
        await _db
            .into(_db.dateSwipes)
            .insertOnConflictUpdate(
              DateSwipesCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: const Value(true),
                schemaVersion: Value(record.schemaVersion),
                ideaId: _requiredBoundedString(
                  record.data,
                  'ideaId',
                  _maxIdLength,
                ),
                verdict: verdict,
              ),
            );
      case SyncEntityTypes.dateMatch:
        await _db
            .into(_db.dateMatches)
            .insertOnConflictUpdate(
              DateMatchesCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: Value(record.isPrivate),
                schemaVersion: Value(record.schemaVersion),
                ideaId: _requiredBoundedString(
                  record.data,
                  'ideaId',
                  _maxIdLength,
                ),
                matchedAtUtc: _requiredDate(record.data, 'matchedAtUtc'),
              ),
            );
      case SyncEntityTypes.sosSession:
        // SOS sessions stay strictly local and are never exported.
        await _db
            .into(_db.sosSessions)
            .insertOnConflictUpdate(
              SosSessionsCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: const Value(true),
                schemaVersion: Value(record.schemaVersion),
                startedAtUtc: Value(_optionalDate(record.data, 'startedAtUtc')),
                endsAtUtc: _requiredDate(record.data, 'endsAtUtc'),
                completedAtUtc: Value(
                  _optionalDate(record.data, 'completedAtUtc'),
                ),
              ),
            );
      case SyncEntityTypes.toolEntry:
        final payload = record.data['payload'];
        if (payload is! Map) {
          throw const InvalidSyncRecordException('Invalid "payload"');
        }
        final encoded = jsonEncode(payload);
        if (encoded.length > _maxToolPayloadLength) {
          throw const InvalidSyncRecordException('"payload" is too large');
        }
        await _db
            .into(_db.toolEntries)
            .insertOnConflictUpdate(
              ToolEntriesCompanion.insert(
                id: record.id,
                createdAtUtc:
                    _optionalDate(record.data, 'createdAtUtc') ?? updatedAt,
                updatedAtUtc: updatedAt,
                deletedAtUtc: Value(deletedAt),
                authorDeviceId: record.authorId,
                isPrivate: Value(record.isPrivate),
                schemaVersion: Value(record.schemaVersion),
                toolId: _requiredBoundedString(
                  record.data,
                  'toolId',
                  _maxCategoryLength,
                ),
                payload: Value(encoded),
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

  // ---------------------------------------------------------------------------
  // Wave 2 entity helpers (BLUEPRINT_WAVE2 §2)
  // ---------------------------------------------------------------------------

  Future<SyncRecord?> findCheckInForDay({
    required String authorDeviceId,
    required String day,
  }) async {
    final rows =
        await (_db.select(_db.checkIns)..where(
              (table) =>
                  table.authorDeviceId.equals(authorDeviceId) &
                  table.day.equals(day),
            ))
            .get();
    if (rows.isEmpty) return null;
    rows.sort((a, b) {
      final byUpdated = a.updatedAtUtc.compareTo(b.updatedAtUtc);
      return byUpdated != 0 ? byUpdated : a.id.compareTo(b.id);
    });
    return _mapCheckIn(rows.last);
  }

  /// One check-in per author and local day; repeated saves edit the same row.
  ///
  /// When [clearSharedAt] is true the row becomes private again and its
  /// `sharedAtUtc` is removed, so it no longer enters the pair package.
  Future<SyncRecord> saveCheckIn({
    required String authorDeviceId,
    required String day,
    required int moodScore,
    required int energyScore,
    String? note,
    DateTime? sharedAtUtc,
    bool clearSharedAt = false,
    String? id,
    RecordVisibility? visibility,
    DateTime? at,
  }) async {
    final existing = await findCheckInForDay(
      authorDeviceId: authorDeviceId,
      day: day,
    );
    final now = (at ?? _now()).toUtc();
    final stamp = existing != null && !now.isAfter(existing.updatedAtUtc)
        ? existing.updatedAtUtc.add(const Duration(microseconds: 1))
        : now;
    final createdAt = existing == null
        ? stamp
        : _optionalDate(existing.data, 'createdAtUtc') ?? stamp;
    final existingSharedAt = existing == null || clearSharedAt
        ? null
        : _optionalDate(existing.data, 'sharedAtUtc');
    final effectiveSharedAt = clearSharedAt
        ? null
        : sharedAtUtc?.toUtc() ?? existingSharedAt;
    final effectiveVisibility = effectiveSharedAt == null
        ? RecordVisibility.private
        : visibility ?? RecordVisibility.shared;
    final record = SyncRecord(
      entityType: SyncEntityTypes.checkIn,
      id: existing?.id ?? id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: stamp,
      visibility: effectiveVisibility,
      data: {
        'day': day,
        'moodScore': moodScore,
        'energyScore': energyScore,
        'note': note,
        'sharedAtUtc': effectiveSharedAt?.toIso8601String(),
        'createdAtUtc': createdAt.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createCheckIn({
    required String authorDeviceId,
    required String day,
    required int moodScore,
    required int energyScore,
    String? note,
    DateTime? sharedAtUtc,
    String? id,
    RecordVisibility? visibility,
    DateTime? at,
  }) {
    return saveCheckIn(
      authorDeviceId: authorDeviceId,
      day: day,
      moodScore: moodScore,
      energyScore: energyScore,
      note: note,
      sharedAtUtc: sharedAtUtc,
      id: id,
      visibility: visibility,
      at: at,
    );
  }

  Future<SyncRecord> createNvcDraft({
    required String authorDeviceId,
    String observation = '',
    String feeling = '',
    String need = '',
    String request = '',
    int step = 0,
    String? id,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.nvcDraft,
      id: id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: RecordVisibility.private,
      data: {
        'observation': observation,
        'feeling': feeling,
        'need': need,
        'request': request,
        'step': step,
        'sentAtUtc': null,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> saveNvcDraft({
    required String authorDeviceId,
    String observation = '',
    String feeling = '',
    String need = '',
    String request = '',
    int step = 0,
    String? id,
    DateTime? at,
  }) async {
    final existing = id == null
        ? null
        : await find(SyncEntityTypes.nvcDraft, id);
    if (existing == null) {
      return createNvcDraft(
        authorDeviceId: authorDeviceId,
        observation: observation,
        feeling: feeling,
        need: need,
        request: request,
        step: step,
        id: id,
        at: at,
      );
    }
    final now = (at ?? _now()).toUtc();
    final stamp = _stampAfter(existing, now);
    final record = existing.copyWith(
      updatedAtUtc: stamp,
      data: {
        ...existing.data,
        'observation': observation,
        'feeling': feeling,
        'need': need,
        'request': request,
        'step': step,
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> sendNvcDraft(String id, {DateTime? at}) async {
    final existing = await find(SyncEntityTypes.nvcDraft, id);
    if (existing == null || existing.isDeleted) {
      throw const InvalidSyncRecordException('NVC draft not found');
    }
    final now = (at ?? _now()).toUtc();
    final sentAt = (at ?? _now()).toUtc();
    final data = Map<String, Object?>.from(existing.data)
      ..['sentAtUtc'] = sentAt.toIso8601String();
    final record = existing.copyWith(
      updatedAtUtc: _stampAfter(existing, now),
      visibility: RecordVisibility.shared,
      data: Map.unmodifiable(data),
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createDateIdea({
    required String authorDeviceId,
    required String title,
    required String category,
    required int costTier,
    required int durationMin,
    bool isCustom = true,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.dateIdea,
      id: id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'title': title,
        'category': category,
        'costTier': costTier,
        'durationMin': durationMin,
        'isCustom': isCustom,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createDateSwipe({
    required String authorDeviceId,
    required String ideaId,
    required String verdict,
    String? id,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.dateSwipe,
      id: id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: RecordVisibility.private,
      data: {
        'ideaId': ideaId,
        'verdict': verdict,
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createDateMatch({
    required String authorDeviceId,
    required String ideaId,
    required DateTime matchedAtUtc,
    String? id,
    RecordVisibility visibility = RecordVisibility.shared,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.dateMatch,
      id: id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: visibility,
      data: {
        'ideaId': ideaId,
        'matchedAtUtc': matchedAtUtc.toUtc().toIso8601String(),
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  Future<SyncRecord> createSosSession({
    required String authorDeviceId,
    required DateTime endsAtUtc,
    DateTime? startedAtUtc,
    DateTime? completedAtUtc,
    String? id,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final record = SyncRecord(
      entityType: SyncEntityTypes.sosSession,
      id: id ?? _uuid.v4(),
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: RecordVisibility.private,
      data: {
        'startedAtUtc': (startedAtUtc ?? now).toUtc().toIso8601String(),
        'endsAtUtc': endsAtUtc.toUtc().toIso8601String(),
        'completedAtUtc': completedAtUtc?.toUtc().toIso8601String(),
        'createdAtUtc': now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  /// Projection used for the non-punitive warmth tree: one point per unique
  /// live shared entity id. Editing or re-importing never adds points.
  ///
  /// Daily check-ins contribute at most once per author and local day
  /// (BLUEPRINT_WAVE2 section 3); missed days never subtract points.
  Future<int> warmthPoints() async {
    final records = await allRecords(includePrivate: false);
    final counted = <String>{};
    for (final record in records) {
      if (record.isDeleted) continue;
      if (record.entityType == SyncEntityTypes.checkIn) {
        final day = record.data['day'];
        counted.add('${record.entityType}:${record.authorId}:$day');
      } else {
        counted.add('${record.entityType}:${record.id}');
      }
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

  SyncRecord _mapCheckIn(CheckIn row) {
    return SyncRecord(
      entityType: SyncEntityTypes.checkIn,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'day': row.day,
        'moodScore': row.moodScore,
        'energyScore': row.energyScore,
        'note': row.note,
        'sharedAtUtc': row.sharedAtUtc?.toUtc().toIso8601String(),
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapNvcDraft(NvcDraft row) {
    return SyncRecord(
      entityType: SyncEntityTypes.nvcDraft,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'observation': row.observation,
        'feeling': row.feeling,
        'need': row.need,
        'request': row.request,
        'step': row.step,
        'sentAtUtc': row.sentAtUtc?.toUtc().toIso8601String(),
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapDateIdea(DateIdea row) {
    return SyncRecord(
      entityType: SyncEntityTypes.dateIdea,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'title': row.title,
        'category': row.category,
        'costTier': row.costTier,
        'durationMin': row.durationMin,
        'isCustom': row.isCustom,
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapDateSwipe(DateSwipe row) {
    return SyncRecord(
      entityType: SyncEntityTypes.dateSwipe,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'ideaId': row.ideaId,
        'verdict': row.verdict,
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapDateMatch(DateMatch row) {
    return SyncRecord(
      entityType: SyncEntityTypes.dateMatch,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'ideaId': row.ideaId,
        'matchedAtUtc': row.matchedAtUtc.toUtc().toIso8601String(),
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  /// Creates or updates a tool record. Shared unless [isPrivate].
  Future<SyncRecord> saveToolEntry({
    required String authorDeviceId,
    required String toolId,
    required Map<String, Object?> payload,
    bool isPrivate = false,
    String? id,
    DateTime? at,
  }) async {
    final now = (at ?? _now()).toUtc();
    final resolvedId = id ?? _uuid.v4();
    final existing = await find(SyncEntityTypes.toolEntry, resolvedId);
    final record = SyncRecord(
      entityType: SyncEntityTypes.toolEntry,
      id: resolvedId,
      authorId: authorDeviceId,
      updatedAtUtc: now,
      visibility: isPrivate
          ? RecordVisibility.private
          : RecordVisibility.shared,
      data: {
        'toolId': toolId,
        'payload': payload,
        'createdAtUtc': existing?.data['createdAtUtc'] ?? now.toIso8601String(),
      },
    );
    await write(record);
    return record;
  }

  SyncRecord _mapToolEntry(ToolEntry row) {
    Object? payload;
    try {
      payload = jsonDecode(row.payload);
    } on FormatException {
      payload = const <String, Object?>{};
    }
    return SyncRecord(
      entityType: SyncEntityTypes.toolEntry,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'toolId': row.toolId,
        'payload': payload is Map ? payload : const <String, Object?>{},
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  SyncRecord _mapSosSession(SosSession row) {
    return SyncRecord(
      entityType: SyncEntityTypes.sosSession,
      id: row.id,
      authorId: row.authorDeviceId,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      visibility: _parseWave2Visibility(row.isPrivate),
      schemaVersion: row.schemaVersion,
      data: {
        'startedAtUtc': row.startedAtUtc?.toUtc().toIso8601String(),
        'endsAtUtc': row.endsAtUtc.toUtc().toIso8601String(),
        'completedAtUtc': row.completedAtUtc?.toUtc().toIso8601String(),
        'createdAtUtc': row.createdAtUtc.toUtc().toIso8601String(),
      },
    );
  }

  RecordVisibility _parseVisibility(String raw) {
    return raw == RecordVisibility.private.name
        ? RecordVisibility.private
        : RecordVisibility.shared;
  }

  RecordVisibility _parseWave2Visibility(bool isPrivate) {
    return isPrivate ? RecordVisibility.private : RecordVisibility.shared;
  }

  bool _isValidDay(String value) {
    if (value.length != _maxCheckInDayLength) return false;
    final match = _dayPattern.firstMatch(value);
    if (match == null) return false;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);
    return date.year == year && date.month == month && date.day == day;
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

  DateTime _stampAfter(SyncRecord existing, DateTime now) {
    final stamp = now.toUtc();
    final previous = existing.updatedAtUtc.toUtc();
    if (stamp.isAfter(previous)) return stamp;
    return previous.add(const Duration(microseconds: 1));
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

  bool? _optionalBool(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    throw InvalidSyncRecordException('Invalid "$key"');
  }

  DateTime _requiredDate(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is DateTime) return value.toUtc();
    if (value is! String) {
      throw InvalidSyncRecordException('Missing or invalid "$key"');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return parsed.toUtc();
  }

  DateTime? _optionalDate(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is DateTime) return value.toUtc();
    if (value is! String || value.isEmpty) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw InvalidSyncRecordException('Invalid "$key"');
    }
    return parsed.toUtc();
  }
}
