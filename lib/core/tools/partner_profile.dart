/// "Всё обо мне": a partner fills facts about themselves so the other can
/// surprise them well. Each field can be shared or kept private; shared and
/// private values live in two separate records so a private value can never
/// travel inside the shared one.
library;

const String profileSharedToolId = 'profile.shared';
const String profilePrivateToolId = 'profile.private';

enum ProfileGroup {
  delivery('Адреса и доставка'),
  food('Еда и напитки'),
  flowers('Цветы'),
  books('Книги'),
  music('Музыка и концерты'),
  gifts('Подарки и размеры'),
  soul('Для души');

  const ProfileGroup(this.label);

  final String label;
}

class ProfileField {
  const ProfileField(
    this.key,
    this.group,
    this.label,
    this.hint, {
    this.sharedByDefault = true,
    this.multiline = false,
  });

  final String key;
  final ProfileGroup group;
  final String label;
  final String hint;

  /// Addresses default to private: sharing them is an explicit choice.
  final bool sharedByDefault;
  final bool multiline;
}

const List<ProfileField> profileFields = [
  ProfileField(
    'homeAddress',
    ProfileGroup.delivery,
    'Адрес дома',
    'Город, улица, дом, квартира',
    sharedByDefault: false,
  ),
  ProfileField(
    'homeDeliveryNotes',
    ProfileGroup.delivery,
    'Как попасть домой',
    'Подъезд, этаж, домофон, когда удобно',
    sharedByDefault: false,
    multiline: true,
  ),
  ProfileField(
    'workAddress',
    ProfileGroup.delivery,
    'Адрес работы',
    'Организация, адрес, офис',
    sharedByDefault: false,
  ),
  ProfileField(
    'workHours',
    ProfileGroup.delivery,
    'Рабочие часы',
    'Например: пн–пт 9:00–18:00, обед 13:00',
  ),
  ProfileField(
    'workDeliveryNotes',
    ProfileGroup.delivery,
    'Доставка на работу',
    'Пропуск, ресепшен, можно ли при коллегах',
    sharedByDefault: false,
    multiline: true,
  ),
  ProfileField('favoriteFood', ProfileGroup.food, 'Любимая еда', 'Блюда'),
  ProfileField('cuisine', ProfileGroup.food, 'Любимая кухня', 'Кухни, места'),
  ProfileField('sweets', ProfileGroup.food, 'Сладкое', 'Десерты, шоколад'),
  ProfileField('drinks', ProfileGroup.food, 'Напитки', 'Кофе, чай, как пьёт'),
  ProfileField(
    'allergies',
    ProfileGroup.food,
    'Аллергии и ограничения',
    'Что нельзя ни в коем случае',
  ),
  ProfileField('dislikedFood', ProfileGroup.food, 'Не любит', 'Что не дарить'),
  ProfileField(
    'favoriteFlowers',
    ProfileGroup.flowers,
    'Любимые цветы',
    'Цветы, цвета букета',
  ),
  ProfileField(
    'dislikedFlowers',
    ProfileGroup.flowers,
    'Не любит или аллергия',
    'Например, лилии — сильный запах',
  ),
  ProfileField(
    'authors',
    ProfileGroup.books,
    'Любимые авторы',
    'Писатели, серии',
  ),
  ProfileField('genres', ProfileGroup.books, 'Жанры', 'Что читает с радостью'),
  ProfileField(
    'bookWishlist',
    ProfileGroup.books,
    'Хочу прочитать',
    'Книги, которых ещё нет',
  ),
  ProfileField(
    'bands',
    ProfileGroup.music,
    'Группы и музыканты',
    'Кого слушает чаще всего',
  ),
  ProfileField(
    'musicGenres',
    ProfileGroup.music,
    'Музыкальные жанры',
    'Жанры, настроение',
  ),
  ProfileField(
    'concerts',
    ProfileGroup.music,
    'Мечтаю попасть на концерт',
    'Артисты, фестивали, театр',
  ),
  ProfileField(
    'giftWishlist',
    ProfileGroup.gifts,
    'Список желаний',
    'Что порадует',
    multiline: true,
  ),
  ProfileField('sizes', ProfileGroup.gifts, 'Размеры', 'Одежда, обувь, кольцо'),
  ProfileField(
    'colors',
    ProfileGroup.gifts,
    'Любимые цвета и стиль',
    'Цвета, материалы, стиль',
  ),
  ProfileField(
    'hobbies',
    ProfileGroup.soul,
    'Увлечения',
    'Чем любит заниматься',
  ),
  ProfileField(
    'dreamTrip',
    ProfileGroup.soul,
    'Куда мечтает поехать',
    'Город, страна, природа',
  ),
  ProfileField(
    'comfort',
    ProfileGroup.soul,
    'Что помогает в плохой день',
    'Слова, дела, тишина',
    multiline: true,
  ),
];

ProfileField? profileFieldByKey(String key) {
  for (final field in profileFields) {
    if (field.key == key) return field;
  }
  return null;
}

/// Merged view of one person's profile.
class PartnerProfileData {
  const PartnerProfileData({this.shared = const {}, this.private = const {}});

  final Map<String, String> shared;
  final Map<String, String> private;

  String? value(String key) => shared[key] ?? private[key];

  bool isShared(String key) => shared.containsKey(key);

  bool get isEmpty => shared.isEmpty && private.isEmpty;

  int get filledCount => {...shared.keys, ...private.keys}.length;

