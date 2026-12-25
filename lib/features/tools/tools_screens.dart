import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tools/fair_play.dart';
import '../../core/tools/love_languages.dart';
import '../../core/tools/nvc_vocabulary.dart';
import '../../core/tools/partner_profile.dart';
import '../../core/tools/couple_methods.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';
import 'methods_screen.dart';

EdgeInsets _pagePadding = const EdgeInsets.fromLTRB(
  AppSpacing.md,
  AppSpacing.md,
  AppSpacing.md,
  AppSpacing.xl,
);

Text _muted(BuildContext context, String text) => Text(
  text,
  style: Theme.of(context).textTheme.bodyMedium
      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
);

/// Hub: big one-button tiles, each says what it gives.
class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    void go(String route) => Navigator.of(context).pushNamed(route);
    void open(String id) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CoupleToolScreen(toolId: id)),
    );
    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
    final accents = [
      c.accentWarm,
      scheme.primary,
      c.accentCalm,
      scheme.tertiary,
    ];
    Widget toolTile(CoupleTool t, int i) => ToolTile(
      key: ValueKey('tool-${t.id}'),
      icon: t.icon,
      title: t.title,
      subtitle: t.benefit,
      accent: accents[i % accents.length],
      onTap: () => open(t.id),
    );
    final daily = coupleTools.where((t) => !t.adult).toList();
    const conflictIds = {
      'eft-cycle',
      'rob-acknowledge',
      'rob-right-or-loved',
      'mv-pause',
    };
    const playIds = {
      'play-novel-7',
      'play-game-night',
      'play-art-date',
      'play-new-place',
    };
    const moneyIds = {'money-date', 'money-personal', 'money-values'};
    final children = <Widget>[
      header('Когда трудно'),
      ToolTile(
        key: const ValueKey('tool-sos'),
        icon: Icons.pan_tool_rounded,
        title: 'SOS-пауза',
        subtitle: 'Остановить ссору, пока не сказано лишнее',
        accent: scheme.error,
        onTap: () => go(AppRoutes.sosStart),
      ),
      ToolTile(
        key: const ValueKey('tool-repair'),
        icon: Icons.healing_rounded,
        title: 'Фразы примирения',
        subtitle: 'Одна фраза вовремя гасит ссору',
        accent: c.accentCalm,
        onTap: () => go(AppRoutes.toolRepair),
      ),
      ToolTile(
        key: const ValueKey('tool-nvc-trainer'),
        icon: Icons.record_voice_over_rounded,
        title: 'Тренажёр ННО',
        subtitle: 'Сказать о трудном так, чтобы вас услышали',
        accent: scheme.primary,
        onTap: () => go(AppRoutes.nvcTrainer),
      ),
      for (final (i, t)
          in daily.where((t) => conflictIds.contains(t.id)).indexed)
        toolTile(t, i),
      header('Чтобы стать ближе'),
      ToolTile(
        key: const ValueKey('tool-date-ideas'),
        icon: Icons.local_florist_rounded,
        title: 'Идеи свиданий',
        subtitle: 'Свайпайте — совпадение покажет свидание мечты обоих',
        accent: c.accentWarm,
        onTap: () => go(AppRoutes.dateIdeas),
      ),
      ToolTile(
        key: const ValueKey('tool-dates'),
        icon: Icons.event_rounded,
        title: 'Важные даты',
        subtitle: 'Ни одной забытой годовщины и дня рождения',
        accent: c.accentCalm,
        onTap: () => go(AppRoutes.dates),
      ),
      for (final (i, t)
          in daily
              .where(
                (t) =>
                    !conflictIds.contains(t.id) &&
                    !playIds.contains(t.id) &&
                    !moneyIds.contains(t.id),
              )
              .indexed)
        toolTile(t, i + 1),
      ToolTile(
        key: const ValueKey('tool-love-languages'),
        icon: Icons.favorite_border_rounded,
        title: 'Языки любви',
        subtitle: 'Узнайте, какие знаки внимания ей особенно важны',
        accent: scheme.error,
        onTap: () => go(AppRoutes.toolLoveLanguages),
      ),
      header('Новое и игры'),
      for (final (i, t) in daily.where((t) => playIds.contains(t.id)).indexed)
        toolTile(t, i + 2),
      header('Деньги вдвоём'),
      for (final (i, t) in daily.where((t) => moneyIds.contains(t.id)).indexed)
        toolTile(t, i + 3),
      header('Слова и быт'),
      ToolTile(
        key: const ValueKey('tool-nvc-vocab'),
        icon: Icons.translate_rounded,
        title: 'Словарь чувств',
        subtitle: 'Найдите точное слово для чувства и потребности',
        accent: scheme.tertiary,
        onTap: () => go(AppRoutes.toolNvcVocab),
      ),
      ToolTile(
        key: const ValueKey('tool-fair-play'),
        icon: Icons.cleaning_services_rounded,
        title: 'Честный быт',
        subtitle: 'Разделите домашние дела так, чтобы никто не тянул всё один',
        accent: scheme.primary,
        onTap: () => go(AppRoutes.toolFairPlay),
      ),
      header('Для взрослых'),
      ToolTile(
        key: const ValueKey('tool-adult'),
        icon: Icons.eighteen_up_rating_rounded,
        title: 'Близость 18+',
        subtitle: 'Желание, прикосновения и удовольствие — по исследованиям',
        accent: scheme.error,
        onTap: () => go(AppRoutes.toolAdult),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Практики'),
        automaticallyImplyLeading: Navigator.of(context).canPop(),
      ),
      body: ListView.separated(
        padding: _pagePadding,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) => Motion.entrance(context, i, children[i]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Partner profile
// ---------------------------------------------------------------------------

class PartnerProfileScreen extends StatefulWidget {
  const PartnerProfileScreen({super.key, this.embedded = false});

  /// When true, renders only the content for the «Карта» tab.
  final bool embedded;

  @override
  State<PartnerProfileScreen> createState() => _PartnerProfileScreenState();
}

class _PartnerProfileScreenState extends State<PartnerProfileScreen> {
  final Map<String, TextEditingController> _fields = {};
  final Set<String> _shared = {};
  bool _loaded = false;
  bool _saving = false;
  int _tab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final mine = AppScope.read(context).myProfile;
    final empty = mine.shared.isEmpty && mine.private.isEmpty;
    for (final f in profileFields) {
      _fields[f.key] = TextEditingController(text: mine.value(f.key) ?? '');
      if (empty ? f.sharedByDefault : mine.isShared(f.key)) _shared.add(f.key);
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    await AppScope.read(context).saveMyProfile({
      for (final e in _fields.entries) e.key: e.value.text,
    }, _shared);
    if (!mounted) return;
    setState(() => _saving = false);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Карта сохранена. Скрытые поля остаются на устройстве.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final partner = controller.partnerSharedProfile;
    final list = ListView(
      key: const ValueKey('love-card-list'),
      padding: _pagePadding,
      children: [
        const ToolValueBanner(
          'Адреса, цветы, вкусы — сюрприз попадает точно в цель.',
        ),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 0, label: Text(controller.partnerLabel)),
            const ButtonSegment(value: 1, label: Text('Моя карта')),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_tab == 0) ..._partnerView(context, partner) else ..._form(context),
      ],
    );
    if (widget.embedded) return list;
    return Scaffold(
      appBar: AppBar(title: const Text('Карта любви')),
      body: list,
    );
  }

  List<Widget> _partnerView(BuildContext context, Map<String, String> partner) {
    final c = AppColors.of(context);
    final tips = [...personalDeliveryTips(partner), ...generalDeliveryTips];
    return [
      if (partner.isEmpty)
        ToolSection(
          title: 'Карта партнёра пока пуста',
          child: _muted(
            context,
            'Попросите заполнить «Мою карту» на её телефоне и синхронизироваться. '
            'Адреса по умолчанию скрыты — она сама решает, чем поделиться.',
          ),
        )
      else
        PartnerPreferenceBoard(partner: partner),
      const _CustomLoveMapSection(mine: false),
      ToolSection(
        title: 'Подсказки для доставки и сюрпризов',
        accent: c.accentCalm,
        child: Column(
          children: [
            for (final t in tips)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  t.personal
                      ? Icons.auto_awesome_rounded
                      : Icons.lightbulb_outline_rounded,
                ),
                title: Text(t.title),
                subtitle: Text(t.body),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _form(BuildContext context) {
    return [
      _muted(
        context,
        'Переключатель «Видно партнёру» решает, уйдёт ли поле в синхронизацию. '
        'Скрытые поля хранятся только на этом устройстве.',
      ),
      const SizedBox(height: AppSpacing.md),
      for (final group in ProfileGroup.values)
        ToolSection(
          title: group.label,
          child: Column(
            children: [
              for (final f in profileFields)
                if (f.group == group) ...[
                  TextField(
                    key: ValueKey('profile-field-${f.key}'),
                    controller: _fields[f.key],
                    minLines: 1,
                    maxLines: f.multiline ? 4 : 1,
                    decoration: InputDecoration(
                      labelText: f.label,
                      hintText: f.hint,
                    ),
                  ),
                  SwitchListTile(
                    key: ValueKey('profile-share-${f.key}'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Видно партнёру'),
                    value: _shared.contains(f.key),
                    onChanged: (v) => setState(
                      () => v ? _shared.add(f.key) : _shared.remove(f.key),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
            ],
          ),
        ),
      _CustomLoveMapSection(mine: true),
      FilledButton.icon(
        key: const ValueKey('profile-save'),
        onPressed: _saving ? null : _save,
        icon: const Icon(Icons.save_rounded),
        label: const Text('Сохранить карту'),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Love languages
// ---------------------------------------------------------------------------

class LoveLanguagesScreen extends StatefulWidget {
  const LoveLanguagesScreen({super.key});

  @override
  State<LoveLanguagesScreen> createState() => _LoveLanguagesScreenState();
}

class _LoveLanguagesScreenState extends State<LoveLanguagesScreen> {
  final Map<int, LoveLanguage> _answers = {};
  bool _quiz = false;

  Future<void> _finish() async {
    await AppScope.read(context)
        .saveLoveLanguages(scoreLoveLanguages(_answers));
    if (mounted) setState(() => _quiz = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final mine = controller.loveRanking(mine: true);
    final partner = controller.loveRanking(mine: false);
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Языки любви')),
      body: ListView(
        padding: _pagePadding,
        children: [
          const ToolValueBanner(
            'Знаки внимания, которые она ценит больше всего.',
          ),
          ...(_quiz
              ? _quizView(context)
              : [
                  if (partner.isNotEmpty)
                    ToolSection(
                      title: 'Что ценит ${controller.partnerLabel}',
                      accent: c.accentWarm,
                      child: _ranking(context, partner, ideas: true),
                    ),
                  ToolSection(
                    title: 'Мой результат',
                    accent: c.accentCalm,
                    child: mine.isEmpty
                        ? _muted(
                            context,
                            'Тест из 10 пар утверждений, около двух минут.',
                          )
                        : _ranking(context, mine),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('love-start'),
                    onPressed: () => setState(() {
                      _answers.clear();
                      _quiz = true;
                    }),
                    icon: const Icon(Icons.quiz_rounded),
                    label: Text(mine.isEmpty ? 'Пройти тест' : 'Пройти заново'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ToolSection(
                    title: 'Что говорит наука',
                    child: _muted(
                      context,
                      'Обзор Impett, Park и Muise (2024) не нашёл подтверждения, что у '
                      'человека один «главный» язык или что совпадение языков делает пару '
                      'счастливее. Полезнее «сбалансированное питание»: проявлять все пять '
                      'способов, чуть чаще — любимые партнёром.',
                    ),
                  ),
                ]),
        ],
      ),
    );
  }

  Widget _ranking(
    BuildContext context,
    List<LoveLanguage> ranking, {
    bool ideas = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, l) in ranking.indexed) ...[
          Text(
            '${i + 1}. ${l.title}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          _muted(context, l.description),
          if (ideas && i < 2)
            for (final idea in loveLanguageIdeas[l] ?? const <String>[])
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.sm,
                  top: AppSpacing.xxs,
                ),
                child: Text('• $idea'),
              ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  List<Widget> _quizView(BuildContext context) {
    return [
      _muted(context, 'Что вам приятнее? Выберите вариант в каждой паре.'),
      const SizedBox(height: AppSpacing.sm),
      for (final (i, q) in loveLanguageQuiz.indexed)
        ToolSection(
          title: 'Вопрос ${i + 1}',
          child: RadioGroup<LoveLanguage>(
            groupValue: _answers[i],
            onChanged: (v) => setState(() => _answers[i] = v!),
            child: Column(
              children: [
                RadioListTile<LoveLanguage>(
                  key: ValueKey('love-q$i-a'),
                  contentPadding: EdgeInsets.zero,
                  value: q.a,
                  title: Text(q.aText),
                ),
                RadioListTile<LoveLanguage>(
                  key: ValueKey('love-q$i-b'),
                  contentPadding: EdgeInsets.zero,
                  value: q.b,
                  title: Text(q.bText),
                ),
              ],
            ),
          ),
        ),
      FilledButton(
        key: const ValueKey('love-finish'),
        onPressed: _answers.length == loveLanguageQuiz.length ? _finish : null,
        child: Text('Готово (${_answers.length}/${loveLanguageQuiz.length})'),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// NVC vocabulary
// ---------------------------------------------------------------------------

class NvcVocabularyScreen extends StatelessWidget {
  const NvcVocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final controller = AppScope.of(context);
    Widget own(String kind, String title) {
      final items = controller.customItems(kind);
      return ToolSection(
        title: title,
        accent: scheme.primary,
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final item in items)
              InputChip(
                label: Text(item.text),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('«${item.text}» скопировано')),
                  );
                },
                onDeleted: () => controller.deleteCustomItem(item),
                deleteButtonTooltipMessage: 'Удалить',
              ),
            ActionChip(
              key: ValueKey('vocab-add-$kind'),
              avatar: const Icon(Icons.add_rounded),
              label: const Text('Своё слово'),
              onPressed: () async {
                final r = await showAddItemDialog(
                  context,
                  title: title,
                  label: 'Слово',
                );
                if (r != null) await controller.addCustomItem(kind, r.text);
              },
            ),
          ],
        ),
      );
    }

    Widget groups(String title, List<VocabularyGroup> list, Color accent) =>
        ToolSection(
          title: title,
          accent: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final g in list) ...[
                Text(g.title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final w in g.words)
                      ActionChip(
                        label: Text(w),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: w));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('«$w» скопировано')),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        );
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Словарь ННО'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Чувства'),
              Tab(text: 'Потребности'),
              Tab(text: 'Практики'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: _pagePadding,
              children: [
                const ToolValueBanner(
                  'Точное слово для чувства — и вас понимают с первого раза.',
                ),
                groups(
                  'Когда потребности удовлетворены',
                  feelingsMet,
                  c.accentCalm,
                ),
                groups('Когда не удовлетворены', feelingsUnmet, c.accentWarm),
                own(CustomKinds.feeling, 'Мои чувства'),
                _muted(context, nvcVocabularyCredit),
              ],
            ),
            ListView(
              padding: _pagePadding,
              children: [
                groups('Потребности', needs, scheme.tertiary),
                own(CustomKinds.need, 'Мои потребности'),
                _muted(context, nvcVocabularyCredit),
              ],
            ),
            ListView(
              padding: _pagePadding,
              children: [
                for (final p in nvcPractices)
                  ToolSection(
                    title: p.title,
                    accent: scheme.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, s) in p.steps.indexed)
                          Text('${i + 1}. $s'),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fair Play
// ---------------------------------------------------------------------------

class FairPlayScreen extends StatelessWidget {
  const FairPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final states = controller.fairPlayStates;
    final me = controller.toolAuthor;
    final customCards = [
      for (final item in controller.customItems(
        CustomKinds.fairPlay,
        includePartner: true,
      ))
        FairPlayCard(item.id, FairPlaySuit.wild, item.text, item.extra),
    ];
    final customById = {
      for (final item in controller.customItems(
        CustomKinds.fairPlay,
        includePartner: true,
      ))
        item.id: item,
    };
    final allCards = [...fairPlayDeck, ...customCards];
    final balance = fairPlayBalance(states, allCards);
    final mineCount = balance[me] ?? 0;
    final free = balance[null] ?? 0;
    final partnerCount = allCards.length - mineCount - free;
    return Scaffold(
      appBar: AppBar(title: const Text('Честный быт')),
      body: ListView(
        padding: _pagePadding,
        children: [
          const ToolValueBanner(
            'У каждого дела один хозяин — меньше упрёков «опять я».',
          ),
          ToolSection(
            title:
                'Баланс: я $mineCount · ${controller.partnerLabel} $partnerCount · свободно $free',
            accent: Theme.of(context).colorScheme.primary,
            child: _muted(context, fairPlaySourceNote),
          ),
          ToolSection(
            title: 'Свои дела',
            accent: AppColors.of(context).accentWarm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final card in customCards)
                  Row(
                    children: [
                      Expanded(
                        child: _FairPlayTile(
                          card: card,
                          state: states[card.id] ?? const FairPlayState(),
                          me: me,
                          partnerLabel: controller.partnerLabel,
                        ),
                      ),
                      if (customById[card.id]!.authorId == me)
                        IconButton(
                          tooltip: 'Удалить',
                          onPressed: () =>
                              controller.deleteCustomItem(customById[card.id]!),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                    ],
                  ),
                OutlinedButton.icon(
                  key: const ValueKey('fairplay-add'),
                  onPressed: () async {
                    final r = await showAddItemDialog(
                      context,
                      title: 'Своё дело',
                      label: 'Название, например «Выгул собаки»',
                      extraLabel: 'Что входит',
                    );
                    if (r != null) {
                      await controller.addCustomItem(
                        CustomKinds.fairPlay,
                        r.text,
                        extra: r.extra,
                        shared: true,
                      );
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Добавить своё дело'),
                ),
              ],
            ),
          ),
          for (final suit in FairPlaySuit.values)
            ToolSection(
              title: suit.label,
              child: Column(
                children: [
                  for (final card in fairPlayDeck)
                    if (card.suit == suit)
                      _FairPlayTile(
                        card: card,
                        state: states[card.id] ?? const FairPlayState(),
                        me: me,
                        partnerLabel: controller.partnerLabel,
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FairPlayTile extends StatelessWidget {
  const _FairPlayTile({
    required this.card,
    required this.state,
    required this.me,
    required this.partnerLabel,
  });

  final FairPlayCard card;
  final FairPlayState state;
  final String me;
  final String partnerLabel;

  String _ownerText() {
    if (state.ownerId == null) return 'Свободна';
    return state.ownerId == me ? 'Моя' : partnerLabel;
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('fp-${card.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        state.isFullyOwned ? Icons.verified_rounded : Icons.style_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(card.title),
      subtitle: Text(_ownerText()),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _FairPlaySheet(card: card, initial: state, me: me),
      ),
    );
  }
}

class _FairPlaySheet extends StatefulWidget {
  const _FairPlaySheet({
    required this.card,
    required this.initial,
    required this.me,
  });

  final FairPlayCard card;
  final FairPlayState initial;
  final String me;

  @override
  State<_FairPlaySheet> createState() => _FairPlaySheetState();
}

class _FairPlaySheetState extends State<_FairPlaySheet> {
  late String? _owner = widget.initial.ownerId;
  late bool _c = widget.initial.conception;
  late bool _p = widget.initial.planning;
  late bool _e = widget.initial.execution;
  late final TextEditingController _standard = TextEditingController(
    text: widget.initial.standard,
  );

  @override
  void dispose() {
    _standard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.read(context);
    final partner = controller.partnerMemberId;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.card.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            _muted(context, widget.card.hint),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('Я'),
                  selected: _owner == widget.me,
                  onSelected: (_) => setState(() => _owner = widget.me),
                ),
                if (partner != null)
                  ChoiceChip(
                    label: Text(controller.partnerLabel),
                    selected: _owner == partner,
                    onSelected: (_) => setState(() => _owner = partner),
                  ),
                ChoiceChip(
                  label: const Text('Свободна'),
                  selected: _owner == null,
                  onSelected: (_) => setState(() => _owner = null),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Замечаю, что нужно'),
              value: _c,
              onChanged: (v) => setState(() => _c = v!),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Планирую'),
              value: _p,
              onChanged: (v) => setState(() => _p = v!),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Делаю'),
              value: _e,
              onChanged: (v) => setState(() => _e = v!),
            ),
            TextField(
              controller: _standard,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Минимальный стандарт',
                hintText: 'Что значит «сделано хорошо» для нас обоих',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () async {
                final nav = Navigator.of(context);
                await controller.saveFairPlay(
                  widget.card.id,
                  FairPlayState(
                    ownerId: _owner,
                    conception: _c,
                    planning: _p,
                    execution: _e,
                    standard: _standard.text.trim(),
                  ),
                );
                nav.pop();
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Own love-map fields (label + value), shared or private per item.
class _CustomLoveMapSection extends StatelessWidget {
  const _CustomLoveMapSection({required this.mine});

  final bool mine;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final all = controller.customItems(
      CustomKinds.loveMap,
      includePartner: true,
    );
    final items = [
      for (final i in all)
        if ((i.authorId == controller.toolAuthor) == mine) i,
    ];
    if (!mine && items.isEmpty) return const SizedBox.shrink();
    return ToolSection(
      title: mine ? 'Свои пункты' : 'Ещё о партнёре',
      accent: AppColors.of(context).accentWarm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final i in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(i.text),
              subtitle: i.extra.isEmpty ? null : Text(i.extra),
              leading: Icon(
                i.isShared
                    ? Icons.visibility_rounded
                    : Icons.lock_outline_rounded,
              ),
              trailing: mine
                  ? IconButton(
                      tooltip: 'Удалить',
                      onPressed: () => controller.deleteCustomItem(i),
                      icon: const Icon(Icons.delete_outline_rounded),
                    )
                  : null,
            ),
          if (mine)
            OutlinedButton.icon(
              key: const ValueKey('lovemap-add'),
              onPressed: () async {
                final r = await showAddItemDialog(
                  context,
                  title: 'Свой пункт',
                  label: 'Что, например «Любимый парфюм»',
                  extraLabel: 'Значение',
                  sharedDefault: true,
                );
                if (r != null) {
                  await controller.addCustomItem(
                    CustomKinds.loveMap,
                    r.text,
                    extra: r.extra,
                    shared: r.shared,
                  );
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Добавить свой пункт'),
            ),
        ],
      ),
    );
  }
}

IconData profileGroupIcon(ProfileGroup g) => switch (g) {
  ProfileGroup.delivery => Icons.local_shipping_rounded,
  ProfileGroup.food => Icons.restaurant_rounded,
  ProfileGroup.flowers => Icons.local_florist_rounded,
  ProfileGroup.books => Icons.menu_book_rounded,
  ProfileGroup.music => Icons.music_note_rounded,
  ProfileGroup.gifts => Icons.card_giftcard_rounded,
  ProfileGroup.soul => Icons.spa_rounded,
};

const Map<String, IconData> _fieldIcons = {
  'homeAddress': Icons.home_rounded,
  'homeDeliveryNotes': Icons.door_front_door_rounded,
  'workAddress': Icons.work_rounded,
  'workHours': Icons.schedule_rounded,
  'workDeliveryNotes': Icons.badge_rounded,
  'favoriteFood': Icons.ramen_dining_rounded,
  'cuisine': Icons.public_rounded,
  'sweets': Icons.cake_rounded,
  'drinks': Icons.local_cafe_rounded,
  'allergies': Icons.health_and_safety_rounded,
  'dislikedFood': Icons.no_food_rounded,
  'favoriteFlowers': Icons.local_florist_rounded,
  'dislikedFlowers': Icons.block_rounded,
  'authors': Icons.person_rounded,
  'genres': Icons.auto_stories_rounded,
  'bookWishlist': Icons.bookmark_add_rounded,
  'bands': Icons.headphones_rounded,
  'musicGenres': Icons.queue_music_rounded,
  'concerts': Icons.confirmation_number_rounded,
  'giftWishlist': Icons.redeem_rounded,
  'sizes': Icons.straighten_rounded,
  'colors': Icons.palette_rounded,
  'hobbies': Icons.sports_esports_rounded,
  'dreamTrip': Icons.flight_takeoff_rounded,
  'comfort': Icons.favorite_rounded,
};

const Set<String> _avoidFields = {
  'allergies',
  'dislikedFood',
  'dislikedFlowers',
};

/// Visual board of the partner's shared preferences: icon tiles per group,
/// "не дарить" items highlighted, and a filled-in progress summary.
class PartnerPreferenceBoard extends StatelessWidget {
  const PartnerPreferenceBoard({super.key, required this.partner});

  final Map<String, String> partner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = AppColors.of(context);
    final filled = profileFields.where((f) => partner[f.key] != null).length;
    final avoid = [
      for (final f in profileFields)
        if (_avoidFields.contains(f.key) && partner[f.key] != null) f,
    ];
    return Column(
      key: const ValueKey('partner-preference-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: c.surfaceTinted,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: profileFields.isEmpty
                            ? 0
                            : filled / profileFields.length,
                        strokeWidth: 6,
                        backgroundColor: c.surfaceBase,
                        color: c.accentWarm,
                      ),
                      Text(
                        '$filled',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: c.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Вы знаете $filled из ${profileFields.length} '
                    'предпочтений. Каждое — готовая идея для сюрприза.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: c.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (avoid.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Card(
            key: const ValueKey('partner-avoid'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.do_not_disturb_on_rounded, color: c.onSurface),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Точно не дарить',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: c.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final f in avoid)
                    Text(
                      '${f.label}: ${partner[f.key]}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: c.onSurface,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        for (final group in ProfileGroup.values)
          if (profileFields.any(
            (f) =>
                f.group == group &&
                partner[f.key] != null &&
                !_avoidFields.contains(f.key),
          )) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: c.surfaceTinted,
                  child: Icon(
                    profileGroupIcon(group),
                    size: 18,
                    color: c.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    group.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: c.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            LayoutBuilder(
              builder: (context, box) {
                final twoCols =
                    box.maxWidth >= 360 &&
                    MediaQuery.textScalerOf(context).scale(1) < 1.5;
                final w = twoCols
                    ? (box.maxWidth - AppSpacing.xs) / 2
                    : box.maxWidth;
                return Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final f in profileFields)
                      if (f.group == group &&
                          partner[f.key] != null &&
                          !_avoidFields.contains(f.key))
                        SizedBox(
                          width: w,
                          child: _PreferenceTile(
                            icon: _fieldIcons[f.key] ?? profileGroupIcon(group),
                            label: f.label,
                            value: partner[f.key]!,
                          ),
                        ),
                  ],
                );
              },
            ),
          ],
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = AppColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: c.surfaceTinted,
                borderRadius: AppRadii.cardBorder,
              ),
              child: Icon(icon, color: c.onSurface),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: c.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            SelectableText(
              value,
              style: theme.textTheme.bodyLarge?.copyWith(color: c.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
