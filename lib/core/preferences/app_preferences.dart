import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Locally persisted user preferences (theme, animations, haptics).
@immutable
class AppPreferences {
  const AppPreferences({
    this.themeMode = ThemeMode.system,
    this.animationsEnabled = true,
    this.hapticsEnabled = true,
  });

  final ThemeMode themeMode;
  final bool animationsEnabled;
  final bool hapticsEnabled;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    bool? animationsEnabled,
    bool? hapticsEnabled,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'v': 1,
      'themeMode': themeMode.name,
      'animationsEnabled': animationsEnabled,
      'hapticsEnabled': hapticsEnabled,
    };
  }

  factory AppPreferences.fromJson(Map<String, Object?> json) {
    final themeName = json['themeMode'];
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
    return AppPreferences(
      themeMode: themeMode,
      animationsEnabled: json['animationsEnabled'] != false,
      hapticsEnabled: json['hapticsEnabled'] != false,
    );
  }
}

abstract interface class AppPreferencesStore {
  Future<AppPreferences> read();

  Future<void> write(AppPreferences preferences);
}

class SecureAppPreferencesStore implements AppPreferencesStore {
  SecureAppPreferencesStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'couple.app.preferences.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<AppPreferences> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return const AppPreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppPreferences.fromJson(
          decoded.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
    } on FormatException {
      // Fall through to defaults for a corrupted preferences blob.
    }
    return const AppPreferences();
  }

  @override
  Future<void> write(AppPreferences preferences) {
    return _storage.write(key: _key, value: jsonEncode(preferences.toJson()));
  }
}

class InMemoryAppPreferencesStore implements AppPreferencesStore {
  InMemoryAppPreferencesStore([this._preferences = const AppPreferences()]);

  AppPreferences _preferences;

  @override
  Future<AppPreferences> read() async => _preferences;

  @override
  Future<void> write(AppPreferences preferences) async {
    _preferences = preferences;
  }
}
