import 'dart:io';

import 'package:couple_app/core/thoughts/thought_of_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File(thoughtsAsset).readAsStringSync();
  final thoughts = Thought.parseList(raw);

  test('thought entries have non-empty source, url, license and checkedAt', () {
    expect(thoughts, isNotEmpty);
    for (final thought in thoughts) {
      expect(thought.text, isNotEmpty);
      expect(thought.source, isNotEmpty);
      expect(Uri.parse(thought.url).isAbsolute, isTrue, reason: thought.id);
      expect(thought.license, isNotEmpty);
      expect(DateTime.tryParse(thought.checkedAt), isNotNull);
    }
  });

  test('thought texts and ids have no duplicates', () {
    expect(thoughts.map((t) => t.text).toSet().length, thoughts.length);
    expect(thoughts.map((t) => t.id).toSet().length, thoughts.length);
  });

  test('thought of the day is deterministic by date and pair seed', () {
    final seed = thoughtSeedFromKey(List.generate(32, (i) => i));
    final day = DateTime(2026, 5, 10);
    final a = thoughtFor(thoughts, day, seed);
    final b = thoughtFor(thoughts, DateTime(2026, 5, 10, 23, 59), seed);
    expect(a.id, b.id);
    expect(
      thoughtIndexFor(day, seed, thoughts.length),
      (dayOfYear(day) + seed) % thoughts.length,
    );
    expect(dayOfYear(DateTime(2026, 1, 1)), 1);
    expect(thoughtSeedFromKey(null), 0);
    final next = thoughtFor(thoughts, DateTime(2026, 5, 11), seed);
    expect(next.id, isNot(a.id));
  });
}
