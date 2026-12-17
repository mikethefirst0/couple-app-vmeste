import 'dart:convert';
import 'dart:typed_data';

import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_test_helpers.dart';

void main() {
  final keyBytes = List<int>.generate(32, (index) => index + 1);
  final day0 = DateTime.utc(2026, 1, 1, 12);

  late TestDevice deviceA;
  late TestDevice deviceB;

  setUp(() async {
    deviceA = await createTestDevice(
      pairId: 'pair-offline-gap',
      memberId: 'member-a',
      partnerMemberId: 'member-b',
      keyBytes: keyBytes,
      displayName: 'A',
    );
    deviceB = await createTestDevice(
      pairId: 'pair-offline-gap',
      memberId: 'member-b',
      partnerMemberId: 'member-a',
      keyBytes: keyBytes,
      displayName: 'B',
    );
  });

  tearDown(() async {
    await deviceA.close();
    await deviceB.close();
  });

  test(
    'offline gap 3 weeks: 21 days of independent edits and deletions converge',
    () async {
      await deviceA.repo.createGratitude(
        authorId: 'member-a',
        id: 'shared-edit',
        text: 'initial',
        at: day0,
      );
      await deviceA.repo.createGratitude(
        authorId: 'member-a',
        id: 'common-delete',
        text: 'to be deleted',
        at: day0,
      );

      // Initial pairing exchange.
      await deviceB.sync.importEncryptedPackage(
        await deviceA.sync.exportEncryptedPackage(),
      );

      // 21 days without any sync: each device creates one entity per day.
      for (var day = 1; day <= 21; day++) {
        final timestamp = day0.add(Duration(days: day));
        await deviceA.repo.createGratitude(
          authorId: 'member-a',
          id: 'a-day-$day',
          text: 'A gratitude $day',
          at: timestamp,
        );
        await deviceB.repo.createLoveMapAnswer(
          authorId: 'member-b',
          id: 'b-day-$day',
          questionId: 'q-$day',
          answer: 'B answer $day',
          at: timestamp,
        );
      }

      // Independent edits on the same shared record: B's day 12 wins.
      await deviceA.repo.write(
        SyncRecord(
          entityType: SyncEntityTypes.gratitude,
          id: 'shared-edit',
          authorId: 'member-a',
          updatedAtUtc: day0.add(const Duration(days: 5)),
          visibility: RecordVisibility.shared,
          data: {
            'text': 'A edit day 5',
            'reaction': null,
            'createdAtUtc': day0.toIso8601String(),
          },
        ),
      );
      final sharedOnB = await deviceB.repo.find(
        SyncEntityTypes.gratitude,
        'shared-edit',
      );
      await deviceB.repo.write(
        SyncRecord(
          entityType: SyncEntityTypes.gratitude,
          id: 'shared-edit',
          authorId: 'member-b',
          updatedAtUtc: day0.add(const Duration(days: 12)),
          visibility: RecordVisibility.shared,
          data: {...sharedOnB!.data, 'text': 'B edit day 12'},
        ),
      );

      // Stale edit (day 8) versus a later tombstone (day 10).
      final commonOnB = await deviceB.repo.find(
        SyncEntityTypes.gratitude,
        'common-delete',
      );
      await deviceB.repo.write(
        SyncRecord(
          entityType: SyncEntityTypes.gratitude,
          id: 'common-delete',
          authorId: 'member-b',
          updatedAtUtc: day0.add(const Duration(days: 8)),
          visibility: RecordVisibility.shared,
          data: {...commonOnB!.data, 'text': 'B stale edit day 8'},
        ),
      );
      await deviceA.repo.softDelete(
        entityType: SyncEntityTypes.gratitude,
        id: 'common-delete',
        authorId: 'member-a',
        at: day0.add(const Duration(days: 10)),
      );

      // Each device also deletes one of its own daily records.
      await deviceA.repo.softDelete(
        entityType: SyncEntityTypes.gratitude,
        id: 'a-day-4',
        authorId: 'member-a',
        at: day0.add(const Duration(days: 15)),
      );
      await deviceB.repo.softDelete(
        entityType: SyncEntityTypes.loveMap,
        id: 'b-day-6',
        authorId: 'member-b',
        at: day0.add(const Duration(days: 18)),
      );

      // Private records stay local.
      await deviceA.repo.createGratitude(
        authorId: 'member-a',
        id: 'private-a',
        text: 'secret A',
        visibility: RecordVisibility.private,
        at: day0.add(const Duration(days: 3)),
      );
      await deviceB.repo.createGratitude(
        authorId: 'member-b',
        id: 'private-b',
        text: 'secret B',
        visibility: RecordVisibility.private,
        at: day0.add(const Duration(days: 4)),
      );

      // Still offline: no cross-device records yet.
      expect(
        await deviceB.repo.find(SyncEntityTypes.gratitude, 'a-day-1'),
        isNull,
      );
      expect(
        await deviceA.repo.find(SyncEntityTypes.loveMap, 'b-day-1'),
        isNull,
      );

      // End of the 3-week offline gap: exchange packages once.
      final exportA = await deviceA.sync.exportEncryptedPackage();
      final exportB = await deviceB.sync.exportEncryptedPackage();
      final reportOnB = await deviceB.sync.importEncryptedPackage(exportA);
      final reportOnA = await deviceA.sync.importEncryptedPackage(exportB);

      expect(reportOnB.skippedPrivate, 0);
      expect(reportOnA.skippedPrivate, 0);
      expect(reportOnB.added, greaterThan(0));
      expect(reportOnA.added, greaterThan(0));

      // Idempotent convergence round.
      await deviceB.sync.importEncryptedPackage(
        await deviceA.sync.exportEncryptedPackage(),
      );
      await deviceA.sync.importEncryptedPackage(
        await deviceB.sync.exportEncryptedPackage(),
      );

      final recordsA = await deviceA.repo.allRecords(includePrivate: false);
      final recordsB = await deviceB.repo.allRecords(includePrivate: false);
      expect(
        recordsA.map((record) => record.toJson()).toList(),
        recordsB.map((record) => record.toJson()).toList(),
      );

      final mergedShared = await deviceA.repo.find(
        SyncEntityTypes.gratitude,
        'shared-edit',
      );
      expect(mergedShared!.data['text'], 'B edit day 12');
      expect(mergedShared.isDeleted, isFalse);

      final mergedTombstoneA = await deviceA.repo.find(
        SyncEntityTypes.gratitude,
        'common-delete',
      );
      final mergedTombstoneB = await deviceB.repo.find(
        SyncEntityTypes.gratitude,
        'common-delete',
      );
      expect(mergedTombstoneA!.isDeleted, isTrue);
      expect(mergedTombstoneB!.isDeleted, isTrue);
      expect(mergedTombstoneA.deletedAtUtc, day0.add(const Duration(days: 10)));

      for (var day = 1; day <= 21; day++) {
        final aRecord = await deviceB.repo.find(
          SyncEntityTypes.gratitude,
          'a-day-$day',
        );
        expect(aRecord, isNotNull, reason: 'A day $day missing on B');
        expect(aRecord!.isDeleted, day == 4);

        final bRecord = await deviceA.repo.find(
          SyncEntityTypes.loveMap,
          'b-day-$day',
        );
        expect(bRecord, isNotNull, reason: 'B day $day missing on A');
        expect(bRecord!.isDeleted, day == 6);
      }

      // Private records never crossed the gap.
      expect(
        await deviceB.repo.find(SyncEntityTypes.gratitude, 'private-a'),
        isNull,
      );
      expect(
        await deviceA.repo.find(SyncEntityTypes.gratitude, 'private-b'),
        isNull,
      );
      expect(
        await deviceA.repo.find(SyncEntityTypes.gratitude, 'private-a'),
        isNotNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.gratitude, 'private-b'),
        isNotNull,
      );

      // Re-exporting the merged state excludes private records and tombstones
      // are still present.
      final finalExport = await deviceA.sync.exportEncryptedPackage();
      expect(
        utf8.decode(finalExport, allowMalformed: true),
        isNot(contains('secret A')),
      );
      final clearText = await SyncCrypto().decrypt(
        envelopeBytes: finalExport,
        keyBytes: keyBytes,
        expectedPairId: 'pair-offline-gap',
      );
      final package = SyncPackage.fromJson(
        (jsonDecode(utf8.decode(clearText)) as Map).cast<String, Object?>(),
      );
      expect(package.records.where((record) => record.isPrivate), isEmpty);
      expect(
        package.records.any((record) => record.data['text'] == 'secret A'),
        isFalse,
      );
      expect(
        package.records.any(
          (record) => record.id == 'common-delete' && record.isDeleted,
        ),
        isTrue,
      );

      // Repeated import of the same package is fully idempotent.
      final pointsBefore = await deviceA.repo.warmthPoints();
      final repeatReport = await deviceB.sync.importEncryptedPackage(
        finalExport,
      );
      expect(repeatReport.added, 0);
      expect(repeatReport.updated, 0);
      expect(repeatReport.skippedPrivate, 0);
      expect(repeatReport.skipped, package.records.length);
      expect(await deviceA.repo.warmthPoints(), pointsBefore);
      expect(await deviceB.repo.warmthPoints(), pointsBefore);
    },
  );

  test(
    'tombstone prevents stale edits from resurrecting a deleted record',
    () async {
      await deviceA.repo.createGratitude(
        authorId: 'member-a',
        id: 'to-delete',
        text: 'alive',
        at: day0,
      );
      await deviceB.sync.importEncryptedPackage(
        await deviceA.sync.exportEncryptedPackage(),
      );

      // B edits the record while offline at day 5.
      final stale = await deviceB.repo.find(
        SyncEntityTypes.gratitude,
        'to-delete',
      );
      await deviceB.repo.write(
        SyncRecord(
          entityType: SyncEntityTypes.gratitude,
          id: 'to-delete',
          authorId: 'member-b',
          updatedAtUtc: day0.add(const Duration(days: 5)),
          visibility: RecordVisibility.shared,
          data: {...stale!.data, 'text': 'stale offline edit'},
        ),
      );

      // A deletes it later, at day 10.
      await deviceA.repo.softDelete(
        entityType: SyncEntityTypes.gratitude,
        id: 'to-delete',
        authorId: 'member-a',
        at: day0.add(const Duration(days: 10)),
      );

      final packageA = await deviceA.sync.exportEncryptedPackage();
      final packageB = await deviceB.sync.exportEncryptedPackage();
      await deviceB.sync.importEncryptedPackage(packageA);
      await deviceA.sync.importEncryptedPackage(packageB);
      await deviceB.sync.importEncryptedPackage(
        await deviceA.sync.exportEncryptedPackage(),
      );

      final onA = await deviceA.repo.find(
        SyncEntityTypes.gratitude,
        'to-delete',
      );
      final onB = await deviceB.repo.find(
        SyncEntityTypes.gratitude,
        'to-delete',
      );
      expect(onA!.isDeleted, isTrue);
      expect(onB!.isDeleted, isTrue);
      expect(onB.deletedAtUtc, day0.add(const Duration(days: 10)));
    },
  );

  test('private records never leak into the pair package', () async {
    await deviceA.repo.createGratitude(
      authorId: 'member-a',
      id: 'shared-1',
      text: 'shared thought',
      at: day0,
    );
    await deviceA.repo.createGratitude(
      authorId: 'member-a',
      id: 'private-1',
      text: 'private diary only',
      visibility: RecordVisibility.private,
      at: day0.add(const Duration(minutes: 1)),
    );

    final packageBytes = await deviceA.sync.exportEncryptedPackage();
    expect(
      utf8.decode(packageBytes, allowMalformed: true),
      isNot(contains('private diary only')),
    );

    final clearText = await SyncCrypto().decrypt(
      envelopeBytes: packageBytes,
      keyBytes: keyBytes,
      expectedPairId: 'pair-offline-gap',
    );
    final package = SyncPackage.fromJson(
      (jsonDecode(utf8.decode(clearText)) as Map).cast<String, Object?>(),
    );
    expect(package.records.map((record) => record.id), ['shared-1']);
    expect(package.records.every((record) => !record.isPrivate), isTrue);

    final report = await deviceB.sync.importEncryptedPackage(
      Uint8List.fromList(packageBytes),
    );
    expect(report.added, 1);
    expect(report.skippedPrivate, 0);
    expect(
      await deviceB.repo.find(SyncEntityTypes.gratitude, 'private-1'),
      isNull,
    );
    expect(
      await deviceB.repo.find(SyncEntityTypes.gratitude, 'shared-1'),
      isNotNull,
    );
  });
}
