import 'dart:convert';

/// Wire protocol version for the encrypted couple package.
const int syncProtocolVersion = 1;

/// Visibility of a synchronisable record.
///
/// Private records are personal-only and must never be included in a couple
/// package (BLUEPRINT §3).
enum RecordVisibility { shared, private }

abstract final class SyncEntityTypes {
  static const String gratitude = 'gratitude';
  static const String loveMap = 'loveMap';
  static const String battery = 'battery';
  static const String importantDate = 'importantDate';

  // Wave 2 entities (BLUEPRINT_WAVE2 §2).
  static const String checkIn = 'checkIn';
  static const String nvcDraft = 'nvcDraft';
  static const String dateIdea = 'dateIdea';
  static const String dateSwipe = 'dateSwipe';
  static const String dateMatch = 'dateMatch';
  static const String sosSession = 'sosSession';

  /// Generic tool records (partner profile, love languages, spoons, Fair Play).
  static const String toolEntry = 'toolEntry';

  static const Set<String> all = {
    gratitude,
    loveMap,
    battery,
    importantDate,
    checkIn,
    nvcDraft,
    dateIdea,
    dateSwipe,
    dateMatch,
    sosSession,
    toolEntry,
  };

  /// Entities that must never leave the device through the pair package.
  static const Set<String> localOnly = {dateSwipe, sosSession};

  /// Whether a record is allowed into the encrypted pair package.
  ///
  /// Private records, local-only entities, unsent NVC drafts, unshared
  /// check-ins and built-in date ideas are all excluded.
  static bool isExportableRecord(SyncRecord record) {
    if (record.isPrivate) return false;
    switch (record.entityType) {
      case dateSwipe:
      case sosSession:
        return false;
      case nvcDraft:
        return _hasTimestamp(record.data['sentAtUtc']);
      case checkIn:
        return _hasTimestamp(record.data['sharedAtUtc']);
      case dateIdea:
        return record.data['isCustom'] == true;
      default:
        return all.contains(record.entityType);
    }
  }

  static bool _hasTimestamp(Object? value) {
    if (value is DateTime) return true;
    if (value is! String || value.trim().isEmpty) return false;
    return DateTime.tryParse(value) != null;
  }
}

class InvalidSyncRecordException implements Exception {
  const InvalidSyncRecordException(this.message);

  final String message;

  @override
  String toString() => 'InvalidSyncRecordException: $message';
}

/// A single synchronisable entity in a transport-neutral form.
///
/// The mandatory system fields mirror BLUEPRINT §3: `id`, `authorId`,
/// `updatedAtUtc`, `deletedAtUtc` (tombstone), `visibility` and
/// `schemaVersion`. Entity-specific values live in [data].
class SyncRecord {
  const SyncRecord({
    required this.entityType,
    required this.id,
    required this.authorId,
    required this.updatedAtUtc,
    required this.visibility,
    required this.data,
    this.deletedAtUtc,
    this.schemaVersion = 1,
  });

  final String entityType;
  final String id;
  final String authorId;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final RecordVisibility visibility;
  final int schemaVersion;
  final Map<String, Object?> data;

  bool get isDeleted => deletedAtUtc != null;

  bool get isPrivate => visibility == RecordVisibility.private;

  Map<String, Object?> toJson() {
    return {
      'entityType': entityType,
      'id': id,
      'authorId': authorId,
      'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
      'deletedAtUtc': deletedAtUtc?.toUtc().toIso8601String(),
      'visibility': visibility.name,
      'schemaVersion': schemaVersion,
      'data': data,
    };
  }

  factory SyncRecord.fromJson(Map<String, Object?> json) {
    final entityType = json['entityType'];
    if (entityType is! String || !SyncEntityTypes.all.contains(entityType)) {
      throw InvalidSyncRecordException('Unknown entityType: $entityType');
    }

    final id = _requiredString(json, 'id');
    final authorId = _requiredString(json, 'authorId');
    final updatedAtUtc = _requiredUtc(json, 'updatedAtUtc');
    final deletedAtUtc = _optionalUtc(json, 'deletedAtUtc');
    final visibilityRaw = json['visibility'];
    final visibility = switch (visibilityRaw) {
      'shared' => RecordVisibility.shared,
      'private' => RecordVisibility.private,
      _ => throw InvalidSyncRecordException(
        'Unknown visibility: $visibilityRaw',
      ),
    };

    final schemaVersion = json['schemaVersion'];
    if (schemaVersion is! int || schemaVersion < 1) {
      throw InvalidSyncRecordException('Invalid schemaVersion: $schemaVersion');
    }

    final rawData = json['data'];
    if (rawData is! Map) {
      throw InvalidSyncRecordException('Record data must be an object');
    }
    final data = rawData.map((key, value) => MapEntry(key.toString(), value));

    return SyncRecord(
      entityType: entityType,
      id: id,
      authorId: authorId,
      updatedAtUtc: updatedAtUtc,
      deletedAtUtc: deletedAtUtc,
      visibility: visibility,
      schemaVersion: schemaVersion,
      data: Map.unmodifiable(data),
    );
  }

  /// Deterministic ordering used by the merge resolver.
  ///
  /// 1. Later `updatedAtUtc` wins.
  /// 2. Equal timestamps are broken by the lexicographically larger `authorId`.
  /// 3. A tombstone wins over a live record with otherwise equal metadata.
  /// 4. The canonical payload is the final deterministic tie-breaker.
  int compareTo(SyncRecord other) {
    final byUpdatedAt = updatedAtUtc.toUtc().compareTo(
      other.updatedAtUtc.toUtc(),
    );
    if (byUpdatedAt != 0) return byUpdatedAt;

    final byAuthor = authorId.compareTo(other.authorId);
    if (byAuthor != 0) return byAuthor;

    if (isDeleted != other.isDeleted) {
      return isDeleted ? 1 : -1;
    }

    return canonicalJson(data).compareTo(canonicalJson(other.data));
  }

