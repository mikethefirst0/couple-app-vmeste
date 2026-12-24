import '../../core/tools/nvc_vocabulary.dart';

/// Inline coaching for each NVC step: good examples, a "было → стало"
/// rewrite, short tips and (for feelings and needs) tap-to-insert words.
class NvcStepGuide {
  const NvcStepGuide({
    required this.examples,
    required this.before,
    required this.after,
    required this.tips,
    this.wordGroups = const [],
    this.warning,
  });

  final List<String> examples;
  final String before;
  final String after;
  final List<String> tips;
  final List<VocabularyGroup> wordGroups;
  final String? warning;
}

final List<NvcStepGuide> nvcStepGuides = [
  const NvcStepGuide(
    examples: [
      'Например: «Вчера вечером сообщение осталось без ответа до утра».',
      '«На этой неделе мы три раза переносили встречу».',
      '«Когда я рассказывала про работу, ты смотрел в телефон».',
    ],
    before: '«Ты вечно меня игнорируешь»',
    after: '«Вчера я написала в 19:00, ответ пришёл утром»',
    tips: [
      'Опишите то, что сняла бы камера: время, слова, действия.',
      'Уберите «всегда», «никогда», «опять» — с ними спорят, а не слышат.',
      'Одна ситуация лучше списка старых обид.',
    ],
  ),
  NvcStepGuide(
    examples: const [
      'Например: «Мне стало тревожно и одиноко».',
      '«Я расстроилась и немного растерялась».',
      '«Мне было обидно и грустно».',
    ],
    before: '«Я чувствую, что ты меня не ценишь»',
    after: '«Мне грустно и обидно»',
    tips: const [
      'Если после «я чувствую» идёт «что ты…» — это мысль, а не чувство.',
      'Одного-двух слов достаточно. Нажмите на слово, чтобы добавить его.',
    ],
    warning:
        '«Брошенная», «обманутая», «использованная», «непонятая» — это оценка '
        'поступков партнёра. Спросите себя: что я при этом чувствую? Обычно '
        'это страх, грусть или злость.',
    wordGroups: [...feelingsUnmet.take(6), ...feelingsMet.take(2)],
  ),
  NvcStepGuide(
    examples: const [
      'Например: «Мне важно чувствовать связь и понимать, что происходит».',
      '«Мне нужна предсказуемость в планах».',
      '«Для меня важно, чтобы меня услышали».',
    ],
    before: '«Мне нужно, чтобы ты звонил каждый вечер»',
    after: '«Мне важны связь и уверенность, что я тебе нужна»',
    tips: const [
      'Потребность — без конкретного человека и действия. Действие будет в просьбе.',
      'Спросите себя «зачем мне это?», пока не дойдёте до ценности.',
    ],
    wordGroups: needs,
  ),
  const NvcStepGuide(
    examples: [
      'Например: «Не мог бы ты вечером написать, если планы изменились?»',
      '«Давай в субботу час погуляем без телефонов?»',
      '«Готов ли ты сейчас пересказать, что услышал?»',
    ],
    before: '«Перестань меня игнорировать»',
    after: '«Напишешь мне, когда освободишься сегодня?»',
    tips: [
      'Просите о том, что сделать, а не о том, чего не делать.',
      'Конкретно: кто, что, когда. Выполнимо сегодня или на этой неделе.',
      'Если «нет» звучит как катастрофа — это требование. Будьте готовы к «нет».',
    ],
  ),
];

/// Inserts [word] into [text], separated by a comma when needed.
String appendNvcWord(String text, String word) {
  final trimmed = text.trimRight();
  if (trimmed.isEmpty) return word;
  if (trimmed.toLowerCase().contains(word.toLowerCase())) return text;
  final sep = trimmed.endsWith(',') ? ' ' : ', ';
  return '$trimmed$sep$word';
}
