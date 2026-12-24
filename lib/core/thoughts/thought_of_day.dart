import 'dart:convert';

const String thoughtsAsset = 'assets/thoughts/thoughts.json';

/// A primary-source thought (BLUEPRINT_WAVE2 section 7).
class Thought {
  const Thought({
    required this.id,
    required this.text,
    required this.source,
    required this.url,
    required this.license,
    required this.checkedAt,
  });

  factory Thought.fromJson(Map<String, Object?> json) {
    String field(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Поле "$key" мысли дня пустое.');
      }
      return value.trim();
    }

    return Thought(
      id: field('id'),
      text: field('text'),
      source: field('source'),
      url: field('url'),
      license: field('license'),
      checkedAt: field('checkedAt'),
    );
  }

  final String id;
  final String text;
  final String source;
  final String url;
  final String license;
  final String checkedAt;

  static List<Thought> parseList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.isEmpty) {
      throw const FormatException('Список мыслей дня пуст.');
    }
    return [
      for (final item in decoded)
        if (item is Map<String, Object?>)
          Thought.fromJson(item)
        else
          throw const FormatException('Неверная запись мысли дня.'),
    ];
  }
}

/// Pair-wide constant derived from the pair key hash (FNV-1a, 32 bit), so
/// both partners see the same thought without any network call.
int thoughtSeedFromKey(List<int>? keyBytes) {
  if (keyBytes == null || keyBytes.isEmpty) return 0;
  var hash = 0x811c9dc5;
  for (final byte in keyBytes) {
    hash ^= byte & 0xff;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

int dayOfYear(DateTime localDate) {
  final start = DateTime.utc(localDate.year, 1, 1);
  final day = DateTime.utc(localDate.year, localDate.month, localDate.day);
  return day.difference(start).inDays + 1;
}

/// i = (dayOfYear + seed) mod N — deterministic, no randomness.
int thoughtIndexFor(DateTime localDate, int seed, int count) {
  if (count <= 0) throw ArgumentError.value(count, 'count');
  return (dayOfYear(localDate) + seed) % count;
}

Thought thoughtFor(List<Thought> thoughts, DateTime localDate, int seed) =>
    thoughts[thoughtIndexFor(localDate, seed, thoughts.length)];
