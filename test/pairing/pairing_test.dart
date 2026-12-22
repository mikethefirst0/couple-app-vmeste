import 'package:couple_app/core/pairing/pairing_models.dart';
import 'package:couple_app/core/pairing/pairing_service.dart';
import 'package:couple_app/core/pairing/pairing_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QR / LDR pairing', () {
    test('creates a 256-bit key and a decodable QR payload', () async {
      final service = PairingService(store: InMemoryPairingStore());
      final payload = await service.createInvitation(displayName: 'Аня');

      expect(payload.keyBytes.length, 32);
      expect(payload.pairId, isNotEmpty);
      expect(payload.memberId, isNotEmpty);

      final code = payload.encode();
      expect(code, startsWith('coupleapp://pair?'));
      final decoded = PairingPayload.decode(code);
      expect(decoded.pairId, payload.pairId);
      expect(decoded.memberId, payload.memberId);
      expect(decoded.displayName, 'Аня');
      expect(decoded.keyBytes, payload.keyBytes);

      final stored = await service.current();
      expect(stored, isNotNull);
      expect(stored!.pairId, payload.pairId);
      expect(stored.keyBytes, payload.keyBytes);
      expect(stored.partnerMemberId, isNull);
    });

    test(
      'accepting an invitation stores the same pair key and partner id',
      () async {
        final inviter = PairingService(store: InMemoryPairingStore());
        final joiner = PairingService(store: InMemoryPairingStore());

        final payload = await inviter.createInvitation(displayName: 'Аня');
        final joinerSecret = await joiner.acceptInvitation(
          payload.encode(),
          displayName: 'Иван',
        );

        expect(joinerSecret.pairId, payload.pairId);
        expect(joinerSecret.partnerMemberId, payload.memberId);
        expect(joinerSecret.partnerDisplayName, 'Аня');
        expect(joinerSecret.memberId, isNot(payload.memberId));
        expect(joinerSecret.keyBytes, payload.keyBytes);
        expect(joinerSecret.isPaired, isTrue);

        final inviterSecret = await inviter.current();
        expect(inviterSecret!.pairId, joinerSecret.pairId);
        expect(inviterSecret.keyBytes, joinerSecret.keyBytes);
      },
    );

    test('each invitation uses a fresh pair id and key', () async {
      final service = PairingService(store: InMemoryPairingStore());
      final first = await service.createInvitation();
      final second = await service.createInvitation();

      expect(first.pairId, isNot(second.pairId));
      expect(first.keyBytes, isNot(second.keyBytes));
    });

    test('rejects malformed pairing codes', () {
      expect(
        () => PairingPayload.decode('https://example.com/pair?key=abc'),
        throwsA(isA<InvalidPairingCodeException>()),
      );
      expect(
        () => PairingPayload.decode(
          'coupleapp://pair?v=9&pairId=p&memberId=m&key=AA',
        ),
        throwsA(isA<InvalidPairingCodeException>()),
      );
      expect(
        () => PairingPayload.decode(
          'coupleapp://pair?v=1&pairId=p&memberId=m&key=AA',
        ),
        throwsA(isA<InvalidPairingCodeException>()),
      );
      expect(
        () => PairingPayload.decode(
          'coupleapp://pair?v=1&pairId=&memberId=m&key=AA',
        ),
        throwsA(isA<InvalidPairingCodeException>()),
      );
    });

    test('unpair clears the stored secret', () async {
      final store = InMemoryPairingStore();
      final service = PairingService(store: store);
      await service.createInvitation();
      expect(await service.current(), isNotNull);
      await service.unpair();
      expect(await service.current(), isNull);
    });
  });
}
