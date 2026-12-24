/// Practical one-button tools from couple-therapy books. Every tool says what
/// it gives, what to do right now, and how strong its evidence is. Texts are
/// short retellings written for the app, not quotes.
library;

import 'package:material_ui/material_ui.dart';

enum Evidence {
  strong('Сильная база: метаанализы'),
  moderate('Частично подтверждено'),
  practice('Практика автора, без отдельных исследований'),
  myth('Миф опровергнут — оставлено только здравое ядро');

  const Evidence(this.label);

  final String label;
}

class MethodSource {
  const MethodSource(this.title, this.note, this.url);

  final String title;
  final String note;
  final String url;
}

const eftSource = MethodSource(
  'Эмоционально-фокусированная терапия, Сью Джонсон',
  'Метаанализ 20 исследований (Spengler и др., 2024): у ~70% пар после '
      'терапии нет клинического дистресса.',
  'https://doi.org/10.1037/cfp0000233',
);
const robinsonSource = MethodSource(
  'Джонатан Робинсон, «Ненасильственное общение для пар»',
  'Приёмы психотерапевта; отдельных исследований эффективности нет.',
  'https://www.mann-ivanov-ferber.ru/catalog/product/communication-miracles-for-couples/',
);
const passionSource = MethodSource(
  'Дин Делис, Кассандра Филлипс, «Парадокс страсти»',
  'Модель «сильного» и «слабого» партнёра; перекликается с циклом '
      '«догоняет — отдаляется» из ЭФТ, прямых исследований мало.',
  'https://www.mann-ivanov-ferber.ru/catalog/product/paradoks-strasti/',
);
const graySource = MethodSource(
  'Джон Грэй, «Мужчины с Марса, женщины с Венеры»',
  'Carothers и Reis (2013): психологические различия полов — шкала, а не '
      'два типа. Оставлены только приёмы, полезные любому человеку.',
  'https://pubmed.ncbi.nlm.nih.gov/23088230/',
);

class CoupleTool {
  const CoupleTool({
    required this.id,
    required this.title,
    required this.benefit,
    required this.action,
    required this.steps,
    required this.evidence,
    required this.source,
    required this.icon,
    this.adult = false,
    this.caution,
  });

  final String id;
  final String title;

  /// One line: what the couple gets from it.
  final String benefit;

  /// The single primary button label.
  final String action;

  /// Guided steps shown one at a time after pressing [action].
  final List<String> steps;
  final Evidence evidence;
  final MethodSource source;
  final IconData icon;

  /// Hidden behind the 18+ gate.
  final bool adult;
  final String? caution;
}

