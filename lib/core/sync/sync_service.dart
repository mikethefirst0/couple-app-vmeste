import 'dart:convert';
import 'dart:typed_data';

import '../dates/date_ideas.dart';
import '../db/app_database.dart';
import '../db/sync_repository.dart';
import '../pairing/pairing_models.dart';
import '../pairing/pairing_store.dart';
import 'sync_crypto.dart';
import 'sync_models.dart';

/// Single synchronisation pipeline: export shared records into an encrypted
/// package, import a peer package with deterministic LWW merge.
class SyncService {
  SyncService({
    required AppDatabase database,
    required this.pairingStore,
    SyncCrypto? crypto,
    SyncRepository? repository,
    this.resolver = const MergeResolver(),
    DateTime Function()? now,
  }) : _db = database,
       _crypto = crypto ?? SyncCrypto(),
       _now = now ?? DateTime.now,
       repository = repository ?? SyncRepository(database, now: now);

  final AppDatabase _db;
  final PairingStore pairingStore;
  final SyncCrypto _crypto;
  final MergeResolver resolver;
  final DateTime Function() _now;
  final SyncRepository repository;

  /// Exports only `shared` records (including tombstones) and encrypts them
  /// with AES-256-GCM using the pair key.
  ///
  /// Throws [MissingSyncKeyException] if the pair key is absent. There is no
  /// plaintext fallback.
  Future<Uint8List> exportEncryptedPackage() async {
    final secret = await _requireSecret();
    final records = await repository.exportableRecords();
    if (records.any((record) => record.isPrivate)) {
      throw StateError('Private records must never be exported.');
    }
    if (records.any((record) => !SyncEntityTypes.isExportableRecord(record))) {
      throw StateError('Non-exportable records must never be exported.');
    }

    final package = SyncPackage(
      pairId: secret.pairId,
      senderMemberId: secret.memberId,
      senderDisplayName: secret.displayName,
      generatedAtUtc: _now().toUtc(),
      records: records,
      likeHashes: await _localLikeHashes(secret),
    );
    final clearText = utf8.encode(jsonEncode(package.toJson()));
    return _crypto.encrypt(
      clearText: clearText,
      keyBytes: secret.keyBytes,
      pairId: secret.pairId,
    );
  }

