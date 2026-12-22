/// Soft, non-blocking check for evaluative words in NVC drafts
/// (BLUEPRINT_WAVE2 section 4).
///
/// The result only suggests a gentler rephrasing; it never blocks saving or
/// sending.
class NvcSoftCheckResult {
  const NvcSoftCheckResult({required this.words, required this.suggestion});

  final List<String> words;
  final String suggestion;

  bool get hasWords => words.isNotEmpty;
}

abstract final class NvcSoftCheck {
  static final RegExp _evaluativeWords = RegExp(
    r'ты\s+опять|всегда|никогда|вечно|постоянно|опять',
    caseSensitive: false,
    unicode: true,
  );

  static const String suggestionText =
      'Можно попробовать описать это конкретнее и без слов-оценок: '
      'сказать, что произошло и что вам важно. Это лишь мягкая подсказка — '
      'отправить можно и так.';

  static NvcSoftCheckResult analyze(String text) {
    if (text.trim().isEmpty) {
      return const NvcSoftCheckResult(words: [], suggestion: '');
    }
    final seen = <String>{};
    final words = <String>[];
    for (final match in _evaluativeWords.allMatches(text)) {
      final normalized = match
          .group(0)!
          .toLowerCase()
          .replaceAll(RegExp(r'\s+'), ' ');
      if (seen.add(normalized)) words.add(normalized);
    }
    if (words.isEmpty) {
      return const NvcSoftCheckResult(words: [], suggestion: '');
    }
    return NvcSoftCheckResult(
      words: List.unmodifiable(words),
      suggestion: suggestionText,
    );
  }
}
