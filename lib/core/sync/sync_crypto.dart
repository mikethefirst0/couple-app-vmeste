import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../pairing/pairing_models.dart';

class SyncAuthenticationException implements Exception {
  const SyncAuthenticationException(this.message);

  final String message;

  @override
  String toString() => 'SyncAuthenticationException: $message';
}

class InvalidSyncPackageException implements Exception {
  const InvalidSyncPackageException(this.message);

  final String message;

  @override
  String toString() => 'InvalidSyncPackageException: $message';
}

/// AES-256-GCM envelope used for the single pair sync channel.
///
/// Wire format (UTF-8 JSON):
/// `{v, alg, pairId, nonce, cipherText, mac}`. Nonce is 12 random bytes and
/// MAC is 16 bytes. `pairId` and the protocol version are authenticated as AAD.
class SyncCrypto {
  SyncCrypto({AesGcm? algorithm})
    : _algorithm = algorithm ?? AesGcm.with256bits();

  static const int envelopeVersion = 1;
  static const String algorithmName = 'AES-256-GCM';
  static const int nonceLengthBytes = 12;
  static const int macLengthBytes = 16;

  final AesGcm _algorithm;

  Future<Uint8List> encrypt({
    required List<int> clearText,
    required List<int> keyBytes,
    required String pairId,
  }) async {
    _validateKey(keyBytes);
    final nonce = _algorithm.newNonce();
    if (nonce.length != nonceLengthBytes) {
      throw StateError('Unexpected nonce length: ${nonce.length}');
    }

    final secretBox = await _algorithm.encrypt(
      clearText,
      secretKey: SecretKeyData(keyBytes),
      nonce: nonce,
      aad: _aad(pairId),
    );
    if (secretBox.mac.bytes.length != macLengthBytes) {
      throw StateError('Unexpected MAC length: ${secretBox.mac.bytes.length}');
    }

    final envelope = <String, Object?>{
      'v': envelopeVersion,
      'alg': algorithmName,
      'pairId': pairId,
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  Future<Uint8List> decrypt({
    required List<int> envelopeBytes,
    required List<int> keyBytes,
    required String expectedPairId,
  }) async {
    _validateKey(keyBytes);

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(envelopeBytes));
    } on FormatException {
      throw const InvalidSyncPackageException('Envelope is not valid JSON');
    }
    if (decoded is! Map) {
      throw const InvalidSyncPackageException('Envelope must be an object');
    }

    final version = decoded['v'];
    if (version != envelopeVersion) {
      throw InvalidSyncPackageException(
        'Unsupported envelope version: $version',
      );
    }
    if (decoded['alg'] != algorithmName) {
      throw const InvalidSyncPackageException('Unsupported cipher');
    }
    if (decoded['pairId'] != expectedPairId) {
      throw const InvalidSyncPackageException('Envelope pairId mismatch');
    }

    final nonce = _decodeBase64(decoded['nonce'], 'nonce');
    final cipherText = _decodeBase64(decoded['cipherText'], 'cipherText');
    final mac = _decodeBase64(decoded['mac'], 'mac');
    if (nonce.length != nonceLengthBytes) {
      throw const InvalidSyncPackageException('Nonce must be 12 bytes');
    }
    if (mac.length != macLengthBytes) {
      throw const InvalidSyncPackageException('MAC must be 16 bytes');
    }

    try {
      final clearText = await _algorithm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: SecretKeyData(keyBytes),
        aad: _aad(expectedPairId),
      );
      return Uint8List.fromList(clearText);
    } on SecretBoxAuthenticationError {
      throw const SyncAuthenticationException(
        'Package authentication failed (wrong key or tampered data).',
      );
    } on ArgumentError {
      throw const InvalidSyncPackageException('Malformed encrypted envelope');
    }
  }

  List<int> _aad(String pairId) =>
      utf8.encode('couple-sync:v$envelopeVersion:$pairId');

  void _validateKey(List<int> keyBytes) {
    if (keyBytes.length != pairingKeyLengthBytes) {
      throw const MissingSyncKeyException('AES key must be 256 bits.');
    }
  }

  Uint8List _decodeBase64(Object? value, String field) {
    if (value is! String || value.isEmpty) {
      throw InvalidSyncPackageException('Missing $field');
    }
    try {
      return Uint8List.fromList(base64Decode(value));
    } on FormatException {
      throw InvalidSyncPackageException('Invalid base64 in $field');
    }
  }
}
