import 'dart:convert';

import 'package:couple_app/app/app_controller.dart';
import 'package:couple_app/app/app_dependencies.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:couple_app/core/profile/profile_models.dart';
import 'package:couple_app/core/profile/profile_store.dart';
import 'package:couple_app/core/sync/personal_backup.dart';
import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_models.dart';
import 'package:couple_app/core/theme/app_tokens.dart';
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_test_helpers.dart';

const _keyStorageKey = 'couple.sync.key.v1';
const _identityStorageKey = 'couple.sync.identity.v1';
const _profileStorageKey = 'couple.app.profile.v1';
final _iso = DateTime.utc(2026, 5, 10, 10).toIso8601String();

Map<String, Object?> _gratitudeData({String text = 'Тёплое слово'}) => {
  'text': text,
  'reaction': null,
  'createdAtUtc': _iso,
};

Future<String> _encryptPersonalBackup(
  SyncPackage package,
  String password,
) async {
  const iterations = PersonalBackupService.pbkdf2Iterations;
  final salt = randomBytes(PersonalBackupService.saltLengthBytes);
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: 256,
  );
  final key = await pbkdf2.deriveKeyFromPassword(
    password: password,
    nonce: salt,
  );
  final algorithm = AesGcm.with256bits();
  final nonce = algorithm.newNonce();
  final box = await algorithm.encrypt(
    utf8.encode(jsonEncode(package.toJson())),
    secretKey: SecretKeyData(await key.extractBytes()),
    nonce: nonce,
    aad: utf8.encode('couple-personal-backup:v1'),
  );
  final envelope = <String, Object?>{
    'v': PersonalBackupService.envelopeVersion,
    'kind': PersonalBackupService.kind,
    'alg': 'AES-256-GCM',
    'kdf': 'PBKDF2-HMAC-SHA256',
    'iterations': iterations,
    'salt': base64Encode(salt),
    'nonce': base64Encode(box.nonce),
    'cipherText': base64Encode(box.cipherText),
    'mac': base64Encode(box.mac.bytes),
  };
  return base64Encode(utf8.encode(jsonEncode(envelope)));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('D-01 pairing store corruption isolation', () {
    test('malformed identity throws MissingSyncKeyException', () async {
      final key = base64Encode(List<int>.filled(32, 7));
      final store = SecurePairingStore();

      FlutterSecureStorage.setMockInitialValues({
        _keyStorageKey: key,
        _identityStorageKey: 'not-json',
      });
      await expectLater(store.read(), throwsA(isA<MissingSyncKeyException>()));

      FlutterSecureStorage.setMockInitialValues({
        _keyStorageKey: key,
        _identityStorageKey: jsonEncode({
          'pairId': 'pair-1',
          'memberId': 'me-1',
          'displayName': 42,
        }),
      });
      await expectLater(store.read(), throwsA(isA<MissingSyncKeyException>()));
    });

    test('corrupted pairing does not brick controller startup', () async {
      FlutterSecureStorage.setMockInitialValues({
        _keyStorageKey: base64Encode(List<int>.filled(32, 7)),
        _identityStorageKey: jsonEncode({
          'pairId': 'pair-1',
          'memberId': 'me-1',
          'partnerMemberId': 99,
        }),
      });
      final deps = memoryDependencies(
        executor: DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
        pairingStore: SecurePairingStore(),
      );
      addTearDown(deps.close);
      final controller = AppController(dependencies: deps);
      addTearDown(controller.dispose);

      await controller.initialize();

      expect(controller.initializationError, isNull);
      expect(controller.pairing, isNull);
      expect(controller.pairingError, isNotNull);
    });
  });

  group('D-02 corrupted profile isolation', () {
    test('wrong-typed stage returns null and throws FormatException', () async {
      FlutterSecureStorage.setMockInitialValues({
        _profileStorageKey: jsonEncode({
          'v': 1,
          'memberId': 'me-1',
          'name': 'Аня',
          'stage': 42,
          'onboardingComplete': true,
          'disclaimerAccepted': true,
        }),
      });
      expect(await SecureProfileStore().read(), isNull);

      expect(
        () => UserProfile.fromJson({
          'memberId': 'me-1',
          'name': 'Аня',
          'stage': 42,
          'onboardingComplete': true,
          'disclaimerAccepted': true,
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('D-03 sync payload validation', () {
    test('repository rejects invalid domain values', () async {
      final h = await createHarness(pairingSecret: testPairingSecret());
      addTearDown(h.dispose);
      final repo = h.dependencies.repository;
      final now = DateTime.utc(2026, 5, 10, 10);

      SyncRecord record(String type, String id, Map<String, Object?> data) {
        return SyncRecord(
          entityType: type,
          id: id,
          authorId: 'me-1',
          updatedAtUtc: now,
          visibility: RecordVisibility.shared,
          data: data,
        );
      }

      await expectLater(
        repo.write(
          record(SyncEntityTypes.battery, 'b1', {
            'level': 101,
            'note': null,
            'loggedAtUtc': _iso,
          }),
        ),
        throwsA(isA<InvalidSyncRecordException>()),
      );
      await expectLater(
        repo.write(
          record(SyncEntityTypes.battery, 'b2', {
            'level': -1,
            'note': null,
            'loggedAtUtc': _iso,
          }),
        ),
        throwsA(isA<InvalidSyncRecordException>()),
      );
      await expectLater(
        repo.write(
          record(SyncEntityTypes.importantDate, 'd1', {
            'title': 'Годовщина',
            'dateUtc': _iso,
            'reminderDaysBefore': 9999,
            'createdAtUtc': _iso,
          }),
        ),
        throwsA(isA<InvalidSyncRecordException>()),
      );
      await expectLater(
        repo.write(
          record(SyncEntityTypes.gratitude, 'g1', _gratitudeData(text: '   ')),
        ),
        throwsA(isA<InvalidSyncRecordException>()),
      );
      await expectLater(
        repo.write(
          record(SyncEntityTypes.loveMap, 'l1', {
            'questionId': 'lm-01',
            'answer': '',
            'createdAtUtc': _iso,
          }),
        ),
        throwsA(isA<InvalidSyncRecordException>()),
      );
      expect(await repo.allRecords(), isEmpty);
    });

    test('import rejects malicious payload atomically', () async {
      final secret = testPairingSecret(seed: 5);
      final h = await createHarness(pairingSecret: secret);
      addTearDown(h.dispose);
      final badPackage = SyncPackage(
        pairId: secret.pairId,
        senderMemberId: 'partner-1',
        generatedAtUtc: DateTime.utc(2026, 5, 10, 10),
        records: [
          SyncRecord(
            entityType: SyncEntityTypes.gratitude,
            id: 'valid-g1',
            authorId: 'partner-1',
            updatedAtUtc: DateTime.utc(2026, 5, 10, 10),
            visibility: RecordVisibility.shared,
            data: _gratitudeData(),
          ),
          SyncRecord(
            entityType: SyncEntityTypes.battery,
            id: 'bad-b1',
            authorId: 'partner-1',
            updatedAtUtc: DateTime.utc(2026, 5, 10, 10),
            visibility: RecordVisibility.shared,
            data: {'level': 150, 'note': null, 'loggedAtUtc': _iso},
          ),
        ],
      );
      final encrypted = await SyncCrypto().encrypt(
        clearText: utf8.encode(jsonEncode(badPackage.toJson())),
        keyBytes: secret.keyBytes,
        pairId: secret.pairId,
      );

      await expectLater(
        h.controller.importEncryptedPackageBytes(Uint8List.fromList(encrypted)),
        throwsA(isA<InvalidSyncPackageException>()),
      );
      expect(await h.dependencies.repository.allRecords(), isEmpty);
    });
  });

  group('D-05 personal backup metadata validation', () {
    test('foreign package metadata is rejected before writing', () async {
      final secret = testPairingSecret(seed: 6);
      final h = await createHarness(pairingSecret: secret);
      addTearDown(h.dispose);
      final foreignPackage = SyncPackage(
        pairId: 'foreign-pair',
        senderMemberId: 'someone',
        generatedAtUtc: DateTime.utc(2026, 5, 10, 10),
        records: [
          SyncRecord(
            entityType: SyncEntityTypes.gratitude,
            id: 'foreign-g1',
            authorId: 'me-1',
            updatedAtUtc: DateTime.utc(2026, 5, 10, 10),
            visibility: RecordVisibility.shared,
            data: _gratitudeData(),
          ),
        ],
      );
      final backup = await _encryptPersonalBackup(
        foreignPackage,
        'strong-password-1',
      );

      await expectLater(
        h.controller.restorePersonalBackup(backup, 'strong-password-1'),
        throwsA(isA<PersonalBackupException>()),
      );
      expect(await h.dependencies.repository.allRecords(), isEmpty);
    });
  });

  test('D-04 semantic status/reminder text passes 4.5:1 contrast', () {
    for (final tokens in [AppColors.light, AppColors.dark]) {
      for (final background in [
        tokens.surfaceBase,
        tokens.surfaceElevated,
        tokens.surfaceTinted,
      ]) {
        expect(
          AppGradients.contrastRatio(tokens.onSurface, background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppGradients.contrastRatio(tokens.onSurfaceVariant, background),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });
}
