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
import '../../core/tools/spoons.dart';
import '../../core/tools/tools_controller.dart';
import '../../shared/widgets/tool_tile.dart';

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

/// Hub with all couple tools.
class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    void go(String route) => Navigator.of(context).pushNamed(route);
    final tiles = [
      _HeroMethodsTile(onTap: () => go(AppRoutes.toolMethods)),
      ToolTile(
        key: const ValueKey('tool-profile'),
        icon: Icons.card_giftcard_rounded,
        title: 'Анкета любимой',
        subtitle: 'Адреса для доставки, цветы, еда, книги, музыка',
        accent: c.accentWarm,
        onTap: () => go(AppRoutes.toolProfile),
      ),
      ToolTile(
        key: const ValueKey('tool-love-languages'),
        icon: Icons.favorite_rounded,
        title: 'Языки любви',
        subtitle: 'Короткий тест и идеи на каждый день',
        accent: scheme.error,
        onTap: () => go(AppRoutes.toolLoveLanguages),
      ),
      ToolTile(
        key: const ValueKey('tool-spoons'),
        icon: Icons.restaurant_rounded,
        title: 'Ложки',
        subtitle: 'Сколько сил сегодня — без долгих объяснений',
        accent: c.accentCalm,
        onTap: () => go(AppRoutes.toolSpoons),
      ),
      ToolTile(
        key: const ValueKey('tool-nvc-vocab'),
        icon: Icons.translate_rounded,
        title: 'Словарь ННО',
        subtitle: 'Чувства, потребности и практики слушания',
        accent: scheme.tertiary,
        onTap: () => go(AppRoutes.toolNvcVocab),
      ),
      ToolTile(
        key: const ValueKey('tool-fair-play'),
        icon: Icons.balance_rounded,
        title: 'Fair Play',
        subtitle: 'Честно делим домашние дела по карточкам',
        accent: scheme.primary,
        onTap: () => go(AppRoutes.toolFairPlay),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Инструменты')),
      body: ListView.separated(
        padding: _pagePadding,
        itemCount: tiles.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) => Motion.entrance(context, i, tiles[i]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Partner profile
// ---------------------------------------------------------------------------

class PartnerProfileScreen extends StatefulWidget {
  const PartnerProfileScreen({super.key});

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
        content: Text('Анкета сохранена. Скрытые поля остаются на устройстве.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final partner = controller.partnerSharedProfile;
    return Scaffold(
      appBar: AppBar(title: const Text('Анкета любимой')),
      body: ListView(
        padding: _pagePadding,
        children: [
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(controller.partnerLabel)),
              const ButtonSegment(value: 1, label: Text('Моя анкета')),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_tab == 0)
            ..._partnerView(context, partner)
          else
            ..._form(context),
        ],
      ),
    );
  }

  List<Widget> _partnerView(BuildContext context, Map<String, String> partner) {
    final c = AppColors.of(context);
    final tips = [...personalDeliveryTips(partner), ...generalDeliveryTips];
    return [
      if (partner.isEmpty)
        ToolSection(
          title: 'Анкета партнёра пока пуста',
          child: _muted(
            context,
            'Попросите заполнить «Мою анкету» на её телефоне и синхронизироваться. '
            'Адреса по умолчанию скрыты — она сама решает, чем поделиться.',
          ),
        )
      else
        for (final group in ProfileGroup.values)
          if (profileFields.any(
            (f) => f.group == group && partner[f.key] != null,
          ))
            ToolSection(
              title: group.label,
              accent: c.accentWarm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final f in profileFields)
                    if (f.group == group && partner[f.key] != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _muted(context, f.label),
                            SelectableText(partner[f.key]!),
                          ],
                        ),
                      ),
                ],
              ),
            ),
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
      FilledButton.icon(
        key: const ValueKey('profile-save'),
        onPressed: _saving ? null : _save,
        icon: const Icon(Icons.save_rounded),
        label: const Text('Сохранить анкету'),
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
        children: _quiz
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
// Spoons
// ---------------------------------------------------------------------------

class SpoonsScreen extends StatefulWidget {
  const SpoonsScreen({super.key});

  @override
  State<SpoonsScreen> createState() => _SpoonsScreenState();
}

class _SpoonsScreenState extends State<SpoonsScreen> {
  int? _draft;
  bool _share = true;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final mine = controller.spoonsToday(mine: true);
    final partner = controller.spoonsToday(mine: false);
    final value = _draft ?? mine?.spoons ?? 6;
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ложки')),
      body: ListView(
        padding: _pagePadding,
        children: [
          if (partner != null)
            ToolSection(
              title:
                  '${controller.partnerLabel}: ${partner.spoons} из $maxSpoons',
              accent: partner.isLow
                  ? Theme.of(context).colorScheme.error
                  : c.accentCalm,
              child: partner.isLow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _muted(context, 'Сил мало. Что можно сделать:'),
                        for (final s in defaultLowSpoonProtocol) Text('• $s'),
                      ],
                    )
                  : _muted(context, 'Сегодня всё в порядке.'),
            ),
          ToolSection(
            title: 'Сколько у меня ложек сегодня',
            accent: c.accentWarm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                Slider(
                  key: const ValueKey('spoons-slider'),
                  value: value.toDouble(),
                  max: maxSpoons.toDouble(),
                  divisions: maxSpoons,
                  label: '$value',
                  semanticFormatterCallback: (v) => '${v.round()} ложек',
                  onChanged: (v) => setState(() => _draft = v.round()),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Показать партнёру'),
                  value: _share,
                  onChanged: (v) => setState(() => _share = v),
                ),
                FilledButton(
                  key: const ValueKey('spoons-save'),
                  onPressed: () => controller.saveSpoons(value, share: _share),
                  child: const Text('Сохранить'),
                ),
              ],
            ),
          ),
          ToolSection(
            title: 'Сколько «стоят» дела',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final a in spoonPriceActivities) Text('• $a')],
            ),
          ),
          _muted(context, spoonsSourceNote),
        ],
      ),
    );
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
                groups(
                  'Когда потребности удовлетворены',
                  feelingsMet,
                  c.accentCalm,
                ),
                groups('Когда не удовлетворены', feelingsUnmet, c.accentWarm),
                _muted(context, nvcVocabularyCredit),
              ],
            ),
            ListView(
              padding: _pagePadding,
              children: [
                groups('Потребности', needs, scheme.tertiary),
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
    final balance = fairPlayBalance(states);
    final mineCount = balance[me] ?? 0;
    final free = balance[null] ?? 0;
    final partnerCount = fairPlayDeck.length - mineCount - free;
    return Scaffold(
      appBar: AppBar(title: const Text('Fair Play')),
      body: ListView(
        padding: _pagePadding,
        children: [
          ToolSection(
            title:
                'Баланс: я $mineCount · ${controller.partnerLabel} $partnerCount · свободно $free',
            accent: Theme.of(context).colorScheme.primary,
            child: _muted(context, fairPlaySourceNote),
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

/// Distinct hero tile (von Restorff): the one gradient card in the hub.
class _HeroMethodsTile extends StatelessWidget {
  const _HeroMethodsTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Методики из книг. ЭФТ, Робинсон, Парадокс страсти, Грэй',
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('tool-methods'),
        decoration: BoxDecoration(
          borderRadius: AppRadii.cardBorder,
          boxShadow: AppShadows.md(scheme.shadow),
        ),
        child: Material(
          borderRadius: AppRadii.cardBorder,
          clipBehavior: Clip.antiAlias,
          color: scheme.primary,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary,
                    Color.lerp(scheme.primary, scheme.tertiary, 0.35)!,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    color: scheme.onPrimary,
                    size: 40,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Методики из книг',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'ЭФТ, Робинсон, «Парадокс страсти», Грэй — с пометкой, что доказано',
                          style: TextStyle(color: scheme.onPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
