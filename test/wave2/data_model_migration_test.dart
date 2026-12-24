import 'dart:convert';
import 'dart:io';

import 'package:couple_app/core/db/app_database.dart';
import 'package:couple_app/core/db/sync_repository.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/core/sync/sync_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sync/sync_test_helpers.dart';

void main() {
  final keyBytes = List<int>.generate(32, (index) => 40 + index);
  const pairId = 'pair-wave2-data';
  final base = DateTime.utc(2026, 5, 10, 10);

  group('drift schema migration', () {
    test(
      'migration from version 1 preserves Wave 1 rows and adds Wave 2 tables',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'couple_w2_migration_',
        );
        addTearDown(() async {
          if (await dir.exists()) {
            await dir.delete(recursive: true);
          }
        });
        final file = File('${dir.path}/legacy_v1.sqlite');

        final db = AppDatabase(
          DatabaseConnection(
            NativeDatabase(
              file,
              setup: (raw) {
                raw.execute('''
                CREATE TABLE gratitude_entries (
                  id TEXT NOT NULL PRIMARY KEY,
                  author_id TEXT NOT NULL,
                  updated_at_utc TEXT NOT NULL,
                  deleted_at_utc TEXT NULL,
                  visibility TEXT NOT NULL DEFAULT 'shared',
                  schema_version INTEGER NOT NULL DEFAULT 1,
                  body TEXT NOT NULL,
                  partner_reaction TEXT NULL,
                  created_at_utc TEXT NOT NULL
                )
              ''');
                raw.execute('''
                CREATE TABLE love_map_answers (
                  id TEXT NOT NULL PRIMARY KEY,
                  author_id TEXT NOT NULL,
                  updated_at_utc TEXT NOT NULL,
                  deleted_at_utc TEXT NULL,
                  visibility TEXT NOT NULL DEFAULT 'shared',
                  schema_version INTEGER NOT NULL DEFAULT 1,
                  question_id TEXT NOT NULL,
                  answer TEXT NOT NULL,
                  created_at_utc TEXT NOT NULL
                )
              ''');
                raw.execute('''
                CREATE TABLE battery_logs (
                  id TEXT NOT NULL PRIMARY KEY,
                  author_id TEXT NOT NULL,
                  updated_at_utc TEXT NOT NULL,
                  deleted_at_utc TEXT NULL,
                  visibility TEXT NOT NULL DEFAULT 'shared',
                  schema_version INTEGER NOT NULL DEFAULT 1,
                  level INTEGER NOT NULL,
                  note TEXT NULL,
                  logged_at_utc TEXT NOT NULL
                )
              ''');
                raw.execute('''
                CREATE TABLE important_dates (
                  id TEXT NOT NULL PRIMARY KEY,
                  author_id TEXT NOT NULL,
                  updated_at_utc TEXT NOT NULL,
                  deleted_at_utc TEXT NULL,
                  visibility TEXT NOT NULL DEFAULT 'shared',
                  schema_version INTEGER NOT NULL DEFAULT 1,
                  title TEXT NOT NULL,
                  date_utc TEXT NOT NULL,
                  reminder_days_before INTEGER NOT NULL DEFAULT 0,
                  created_at_utc TEXT NOT NULL
                )
              ''');
                final stamp = base.toIso8601String();
                raw.execute(
                  'INSERT INTO gratitude_entries '
                  '(id, author_id, updated_at_utc, deleted_at_utc, visibility, '
                  'schema_version, body, partner_reaction, created_at_utc) '
                  "VALUES ('legacy-g1', 'member-a', ?, NULL, 'shared', 1, "
                  "'legacy thanks', NULL, ?)",
                  [stamp, stamp],
                );
                raw.execute(
                  'INSERT INTO love_map_answers '
                  '(id, author_id, updated_at_utc, deleted_at_utc, visibility, '
                  'schema_version, question_id, answer, created_at_utc) '
                  "VALUES ('legacy-l1', 'member-a', ?, NULL, 'private', 1, "
                  "'q1', 'legacy answer', ?)",
                  [stamp, stamp],
                );
                raw.execute(
                  'INSERT INTO battery_logs '
                  '(id, author_id, updated_at_utc, deleted_at_utc, visibility, '
                  'schema_version, level, note, logged_at_utc) '
                  "VALUES ('legacy-b1', 'member-a', ?, NULL, 'shared', 1, 70, "
                  "'legacy note', ?)",
                  [stamp, stamp],
                );
                raw.execute(
                  'INSERT INTO important_dates '
                  '(id, author_id, updated_at_utc, deleted_at_utc, visibility, '
                  'schema_version, title, date_utc, reminder_days_before, '
                  'created_at_utc) '
                  "VALUES ('legacy-d1', 'member-a', ?, NULL, 'shared', 1, "
                  "'Anniversary', ?, 3, ?)",
                  [
                    stamp,
                    base.add(const Duration(days: 20)).toIso8601String(),
                    stamp,
                  ],
                );
                raw.execute('PRAGMA user_version = 1');
              },
            ),
            closeStreamsSynchronously: true,
          ),
        );
        addTearDown(db.close);

        final repo = SyncRepository(db, now: () => base);
        final migrated = await repo.allRecords(includePrivate: true);
        expect(migrated, hasLength(4));
        expect(
          migrated.map((record) => record.id),
          containsAll(<String>[
            'legacy-g1',
            'legacy-l1',
            'legacy-b1',
            'legacy-d1',
          ]),
        );
        final gratitude = await repo.find(
          SyncEntityTypes.gratitude,
          'legacy-g1',
        );
        expect(gratitude!.data['text'], 'legacy thanks');
        final loveMap = await repo.find(SyncEntityTypes.loveMap, 'legacy-l1');
        expect(loveMap!.isPrivate, isTrue);
        expect(loveMap.data['answer'], 'legacy answer');
        final battery = await repo.find(SyncEntityTypes.battery, 'legacy-b1');
        expect(battery!.data['level'], 70);
        final date = await repo.find(
          SyncEntityTypes.importantDate,
          'legacy-d1',
        );
        expect(date!.data['title'], 'Anniversary');
        expect(date.data['reminderDaysBefore'], 3);

        final versionRow = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(versionRow.data.values.first, 3);

        // New Wave 2 tables are usable right after the migration.
        await repo.saveCheckIn(
          authorDeviceId: 'member-a',
          day: '2026-05-10',
          moodScore: 4,
          energyScore: 3,
          note: 'after migration',
          sharedAtUtc: base,
          at: base,
        );
        final checkIn = await repo.findCheckInForDay(
          authorDeviceId: 'member-a',
          day: '2026-05-10',
        );
        expect(checkIn, isNotNull);
        expect(checkIn!.data['note'], 'after migration');

        await repo.createNvcDraft(
          authorDeviceId: 'member-a',
          observation: 'fact',
          feeling: 'calm',
          need: 'rest',
          request: 'listen',
          id: 'nvc-after',
          at: base,
        );
        expect(
          await repo.find(SyncEntityTypes.nvcDraft, 'nvc-after'),
          isNotNull,
        );
        final dateIdea = await repo.createDateIdea(
          authorDeviceId: 'member-a',
          title: 'Walk',
          category: 'outside',
          costTier: 0,
          durationMin: 30,
          id: 'idea-after',
          at: base,
        );
        expect(dateIdea.entityType, SyncEntityTypes.dateIdea);
        await repo.createDateSwipe(
          authorDeviceId: 'member-a',
          ideaId: 'idea-after',
          verdict: 'like',
          id: 'swipe-after',
          at: base,
        );
        await repo.createDateMatch(
          authorDeviceId: 'member-a',
          ideaId: 'idea-after',
          matchedAtUtc: base,
          id: 'match-after',
          at: base,
        );
        await repo.createSosSession(
          authorDeviceId: 'member-a',
          endsAtUtc: base.add(const Duration(minutes: 20)),
          id: 'sos-after',
          at: base,
        );
        expect(
          await repo.find(SyncEntityTypes.sosSession, 'sos-after'),
          isNotNull,
        );
      },
    );
  });

  group('Wave 2 codec and sync', () {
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

    test('idempotent repeated import, tombstone and private leak guards for Wave 2', () async {
      final sharedCheckIn = await deviceA.repo.saveCheckIn(
        authorDeviceId: 'member-a',
        day: '2026-05-10',
        moodScore: 4,
        energyScore: 3,
        note: 'shared checkin note',
        sharedAtUtc: base,
        id: 'checkin-shared',
        at: base,
      );
      await deviceA.repo.saveCheckIn(
        authorDeviceId: 'member-a',
        day: '2026-05-11',
        moodScore: 2,
        energyScore: 2,
        note: 'unshared checkin private',
        id: 'checkin-private',
        at: base,
      );
      await deviceA.repo.createNvcDraft(
        authorDeviceId: 'member-a',
        observation: 'I noticed',
        feeling: 'tired',
        need: 'support',
        request: 'help me',
        id: 'nvc-sent',
        at: base,
      );
      await deviceA.repo.sendNvcDraft(
        'nvc-sent',
        at: base.add(const Duration(minutes: 1)),
      );
      await deviceA.repo.createNvcDraft(
        authorDeviceId: 'member-a',
        observation: 'secret draft text',
        feeling: 'hurt',
        need: 'space',
        request: 'pause',
        id: 'nvc-private',
        at: base,
      );
      await deviceA.repo.createDateIdea(
        authorDeviceId: 'member-a',
        title: 'Custom picnic',
        category: 'outside',
        costTier: 1,
        durationMin: 90,
        id: 'idea-custom',
        at: base,
      );
      await deviceA.repo.createDateIdea(
        authorDeviceId: 'member-a',
        title: 'Built in idea',
        category: 'home',
        costTier: 0,
        durationMin: 20,
        isCustom: false,
        id: 'idea-builtin',
        at: base,
      );
      await deviceA.repo.createDateMatch(
        authorDeviceId: 'member-a',
        ideaId: 'idea-custom',
        matchedAtUtc: base,
        id: 'match-1',
        at: base,
      );
      await deviceA.repo.createDateSwipe(
        authorDeviceId: 'member-a',
        ideaId: 'idea-custom',
        verdict: 'like',
        id: 'swipe-private',
        at: base,
      );
      await deviceA.repo.createSosSession(
        authorDeviceId: 'member-a',
        endsAtUtc: base.add(const Duration(minutes: 20)),
        id: 'sos-local',
        at: base,
      );

      final packageBytes = await deviceA.sync.exportEncryptedPackage();
      final clearText = await SyncCrypto().decrypt(
        envelopeBytes: packageBytes,
        keyBytes: keyBytes,
        expectedPairId: pairId,
      );
      final package = SyncPackage.fromJson(
        (jsonDecode(utf8.decode(clearText)) as Map).cast<String, Object?>(),
      );
      final exportedIds = package.records.map((record) => record.id).toSet();
      expect(
        exportedIds,
        containsAll(<String>[
          'checkin-shared',
          'nvc-sent',
          'idea-custom',
          'match-1',
        ]),
      );
      expect(exportedIds, isNot(contains('checkin-private')));
      expect(exportedIds, isNot(contains('nvc-private')));
      expect(exportedIds, isNot(contains('idea-builtin')));
      expect(exportedIds, isNot(contains('swipe-private')));
      expect(exportedIds, isNot(contains('sos-local')));
      expect(
        package.records.map((record) => record.entityType),
        isNot(contains(SyncEntityTypes.dateSwipe)),
      );
      expect(
        package.records.map((record) => record.entityType),
        isNot(contains(SyncEntityTypes.sosSession)),
      );
      expect(
        utf8.decode(clearText, allowMalformed: true),
        isNot(contains('secret draft text')),
      );
      expect(package.records.every((record) => !record.isPrivate), isTrue);

      final report = await deviceB.sync.importEncryptedPackage(packageBytes);
      expect(report.added, 4);
      expect(report.updated, 0);
      expect(report.skippedPrivate, 0);
      expect(
        await deviceB.repo.find(SyncEntityTypes.checkIn, 'checkin-shared'),
        isNotNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.nvcDraft, 'nvc-sent'),
        isNotNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.checkIn, 'checkin-private'),
        isNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.nvcDraft, 'nvc-private'),
        isNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.dateSwipe, 'swipe-private'),
        isNull,
      );
      expect(
        await deviceB.repo.find(SyncEntityTypes.sosSession, 'sos-local'),
        isNull,
      );

      final points = await deviceB.repo.warmthPoints();
      final repeated = await deviceB.sync.importEncryptedPackage(packageBytes);
      expect(repeated.added, 0);
      expect(repeated.updated, 0);
      expect(repeated.skipped, 4);
      expect(repeated.skippedPrivate, 0);
      expect(await deviceB.repo.warmthPoints(), points);

      // Tombstone propagates deterministically and is idempotent on repeat.
      await deviceA.repo.softDelete(
        entityType: SyncEntityTypes.checkIn,
        id: 'checkin-shared',
        authorId: 'member-a',
        at: base.add(const Duration(hours: 1)),
      );
      final tombstonePackage = await deviceA.sync.exportEncryptedPackage();
      final tombstoneReport = await deviceB.sync.importEncryptedPackage(
        tombstonePackage,
      );
      expect(tombstoneReport.updated, 1);
      final deletedOnB = await deviceB.repo.find(
        SyncEntityTypes.checkIn,
        'checkin-shared',
      );
      expect(deletedOnB!.isDeleted, isTrue);
      expect(deletedOnB.deletedAtUtc, base.add(const Duration(hours: 1)));
      final repeatTombstone = await deviceB.sync.importEncryptedPackage(
        tombstonePackage,
      );
      expect(repeatTombstone.added, 0);
      expect(repeatTombstone.updated, 0);
      expect(
        (await deviceB.repo.find(
          SyncEntityTypes.checkIn,
          'checkin-shared',
        ))!.isDeleted,
        isTrue,
      );
      // Keep reference to the created record so analyzer does not flag it.
      expect(sharedCheckIn.id, 'checkin-shared');
    });

    test(
      'check-in keeps one row per author and day and editing updates it',
      () async {
        final first = await deviceA.repo.saveCheckIn(
          authorDeviceId: 'member-a',
          day: '2026-05-10',
          moodScore: 3,
          energyScore: 3,
          note: 'first',
          sharedAtUtc: base,
          at: base,
        );
        final second = await deviceA.repo.saveCheckIn(
          authorDeviceId: 'member-a',
          day: '2026-05-10',
          moodScore: 5,
          energyScore: 4,
          note: 'updated',
          sharedAtUtc: base,
          at: base.add(const Duration(minutes: 5)),
        );
        expect(second.id, first.id);
        final checkIns = (await deviceA.repo.allRecords(includePrivate: true))
            .where((record) => record.entityType == SyncEntityTypes.checkIn)
            .toList();
        expect(checkIns, hasLength(1));
        expect(checkIns.single.data['moodScore'], 5);
        expect(checkIns.single.data['note'], 'updated');
      },
    );

    test(
      'export without key fails hard and never falls back to plaintext',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = AppDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );
        addTearDown(db.close);
        final sync = SyncService(
          database: db,
          pairingStore: InMemoryPairingStore(),
        );
        await expectLater(
          sync.exportEncryptedPackage(),
          throwsA(isA<MissingSyncKeyException>()),
        );
        await expectLater(
          sync.importEncryptedPackage(Uint8List.fromList([1, 2, 3])),
          throwsA(isA<MissingSyncKeyException>()),
        );
      },
    );

    test(
      'private Wave 2 records smuggled in a peer package are rejected',
      () async {
        final malicious = SyncPackage(
          pairId: pairId,
          senderMemberId: 'member-b',
          generatedAtUtc: base,
          records: <SyncRecord>[
            SyncRecord(
              entityType: SyncEntityTypes.nvcDraft,
              id: 'smuggled-nvc',
              authorId: 'member-b',
              updatedAtUtc: base,
              visibility: RecordVisibility.private,
              data: const {
                'observation': 'secret',
                'feeling': 'f',
                'need': 'n',
                'request': 'r',
                'step': 1,
                'sentAtUtc': null,
              },
            ),
            SyncRecord(
              entityType: SyncEntityTypes.dateSwipe,
              id: 'smuggled-swipe',
              authorId: 'member-b',
              updatedAtUtc: base,
              visibility: RecordVisibility.shared,
              data: const {'ideaId': 'idea-1', 'verdict': 'skip'},
            ),
            SyncRecord(
              entityType: SyncEntityTypes.sosSession,
              id: 'smuggled-sos',
              authorId: 'member-b',
              updatedAtUtc: base,
              visibility: RecordVisibility.shared,
              data: {'endsAtUtc': base.toIso8601String()},
            ),
            SyncRecord(
              entityType: SyncEntityTypes.nvcDraft,
              id: 'smuggled-unsent',
              authorId: 'member-b',
              updatedAtUtc: base,
              visibility: RecordVisibility.shared,
              data: const {
                'observation': 'unsent',
                'feeling': 'f',
                'need': 'n',
                'request': 'r',
                'step': 0,
                'sentAtUtc': null,
              },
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
        expect(report.skippedPrivate, 4);
        expect(await deviceA.repo.allRecords(includePrivate: true), isEmpty);
      },
    );
  });
}
