/// Practical methods from couple-therapy books, each tagged with how strong
/// its evidence is. Texts are short retellings written for the app, not
/// quotes from the books.
library;

enum Evidence {
  strong('Сильная база: метаанализы'),
  moderate('Частично подтверждено'),
  practice('Практика автора, без отдельных исследований'),
  myth('Не подтверждено — оставили только здравое ядро');

  const Evidence(this.label);

  final String label;
}

class CoupleMethod {
  const CoupleMethod({
    required this.id,
    required this.title,
    required this.summary,
    required this.steps,
    required this.evidence,
    this.caution,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> steps;
  final Evidence evidence;
  final String? caution;
}

class MethodBook {
  const MethodBook({
    required this.id,
    required this.title,
    required this.author,
    required this.note,
    required this.url,
    required this.methods,
  });

  final String id;
  final String title;
  final String author;
  final String note;
  final String url;
  final List<CoupleMethod> methods;
}

const List<MethodBook> methodBooks = [
  MethodBook(
    id: 'eft',
    title: 'Эмоционально-фокусированная терапия (ЭФТ)',
    author: 'Сью Джонсон, «Обними меня крепче»',
    note:
        'Метаанализ 20 исследований (Spengler и др., 2024): у ~70% пар после '
        'терапии нет клинического дистресса. Здесь — упражнения для дома, не '
        'замена терапевту.',
    url: 'https://doi.org/10.1037/cfp0000233',
    methods: [
      CoupleMethod(
        id: 'eft-are',
        title: 'Три вопроса привязанности (A.R.E.)',
        summary: 'Раз в неделю проверьте, чувствуете ли вы связь.',
        evidence: Evidence.strong,
        steps: [
          'Доступен ли ты мне? Могу ли я до тебя «достучаться»?',
          'Отзывчив ли ты? Откликаешься ли на мои чувства?',
          'Вовлечён ли ты? Важна ли я тебе, рядом ли ты?',
          'Отметьте каждый пункт от 1 до 5 и обсудите самый низкий.',
        ],
      ),
      CoupleMethod(
        id: 'eft-cycle',
        title: 'Поймать «демонический диалог»',
        summary:
            'Ссора — это общий цикл, а не плохой партнёр. Врагом становится '
            'цикл.',
        evidence: Evidence.strong,
        steps: [
          '«Найди виноватого»: оба обвиняют.',
          '«Протестная полька»: один догоняет и критикует, другой закрывается.',
          '«Замри и беги»: оба отстраняются.',
          'Назовите цикл вслух: «Кажется, нас снова закрутила полька».',
          'Скажите, что под ним: «Я злюсь, потому что боюсь, что я тебе не нужна».',
        ],
      ),
      CoupleMethod(
        id: 'eft-hold-me',
        title: 'Разговор «Обними меня крепче»',
        summary: 'Попросить о близости через уязвимость, а не через упрёк.',
        evidence: Evidence.strong,
        steps: [
          'Выберите спокойное время, не во время ссоры.',
          'Назовите мягкое чувство под злостью: страх, одиночество, обиду.',
          'Скажите, что вам нужно: «Мне нужно знать, что я важна».',
          'Партнёр отвечает на чувство, а не спорит с фактами.',
        ],
      ),
    ],
  ),
  MethodBook(
    id: 'robinson',
    title: 'Ненасильственное общение для пар',
    author: 'Джонатан Робинсон (Communication Miracles for Couples)',
    note:
        'Практические приёмы психотерапевта. Это не классическое ННО '
        'Розенберга, а его упрощённая версия; эффективность отдельно не '
        'исследовалась.',
    url: 'https://www.mann-ivanov-ferber.ru/catalog/product/communication-miracles-for-couples/',
    methods: [
      CoupleMethod(
        id: 'rob-appreciation',
        title: 'Формула признания',
        summary: 'Конкретная благодарность действует сильнее общих слов.',
        evidence: Evidence.moderate,
        steps: [
          '«Я ценю тебя за… (конкретный поступок)».',
          '«Когда ты это сделала, я почувствовал… »',
          'Без «но» в конце.',
        ],
      ),
      CoupleMethod(
        id: 'rob-love-list',
        title: 'Список «от чего я чувствую себя любимым»',
        summary: 'Мы редко прямо просим то, что нам нужно.',
        evidence: Evidence.practice,
        steps: [
          'Каждый пишет 5–10 конкретных действий: «обнять, когда прихожу».',
          'Обменяйтесь списками.',
          'Делайте хотя бы одно действие из списка партнёра в день.',
        ],
      ),
      CoupleMethod(
        id: 'rob-right-or-loved',
        title: 'Быть правым или быть любимым',
        summary: 'Договоритесь о стоп-слове, когда спор идёт ради победы.',
        evidence: Evidence.practice,
        steps: [
          'Выберите нейтральное слово-сигнал, например «пауза».',
          'Тот, кто его сказал, первым делает шаг назад.',
          'Вернитесь к теме, когда оба спокойны, с вопроса «что тебе важно?».',
        ],
      ),
      CoupleMethod(
        id: 'rob-touch',
        title: 'Прикосновения и сонастройка дыхания',
        summary:
            'Автор советует три прикосновения в день и лежать рядом, '
            'синхронизируя дыхание.',
        evidence: Evidence.practice,
        caution:
            'Только по взаимному желанию. Не используйте прикосновения, чтобы '
            '«погасить» ссору без согласия партнёра.',
        steps: [
          'Спросите: «Хочешь, я тебя обниму?»',
          'Если да — 5–10 минут дышите в одном ритме.',
          'Если нет — это нормально, предложите позже.',
        ],
      ),
    ],
  ),
  MethodBook(
    id: 'passion',
    title: 'Парадокс страсти',
    author: 'Дин Делис, Кассандра Филлипс (The Passion Trap)',
    note:
        'Модель «сильного» и «слабого» партнёра: чем больше один догоняет, '
        'тем больше другой отдаляется. Перекликается с циклом «догоняет — '
        'отдаляется» из ЭФТ; прямых исследований самой модели мало.',
    url: 'https://www.mann-ivanov-ferber.ru/catalog/product/paradoks-strasti/',
    methods: [
      CoupleMethod(
        id: 'passion-check',
        title: 'Проверка баланса',
        summary: 'Заметить перекос — первый шаг его исправить.',
        evidence: Evidence.moderate,
        steps: [
          'Кто чаще пишет первым и ждёт ответа?',
          'Кто больше боится расставания?',
          'Кто чаще подстраивает свои планы?',
          'Если почти всё про одного — баланс сместился.',
        ],
      ),
      CoupleMethod(
        id: 'passion-down',
        title: 'Если вы «догоняете»',
        summary: 'Вернуть себе опору, а не давить сильнее.',
        evidence: Evidence.moderate,
        steps: [
          'Перестаньте умолять, проверять и требовать подтверждений.',
          'Вложитесь в свою жизнь: друзья, спорт, свои цели.',
          'Говорите о чувствах спокойно и без обвинений, один раз.',
        ],
      ),
      CoupleMethod(
        id: 'passion-up',
        title: 'Если вы «отдаляетесь»',
        summary: 'Холодность растит тревогу партнёра и вашу вину.',
        evidence: Evidence.moderate,
        steps: [
          'Скажите прямо, что цените в отношениях.',
          'Предупреждайте о паузах: «мне нужен вечер, завтра созвонимся».',
          'Если чувств нет — честность бережнее, чем тянуть.',
        ],
      ),
    ],
  ),
  MethodBook(
    id: 'marsvenus',
    title: 'Мужчины с Марса, женщины с Венеры — что осталось',
    author: 'Джон Грэй',
    note:
        'Исследование Carothers и Reis (2013) показало: психологические '
        'различия полов — это шкала, а не два типа. По полу нельзя '
        'угадать человека. Оставили два приёма, которые работают для всех.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/23088230/',
    methods: [
      CoupleMethod(
        id: 'mv-listen-or-fix',
        title: 'Выслушать или помочь решить?',
        summary:
            'Вместо догадок по полу — спросить. Совет без запроса часто '
            'звучит как «ты не справляешься».',
        evidence: Evidence.myth,
        steps: [
          'Спросите: «Тебе сейчас выслушать или вместе подумать, что делать?»',
          'Если выслушать — пересказывайте и называйте чувства.',
          'Советы — только по просьбе.',
        ],
      ),
      CoupleMethod(
        id: 'mv-cave',
        title: '«Пещера» = честная пауза',
        summary:
            'У Грэя мужчина «уходит в пещеру». Здравое ядро: при сильном '
            'возбуждении разговор лучше прервать — это нужно любому полу.',
        evidence: Evidence.myth,
        steps: [
          'Скажите: «Мне нужна пауза, я вернусь к разговору в 20:00».',
          'Назовите время возвращения — без него пауза ранит.',
          'Во время паузы успокаивайтесь, а не прокручивайте обиды.',
          'Вернитесь вовремя.',
        ],
      ),
    ],
  ),
];

const String methodsDisclaimer =
    'Это упражнения для самопомощи, не психотерапия. При насилии, угрозах '
    'или кризисе обратитесь к специалисту.';

/// Weekly A.R.E. check payload: three 1..5 scores.
const String areToolId = 'eft.are';

Map<String, Object?> arePayload(String week, int a, int r, int e) => {
  'week': week,
  'accessible': a.clamp(1, 5),
  'responsive': r.clamp(1, 5),
  'engaged': e.clamp(1, 5),
};

/// Returns the lowest A.R.E. dimension name in Russian, or null if invalid.
String? lowestAre(Object? payload) {
  if (payload is! Map) return null;
  final items = {
    'доступность': payload['accessible'],
    'отзывчивость': payload['responsive'],
    'вовлечённость': payload['engaged'],
  };
  if (items.values.any((v) => v is! int)) return null;
  final sorted = items.entries.toList()
    ..sort((x, y) => (x.value as int).compareTo(y.value as int));
  return sorted.first.key;
}