const List<CoupleTool> coupleTools = [
  CoupleTool(
    id: 'eft-are',
    title: 'Проверка связи',
    benefit: 'За 2 минуты видно, где вам не хватает близости.',
    action: 'Оценить неделю',
    icon: Icons.favorite_rounded,
    evidence: Evidence.strong,
    source: eftSource,
    steps: [
      'Доступен ли партнёр? Можно ли до него «достучаться», когда нужно?',
      'Отзывчив ли? Откликается ли на ваши чувства?',
      'Вовлечён ли? Чувствуете ли, что вы ему важны?',
      'Выберите самый слабый пункт и скажите о нём: «Мне было бы важно…».',
    ],
  ),
  CoupleTool(
    id: 'eft-cycle',
    title: 'Стоп-цикл ссоры',
    benefit: 'Превращает «ты виноват» в «нас крутит один и тот же круг».',
    action: 'Остановить ссору',
    icon: Icons.loop_rounded,
    evidence: Evidence.strong,
    source: eftSource,
    steps: [
      'Назовите вслух: «Стоп. Кажется, нас опять закрутило».',
      'Узнайте свой круг: оба обвиняют / один догоняет, другой молчит / оба закрылись.',
      'Скажите, что под злостью: «Я злюсь, потому что боюсь, что я тебе не нужна».',
      'Спросите партнёра: «А что сейчас происходит с тобой?»',
    ],
  ),
  CoupleTool(
    id: 'eft-hold-me',
    title: 'Попросить о близости',
    benefit: 'Просьба через уязвимость слышна лучше, чем упрёк.',
    action: 'Подготовить разговор',
    icon: Icons.volunteer_activism_rounded,
    evidence: Evidence.strong,
    source: eftSource,
    steps: [
      'Выберите спокойный момент — не во время ссоры.',
      'Назовите мягкое чувство под злостью: страх, одиночество, обиду.',
      'Скажите, что вам нужно: «Мне нужно знать, что я важна для тебя».',
      'Партнёр отвечает на чувство, а не спорит с фактами.',
    ],
  ),
  CoupleTool(
    id: 'rob-acknowledge',
    title: 'Формула признания',
    benefit: 'Снимает оборону: партнёр чувствует, что его поняли.',
    action: 'Ответить на обиду',
    icon: Icons.hearing_rounded,
    evidence: Evidence.practice,
    source: robinsonSource,
    steps: [
      '«Похоже, ты…» — перескажите, как партнёр видит ситуацию.',
      '«Наверное, это было…» — предположите, каково ему было.',
      '«Мне жаль, что тебе…» — назовите его чувство.',
      'Не спорьте с фактами, пока он не скажет «да, именно так».',
    ],
  ),
  CoupleTool(
    id: 'rob-right-or-loved',
    title: 'Правым или любимым?',
    benefit: 'Три вопроса, которые гасят спор до того, как он вспыхнул.',
    action: 'Задать себе вопросы',
    icon: Icons.balance_rounded,
    evidence: Evidence.practice,
    source: robinsonSource,
    steps: [
      'Что будет, если я продолжу доказывать свою правоту?',
      'Что я хочу больше: чувствовать любовь или быть правым?',
      'Что мне особенно нравится в моём партнёре?',
      'Как я сам мог повлиять на то, что сейчас происходит? Найдите три варианта.',
    ],
  ),
  CoupleTool(
    id: 'rob-love-list',
    title: 'Список «я чувствую любовь, когда…»',
    benefit: 'Перестаёте гадать — партнёр сам говорит, что ему нужно.',
    action: 'Составить список',
    icon: Icons.checklist_rounded,
    evidence: Evidence.practice,
    source: robinsonSource,
    steps: [
      'Напишите 5–10 конкретных действий: «обнимаешь, когда я прихожу».',
      'Попросите партнёра сделать свой список.',
      'Обменяйтесь списками.',
      'Делайте сегодня одно действие из его списка.',
    ],
  ),
  CoupleTool(
    id: 'passion-check',
    title: 'Баланс в паре',
    benefit: 'Замечаете перекос «один догоняет — другой отдаляется».',
    action: 'Проверить баланс',
    icon: Icons.swap_horiz_rounded,
    evidence: Evidence.moderate,
    source: passionSource,
    steps: [
      'Кто чаще пишет первым и ждёт ответа?',
      'Кто больше боится расставания?',
      'Кто чаще подстраивает свои планы?',
      'Если почти всё про вас — перестаньте давить и вложитесь в свою жизнь. '
          'Если про партнёра — скажите прямо, что цените его, и предупреждайте о паузах.',
    ],
  ),
  CoupleTool(
    id: 'mv-listen-or-fix',
    title: 'Выслушать или решить?',
    benefit: 'Один вопрос — и вы даёте ту поддержку, которая нужна.',
    action: 'Спросить партнёра',
    icon: Icons.help_outline_rounded,
    evidence: Evidence.myth,
    source: graySource,
    steps: [
      'Спросите: «Тебе сейчас выслушать или вместе подумать, что делать?»',
      'Если «выслушать» — пересказывайте и называйте чувства.',
      'Советы — только если попросят.',
    ],
  ),
  CoupleTool(
    id: 'mv-pause',
    title: 'Честная пауза',
    benefit: 'Остыть, не бросая партнёра в неизвестности.',
    action: 'Взять паузу',
    icon: Icons.pause_circle_rounded,
    evidence: Evidence.myth,
    source: graySource,
    steps: [
      'Скажите: «Мне нужна пауза, я вернусь к разговору в …» и назовите время.',
      'Во время паузы успокаивайтесь, а не прокручивайте обиды.',
      'Вернитесь вовремя — с этого начинается доверие.',
    ],
  ),
  CoupleTool(
    id: 'rob-spoon-tune',
    title: 'Сонастройка в позе ложек',
    benefit: 'Тело успокаивается раньше слов — после неё легче договориться.',
    action: 'Начать сонастройку',
    icon: Icons.bedtime_rounded,
    evidence: Evidence.practice,
    source: robinsonSource,
    adult: true,
    caution:
        'Только если оба хотят. Не используйте её, чтобы «закрыть» ссору без '
        'согласия партнёра.',
    steps: [
      'Спросите: «Полежим вместе пару минут?» Если «нет» — это нормально.',
      'Лягте на бок, один обнимает другого сзади.',
      'Тот, кто сзади, подстраивает своё дыхание под дыхание партнёра.',
      'Дышите вместе медленно 5–10 минут, ничего не обсуждая.',
      'После — вернитесь к разговору, если он ещё нужен.',
    ],
  ),
  CoupleTool(
    id: 'rob-electric',
    title: '«Электрический секс»',
    benefit: 'Близость без слов и без раздевания: глаза, руки, дыхание.',
    action: 'Начать практику',
    icon: Icons.bolt_rounded,
    evidence: Evidence.practice,
    source: robinsonSource,
    adult: true,
    caution: 'Только по взаимному желанию. Любой из вас может остановиться.',
    steps: [
      'Сядьте друг напротив друга и возьмитесь за руки.',
      'Смотрите друг другу в глаза.',
      'Один дышит как обычно, другой подстраивается под его вдохи и выдохи.',
      'Включите тихую музыку и приглушите свет, если хочется.',
      'Побудьте так 5–10 минут.',
    ],
  ),
];

const String methodsDisclaimer =
    'Это упражнения для самопомощи, не психотерапия. При насилии, угрозах '
    'или кризисе обратитесь к специалисту.';

CoupleTool? coupleToolById(String id) {
  for (final t in coupleTools) {
    if (t.id == id) return t;
  }
  return null;
}

/// Weekly A.R.E. check payload: three 1..5 scores.
const String areToolId = 'eft.are';

/// Private flag: the user confirmed being 18+.
const String adultGateToolId = 'adult.gate';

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