  /// Splits [values] by the per-field [sharedKeys] choice, dropping blanks.
  static PartnerProfileData split(
    Map<String, String> values,
    Set<String> sharedKeys,
  ) {
    final shared = <String, String>{};
    final private = <String, String>{};
    for (final entry in values.entries) {
      final text = entry.value.trim();
      if (text.isEmpty || profileFieldByKey(entry.key) == null) continue;
      if (sharedKeys.contains(entry.key)) {
        shared[entry.key] = text;
      } else {
        private[entry.key] = text;
      }
    }
    return PartnerProfileData(shared: shared, private: private);
  }

  static Map<String, String> readPayload(Object? payload) {
    if (payload is! Map) return const {};
    return {
      for (final entry in payload.entries)
        if (entry.key is String &&
            entry.value is String &&
            profileFieldByKey(entry.key as String) != null)
          entry.key as String: (entry.value as String).trim(),
    };
  }
}

/// A delivery or gift hint derived from what the partner chose to share.
class DeliveryTip {
  const DeliveryTip(this.title, this.body, {this.personal = false});

  final String title;
  final String body;

  /// Based on the partner's own answers rather than general advice.
  final bool personal;
}

const List<DeliveryTip> generalDeliveryTips = [
  DeliveryTip(
    'Спросите разрешения один раз',
    'Договоритесь заранее, можно ли присылать сюрпризы на работу и домой. '
        'Неожиданный курьер при коллегах радует не всех.',
  ),
  DeliveryTip(
    'Записка от руки',
    'Попросите магазин вложить карточку с вашим текстом или пришлите фото '
        'записки отдельно — это ценнее самого подарка.',
  ),
  DeliveryTip(
    'Время с запасом',
    'Заказывайте доставку на окно в первой половине рабочего дня: если '
        'курьер опоздает, подарок всё равно успеет к ней.',
  ),
  DeliveryTip(
    'Без лишних хлопот',
    'Выбирайте то, что не нужно сразу ставить в воду или в холодильник, '
        'если она весь день занята: букет в коробке, сухоцветы, шоколад.',
  ),
  DeliveryTip(
    'Отслеживайте',
    'Сохраните трек-номер и телефон службы доставки, чтобы ей не пришлось '
        'самой разбираться с курьером.',
  ),
  DeliveryTip(
    'Не только вещи',
    'Сюрпризом может быть обед, оплаченное такси домой в тяжёлый день или '
        'плейлист с короткой запиской.',
  ),
];

/// Personal hints built only from fields the partner shared.
List<DeliveryTip> personalDeliveryTips(Map<String, String> shared) {
  final tips = <DeliveryTip>[];
  String? v(String key) {
    final text = shared[key]?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  final work = v('workAddress');
  final hours = v('workHours');
  final workNotes = v('workDeliveryNotes');
  if (work != null) {
    tips.add(
      DeliveryTip(
        'Доставка на работу',
        [
          'Адрес: $work.',
          if (hours != null) 'Курьеру лучше успеть в часы: $hours.',
          if (workNotes != null) 'Важно: $workNotes.',
        ].join(' '),
        personal: true,
      ),
    );
  } else if (hours != null) {
    tips.add(
      DeliveryTip(
        'Рабочие часы',
        'Она на работе: $hours. Планируйте сюрприз с учётом этого.',
        personal: true,
      ),
    );
  }
  final home = v('homeAddress');
  if (home != null) {
    final notes = v('homeDeliveryNotes');
    tips.add(
      DeliveryTip(
        'Доставка домой',
        ['Адрес: $home.', if (notes != null) 'Как попасть: $notes.'].join(' '),
        personal: true,
      ),
    );
  }
  final flowers = v('favoriteFlowers');
  final noFlowers = v('dislikedFlowers');
  if (flowers != null || noFlowers != null) {
    tips.add(
      DeliveryTip(
        'Букет',
        [
          if (flowers != null) 'Выбирайте: $flowers.',
          if (noFlowers != null) 'Избегайте: $noFlowers.',
        ].join(' '),
        personal: true,
      ),
    );
  }
  final allergies = v('allergies');
  if (allergies != null) {
    tips.add(
      DeliveryTip(
        'Проверьте состав',
        'Перед заказом еды или сладкого сверьтесь: $allergies.',
        personal: true,
      ),
    );
  }
  final food = [v('favoriteFood'), v('sweets'), v('drinks')].nonNulls;
  if (food.isNotEmpty) {
    tips.add(
      DeliveryTip(
        'Вкусный сюрприз',
        'Её любимое: ${food.join('; ')}.',
        personal: true,
      ),
    );
  }
  final books = [v('bookWishlist'), v('authors')].nonNulls;
  if (books.isNotEmpty) {
    tips.add(
      DeliveryTip(
        'Книга в подарок',
        'Подойдёт: ${books.join('; ')}.',
        personal: true,
      ),
    );
  }
  final music = [v('concerts'), v('bands')].nonNulls;
  if (music.isNotEmpty) {
    tips.add(
      DeliveryTip(
        'Музыка и концерты',
        'Билеты или пластинка: ${music.join('; ')}.',
        personal: true,
      ),
    );
  }
  final wish = v('giftWishlist');
  if (wish != null) {
    final sizes = v('sizes');
    tips.add(
      DeliveryTip(
        'Из списка желаний',
        [wish, if (sizes != null) 'Размеры: $sizes.'].join(' '),
        personal: true,
      ),
    );
  }
  return tips;
}
