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
const nagoskiSource = MethodSource(
  'Эмили Нагоски, «Как хочет женщина»',
  'Модель двойного контроля (газ и тормоз) Бэнкрофта и Янссен и идея '
      'отзывчивого желания; книга опирается на исследования сексологии.',
  'https://www.mann-ivanov-ferber.ru/catalog/product/kak-hochet-zhenshina-master-klass-po-nauke-seksa/',
);
const sensateSource = MethodSource(
  'Сенсорный фокус Мастерса и Джонсон',
  'Классика секс-терапии; обзор Linschoten и др. (2016) отмечает широкое '
      'применение, но мало строгих исследований эффективности.',
  'https://doi.org/10.1080/14681994.2015.1127909',
);
const kernerSource = MethodSource(
  'Иэн Кернер, «Она кончает первой» (She Comes First)',
  'Frederick и др. (2018), 52 588 взрослых: обычно достигают оргазма 95% '
      'гетеросексуальных мужчин и 65% женщин; чаще — при долгой прелюдии, '
      'ласках руками, оральном сексе и просьбах о желаемом.',
  'https://doi.org/10.1007/s10508-017-0939-z',
);
const graySource = MethodSource(
  'Джон Грэй, «Мужчины с Марса, женщины с Венеры»',
  'Carothers и Reis (2013): психологические различия полов — шкала, а не '
      'два типа. Оставлены только приёмы, полезные любому человеку.',
  'https://pubmed.ncbi.nlm.nih.gov/23088230/',
);
const aronSource = MethodSource(
  'Арон и др., 2000: новое и волнующее вместе',
  'Три эксперимента: после 7 минут нового задания вдвоём пары оценивали '
      'отношения выше, чем после рутинного; эффект шёл через снижение скуки.',
  'https://pubmed.ncbi.nlm.nih.gov/10707334/',
);
const meltonSource = MethodSource(
  'Мелтон и др., 2019: игры и творчество вдвоём',
  'У всех 20 пар после настольных игр или урока рисования вырос окситоцин; '
      'выборка маленькая — это правдоподобный механизм, а не доказанный эффект.',
  'https://doi.org/10.1111/jomf.12556',
);
const dewSource = MethodSource(
  'Дью, Бритт и Хьюстон, 2012: деньги и развод',
  '4 574 пары: ссоры из-за денег сильнее других разногласий предсказывали '
      'развод, а уровень дохода — нет. Важен способ разговора о деньгах.',
  'https://doi.org/10.1111/j.1741-3729.2012.00715.x',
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
  CoupleTool(
    id: 'sex-gas-brake',
    title: 'Газ и тормоз',
    benefit:
        'Понять, что включает желание, а что его гасит, и убрать «тормоза».',
    action: 'Найти свои педали',
    icon: Icons.tune_rounded,
    evidence: Evidence.moderate,
    source: nagoskiSource,
    adult: true,
    caution: 'Только по взаимному желанию. «Стоп» любого из вас — сразу стоп.',
    steps: [
      'Каждый пишет 3–5 «педалей газа»: что помогает захотеть близости (запах, прикосновение, отдых, комплимент).',
      'Затем 3–5 «тормозов»: что мешает (усталость, стресс, грязная посуда, страх, что увидят дети).',
      'Обменяйтесь списками без оценок и споров.',
      'Выберите один тормоз партнёра, который можете убрать на этой неделе.',
      'Нажимайте на газ партнёра, а не на свой.',
    ],
  ),
  CoupleTool(
    id: 'sex-responsive',
    title: 'Желание приходит в процессе',
    benefit: 'Снять вину «я не хочу первой» — у многих желание просыпается уже от прикосновений.',
    action: 'Попробовать',
    icon: Icons.local_fire_department_rounded,
    evidence: Evidence.moderate,
    source: nagoskiSource,
    adult: true,
    caution: 'Только по взаимному желанию. «Стоп» любого из вас — сразу стоп.',
    steps: [
      'Договоритесь: начать с объятий и поцелуев — не обещание продолжения.',
      'Создайте условия: тепло, приглушённый свет, без телефонов.',
      'Через 10 минут спросите друг друга: «Хочешь дальше?»',
      '«Нет» — нормальный ответ, вы всё равно были близки.',
    ],
  ),
  CoupleTool(
    id: 'sex-sensate',
    title: 'Сенсорный фокус',
    benefit: 'Вернуть удовольствие от прикосновений без давления «надо дойти до конца».',
    action: 'Начать сеанс',
    icon: Icons.pan_tool_alt_rounded,
    evidence: Evidence.moderate,
    source: sensateSource,
    adult: true,
    caution: 'Только по взаимному желанию. «Стоп» любого из вас — сразу стоп.',
    steps: [
      'Договоритесь: сегодня без секса и оргазма — только прикосновения.',
      'Один ложится, другой 10–15 минут касается тела, кроме груди и половых органов.',
      'Тот, кто касается, замечает свои ощущения: тепло, текстуру, температуру.',
      'Поменяйтесь ролями.',
      'Поделитесь одним приятным открытием. Следующие сеансы можно расширять.',
    ],
  ),
  CoupleTool(
    id: 'sex-her-first',
    title: 'Сначала она',
    benefit:
        'Сократить разрыв в оргазмах: её удовольствие — не «бонус в конце».',
    action: 'Узнать подход',
    icon: Icons.favorite_rounded,
    evidence: Evidence.moderate,
    source: kernerSource,
    adult: true,
    caution: 'Только по взаимному желанию. «Стоп» любого из вас — сразу стоп.',
    steps: [
      'Начинайте с долгой прелюдии: поцелуи, руки, ласки — без спешки.',
      'Больше всего помогает стимуляция клитора руками или губами — спросите, как ей приятно.',
      'Пусть она ведёт: темп, сила, где. Слова «так», «медленнее» — подсказка, а не критика.',
      'Её оргазм — до или вне проникновения, а не обязательно во время.',
      'После — объятия и пара тёплых слов.',
    ],
  ),
  CoupleTool(
    id: 'sex-yes-no-maybe',
    title: 'Да / нет / может быть',
    benefit: 'Безопасно узнать желания друг друга без неловких разговоров.',
    action: 'Составить списки',
    icon: Icons.checklist_rounded,
    evidence: Evidence.practice,
    source: nagoskiSource,
    adult: true,
    caution: 'Только по взаимному желанию. «Стоп» любого из вас — сразу стоп.',
    steps: [
      'Каждый отдельно делит идеи на «да», «нет» и «может быть»: места, ласки, время, слова.',
      'Обменяйтесь только совпадениями «да» и «может быть».',
      'Чужое «нет» не обсуждается и не выпрашивается.',
      'Выберите одно общее «да» на ближайшие дни.',
      'Пересматривайте списки раз в несколько месяцев.',
    ],
  ),
  CoupleTool(
    id: 'play-novel-7',
    title: '7 минут нового',
    benefit: 'Сбить рутину: новое занятие вдвоём освежает отношения.',
    action: 'Выбрать задание',
    icon: Icons.rocket_launch_rounded,
    evidence: Evidence.strong,
    source: aronSource,
    steps: [
      'Выберите то, чего вы вдвоём ещё не делали: новый рецепт, танец по видео, другой маршрут прогулки.',
      'Лучше всего — слегка волнующее и совместное, где нужно действовать вместе.',
      'Поставьте таймер на 7 минут и делайте, не стремясь к идеалу.',
      'После скажите друг другу, что было самым забавным.',
      'Повторяйте раз в неделю с новым занятием.',
    ],
  ),
  CoupleTool(
    id: 'play-game-night',
    title: 'Вечер игр',
    benefit: 'Смех и азарт вдвоём сближают лучше, чем сериал рядом.',
    action: 'Устроить вечер',
    icon: Icons.casino_rounded,
    evidence: Evidence.moderate,
    source: meltonSource,
    steps: [
      'Выберите игру, правила которой знаете оба: карты, шашки, домино, «Дженга», пазл.',
      'Уберите телефоны на 45–60 минут.',
      'Играйте на маленькое желание: массаж, завтрак, выбор фильма.',
      'Хвалите удачные ходы партнёра вслух.',
    ],
  ),
  CoupleTool(
    id: 'play-art-date',
    title: 'Творим вдвоём',
    benefit: 'Совместное творчество — больше касаний и тепла, чем у обычного досуга.',
    action: 'Начать',
    icon: Icons.palette_rounded,
    evidence: Evidence.moderate,
    source: meltonSource,
    steps: [
      'Возьмите бумагу и краски, пластилин или глину — или найдите мастер-класс для пар.',
      'Сделайте одну работу на двоих: каждый добавляет по детали по очереди.',
      'Не оценивайте результат — важен процесс.',
      'Подпишите работу датой и сохраните фото.',
    ],
  ),
  CoupleTool(
    id: 'play-new-place',
    title: 'Новое место',
    benefit: 'Новые впечатления вдвоём — противоядие от скуки в паре.',
    action: 'Выбрать место',
    icon: Icons.explore_rounded,
    evidence: Evidence.strong,
    source: aronSource,
    steps: [
      'Составьте вместе список из 5 мест в городе, где вы не были: кафе, музей, парк, район.',
      'Раз в неделю или две идите в одно из них.',
      'По дороге договоритесь заметить три необычные детали.',
      'Вечером вспомните лучший момент дня.',
    ],
  ),
  CoupleTool(
    id: 'money-date',
    title: 'Денежное свидание',
    benefit: 'Обсуждать деньги спокойно и заранее, а не в ссоре.',
    action: 'Провести свидание',
    icon: Icons.savings_rounded,
    evidence: Evidence.moderate,
    source: dewSource,
    steps: [
      'Раз в месяц назначьте 30 минут на деньги — с чаем и чем-то вкусным.',
      'Начните с хорошего: что получилось за месяц.',
      'Обсудите крупные траты следующего месяца и одну общую цель.',
      'Говорите «я хочу» и «мне важно», а не «ты опять потратил(а)».',
      'Закончите конкретным решением и датой следующего свидания.',
    ],
  ),
  CoupleTool(
    id: 'money-personal',
    title: 'Личные деньги без отчёта',
    benefit: 'У каждого своя сумма на себя — меньше упрёков за мелочи.',
    action: 'Договориться',
    icon: Icons.account_balance_wallet_rounded,
    evidence: Evidence.practice,
    source: dewSource,
    steps: [
      'Договоритесь о равной сумме в месяц, которую каждый тратит как хочет.',
      'Эти траты не обсуждаются и не оцениваются.',
      'Всё сверх неё — общие решения на денежном свидании.',
      'Пересматривайте сумму раз в полгода.',
    ],
  ),
  CoupleTool(
    id: 'money-values',
    title: 'Что для нас деньги',
    benefit:
        'Понять, почему партнёр тратит иначе, — и перестать спорить о мелочах.',
    action: 'Начать разговор',
    icon: Icons.forum_rounded,
    evidence: Evidence.practice,
    source: dewSource,
    steps: [
      'Каждый отвечает: как в моей семье относились к деньгам?',
      'Что для меня деньги: безопасность, свобода, забота, удовольствие?',
      'Какая трата партнёра меня тревожит и почему — без обвинений.',
      'Найдите одно общее «зачем» для накоплений.',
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
