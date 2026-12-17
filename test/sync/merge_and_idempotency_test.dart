import 'dart:convert';
import 'dart:typed_data';

import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_test_helpers.dart';

SyncRecord _record({
  required String id,
  required String authorId,
  required DateTime updatedAtUtc,
  DateTime? deletedAtUtc,
  String text = 'text',
  RecordVisibility visibility = RecordVisibility.shared,
}) {
  return SyncRecord(
    entityType: SyncEntityTypes.gratitude,
    id: id,
    authorId: authorId,
    updatedAtUtc: updatedAtUtc,
    deletedAtUtc: deletedAtUtc,
    visibility: visibility,
    data: {
      'text': text,
      'reaction': null,
      'createdAtUtc': DateTime.utc(2026).toIso8601String(),
    },
  );
}

void main() {
  final keyBytes = List<int>.generate(32, (index) => 100 + index);
  const pairId = 'pair-merge';
  final base = DateTime.utc(2026, 2, 1, 10);

  group('deterministic merge resolver', () {
    const resolver = MergeResolver();

    test('new record is added', () {
      final incoming = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
      );
      expect(
        resolver.decide(incoming: incoming, local: null),
        MergeOutcome.added,
      );
    });

    test('later updatedAtUtc wins', () {
      final local = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
        text: 'old',
      );
      final incoming = _record(
        id: 'r1',
        authorId: 'member-b',
        updatedAtUtc: base.add(const Duration(seconds: 1)),
        text: 'new',
      );
      expect(
        resolver.decide(incoming: incoming, local: local),
        MergeOutcome.updated,
      );
      expect(
        resolver.decide(incoming: local, local: incoming),
        MergeOutcome.skipped,
      );
    });

    test('equal timestamps use lexicographically larger authorId', () {
      final smaller = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
        text: 'A',
      );
      final larger = _record(
        id: 'r1',
        authorId: 'member-b',
        updatedAtUtc: base,
        text: 'B',
      );
      expect(
        resolver.decide(incoming: larger, local: smaller),
        MergeOutcome.updated,
      );
      expect(
        resolver.decide(incoming: smaller, local: larger),
        MergeOutcome.skipped,
      );
      // Reversed comparison is symmetric and deterministic.
      expect(larger.compareTo(smaller), greaterThan(0));
      expect(smaller.compareTo(larger), lessThan(0));
    });

    test('equal timestamps and author: tombstone beats a live record', () {
      final live = _record(id: 'r1', authorId: 'member-a', updatedAtUtc: base);
      final tombstone = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
        deletedAtUtc: base,
      );
      expect(
        resolver.decide(incoming: tombstone, local: live),
        MergeOutcome.updated,
      );
      expect(
        resolver.decide(incoming: live, local: tombstone),
        MergeOutcome.skipped,
      );
    });

    test('equal metadata falls back to canonical payload hash ordering', () {
      final first = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
        text: 'alpha',
      );
      final second = _record(
        id: 'r1',
        authorId: 'member-a',
        updatedAtUtc: base,
        text: 'beta',
      );
      final firstWins = first.compareTo(second) > 0;
      final winner = firstWins ? first : second;
      final loser = firstWins ? second : first;
      expect(
        resolver.decide(incoming: winner, local: loser),
        MergeOutcome.updated,
      );
      expect(
        resolver.decide(incoming: loser, local: winner),
        MergeOutcome.skipped,
      );
    });
  });

  group('import guarantees', () {
    late TestDevice deviceA;
    late TestDevice deviceB;

    setUp(() async {
      deviceA = await createTestDevice(
        pairId: pairId,
        memberId: 'member-a',
        partnerMemberId: 'member-b',
        keyBytes: keyBytes,
      );
      deviceB = await createTestDevice(
        pairId: pairId,
        memberId: 'member-b',
        partnerMemberId: 'member-a',
        keyBytes: keyBytes,
      );
    });

    tearDown(() async {
      await deviceA.close();
      await deviceB.close();
    });

    test(
      'repeated import is idempotent and warmth points are a projection',
      () async {
        await deviceA.repo.createGratitude(
          authorId: 'member-a',
          id: 'g1',
          text: 'thanks',
          at: base,
        );
        await deviceA.repo.createBatteryLog(
          authorId: 'member-a',
          id: 'b1',
          level: 70,
          at: base,
        );

        final pkg1 = await deviceA.sync.exportEncryptedPackage();
        final first = await deviceB.sync.importEncryptedPackage(pkg1);
        expect(first.added, 2);
        expect(first.updated, 0);
        expect(first.skipped, 0);
        expect(await deviceB.repo.warmthPoints(), 2);

        // Editing a record updates it, but never multiplies tree points.
        await deviceA.repo.write(
          SyncRecord(
            entityType: SyncEntityTypes.gratitude,
            id: 'g1',
            authorId: 'member-a',
            updatedAtUtc: base.add(const Duration(minutes: 1)),
            visibility: RecordVisibility.shared,
            data: {
              'text': 'thanks again',
              'reaction': 'heart',
              'createdAtUtc': base.toIso8601String(),
            },
          ),
        );
        final pkg2 = await deviceA.sync.exportEncryptedPackage();
        final updateReport = await deviceB.sync.importEncryptedPackage(pkg2);
        expect(updateReport.updated, 1);
        expect(updateReport.added, 0);
        expect(await deviceB.repo.warmthPoints(), 2);

        final repeat = await deviceB.sync.importEncryptedPackage(pkg2);
        expect(repeat.added, 0);
        expect(repeat.updated, 0);
        expect(repeat.skipped, 2);
        expect(await deviceB.repo.warmthPoints(), 2);
      },
    );

    test('private records inside a peer package are rejected', () async {
      final malicious = SyncPackage(
        pairId: pairId,
        senderMemberId: 'member-b',
        generatedAtUtc: base,
        records: [
          _record(
            id: 'smuggled',
            authorId: 'member-b',
            updatedAtUtc: base,
            text: 'should not be stored',
            visibility: RecordVisibility.private,
          ),
        ],
      );
      final encrypted = await SyncCrypto().encrypt(
        clearText: utf8.encode(jsonEncode(malicious.toJson())),
        keyBytes: keyBytes,
        pairId: pairId,
      );
      final report = await deviceA.sync.importEncryptedPackage(
        Uint8List.fromList(encrypted),
      );
      expect(report.added, 0);
      expect(report.skippedPrivate, 1);
      expect(await deviceA.repo.allRecords(includePrivate: true), isEmpty);
    });

    test(
      'wrong pairId inside the encrypted package rejects the whole import',
      () async {
        final wrongPair = SyncPackage(
          pairId: 'other-pair',
          senderMemberId: 'member-b',
          generatedAtUtc: base,
          records: [
            _record(id: 'r1', authorId: 'member-b', updatedAtUtc: base),
          ],
        );
        final encrypted = await SyncCrypto().encrypt(
          clearText: utf8.encode(jsonEncode(wrongPair.toJson())),
          keyBytes: keyBytes,
          pairId: pairId,
        );
        await expectLater(
          deviceA.sync.importEncryptedPackage(Uint8List.fromList(encrypted)),
          throwsA(isA<InvalidSyncPackageException>()),
        );
        expect(await deviceA.repo.allRecords(includePrivate: true), isEmpty);
      },
    );

    test('wrong protocolVersion rejects the whole import', () async {
      final wrongVersion = SyncPackage(
        pairId: pairId,
        protocolVersion: 99,
        senderMemberId: 'member-b',
        generatedAtUtc: base,
        records: [_record(id: 'r1', authorId: 'member-b', updatedAtUtc: base)],
      );
      final encrypted = await SyncCrypto().encrypt(
        clearText: utf8.encode(jsonEncode(wrongVersion.toJson())),
        keyBytes: keyBytes,
        pairId: pairId,
      );
      await expectLater(
        deviceA.sync.importEncryptedPackage(Uint8List.fromList(encrypted)),
        throwsA(isA<InvalidSyncPackageException>()),
      );
      expect(await deviceA.repo.allRecords(includePrivate: true), isEmpty);
    });

    test('all four entity types round-trip through the package', () async {
      await deviceA.repo.createGratitude(
        authorId: 'member-a',
        id: 'g1',
        text: 'g',
        at: base,
      );
      await deviceA.repo.createLoveMapAnswer(
        authorId: 'member-a',
        id: 'l1',
        questionId: 'q1',
        answer: 'a',
        at: base,
      );
      await deviceA.repo.createBatteryLog(
        authorId: 'member-a',
        id: 'b1',
        level: 55,
        note: 'n',
        at: base,
      );
      await deviceA.repo.createImportantDate(
        authorId: 'member-a',
        id: 'd1',
        title: 'Anniversary',
        dateUtc: base.add(const Duration(days: 30)),
        reminderDaysBefore: 3,
        at: base,
      );

      final report = await deviceB.sync.importEncryptedPackage(
        await deviceA.sync.exportEncryptedPackage(),
      );
      expect(report.added, 4);

      for (final pair in [
        (SyncEntityTypes.gratitude, 'g1'),
        (SyncEntityTypes.loveMap, 'l1'),
        (SyncEntityTypes.battery, 'b1'),
        (SyncEntityTypes.importantDate, 'd1'),
      ]) {
        final record = await deviceB.repo.find(pair.$1, pair.$2);
        expect(record, isNotNull, reason: '${pair.$1} ${pair.$2}');
        expect(record!.isDeleted, isFalse);
        expect(record.schemaVersion, 1);
      }
    });
  });
}
