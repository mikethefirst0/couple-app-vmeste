/// Feelings and needs vocabulary for NVC (Marshall Rosenberg).
///
/// Russian adaptation of the "Feelings and Needs Inventory"
/// © 2005 Center for Nonviolent Communication, www.cnvc.org. CNVC allows
/// copying with this credit. The lists are a starting point, not a canon.
library;

const String nvcVocabularyCredit =
    'По материалам «Feelings and Needs Inventory» © 2005 Center for '
    'Nonviolent Communication, cnvc.org.';

class VocabularyGroup {
  const VocabularyGroup(this.title, this.words);

  final String title;
  final List<String> words;
}

const List<VocabularyGroup> feelingsMet = [
  VocabularyGroup('Нежность', ['тёплый', 'любящий', 'открытый', 'нежный']),
  VocabularyGroup('Увлечённость', [
    'заинтересованный',
    'любопытный',
    'очарованный',
    'вовлечённый',
  ]),
  VocabularyGroup('Надежда', ['ожидающий', 'ободрённый', 'оптимистичный']),
  VocabularyGroup('Уверенность', ['сильный', 'гордый', 'в безопасности']),
  VocabularyGroup('Воодушевление', [
    'оживлённый',
    'энергичный',
    'восторженный',
    'страстный',
  ]),
  VocabularyGroup('Благодарность', ['признательный', 'тронутый']),
  VocabularyGroup('Радость', ['весёлый', 'довольный', 'счастливый']),
  VocabularyGroup('Покой', [
    'спокойный',
    'расслабленный',
    'умиротворённый',
    'доверяющий',
    'испытывающий облегчение',
  ]),
  VocabularyGroup('Свежесть', ['отдохнувший', 'обновлённый', 'бодрый']),
];

const List<VocabularyGroup> feelingsUnmet = [
  VocabularyGroup('Страх', ['тревожный', 'испуганный', 'настороженный']),
  VocabularyGroup('Раздражение', [
    'досадующий',
    'фрустрированный',
    'нетерпеливый',
  ]),
  VocabularyGroup('Злость', ['рассерженный', 'возмущённый', 'обиженный']),
  VocabularyGroup('Растерянность', [
    'сбитый с толку',
    'колеблющийся',
    'разрывающийся',
  ]),
  VocabularyGroup('Отстранённость', [
    'безразличный',
    'отчуждённый',
    'онемевший',
    'скучающий',
  ]),
  VocabularyGroup('Беспокойство', [
    'встревоженный',
    'неловкий',
    'взволнованный',
  ]),
  VocabularyGroup('Смущение', ['пристыженный', 'виноватый', 'неуверенный']),
  VocabularyGroup('Усталость', ['истощённый', 'выгоревший', 'вялый', 'сонный']),
  VocabularyGroup('Боль', ['одинокий', 'уязвлённый', 'с разбитым сердцем']),
  VocabularyGroup('Грусть', [
    'разочарованный',
    'подавленный',
    'унылый',
    'безнадёжный',
  ]),
  VocabularyGroup('Напряжение', [
    'перегруженный',
    'нервный',
    'взвинченный',
    'в стрессе',
  ]),
  VocabularyGroup('Уязвимость', ['хрупкий', 'беззащитный', 'осторожный']),
  VocabularyGroup('Тоска', ['скучающий по', 'ностальгирующий', 'ревнующий']),
];

const List<VocabularyGroup> needs = [
  VocabularyGroup('Связь', [
    'принятие',
    'нежность',
    'признание',
    'близость',
    'сотрудничество',
    'эмпатия',
    'поддержка',
    'доверие',
    'быть услышанным',
    'быть увиденным',
    'теплота',
  ]),
  VocabularyGroup('Тело', [
    'отдых и сон',
    'движение',
    'прикосновения',
    'безопасность',
    'еда',
  ]),
  VocabularyGroup('Честность', ['искренность', 'целостность', 'присутствие']),
  VocabularyGroup('Игра', ['радость', 'юмор', 'лёгкость']),
  VocabularyGroup('Мир', ['гармония', 'красота', 'порядок', 'равенство']),
  VocabularyGroup('Свобода', ['выбор', 'независимость', 'пространство']),
  VocabularyGroup('Смысл', [
    'вклад',
    'рост',
    'ясность',
    'творчество',
    'надежда',
    'значимость',
  ]),
];

/// Everyday NVC tools for couples beyond the 4-step trainer.
class NvcPractice {
  const NvcPractice(this.title, this.steps);

  final String title;
  final List<String> steps;
}

const List<NvcPractice> nvcPractices = [
  NvcPractice('Эмпатическое слушание', [
    'Отложите советы и оценки — сейчас вы только слушаете.',
    'Угадайте чувство: «Ты расстроена, потому что…?»',
    'Угадайте потребность: «Тебе важно, чтобы тебя услышали?»',
    'Проверьте: «Я правильно понял?» Ошибиться не страшно.',
  ]),
  NvcPractice('Перевод упрёка', [
    'Возьмите фразу партнёра, которая задела.',
    'Спросите себя: какое чувство за ней стоит?',
    'Какая потребность не удовлетворена?',
    'Ответьте на потребность, а не на слова.',
  ]),
  NvcPractice('Самоэмпатия перед разговором', [
    'Что я сейчас наблюдаю — без оценок?',
    'Что я чувствую в теле?',
    'Что мне на самом деле нужно?',
    'О чём конкретно я хочу попросить?',
  ]),
  NvcPractice('Благодарность по ННО', [
    'Назовите конкретный поступок партнёра.',
    'Скажите, что вы почувствовали.',
    'Назовите потребность, которую это удовлетворило.',
  ]),
];
