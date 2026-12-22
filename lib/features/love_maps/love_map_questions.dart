/// A gentle prompt for the Love Maps card deck.
class LoveMapQuestion {
  const LoveMapQuestion({
    required this.id,
    required this.text,
    required this.hint,
  });

  final String id;
  final String text;
  final String hint;
}

/// MVP question bank for "Карта любви".
const List<LoveMapQuestion> loveMapQuestions = [
  LoveMapQuestion(
    id: 'lm-01',
    text: 'Какой маленький жест партнёра сегодня согрел вас?',
    hint: 'Можно вспомнить слово, взгляд или заботу о мелочах.',
  ),
  LoveMapQuestion(
    id: 'lm-02',
    text: 'Что помогает вам чувствовать близость даже на расстоянии?',
    hint: 'Например, общий ритуал перед сном или голосовое сообщение.',
  ),
  LoveMapQuestion(
    id: 'lm-03',
    text: 'Какая общая привычка или ритуал нравится вам больше всего?',
    hint: 'Подумайте о том, что уже стало вашим маленьким «мы».',
  ),
  LoveMapQuestion(
    id: 'lm-04',
    text: 'О чём вам хочется мечтать вместе в этом году?',
    hint: 'Это может быть поездка, дом, хобби или просто больше тишины вдвоём.',
  ),
  LoveMapQuestion(
    id: 'lm-05',
    text: 'Как вы понимаете, что партнёру нужно немного тишины и заботы?',
    hint: 'Опишите сигналы, которые замечаете в его или её настроении.',
  ),
  LoveMapQuestion(
    id: 'lm-06',
    text: 'Какое воспоминание о вас двоих вы любите пересматривать в памяти?',
    hint: 'Маленькая деталь делает воспоминание живым.',
  ),
  LoveMapQuestion(
    id: 'lm-07',
    text: 'Что нового вам хотелось бы попробовать вместе?',
    hint: 'Не обязательно большое — подойдёт и новое блюдо на ужин.',
  ),
  LoveMapQuestion(
    id: 'lm-08',
    text: 'Какие слова поддержки работают для вас лучше всего?',
    hint: 'Бывает, что вместо совета хочется услышать «я рядом».',
  ),
];
