# Plan 004: Add a «Новое и игры» section with evidence-based novelty and play tools

> **Executor instructions**: Follow step by step; run each verification. On a
> STOP condition, stop and report. Update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 9eb536a..HEAD -- lib/core/tools/couple_methods.dart lib/features/tools/tools_screens.dart test/wave3_tools/methods_test.dart`

## Status

- **Priority**: P2
- **Effort**: S
- **Risk**: LOW
- **Depends on**: plans/003-tests-for-new-features.md
- **Category**: direction
- **Planned at**: commit `9eb536a`, 2026-12-25

## Why this matters

Couples who did a 7-minute novel, mildly exciting task together rated their relationship higher afterwards than couples who did a mundane task; boredom mediated the effect (Aron et al., 2000, JPSP 78(2):273–284, https://pubmed.ncbi.nlm.nih.gov/10707334/). Couples playing board games or painting together all showed oxytocin rises (Melton et al., 2019, J. Marriage Fam., n = 20 couples, small sample — https://doi.org/10.1111/jomf.12556). The app has date ideas but nothing aimed at novelty or play.

## Current state

- `lib/core/tools/couple_methods.dart` — `const List<CoupleTool> coupleTools = [ ... ];` Each tool:

```dart
  CoupleTool(
    id: 'mv-pause',
    title: 'Честная пауза',
    benefit: 'Остыть, не бросая партнёра в неизвестности.',
    action: 'Взять паузу',
    icon: Icons.pause_circle_rounded,
    evidence: Evidence.myth,
    source: graySource,
    steps: [ '...', '...' ],
  ),
```

  `Evidence` values: `strong`, `moderate`, `practice`, `myth`. Sources are top-level `const xxxSource = MethodSource(title, note, url);` (see `eftSource`, `graySource`, `nagoskiSource`).
- `lib/features/tools/tools_screens.dart` — `ToolsHubScreen` build: `final daily = coupleTools.where((t) => !t.adult).toList();`, a `const conflictIds = {...}` set, then sections built with `header('...')` and `toolTile(t, i)`. The «Чтобы стать ближе» section currently renders **every** non-adult, non-conflict tool:

```dart
      for (final (i, t)
          in daily.where((t) => !conflictIds.contains(t.id)).indexed)
        toolTile(t, i + 1),
```

  Tool tiles get key `ValueKey('tool-${t.id}')`; tapping opens `CoupleToolScreen(toolId:)` (one-button guided steps). No new screen is needed.
- UI copy is Russian, short, second person plural («вы»), practical. Tool texts are retellings, not quotes.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `dart analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| Format | `dart format lib test` | exit 0 |

## Scope

**In scope**: `lib/core/tools/couple_methods.dart`, `lib/features/tools/tools_screens.dart`, `test/wave3_tools/methods_test.dart`.
**Out of scope**: date ideas screen/data (`lib/features/date_ideas/`), DB schema, sync code, the 18+ gate.

## Git workflow

Branch `advisor/004-novelty-play`; commit `feat: novelty and play tools`.

## Steps

### Step 1: Add sources

Next to the other `MethodSource` constants:

```dart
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
```

### Step 2: Add four tools (non-adult) to `coupleTools`

Append before the closing `];` (exact texts):

1. `id: 'play-novel-7'`, title `'7 минут нового'`, benefit `'Сбить рутину: новое занятие вдвоём освежает отношения.'`, action `'Выбрать задание'`, icon `Icons.rocket_launch_rounded`, evidence `Evidence.strong`, source `aronSource`, steps:
   - `'Выберите то, чего вы вдвоём ещё не делали: новый рецепт, танец по видео, другой маршрут прогулки.'`
   - `'Лучше всего — слегка волнующее и совместное, где нужно действовать вместе.'`
   - `'Поставьте таймер на 7 минут и делайте, не стремясь к идеалу.'`
   - `'После скажите друг другу, что было самым забавным.'`
   - `'Повторяйте раз в неделю с новым занятием.'`
