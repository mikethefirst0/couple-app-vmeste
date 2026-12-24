/// Five love languages (Gary Chapman, 1992). The quiz below is written for
/// this app and is not the official Chapman questionnaire.
///
/// Evidence note shown in the UI: relationship researchers found little
/// empirical support for the idea that matching a partner's single
/// "language" is what makes couples happy (Impett, Park & Muise, 2024,
/// Current Directions in Psychological Science). The app treats the result as
/// a conversation starter, not a diagnosis.
library;

const String loveLanguagesToolId = 'loveLanguages';

enum LoveLanguage {
  words('Слова поддержки', 'Признания, похвала, благодарность вслух.'),
  time('Время вместе', 'Внимание без телефона, разговоры, общие дела.'),
  gifts('Подарки', 'Знаки внимания, которые говорят «я помню о тебе».'),
  service('Помощь делом', 'Взять на себя то, что ей тяжело или скучно.'),
  touch('Прикосновения', 'Объятия, держаться за руки, быть рядом.');

  const LoveLanguage(this.title, this.description);

  final String title;
  final String description;
}

class LoveLanguageQuestion {
  const LoveLanguageQuestion(this.a, this.aText, this.b, this.bText);

  final LoveLanguage a;
  final String aText;
  final LoveLanguage b;
  final String bText;
}

/// Ten forced-choice pairs; every language appears exactly four times.
const List<LoveLanguageQuestion> loveLanguageQuiz = [
  LoveLanguageQuestion(
    LoveLanguage.words,
    'Мне важно услышать «я тобой горжусь»',
    LoveLanguage.time,
    'Мне важен вечер вдвоём без телефонов',
  ),
  LoveLanguageQuestion(
    LoveLanguage.gifts,
    'Меня трогает маленький подарок без повода',
    LoveLanguage.service,
    'Меня трогает, когда за меня сделали скучное дело',
  ),
  LoveLanguageQuestion(
    LoveLanguage.touch,
    'Мне спокойнее, когда меня обнимают',
    LoveLanguage.words,
    'Мне спокойнее, когда мне говорят тёплые слова',
  ),
  LoveLanguageQuestion(
    LoveLanguage.time,
    'Лучше прогулка вместе, чем подарок',
    LoveLanguage.gifts,
    'Лучше подарок на память, чем прогулка',
  ),
  LoveLanguageQuestion(
    LoveLanguage.service,
    'В трудный день помоги делом',
    LoveLanguage.touch,
    'В трудный день просто будь рядом и обними',
  ),
  LoveLanguageQuestion(
    LoveLanguage.words,
    'Записка с признанием',
    LoveLanguage.gifts,
    'Цветы или сладость',
  ),
  LoveLanguageQuestion(
    LoveLanguage.time,
    'Долгий разговор по душам',
    LoveLanguage.service,
    'Ужин, который приготовили для меня',
  ),
  LoveLanguageQuestion(
    LoveLanguage.touch,
    'Держаться за руки на прогулке',
    LoveLanguage.time,
    'Общее занятие, которое мы оба любим',
  ),
  LoveLanguageQuestion(
    LoveLanguage.gifts,
    'Сувенир из поездки',
    LoveLanguage.touch,
    'Массаж после тяжёлого дня',
  ),
  LoveLanguageQuestion(
    LoveLanguage.service,
    'Починили то, что давно сломано',
    LoveLanguage.words,
    'Сказали, за что меня ценят',
  ),
];

/// Counts choices; [answers] holds the chosen language per question index.
Map<LoveLanguage, int> scoreLoveLanguages(Map<int, LoveLanguage> answers) {
  final scores = {for (final l in LoveLanguage.values) l: 0};
  for (final entry in answers.entries) {
    if (entry.key < 0 || entry.key >= loveLanguageQuiz.length) continue;
    final q = loveLanguageQuiz[entry.key];
    if (entry.value != q.a && entry.value != q.b) continue;
    scores[entry.value] = scores[entry.value]! + 1;
  }
  return scores;
}

/// Languages sorted by score, ties kept in enum order (deterministic).
List<LoveLanguage> rankLoveLanguages(Map<LoveLanguage, int> scores) {
  final list = LoveLanguage.values.toList();
  list.sort((x, y) {
    final by = (scores[y] ?? 0).compareTo(scores[x] ?? 0);
    return by != 0 ? by : x.index.compareTo(y.index);
  });
  return list;
}

Map<String, Object?> loveLanguagePayload(Map<LoveLanguage, int> scores) => {
  'scores': {for (final e in scores.entries) e.key.name: e.value},
  'ranking': rankLoveLanguages(scores).map((l) => l.name).toList(),
};

List<LoveLanguage> rankingFromPayload(Object? payload) {
  if (payload is! Map) return const [];
  final raw = payload['ranking'];
  if (raw is! List) return const [];
  return [
    for (final name in raw)
      for (final l in LoveLanguage.values)
        if (l.name == name) l,
  ];
}

/// Small, concrete ideas for each language.
const Map<LoveLanguage, List<String>> loveLanguageIdeas = {
  LoveLanguage.words: [
    'Напишите три вещи, которые цените в ней, и отправьте утром.',
    'Похвалите при друзьях за конкретный поступок.',
    'Оставьте записку в кармане куртки или в книге.',
  ],
  LoveLanguage.time: [
    'Назначьте вечер без телефонов: оба кладут их в другую комнату.',
    'Спросите «как прошёл день?» и дослушайте до конца.',
    'Прогулка с одним правилом: говорим только о нас.',
  ],
  LoveLanguage.gifts: [
    'Подарок без повода из её анкеты «Всё обо мне».',
    'Сохраните билет или открытку с вашего свидания и подарите в рамке.',
    'Маленький сюрприз из поездки — главное, что вы о ней подумали.',
  ],
  LoveLanguage.service: [
    'Заберите на себя одну карточку Fair Play целиком.',
    'Сделайте дело из её списка, не дожидаясь просьбы.',
    'Подготовьте ей утро: кофе, тёплая куртка, заправленная машина.',
  ],
  LoveLanguage.touch: [
    'Долгое объятие на 20 секунд при встрече.',
    'Массаж плеч, пока она рассказывает про день.',
    'Возьмите её за руку там, где обычно не берёте.',
  ],
};
