import 'dart:math';

import 'package:uuid/uuid.dart';

import 'pairing_models.dart';
import 'pairing_store.dart';

/// Owns the QR pairing handshake and the lifetime of the shared 256-bit key.
class PairingService {
  PairingService({required this.store, Uuid? uuid, Random? random})
    : _uuid = uuid ?? const Uuid(),
      _random = random ?? Random.secure();

  final PairingStore store;
  final Uuid _uuid;
  final Random _random;

  Future<PairingSecret?> current() => store.read();

  /// Creates a pending pairing and returns the QR / LDR code to show.
  ///
  /// [memberId] lets the app reuse the stable onboarding member id so local
  /// records authored before pairing keep their author after sync.
  Future<PairingPayload> createInvitation({
    String? displayName,
    String? memberId,
  }) async {
    final pairId = _uuid.v4();
    final inviteMemberId = (memberId != null && memberId.isNotEmpty)
        ? memberId
        : _uuid.v4();
    final keyBytes = List<int>.unmodifiable(
      List<int>.generate(pairingKeyLengthBytes, (_) => _random.nextInt(256)),
    );

    final secret = PairingSecret(
      pairId: pairId,
      memberId: inviteMemberId,
      displayName: displayName?.trim(),
      keyBytes: keyBytes,
    );
    await store.write(secret);

    return PairingPayload(
      pairId: pairId,
      memberId: inviteMemberId,
      displayName: displayName?.trim(),
      keyBytes: keyBytes,
    );
  }

  /// Joins an existing pair from a scanned QR code or pasted LDR code.
  Future<PairingSecret> acceptInvitation(
    String code, {
    String? displayName,
    String? memberId,
  }) async {
    final payload = PairingPayload.decode(code);
    final localMemberId = (memberId != null && memberId.isNotEmpty)
        ? memberId
        : _uuid.v4();
    final secret = PairingSecret(
      pairId: payload.pairId,
      memberId: localMemberId,
      displayName: displayName?.trim(),
      partnerMemberId: payload.memberId,
      partnerDisplayName: payload.displayName,
      keyBytes: payload.keyBytes,
    );
    await store.write(secret);
    return secret;
  }

  /// Rebuilds the invitation payload from a stored pending secret so the QR
  /// stays available after an app restart.
  static PairingPayload payloadFromSecret(PairingSecret secret) {
    return PairingPayload(
      pairId: secret.pairId,
      memberId: secret.memberId,
      displayName: secret.displayName,
      keyBytes: secret.keyBytes,
    );
  }

  Future<void> unpair() => store.clear();
}