2. `id: 'play-game-night'`, title `'Вечер игр'`, benefit `'Смех и азарт вдвоём сближают лучше, чем сериал рядом.'`, action `'Устроить вечер'`, icon `Icons.casino_rounded`, evidence `Evidence.moderate`, source `meltonSource`, steps:
   - `'Выберите игру, правила которой знаете оба: карты, шашки, домино, «Дженга», пазл.'`
   - `'Уберите телефоны на 45–60 минут.'`
   - `'Играйте на маленькое желание: массаж, завтрак, выбор фильма.'`
   - `'Хвалите удачные ходы партнёра вслух.'`
3. `id: 'play-art-date'`, title `'Творим вдвоём'`, benefit `'Совместное творчество — больше касаний и тепла, чем у обычного досуга.'`, action `'Начать'`, icon `Icons.palette_rounded`, evidence `Evidence.moderate`, source `meltonSource`, steps:
   - `'Возьмите бумагу и краски, пластилин или глину — или найдите мастер-класс для пар.'`
   - `'Сделайте одну работу на двоих: каждый добавляет по детали по очереди.'`
   - `'Не оценивайте результат — важен процесс.'`
   - `'Подпишите работу датой и сохраните фото.'`
4. `id: 'play-new-place'`, title `'Новое место'`, benefit `'Новые впечатления вдвоём — противоядие от скуки в паре.'`, action `'Выбрать место'`, icon `Icons.explore_rounded`, evidence `Evidence.strong`, source `aronSource`, steps:
   - `'Составьте вместе список из 5 мест в городе, где вы не были: кафе, музей, парк, район.'`
   - `'Раз в неделю или две идите в одно из них.'`
   - `'По дороге договоритесь заметить три необычные детали.'`
   - `'Вечером вспомните лучший момент дня.'`

### Step 3: New hub section

In `ToolsHubScreen` build, add next to `conflictIds`:

```dart
    const playIds = {
      'play-novel-7',
      'play-game-night',
      'play-art-date',
      'play-new-place',
    };
```

Change the «Чтобы стать ближе» loop filter to
`daily.where((t) => !conflictIds.contains(t.id) && !playIds.contains(t.id))`.
Insert **before** `header('Слова и быт'),`:

```dart
      header('Новое и игры'),
      for (final (i, t) in daily.where((t) => playIds.contains(t.id)).indexed)
        toolTile(t, i + 2),
```

(If plan 005 already landed and added `moneyIds`, also exclude those in the «Чтобы стать ближе» filter.)

**Verify**: `dart analyze` → `No issues found!`

### Step 4: Tests

In `test/wave3_tools/methods_test.dart`, add a test:

```dart
  test('novelty and play tools exist and are not adult', () {
    for (final id in ['play-novel-7', 'play-game-night', 'play-art-date', 'play-new-place']) {
      final t = coupleToolById(id);
      expect(t, isNotNull, reason: id);
      expect(t!.adult, isFalse);
    }
  });
```

and a widget test: pump `const ToolsHubScreen()` with `pumpScreen`, then
`await tester.scrollUntilVisible(find.byKey(const ValueKey('tool-play-novel-7')), 200);` → `findsOneWidget`; tap it, `pumpAndSettle`, expect `find.text('7 минут нового')` `findsWidgets`.
The existing hub a11y test (light/dark, textScale 2) in this file must keep passing.

**Verify**: `flutter test` → `All tests passed!`

## Done criteria

- [ ] `dart analyze` → no issues; `flutter test` → all pass
- [ ] `rg -n "play-novel-7" lib test` → matches in `couple_methods.dart`, `tools_screens.dart`, `methods_test.dart`
- [ ] `git status --porcelain` → only in-scope files + `plans/README.md`
- [ ] `plans/README.md` row 004 updated

## STOP conditions

- `coupleTools`, `ToolsHubScreen`'s `conflictIds`, or `header(...)` helper no longer exist as excerpted.
- The hub a11y test fails at textScale 2 after adding the section (overflow) — report; do not restyle `ToolTile`.
- Golden tests fail: run `flutter test test/goldens --update-goldens` **only** if the only failures are goldens, then delete `test/goldens/failures`.

## Maintenance notes

- Melton 2019 is a 20-couple study — keep `Evidence.moderate`, never `strong`.
- Future idea (deferred): a weekly «Неделя нового» reminder; needs the notification system, so it is out of scope here.
