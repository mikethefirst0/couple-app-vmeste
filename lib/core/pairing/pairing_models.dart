import 'dart:convert';

const int pairingProtocolVersion = 1;
const int pairingKeyLengthBytes = 32;

class InvalidPairingCodeException implements Exception {
  const InvalidPairingCodeException(this.message);

  final String message;

  @override
  String toString() => 'InvalidPairingCodeException: $message';
}

class MissingSyncKeyException implements Exception {
  const MissingSyncKeyException([
    this.message = 'Encryption key is missing; refusing plaintext fallback.',
  ]);

  final String message;

  @override
  String toString() => 'MissingSyncKeyException: $message';
}

/// Pair-scoped secret stored in platform secure storage.
///
/// [keyBytes] is a 256-bit AES key. It is never written to the SQLite database
/// and never included in an exported package.
class PairingSecret {
  PairingSecret({
    required this.pairId,
    required this.memberId,
    required this.keyBytes,
    this.displayName,
    this.partnerMemberId,
    this.partnerDisplayName,
  });

  final String pairId;
  final String memberId;
  final String? displayName;
  final String? partnerMemberId;
  final String? partnerDisplayName;
  final List<int> keyBytes;

  bool get isPaired => partnerMemberId != null;

  PairingSecret copyWith({
    String? partnerMemberId,
    String? partnerDisplayName,
  }) {
    return PairingSecret(
      pairId: pairId,
      memberId: memberId,
      displayName: displayName,
      partnerMemberId: partnerMemberId ?? this.partnerMemberId,
      partnerDisplayName: partnerDisplayName ?? this.partnerDisplayName,
      keyBytes: keyBytes,
    );
  }
}

/// QR / LDR code that transfers the pair id, inviter member id and shared key.
class PairingPayload {
  PairingPayload({
    required this.pairId,
    required this.memberId,
    required this.keyBytes,
    this.displayName,
  }) : assert(keyBytes.length == pairingKeyLengthBytes);

  static const String uriScheme = 'coupleapp';
  static const String uriHost = 'pair';

  final String pairId;
  final String memberId;
  final String? displayName;
  final List<int> keyBytes;

  String encode() {
    final uri = Uri(
      scheme: uriScheme,
      host: uriHost,
      queryParameters: {
        'v': '$pairingProtocolVersion',
        'pairId': pairId,
        'memberId': memberId,
        'key': base64UrlEncode(keyBytes),
        if (displayName != null && displayName!.trim().isNotEmpty)
          'name': displayName!.trim(),
      },
    );
    return uri.toString();
  }

  factory PairingPayload.decode(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != uriScheme || uri.host != uriHost) {
      throw const InvalidPairingCodeException('Unknown pairing code format');
    }

    final params = uri.queryParameters;
    if (params['v'] != '$pairingProtocolVersion') {
      throw const InvalidPairingCodeException('Unsupported pairing version');
    }

    final pairId = params['pairId'];
    final memberId = params['memberId'];
    final keyRaw = params['key'];
    if (pairId == null || pairId.isEmpty) {
      throw const InvalidPairingCodeException('Missing pairId');
    }
    if (memberId == null || memberId.isEmpty) {
      throw const InvalidPairingCodeException('Missing memberId');
    }
    if (keyRaw == null || keyRaw.isEmpty) {
      throw const InvalidPairingCodeException('Missing key');
    }

    List<int> keyBytes;
    try {
      keyBytes = base64Url.decode(keyRaw);
    } on FormatException {
      throw const InvalidPairingCodeException('Key is not valid base64url');
    }
    if (keyBytes.length != pairingKeyLengthBytes) {
      throw const InvalidPairingCodeException('Key must be 256 bits');
    }

    final name = params['name']?.trim();
    return PairingPayload(
      pairId: pairId,
      memberId: memberId,
      keyBytes: List.unmodifiable(keyBytes),
      displayName: (name == null || name.isEmpty) ? null : name,
    );
  }
}
