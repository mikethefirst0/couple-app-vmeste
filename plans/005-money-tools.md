# Plan 005: Add a «Деньги вдвоём» section with tools against money conflicts

> **Executor instructions**: Follow step by step; run each verification. On a
> STOP condition, stop and report. Update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 9eb536a..HEAD -- lib/core/tools/couple_methods.dart lib/features/tools/tools_screens.dart test/wave3_tools/methods_test.dart`

## Status

- **Priority**: P2
- **Effort**: S
- **Risk**: LOW
- **Depends on**: plans/003-tests-for-new-features.md; edits the same hub code as 004 (do 004 first or merge carefully)
- **Category**: direction
- **Planned at**: commit `9eb536a`, 2026-12-25

## Why this matters

In 4,574 couples followed over time, financial disagreements were the strongest disagreement type predicting divorce for both wives and husbands, and objective financial well-being stopped mattering once disagreements were accounted for (Dew, Britt & Huston, 2012, Family Relations 61(4):615–628, https://doi.org/10.1111/j.1741-3729.2012.00715.x). So the target is *how couples talk about money*, not income. The app has nothing on money today (`rg -i "деньг|финанс" lib` finds only a budget label in date ideas).

## Current state

Same structures as plan 004 — inlined here because plans are independent:

- `lib/core/tools/couple_methods.dart` — `const List<CoupleTool> coupleTools = [...]`; tool shape:

```dart
  CoupleTool(
    id: 'mv-pause',
    title: 'Честная пауза',
    benefit: 'Остыть, не бросая партнёра в неизвестности.',
    action: 'Взять паузу',
    icon: Icons.pause_circle_rounded,
    evidence: Evidence.myth,
    source: graySource,
    steps: [ '...' ],
  ),
```

  `Evidence`: `strong | moderate | practice | myth`. Sources: `const xSource = MethodSource(title, note, url);`.
- `lib/features/tools/tools_screens.dart` — `ToolsHubScreen`: `final daily = coupleTools.where((t) => !t.adult).toList();`, `const conflictIds = {...};`, sections via `header('...')`, tiles via `toolTile(t, i)`; «Чтобы стать ближе» loop:

```dart
      for (final (i, t)
          in daily.where((t) => !conflictIds.contains(t.id)).indexed)
        toolTile(t, i + 1),
```

  (If plan 004 landed, the filter also has `&& !playIds.contains(t.id)` and a «Новое и игры» section exists before «Слова и быт».)
- Russian UI copy, short, «вы», practical; no financial advice about investments, loans or taxes.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `dart analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| Format | `dart format lib test` | exit 0 |

## Scope

**In scope**: `lib/core/tools/couple_methods.dart`, `lib/features/tools/tools_screens.dart`, `test/wave3_tools/methods_test.dart`.
**Out of scope**: any budget tracking, amounts storage, DB schema, sync — this plan adds guided conversation tools only (no money data is stored).

## Git workflow

Branch `advisor/005-money-tools`; commit `feat: money conversation tools`.

## Steps

### Step 1: Add the source

```dart
const dewSource = MethodSource(
  'Дью, Бритт и Хьюстон, 2012: деньги и развод',
  '4 574 пары: ссоры из-за денег сильнее других разногласий предсказывали '
      'развод, а уровень дохода — нет. Важен способ разговора о деньгах.',
  'https://doi.org/10.1111/j.1741-3729.2012.00715.x',
);
```

### Step 2: Add three tools (non-adult)

1. `id: 'money-date'`, title `'Денежное свидание'`, benefit `'Обсуждать деньги спокойно и заранее, а не в ссоре.'`, action `'Провести свидание'`, icon `Icons.savings_rounded`, evidence `Evidence.moderate`, source `dewSource`, steps:
   - `'Раз в месяц назначьте 30 минут на деньги — с чаем и чем-то вкусным.'`
   - `'Начните с хорошего: что получилось за месяц.'`
   - `'Обсудите крупные траты следующего месяца и одну общую цель.'`
   - `'Говорите «я хочу» и «мне важно», а не «ты опять потратил(а)».'`
   - `'Закончите конкретным решением и датой следующего свидания.'`
2. `id: 'money-personal'`, title `'Личные деньги без отчёта'`, benefit `'У каждого своя сумма на себя — меньше упрёков за мелочи.'`, action `'Договориться'`, icon `Icons.account_balance_wallet_rounded`, evidence `Evidence.practice`, source `dewSource`, steps:
   - `'Договоритесь о равной сумме в месяц, которую каждый тратит как хочет.'`
   - `'Эти траты не обсуждаются и не оцениваются.'`
   - `'Всё сверх неё — общие решения на денежном свидании.'`
   - `'Пересматривайте сумму раз в полгода.'`
3. `id: 'money-values'`, title `'Что для нас деньги'`, benefit `'Понять, почему партнёр тратит иначе, — и перестать спорить о мелочах.'`, action `'Начать разговор'`, icon `Icons.forum_rounded`, evidence `Evidence.practice`, source `dewSource`, steps:
   - `'Каждый отвечает: как в моей семье относились к деньгам?'`
   - `'Что для меня деньги: безопасность, свобода, забота, удовольствие?'`
   - `'Какая трата партнёра меня тревожит и почему — без обвинений.'`
   - `'Найдите одно общее «зачем» для накоплений.'`

### Step 3: Hub section

In `ToolsHubScreen`, next to `conflictIds`:

```dart
    const moneyIds = {'money-date', 'money-personal', 'money-values'};
```

Add `&& !moneyIds.contains(t.id)` to the «Чтобы стать ближе» filter. Insert **immediately before** `header('Слова и быт'),` (after «Новое и игры» if it exists):

```dart
      header('Деньги вдвоём'),
      for (final (i, t) in daily.where((t) => moneyIds.contains(t.id)).indexed)
        toolTile(t, i + 3),
```

**Verify**: `dart analyze` → `No issues found!`

### Step 4: Tests

In `test/wave3_tools/methods_test.dart`:

```dart
  test('money tools exist, are not adult and cite Dew 2012', () {
    for (final id in ['money-date', 'money-personal', 'money-values']) {
      final t = coupleToolById(id)!;
      expect(t.adult, isFalse);
      expect(t.source.url, 'https://doi.org/10.1111/j.1741-3729.2012.00715.x');
    }
  });
```

and a widget test: pump `const ToolsHubScreen()`, `scrollUntilVisible(find.byKey(const ValueKey('tool-money-date')), 200)` → `findsOneWidget`; tap, `pumpAndSettle`, `find.text('Денежное свидание')` → `findsWidgets`.

**Verify**: `flutter test` → all pass.

## Done criteria

- [ ] `dart analyze` → no issues; `flutter test` → all pass
- [ ] `rg -n "money-date" lib test` → matches in the 3 in-scope files
- [ ] `git status --porcelain` → only in-scope files + `plans/README.md`
- [ ] `plans/README.md` row 005 updated

## STOP conditions

- Excerpted structures (`coupleTools`, `conflictIds`, `header`) differ from the live code.
- Hub a11y test (textScale 2) fails with overflow after adding the section.
- Anyone asks to store real amounts/balances — that is a new feature with privacy implications (amounts must be private records); report instead.

## Maintenance notes

- Only `money-date` is labeled `moderate`: Dew 2012 shows money *conflict* predicts divorce; it does not test these specific exercises. Keep the others `practice`.
- Deferred: a private budget/goal tracker (would need `isPrivate: true` tool entries and export-privacy tests like `test/wave3_tools/tools_test.dart` "private profile fields never exported").
