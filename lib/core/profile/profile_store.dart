import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'profile_models.dart';

/// Persistent local profile (no account, no server).
abstract interface class ProfileStore {
  Future<UserProfile?> read();

  Future<void> write(UserProfile profile);

  Future<void> clear();
}

class SecureProfileStore implements ProfileStore {
  SecureProfileStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'couple.app.profile.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<UserProfile?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return UserProfile.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    } catch (_) {
      // Corrupted local profile must reopen onboarding, not block startup.
      return null;
    }
  }

  @override
  Future<void> write(UserProfile profile) {
    return _storage.write(key: _key, value: jsonEncode(profile.toJson()));
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class InMemoryProfileStore implements ProfileStore {
  InMemoryProfileStore([this._profile]);

  UserProfile? _profile;

  @override
  Future<UserProfile?> read() async => _profile;

  @override
  Future<void> write(UserProfile profile) async {
    _profile = profile;
  }

  @override
  Future<void> clear() async {
    _profile = null;
  }
}
