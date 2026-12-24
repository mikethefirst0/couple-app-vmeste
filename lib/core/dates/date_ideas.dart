import 'dart:convert';

import 'package:cryptography/cryptography.dart';

const String dateIdeasAsset = 'assets/dates/ideas.json';

const String swipeLike = 'like';
const String swipeSkip = 'skip';

enum DateFormatFilter {
  any('Любой'),
  inPerson('Очно'),
  remote('На расстоянии');

  const DateFormatFilter(this.label);

  final String label;
}

const Map<String, String> dateCategoryLabels = {
  'home': 'Дома',
  'food': 'Еда',
  'outdoor': 'На улице',
  'active': 'Активно',
  'creative': 'Творчество',
  'culture': 'Культура',
  'cozy': 'Уют',
  'care': 'Забота',
};

const List<String> costTierLabels = [
  'Бесплатно',
  'Недорого',
  'Средне',
  'Особый случай',
];

/// Built-in date idea from [dateIdeasAsset]. Built-ins are never synced.
class DateIdeaItem {
  const DateIdeaItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.costTier,
    required this.durationMin,
    required this.format,
  });

  factory DateIdeaItem.fromJson(Map<String, Object?> json) {
    String text(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Поле "$key" идеи свидания пустое.');
      }
      return value.trim();
    }

    int number(String key, int min, int max) {
      final value = json[key];
      if (value is! int || value < min || value > max) {
        throw FormatException('Поле "$key" идеи свидания вне диапазона.');
      }
      return value;
    }

    final format = text('format');
    if (!const {'inPerson', 'remote', 'both'}.contains(format)) {
      throw FormatException('Неизвестный формат свидания: $format');
    }
    return DateIdeaItem(
      id: text('id'),
      title: text('title'),
      description: text('description'),
      category: text('category'),
      costTier: number('costTier', 0, 3),
      durationMin: number('durationMin', 1, 24 * 60),
      format: format,
    );
  }

  final String id;
  final String title;
  final String description;
  final String category;
  final int costTier;
  final int durationMin;

  /// `inPerson`, `remote` or `both`.
  final String format;

  bool get isRemoteFriendly => format == 'remote' || format == 'both';
  bool get isInPerson => format == 'inPerson' || format == 'both';

  String get categoryLabel => dateCategoryLabels[category] ?? category;
  String get costLabel => costTierLabels[costTier];

  String get durationLabel {
    if (durationMin < 60) return '$durationMin мин';
    final hours = durationMin ~/ 60;
    final minutes = durationMin % 60;
    return minutes == 0 ? '$hours ч' : '$hours ч $minutes мин';
  }

  static List<DateIdeaItem> parseList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.isEmpty) {
      throw const FormatException('Каталог идей пуст.');
    }
    return [
      for (final item in decoded)
        if (item is Map<String, Object?>)
          DateIdeaItem.fromJson(item)
        else
          throw const FormatException('Неверная запись идеи.'),
    ];
  }
}

/// Filters from BLUEPRINT_WAVE2 section 6: budget, duration, format, category.
class DateIdeaFilter {
  const DateIdeaFilter({
    this.maxCostTier = 3,
    this.maxDurationMin,
    this.format = DateFormatFilter.any,
    this.category,
  });

  final int maxCostTier;
  final int? maxDurationMin;
  final DateFormatFilter format;
  final String? category;

  bool matches(DateIdeaItem idea) {
    if (idea.costTier > maxCostTier) return false;
    if (maxDurationMin != null && idea.durationMin > maxDurationMin!) {
      return false;
    }
    switch (format) {
      case DateFormatFilter.inPerson:
        if (!idea.isInPerson) return false;
      case DateFormatFilter.remote:
        if (!idea.isRemoteFriendly) return false;
      case DateFormatFilter.any:
        break;
    }
    if (category != null && idea.category != category) return false;
    return true;
  }

  DateIdeaFilter copyWith({
    int? maxCostTier,
    int? Function()? maxDurationMin,
    DateFormatFilter? format,
    String? Function()? category,
  }) {
    return DateIdeaFilter(
      maxCostTier: maxCostTier ?? this.maxCostTier,
      maxDurationMin: maxDurationMin != null
          ? maxDurationMin()
          : this.maxDurationMin,
      format: format ?? this.format,
      category: category != null ? category() : this.category,
    );
  }
}

/// HMAC-SHA256(pair key, ideaId), base64url without padding.
///
/// Only these opaque hashes of *likes* leave the device; skips never do.
Future<String> dateLikeHash(List<int> pairKey, String ideaId) async {
  final mac = await Hmac.sha256().calculateMac(
    utf8.encode('date-like:v1:$ideaId'),
    secretKey: SecretKey(pairKey),
  );
  return base64Url.encode(mac.bytes).replaceAll('=', '');
}

/// Deterministic DateMatch id so both devices create the same record and a
/// repeated exchange is idempotent.
Future<String> dateMatchId(List<int> pairKey, String ideaId) async {
  final mac = await Hmac.sha256().calculateMac(
    utf8.encode('date-match:v1:$ideaId'),
    secretKey: SecretKey(pairKey),
  );
  final hex = mac.bytes
      .take(16)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return 'match-$hex';
}

/// Local set intersection: returns idea ids liked by both partners.
Future<Set<String>> mutualLikes({
  required List<int> pairKey,
  required Iterable<String> localLikedIdeaIds,
  required Iterable<String> partnerLikeHashes,
}) async {
  final partner = partnerLikeHashes.toSet();
  final result = <String>{};
  for (final ideaId in localLikedIdeaIds) {
    if (partner.contains(await dateLikeHash(pairKey, ideaId))) {
      result.add(ideaId);
    }
  }
  return result;
}
