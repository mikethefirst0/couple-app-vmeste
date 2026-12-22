import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'pairing_models.dart';

/// Persistent storage for the pair identity and the AES-256-GCM key.
///
/// Implementations must never fall back to plaintext storage: a partially
/// present or unreadable secret has to surface as [MissingSyncKeyException].
abstract interface class PairingStore {
  Future<PairingSecret?> read();

  Future<void> write(PairingSecret secret);

  Future<void> clear();
}

class SecurePairingStore implements PairingStore {
  SecurePairingStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyStorageKey = 'couple.sync.key.v1';
  static const String _identityStorageKey = 'couple.sync.identity.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<PairingSecret?> read() async {
    final keyRaw = await _storage.read(key: _keyStorageKey);
    final identityRaw = await _storage.read(key: _identityStorageKey);
    if (keyRaw == null && identityRaw == null) return null;
    if (keyRaw == null || identityRaw == null) {
      throw const MissingSyncKeyException(
        'Pairing key or identity is partially missing.',
      );
    }

    List<int> keyBytes;
    try {
      keyBytes = base64Decode(keyRaw);
    } on FormatException {
      throw const MissingSyncKeyException('Stored pairing key is corrupted.');
    }
    if (keyBytes.length != pairingKeyLengthBytes) {
      throw const MissingSyncKeyException(
        'Stored pairing key has an invalid length.',
      );
    }

    final Object? decodedIdentity;
    try {
      decodedIdentity = jsonDecode(identityRaw);
    } on FormatException {
      throw const MissingSyncKeyException(
        'Stored pairing identity is corrupted.',
      );
    }
    if (decodedIdentity is! Map) {
      throw const MissingSyncKeyException(
        'Stored pairing identity is invalid.',
      );
    }
    final identity = decodedIdentity;
    final pairId = identity['pairId'];
    final memberId = identity['memberId'];
    if (pairId is! String ||
        pairId.isEmpty ||
        memberId is! String ||
        memberId.isEmpty) {
      throw const MissingSyncKeyException(
        'Stored pairing identity is invalid.',
      );
    }

    String? optionalString(String key) {
      final value = identity[key];
      if (value == null) return null;
      if (value is! String) {
        throw const MissingSyncKeyException(
          'Stored pairing identity is invalid.',
        );
      }
      return value;
    }

    return PairingSecret(
      pairId: pairId,
      memberId: memberId,
      displayName: optionalString('displayName'),
      partnerMemberId: optionalString('partnerMemberId'),
      partnerDisplayName: optionalString('partnerDisplayName'),
      keyBytes: List.unmodifiable(keyBytes),
    );
  }

  @override
  Future<void> write(PairingSecret secret) async {
    await _storage.write(
      key: _keyStorageKey,
      value: base64Encode(secret.keyBytes),
    );
    await _storage.write(
      key: _identityStorageKey,
      value: jsonEncode({
        'v': 1,
        'pairId': secret.pairId,
        'memberId': secret.memberId,
        'displayName': secret.displayName,
        'partnerMemberId': secret.partnerMemberId,
        'partnerDisplayName': secret.partnerDisplayName,
      }),
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _keyStorageKey);
    await _storage.delete(key: _identityStorageKey);
  }
}

/// Test and preview implementation that keeps the secret only in memory.
class InMemoryPairingStore implements PairingStore {
  InMemoryPairingStore([this._secret]);

  PairingSecret? _secret;

  @override
  Future<PairingSecret?> read() async => _secret;

  @override
  Future<void> write(PairingSecret secret) async {
    _secret = secret;
  }

  @override
  Future<void> clear() async {
    _secret = null;
  }
}
