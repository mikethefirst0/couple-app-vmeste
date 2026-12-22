import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';

import '../db/app_database.dart';
import '../db/sync_repository.dart';
import 'sync_models.dart';

class PersonalBackupException implements Exception {
  const PersonalBackupException(this.message);

  final String message;

  @override
  String toString() => 'PersonalBackupException: $message';
}

class PersonalBackupAuthenticationException extends PersonalBackupException {
  const PersonalBackupAuthenticationException(super.message);
}

/// Password-protected personal backup that includes `private` records.
///
/// BLUEPRINT §3: personal backup is encrypted with a separate user password,
/// never with the pair key. Key derivation uses PBKDF2-HMAC-SHA256 with a
/// random 16-byte salt and 120 000 iterations; encryption is AES-256-GCM.
class PersonalBackupService {
  PersonalBackupService({
    required AppDatabase database,
    required this.repository,
    AesGcm? algorithm,
    DateTime Function()? now,
  }) : _db = database,
       _algorithm = algorithm ?? AesGcm.with256bits(),
       _now = now ?? DateTime.now;

  static const int envelopeVersion = 1;
  static const String kind = 'personal-backup';
  static const String packagePairId = 'personal-backup';
  static const String packageSenderMemberId = 'local';
  static const int pbkdf2Iterations = 120000;
  static const int saltLengthBytes = 16;
  static const int nonceLengthBytes = 12;
  static const int minimumPasswordLength = 8;

  final AppDatabase _db;
  final SyncRepository repository;
  final AesGcm _algorithm;
  final DateTime Function() _now;

  static final List<int> _aad = utf8.encode('couple-personal-backup:v1');

  Future<String> createBackup(String password) async {
    _validatePassword(password);
    final records = await repository.allRecords(includePrivate: true);
    final package = SyncPackage(
      pairId: packagePairId,
      senderMemberId: packageSenderMemberId,
      generatedAtUtc: _now().toUtc(),
      records: records,
    );
    final clearText = utf8.encode(jsonEncode(package.toJson()));
    final salt = randomBytes(saltLengthBytes);
    final keyBytes = await _deriveKey(password, salt);
    final nonce = _algorithm.newNonce();
    final secretBox = await _algorithm.encrypt(
      clearText,
      secretKey: SecretKeyData(keyBytes),
      nonce: nonce,
      aad: _aad,
    );
    final envelope = <String, Object?>{
      'v': envelopeVersion,
      'kind': kind,
      'alg': 'AES-256-GCM',
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': pbkdf2Iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return base64Encode(utf8.encode(jsonEncode(envelope)));
  }

  Future<ImportReport> restoreBackup(
    String backupInput,
    String password,
  ) async {
    _validatePassword(password);
    final bytes = _decodeInput(backupInput);
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const PersonalBackupException('Бэкап не является корректным JSON');
    }
    if (decoded is! Map) {
      throw const PersonalBackupException('Бэкап должен быть объектом');
    }
    if (decoded['v'] != envelopeVersion || decoded['kind'] != kind) {
      throw const PersonalBackupException('Неподдерживаемый формат бэкапа');
    }
    if (decoded['alg'] != 'AES-256-GCM' ||
        decoded['kdf'] != 'PBKDF2-HMAC-SHA256' ||
        decoded['iterations'] != pbkdf2Iterations) {
      throw const PersonalBackupException('Неподдерживаемый алгоритм бэкапа');
    }

    final salt = _decodeBase64(decoded['salt'], 'salt');
    final nonce = _decodeBase64(decoded['nonce'], 'nonce');
    final cipherText = _decodeBase64(decoded['cipherText'], 'cipherText');
    final mac = _decodeBase64(decoded['mac'], 'mac');
    if (salt.length != saltLengthBytes) {
      throw const PersonalBackupException('Некорректная соль бэкапа');
    }
    if (nonce.length != nonceLengthBytes) {
      throw const PersonalBackupException('Некорректный nonce бэкапа');
    }
    if (mac.length != 16) {
      throw const PersonalBackupException('Некорректный MAC бэкапа');
    }

    final List<int> clearText;
    try {
      final keyBytes = await _deriveKey(password, salt);
      final decrypted = await _algorithm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: SecretKeyData(keyBytes),
        aad: _aad,
      );
      clearText = decrypted;
    } on SecretBoxAuthenticationError {
      throw const PersonalBackupAuthenticationException(
        'Не удалось расшифровать бэкап: неверный пароль или повреждённые данные.',
      );
    }

    final SyncPackage package;
    try {
      final dynamic packageJson = jsonDecode(utf8.decode(clearText));
      if (packageJson is! Map) {
        throw const PersonalBackupException('Некорректное содержимое бэкапа');
      }
      package = SyncPackage.fromJson(
        packageJson.map((key, value) => MapEntry(key.toString(), value)),
      );
    } on InvalidSyncRecordException catch (error) {
      throw PersonalBackupException(error.message);
    } on FormatException {
      throw const PersonalBackupException('Некорректное содержимое бэкапа');
    }
    if (package.protocolVersion != syncProtocolVersion) {
      throw const PersonalBackupException(
        'Неподдерживаемая версия протокола бэкапа',
      );
    }
    if (package.pairId != packagePairId ||
        package.senderMemberId != packageSenderMemberId) {
      throw const PersonalBackupException('Некорректные метаданные бэкапа');
    }

    try {
      return await _db.transaction(() async {
        var added = 0;
        var updated = 0;
        var skipped = 0;
        const resolver = MergeResolver();
        for (final incoming in package.records) {
          if (!SyncEntityTypes.all.contains(incoming.entityType)) {
            skipped++;
            continue;
          }
          final local = await repository.find(incoming.entityType, incoming.id);
          final outcome = resolver.decide(incoming: incoming, local: local);
          switch (outcome) {
            case MergeOutcome.added:
              await repository.write(incoming);
              added++;
            case MergeOutcome.updated:
              await repository.write(incoming);
              updated++;
            case MergeOutcome.skipped:
              skipped++;
          }
        }
        return ImportReport(added: added, updated: updated, skipped: skipped);
      });
    } on InvalidSyncRecordException catch (error) {
      throw PersonalBackupException(error.message);
    }
  }

  void _validatePassword(String password) {
    if (password.length < minimumPasswordLength) {
      throw const PersonalBackupException(
        'Пароль личного бэкапа должен быть не короче 8 символов.',
      );
    }
  }

  Future<List<int>> _deriveKey(String password, List<int> salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: pbkdf2Iterations,
      bits: 256,
    );
    final key = await pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return key.extractBytes();
  }

  Uint8List _decodeInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const PersonalBackupException('Вставьте текст личного бэкапа');
    }
    if (trimmed.startsWith('{')) {
      return Uint8List.fromList(utf8.encode(trimmed));
    }
    final compact = trimmed.replaceAll(RegExp(r'\s+'), '');
    try {
      // The UI returns base64 of the JSON envelope.
      final outer = base64Decode(compact);
      final outerText = utf8.decode(outer);
      if (outerText.trimLeft().startsWith('{')) {
        return Uint8List.fromList(utf8.encode(outerText));
      }
      return outer;
    } on FormatException {
      throw const PersonalBackupException('Бэкап повреждён (не base64)');
    }
  }

  Uint8List _decodeBase64(Object? raw, String field) {
    if (raw is! String || raw.isEmpty) {
      throw PersonalBackupException('В бэкапе отсутствует поле $field');
    }
    try {
      return Uint8List.fromList(base64Decode(raw));
    } on FormatException {
      throw PersonalBackupException('Поле $field повреждено');
    }
  }
}
