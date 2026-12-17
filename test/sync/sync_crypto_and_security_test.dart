import 'dart:convert';

import 'package:couple_app/core/db/app_database.dart';
import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:couple_app/core/sync/sync_crypto.dart';
import 'package:couple_app/core/sync/sync_service.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final key = List<int>.generate(32, (index) => 255 - index);
  const pairId = 'pair-crypto';

  group('AES-256-GCM sync envelope', () {
    final crypto = SyncCrypto();

    test('uses 12-byte nonce, 16-byte MAC and round-trips', () async {
      final clearText = utf8.encode('top secret shared note');
      final envelopeBytes = await crypto.encrypt(
        clearText: clearText,
        keyBytes: key,
        pairId: pairId,
      );

      final envelope = (jsonDecode(utf8.decode(envelopeBytes)) as Map)
          .cast<String, Object?>();
      expect(envelope['v'], 1);
      expect(envelope['alg'], 'AES-256-GCM');
      expect(envelope['pairId'], pairId);
      expect(base64Decode(envelope['nonce'] as String).length, 12);
      expect(base64Decode(envelope['mac'] as String).length, 16);
      expect(utf8.decode(envelopeBytes), isNot(contains('top secret')));

      final decrypted = await crypto.decrypt(
        envelopeBytes: envelopeBytes,
        keyBytes: key,
        expectedPairId: pairId,
      );
      expect(decrypted, equals(clearText));
    });

    test('random nonce makes repeated encryptions different', () async {
      final first = await crypto.encrypt(
        clearText: utf8.encode('same'),
        keyBytes: key,
        pairId: pairId,
      );
      final second = await crypto.encrypt(
        clearText: utf8.encode('same'),
        keyBytes: key,
        pairId: pairId,
      );
      expect(first, isNot(equals(second)));

      final firstNonce = jsonDecode(utf8.decode(first))['nonce'] as String;
      final secondNonce = jsonDecode(utf8.decode(second))['nonce'] as String;
      expect(firstNonce, isNot(equals(secondNonce)));
    });

    test('tampered ciphertext fails authentication', () async {
      final envelopeBytes = await crypto.encrypt(
        clearText: utf8.encode('integrity matters'),
        keyBytes: key,
        pairId: pairId,
      );
      final envelope = (jsonDecode(utf8.decode(envelopeBytes)) as Map)
          .cast<String, Object?>();
      final cipherText = base64Decode(envelope['cipherText'] as String);
      cipherText[0] ^= 0x01;
      envelope['cipherText'] = base64Encode(cipherText);

      expect(
        () => crypto.decrypt(
          envelopeBytes: Uint8List.fromList(utf8.encode(jsonEncode(envelope))),
          keyBytes: key,
          expectedPairId: pairId,
        ),
        throwsA(isA<SyncAuthenticationException>()),
      );
    });

    test('wrong key fails authentication', () async {
      final envelopeBytes = await crypto.encrypt(
        clearText: utf8.encode('integrity matters'),
        keyBytes: key,
        pairId: pairId,
      );
      final wrongKey = List<int>.generate(32, (index) => index + 7);
      expect(
        () => crypto.decrypt(
          envelopeBytes: envelopeBytes,
          keyBytes: wrongKey,
          expectedPairId: pairId,
        ),
        throwsA(isA<SyncAuthenticationException>()),
      );
    });

    test('pairId mismatch is rejected before decryption', () async {
      final envelopeBytes = await crypto.encrypt(
        clearText: utf8.encode('pair scoped'),
        keyBytes: key,
        pairId: pairId,
      );
      expect(
        () => crypto.decrypt(
          envelopeBytes: envelopeBytes,
          keyBytes: key,
          expectedPairId: 'another-pair',
        ),
        throwsA(isA<InvalidSyncPackageException>()),
      );
    });
  });

  group('hard failure when the pair key is missing', () {
    late AppDatabase db;
    late SyncService sync;

    setUp(() {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      sync = SyncService(database: db, pairingStore: InMemoryPairingStore());
    });

    tearDown(() => db.close());

    test(
      'export throws MissingSyncKeyException without plaintext fallback',
      () async {
        await expectLater(
          sync.exportEncryptedPackage(),
          throwsA(isA<MissingSyncKeyException>()),
        );
      },
    );

    test(
      'import throws MissingSyncKeyException without writing anything',
      () async {
        await expectLater(
          sync.importEncryptedPackage(Uint8List.fromList([1, 2, 3])),
          throwsA(isA<MissingSyncKeyException>()),
        );
        expect(await sync.repository.allRecords(), isEmpty);
      },
    );

    test('invalid stored key length is a hard error', () async {
      final store = InMemoryPairingStore();
      final bad = PairingSecret(
        pairId: 'p',
        memberId: 'm',
        keyBytes: List<int>.filled(16, 1),
      );
      await store.write(bad);
      final service = SyncService(database: db, pairingStore: store);
      await expectLater(
        service.exportEncryptedPackage(),
        throwsA(isA<MissingSyncKeyException>()),
      );
    });
  });
}
