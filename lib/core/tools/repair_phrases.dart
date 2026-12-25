/// Repair phrases (Gottman Repair Checklist categories), retold in Russian
/// for the app. They double as short affirmations in conflict tools.
library;

class RepairCategory {
  const RepairCategory(this.id, this.title, this.hint, this.phrases);

  final String id;
  final String title;
  final String hint;
  final List<String> phrases;
}

const String repairSource =
    'Категории — Gottman Repair Checklist (Институт Готтмана). '
    'Фразы переведены и адаптированы для приложения.';
const String repairSourceUrl = 'https://www.gottman.com/blog/r-is-for-repair/';

const List<RepairCategory> repairCategories = [
  RepairCategory('feel', 'Я чувствую', 'Сказать о себе, а не о партнёре', [
    'Мне становится страшно.',
    'Скажи это, пожалуйста, мягче.',
    'Мне обидно от этих слов.',
    'Я чувствую себя виноватой. Можешь сказать иначе?',
    'Мне кажется, ты меня сейчас не понимаешь.',
    'Мне грустно.',
    'Пожалуйста, не отдаляйся.',
  ]),
  RepairCategory('sorry', 'Прости', 'Признать свою часть', [
    'Я перегнул. Прости.',
    'Давай я попробую сказать ещё раз — мягче.',
    'Я вижу свою часть в этом.',
    'Как мне сделать лучше?',
    'Скажи, что ты услышала от меня?',
    'Прости меня, пожалуйста.',
  ]),
  RepairCategory('yes', 'К согласию', 'Найти общее', [
    'В чём-то ты права.',
    'Давай найдём, в чём мы согласны.',
    'Я об этом так не думал.',
    'Твоя точка зрения понятна.',
    'Давай учтём оба взгляда.',
    'Что тебя больше всего волнует?',
    'В масштабах нашей жизни это не так уж важно.',
  ]),
  RepairCategory('calm', 'Мне нужно успокоиться', 'Попросить о безопасности', [
    'Мне нужна твоя поддержка.',
    'Просто выслушай меня сейчас.',
    'Скажи, что любишь меня.',
    'Можно я заберу свои слова назад?',
    'Помоги мне успокоиться.',
    'Это важно для меня. Пожалуйста, послушай.',
    'Я начинаю закипать. Давай сделаем паузу?',
  ]),
  RepairCategory('stop', 'Стоп', 'Остановить, пока не поздно', [
    'Возможно, я не прав.',
    'Давай остановимся ненадолго.',
    'Дай мне минуту. Я вернусь.',
    'Мы ушли не туда.',
    'Давай начнём сначала.',
    'Давай согласимся, что мы видим это по-разному.',
  ]),
  RepairCategory('appreciate', 'Я ценю', 'Напомнить о тепле', [
    'Я знаю, что это не твоя вина.',
    'Это хорошая мысль.',
    'Я тебя понимаю.',
    'Я тебя люблю.',
    'Спасибо тебе за…',
    'Это не твоя проблема — это наша общая задача.',
    'Мне нравится в тебе то, что…',
  ]),
];

List<String> get allRepairPhrases => [
  for (final c in repairCategories) ...c.phrases,
];

/// Deterministic phrase for a given day/seed, so screens feel alive.
String repairPhraseFor(int seed, {String? categoryId}) {
  final pool = categoryId == null
      ? allRepairPhrases
      : repairCategories.firstWhere((c) => c.id == categoryId).phrases;
  return pool[seed.abs() % pool.length];
}
