/// Spoon theory (Christine Miserandino, 2003): daily energy counted in
/// spoons. Couples use it as a shared language: "how many spoons are left?"
/// plus an agreed protocol for low-spoon days.
library;

const String spoonsToolId = 'spoons';
const String spoonsAgreementToolId = 'spoons.agreement';

const int maxSpoons = 12;

/// At or below this count the agreed low-spoon protocol applies.
const int lowSpoonThreshold = 3;

class SpoonsDay {
  const SpoonsDay({
    required this.authorId,
    required this.day,
    required this.spoons,
    this.note,
  });

  final String authorId;
  final String day;
  final int spoons;
  final String? note;

  bool get isLow => spoons <= lowSpoonThreshold;

  static SpoonsDay? fromPayload(String authorId, Object? payload) {
    if (payload is! Map) return null;
    final day = payload['day'];
    final spoons = payload['spoons'];
    if (day is! String || spoons is! int) return null;
    if (spoons < 0 || spoons > maxSpoons) return null;
    final note = payload['note'];
    return SpoonsDay(
      authorId: authorId,
      day: day,
      spoons: spoons,
      note: note is String && note.trim().isNotEmpty ? note.trim() : null,
    );
  }
}

String spoonsEntryId(String authorId, String day) => 'spoons-$authorId-$day';

const List<String> defaultLowSpoonProtocol = [
  'Ужин — самый простой, без готовки.',
  'Новых планов сегодня не предлагаем.',
  'Час тишины для того, у кого мало ложек, и никто не обижается.',
  'Сложные разговоры переносим на день с запасом ложек.',
];

/// Typical costs to discuss; each partner sets their own price.
const List<String> spoonPriceActivities = [
  'Дорога на работу',
  'Рабочая встреча',
  'Звонок родственникам',
  'Поход в магазин',
  'Шумное кафе',
  'Уборка',
  'Готовка ужина',
  'Сложный разговор',
  'Внезапная смена планов',
  'Тихий вечер дома',
];

const String spoonsSourceNote =
    'Теория ложек — эссе Кристин Мизерандино «The Spoon Theory» (2003). '
    'Числа — не точный расчёт, а общий язык: «у меня осталось две ложки» '
    'понятнее, чем «я устала».';