  SyncRecord copyWith({
    DateTime? updatedAtUtc,
    DateTime? deletedAtUtc,
    RecordVisibility? visibility,
    Map<String, Object?>? data,
  }) {
    return SyncRecord(
      entityType: entityType,
      id: id,
      authorId: authorId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      visibility: visibility ?? this.visibility,
      schemaVersion: schemaVersion,
      data: data ?? this.data,
    );
  }
}

class SyncPackage {
  const SyncPackage({
    required this.pairId,
    required this.senderMemberId,
    required this.generatedAtUtc,
    required this.records,
    this.senderDisplayName,
    this.protocolVersion = syncProtocolVersion,
    this.likeHashes = const [],
  });

  final int protocolVersion;
  final String pairId;
  final String senderMemberId;
  final String? senderDisplayName;
  final DateTime generatedAtUtc;
  final List<SyncRecord> records;

  /// HMAC-SHA256(pair key, ideaId) of this sender's date likes only.
  final List<String> likeHashes;

  Map<String, Object?> toJson() {
    return {
      'protocolVersion': protocolVersion,
      'pairId': pairId,
      'senderMemberId': senderMemberId,
      'senderDisplayName': senderDisplayName,
      'generatedAtUtc': generatedAtUtc.toUtc().toIso8601String(),
      'records': records.map((record) => record.toJson()).toList(),
      if (likeHashes.isNotEmpty) 'likeHashes': likeHashes,
    };
  }

  factory SyncPackage.fromJson(Map<String, Object?> json) {
    final protocolVersion = json['protocolVersion'];
    if (protocolVersion is! int) {
      throw const InvalidSyncRecordException('Missing protocolVersion');
    }

    final rawRecords = json['records'];
    if (rawRecords is! List) {
      throw const InvalidSyncRecordException('Package records must be a list');
    }

    final rawLikes = json['likeHashes'];
    if (rawLikes != null &&
        (rawLikes is! List || rawLikes.any((item) => item is! String))) {
      throw const InvalidSyncRecordException('likeHashes must be strings');
    }

    return SyncPackage(
      likeHashes: rawLikes == null
          ? const []
          : List<String>.unmodifiable(rawLikes as List),
      protocolVersion: protocolVersion,
      pairId: _requiredString(json, 'pairId'),
      senderMemberId: _requiredString(json, 'senderMemberId'),
      senderDisplayName: _optionalString(json, 'senderDisplayName'),
      generatedAtUtc: _requiredUtc(json, 'generatedAtUtc'),
      records: rawRecords
          .map((raw) {
            if (raw is! Map) {
              throw const InvalidSyncRecordException(
                'Record must be an object',
              );
            }
            return SyncRecord.fromJson(
              raw.map((key, value) => MapEntry(key.toString(), value)),
            );
          })
          .toList(growable: false),
    );
  }
}

enum MergeOutcome { added, updated, skipped }

class MergeResolver {
  const MergeResolver();

  MergeOutcome decide({required SyncRecord incoming, SyncRecord? local}) {
    if (local == null) return MergeOutcome.added;
    return incoming.compareTo(local) > 0
        ? MergeOutcome.updated
        : MergeOutcome.skipped;
  }
}

class ImportReport {
  const ImportReport({
    this.added = 0,
    this.updated = 0,
    this.skipped = 0,
    this.skippedPrivate = 0,
    this.newMatches = 0,
  });

  final int added;
  final int updated;
  final int skipped;
  final int skippedPrivate;

  /// Mutual date likes discovered during this import.
  final int newMatches;

  int get total => added + updated + skipped + skippedPrivate;

  ImportReport operator +(ImportReport other) {
    return ImportReport(
      added: added + other.added,
      updated: updated + other.updated,
      skipped: skipped + other.skipped,
      skippedPrivate: skippedPrivate + other.skippedPrivate,
      newMatches: newMatches + other.newMatches,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'added': added,
      'updated': updated,
      'skipped': skipped,
      'skippedPrivate': skippedPrivate,
    };
  }

  @override
  String toString() =>
      'ImportReport(added: $added, updated: $updated, '
      'skipped: $skipped, skippedPrivate: $skippedPrivate)';
}

/// Stable JSON encoding with sorted object keys, used for deterministic
/// payload comparison between devices.
String canonicalJson(Object? value) => jsonEncode(_canonicalize(value));

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((key) => key.toString()).toList()..sort();
    return {for (final key in keys) key: _canonicalize(value[key])};
  }
  if (value is Iterable) {
    return value.map(_canonicalize).toList(growable: false);
  }
  return value;
}

String _requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw InvalidSyncRecordException('Missing $key');
  }
  return value;
}

String? _optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) {
    throw InvalidSyncRecordException('Invalid $key');
  }
  return value;
}

DateTime _requiredUtc(Map<String, Object?> json, String key) {
  final value = _optionalUtc(json, key);
  if (value == null) {
    throw InvalidSyncRecordException('Missing $key');
  }
  return value;
}

DateTime? _optionalUtc(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) {
    throw InvalidSyncRecordException('Invalid $key');
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw InvalidSyncRecordException('Invalid $key');
  }
  return parsed.toUtc();
}
