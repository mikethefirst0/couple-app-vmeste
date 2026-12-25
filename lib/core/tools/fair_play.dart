/// Fair sharing of household work, inspired by Eve Rodsky's "Fair Play"
/// (2019). The key idea: whoever holds a card owns it completely —
/// Conception (notice it is needed), Planning (figure out how) and
/// Execution (do it). The card list below is written for this app and is not
/// the official Fair Play deck.
library;

const String fairPlayToolId = 'fairPlay';

enum FairPlaySuit {
  home('Дом'),
  out('Вне дома'),
  care('Забота'),
  magic('Волшебство'),
  wild('Особые случаи');

  const FairPlaySuit(this.label);

  final String label;
}

class FairPlayCard {
  const FairPlayCard(this.id, this.suit, this.title, this.hint);

  final String id;
  final FairPlaySuit suit;
  final String title;

  /// What "done well" usually includes — a starting point for the minimum
  /// standard the couple agrees on.
  final String hint;
}

const List<FairPlayCard> fairPlayDeck = [
  FairPlayCard(
    'dishes',
    FairPlaySuit.home,
    'Посуда',
    'Помыть, убрать, следить за средствами',
  ),
  FairPlayCard(
    'laundry',
    FairPlaySuit.home,
    'Стирка',
    'Собрать, постирать, развесить, разложить',
  ),
  FairPlayCard(
    'cleaning',
    FairPlaySuit.home,
    'Уборка',
    'График, пылесос, ванная, полы',
  ),
  FairPlayCard(
    'cooking',
    FairPlaySuit.home,
    'Ужины',
    'Меню, продукты, готовка',
  ),
  FairPlayCard(
    'groceries',
    FairPlaySuit.home,
    'Продукты',
    'Заметить, что кончается, список, покупка',
  ),
  FairPlayCard(
    'trash',
    FairPlaySuit.home,
    'Мусор',
    'Вынести, пакеты, сортировка',
  ),
  FairPlayCard(
    'bills',
    FairPlaySuit.home,
    'Счета и платежи',
    'Сроки, оплата, проверка',
  ),
  FairPlayCard(
    'repairs',
    FairPlaySuit.home,
    'Ремонт и поломки',
    'Заметить, вызвать мастера или починить',
  ),
  FairPlayCard(
    'plants',
    FairPlaySuit.home,
    'Растения и питомцы',
    'Полив, корм, ветеринар',
  ),
  FairPlayCard('car', FairPlaySuit.out, 'Транспорт', 'Заправка, ТО, проездные'),
  FairPlayCard(
    'errands',
    FairPlaySuit.out,
    'Мелкие поручения',
    'Почта, аптека, химчистка',
  ),
  FairPlayCard('travel', FairPlaySuit.out, 'Поездки', 'Билеты, жильё, сборы'),
  FairPlayCard(
    'social',
    FairPlaySuit.out,
    'Встречи с друзьями',
    'Пригласить, договориться, напомнить',
  ),
  FairPlayCard(
    'family',
    FairPlaySuit.care,
    'Связь с родными',
    'Звонки, поздравления, визиты',
  ),
  FairPlayCard(
    'health',
    FairPlaySuit.care,
    'Здоровье',
    'Записи к врачам, лекарства, аптечка',
  ),
  FairPlayCard(
    'sickcare',
    FairPlaySuit.care,
    'Забота, когда болеем',
    'Чай, лекарства, тишина',
  ),
  FairPlayCard(
    'birthdays',
    FairPlaySuit.magic,
    'Дни рождения',
    'Помнить даты, подарки, праздник',
  ),
  FairPlayCard(
    'holidays',
    FairPlaySuit.magic,
    'Праздники',
    'План, украшения, угощения',
  ),
  FairPlayCard(
    'dates',
    FairPlaySuit.magic,
    'Свидания',
    'Придумать, забронировать, удивить',
  ),
  FairPlayCard(
    'gifts',
    FairPlaySuit.magic,
    'Подарки близким',
    'Идеи, бюджет, упаковка',
  ),
  FairPlayCard(
    'memories',
    FairPlaySuit.magic,
    'Фото и воспоминания',
    'Альбомы, распечатки, видео',
  ),
  FairPlayCard(
    'moving',
    FairPlaySuit.wild,
    'Переезд',
    'Поиск, коробки, перевозка',
  ),
  FairPlayCard(
    'newborn',
    FairPlaySuit.wild,
    'Большие перемены',
    'Ребёнок, новая работа, болезнь родных',
  ),
  FairPlayCard(
    'unicorn',
    FairPlaySuit.wild,
    'Время для себя',
    'У каждого есть своё хобби — и время на него',
  ),
];

/// Ownership and CPE state of one card.
class FairPlayState {
  const FairPlayState({
    this.ownerId,
    this.conception = false,
    this.planning = false,
    this.execution = false,
    this.standard = '',
  });

  final String? ownerId;
  final bool conception;
  final bool planning;
  final bool execution;

  /// Agreed minimum standard of "done well".
  final String standard;

  bool get isFullyOwned =>
      ownerId != null && conception && planning && execution;

  Map<String, Object?> toPayload(String cardId) => {
    'cardId': cardId,
    'ownerId': ownerId,
    'conception': conception,
    'planning': planning,
    'execution': execution,
    'standard': standard,
  };

  static FairPlayState fromPayload(Object? payload) {
    if (payload is! Map) return const FairPlayState();
    final owner = payload['ownerId'];
    final standard = payload['standard'];
    return FairPlayState(
      ownerId: owner is String && owner.isNotEmpty ? owner : null,
      conception: payload['conception'] == true,
      planning: payload['planning'] == true,
      execution: payload['execution'] == true,
      standard: standard is String ? standard : '',
    );
  }
}

String fairPlayEntryId(String cardId) => 'fairplay-$cardId';

/// Count of held cards per owner; unassigned cards are under `null`.
Map<String?, int> fairPlayBalance(
  Map<String, FairPlayState> states, [
  List<FairPlayCard> cards = fairPlayDeck,
]) {
  final result = <String?, int>{};
  for (final card in cards) {
    final owner = states[card.id]?.ownerId;
    result[owner] = (result[owner] ?? 0) + 1;
  }
  return result;
}

const String fairPlaySourceNote =
    'Идея — книга Евы Родски «Fair Play» (2019): у каждой карточки один '
    'хозяин, который сам замечает задачу, планирует и выполняет её. Список '
    'карточек составлен для приложения.';