  /// Decrypts and merges a peer package in one SQLite transaction.
  ///
  /// Repeated import of the same package is idempotent.
  Future<ImportReport> importEncryptedPackage(Uint8List envelopeBytes) async {
    final secret = await _requireSecret();
    final clearText = await _crypto.decrypt(
      envelopeBytes: envelopeBytes,
      keyBytes: secret.keyBytes,
      expectedPairId: secret.pairId,
    );

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(clearText));
    } on FormatException {
      throw const InvalidSyncPackageException('Package is not valid JSON');
    }
    if (decoded is! Map) {
      throw const InvalidSyncPackageException('Package must be an object');
    }
    final SyncPackage package;
    try {
      package = SyncPackage.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    } on InvalidSyncRecordException catch (error) {
      throw InvalidSyncPackageException(error.message);
    }
    if (package.protocolVersion != syncProtocolVersion) {
      throw InvalidSyncPackageException(
        'Unsupported protocol version: ${package.protocolVersion}',
      );
    }
    if (package.pairId != secret.pairId) {
      throw const InvalidSyncPackageException('Package pairId mismatch');
    }

    // Persist learned partner metadata before touching the database so a
    // secure-storage failure cannot report an error after a committed import.
    if (secret.partnerMemberId == null &&
        package.senderMemberId != secret.memberId) {
      await pairingStore.write(
        secret.copyWith(
          partnerMemberId: package.senderMemberId,
          partnerDisplayName: package.senderDisplayName,
        ),
      );
    }

    final ImportReport report;
    try {
      report = await _db.transaction(() async {
        var added = 0;
        var updated = 0;
        var skipped = 0;
        var skippedPrivate = 0;

        for (final incoming in package.records) {
          // Defence in depth: a malformed peer package must not inject private
          // records into this device.
          if (incoming.visibility == RecordVisibility.private) {
            skippedPrivate++;
            continue;
          }
          if (!SyncEntityTypes.all.contains(incoming.entityType)) {
            skipped++;
            continue;
          }
          // Defence in depth: never import local-only/private-by-default
          // Wave 2 records (DateSwipe, SosSession, unsent NvcDraft,
          // unshared CheckIn, built-in DateIdea) from a peer package.
          if (!SyncEntityTypes.isExportableRecord(incoming)) {
            if (incoming.entityType == SyncEntityTypes.dateIdea) {
              skipped++;
            } else {
              skippedPrivate++;
            }
            continue;
          }

          final local = await repository.find(incoming.entityType, incoming.id);
          switch (resolver.decide(incoming: incoming, local: local)) {
            case MergeOutcome.added:
              await repository.write(incoming);
              added++;
            case MergeOutcome.updated:
              await repository.write(incoming);
              updated++;
            case MergeOutcome.skipped:
              skipped++;
          }
        }

        final newMatches = await _recordMutualLikes(secret, package.likeHashes);

        return ImportReport(
          newMatches: newMatches,
          added: added,
          updated: updated,
          skipped: skipped,
          skippedPrivate: skippedPrivate,
        );
      });
    } on InvalidSyncRecordException catch (error) {
      throw InvalidSyncPackageException(error.message);
    }

    return report;
  }

  /// Latest verdict per idea from this member's private swipes.
  Future<Set<String>> _localLikedIdeaIds(PairingSecret secret) async {
    final swipes = (await repository.allRecords(includePrivate: true)).where(
      (record) =>
          record.entityType == SyncEntityTypes.dateSwipe &&
          !record.isDeleted &&
          record.authorId == secret.memberId,
    );
    final latest = <String, SyncRecord>{};
    for (final swipe in swipes) {
      final ideaId = swipe.data['ideaId'];
      if (ideaId is! String) continue;
      final previous = latest[ideaId];
      if (previous == null ||
          swipe.updatedAtUtc.isAfter(previous.updatedAtUtc) ||
          (swipe.updatedAtUtc == previous.updatedAtUtc &&
              swipe.id.compareTo(previous.id) > 0)) {
        latest[ideaId] = swipe;
      }
    }
    return {
      for (final entry in latest.entries)
        if (entry.value.data['verdict'] == swipeLike) entry.key,
    };
  }

  /// Only HMAC hashes of likes are exported; skips never leave the device.
  Future<List<String>> _localLikeHashes(PairingSecret secret) async {
    final liked = await _localLikedIdeaIds(secret);
    final hashes = <String>[
      for (final ideaId in liked) await dateLikeHash(secret.keyBytes, ideaId),
    ]..sort();
    return hashes;
  }

  /// Intersects partner like hashes with local likes and stores matches with
  /// deterministic ids (idempotent across repeated exchanges).
  Future<int> _recordMutualLikes(
    PairingSecret secret,
    List<String> partnerHashes,
  ) async {
    if (partnerHashes.isEmpty) return 0;
    final mutual = await mutualLikes(
      pairKey: secret.keyBytes,
      localLikedIdeaIds: await _localLikedIdeaIds(secret),
      partnerLikeHashes: partnerHashes,
    );
    var created = 0;
    for (final ideaId in mutual.toList()..sort()) {
      final id = await dateMatchId(secret.keyBytes, ideaId);
      final existing = await repository.find(SyncEntityTypes.dateMatch, id);
      if (existing != null) continue;
      final at = _now().toUtc();
      await repository.createDateMatch(
        id: id,
        authorDeviceId: secret.memberId,
        ideaId: ideaId,
        matchedAtUtc: at,
        at: at,
      );
      created++;
    }
    return created;
  }

  Future<PairingSecret> _requireSecret() async {
    final secret = await pairingStore.read();
    if (secret == null) {
      throw const MissingSyncKeyException(
        'Pairing key is not stored; cannot encrypt or decrypt sync package.',
      );
    }
    if (secret.keyBytes.length != pairingKeyLengthBytes) {
      throw const MissingSyncKeyException(
        'Stored pairing key is not 256 bits.',
      );
    }
    return secret;
  }
}
