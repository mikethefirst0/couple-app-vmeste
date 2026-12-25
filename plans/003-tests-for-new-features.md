# Plan 003: Cover «Чего я хочу сегодня», the preference board and new 18+ tools with tests

> **Executor instructions**: Follow step by step; run each verification. On a
> STOP condition, stop and report. Update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 9eb536a..HEAD -- lib/features/home/today_wants_card.dart lib/core/tools/tools_controller.dart lib/features/tools/tools_screens.dart lib/core/tools/couple_methods.dart test/`

## Status

- **Priority**: P1
- **Effort**: S
- **Risk**: LOW (tests only)
- **Depends on**: none
- **Category**: tests
- **Planned at**: commit `9eb536a`, 2026-12-25

## Why this matters

Three features shipped on 2026-12-25 have zero tests (`rg "TodayWantsCard|PartnerPreferenceBoard|sex-gas-brake|today.wants" test` → no matches). The wants card syncs to the partner, and the board must keep "do not gift" items separate — regressions there are silent and visible to the partner. Plans 004–005 add more tools to the same lists; these tests must exist first.

## Current state

- `lib/core/tools/tools_controller.dart` — extension `ToolsController on AppController`:
  - `static const todayWantsToolId = 'today.wants';`
  - `Set<String> todayWants({required bool mine})` — reads latest record for today (`payload.day == todayKey`).
  - `Future<void> saveTodayWants(Set<String> items)` — saves id `wants-$toolAuthor-$todayKey`, payload `{'day': todayKey, 'items': [...sorted]}`, **shared** (not private).
  - `CustomKinds.want = 'want'`; `addCustomItem(kind, text, shared: true)`.
- `lib/features/home/today_wants_card.dart` — `TodayWantsCard`; chips `ValueKey('want-<text>')`, add chip `ValueKey('want-add')`, partner text `ValueKey('wants-partner')`; presets in `kTodayWantPresets` (12 strings, first is `'Обнимашки'`).
- `lib/features/tools/tools_screens.dart` — `PartnerPreferenceBoard(partner: Map<String,String>)`, root key `ValueKey('partner-preference-board')`; "do not gift" card `ValueKey('partner-avoid')` shown when any of `allergies`, `dislikedFood`, `dislikedFlowers` is set.
- `lib/core/tools/couple_methods.dart` — adult tool ids added: `sex-gas-brake`, `sex-responsive`, `sex-sensate`, `sex-her-first`, `sex-yes-no-maybe`.
- Test conventions — exemplar `test/wave3_tools/tools_test.dart`:

```dart
final h = await createHarness(pairingSecret: testPairingSecret());
await pumpScreen(tester, h, e.value, themeMode: mode, textScale: 2.0);
await tester.pumpAndSettle();
expect(tester.takeException(), isNull);
await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
```

- Two-device sync pattern — exemplar `test/wave2/daily_checkin_test.dart:218-270`: two harnesses with mirrored `testPairingSecret(memberId:, partnerMemberId:, seed: 21)`, then `final pkg = await partner.controller.exportEncryptedPackage(); await me.controller.importEncryptedPackageBytes(pkg);`.
- Widget-test async saves need real async: wrap in `await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));` after a tap that writes to the DB, then `await tester.pumpAndSettle();`.
- Import `package:material_ui/material_ui.dart` (not `material.dart`) — repo convention.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Single file | `flutter test test/wave3_tools/new_features_test.dart` | `All tests passed!` |
| All tests | `flutter test` | `All tests passed!` (233 before + new) |
| Analyze | `dart analyze` | `No issues found!` |
| Format | `dart format test` | exit 0 |

## Scope

**In scope**: `test/wave3_tools/new_features_test.dart` (create); extend the existing assertion in `test/wave3_tools/methods_test.dart` (the `containsAll(['rob-spoon-tune', 'rob-electric'])` line).
**Out of scope**: any file under `lib/` — if a test reveals a bug, STOP and report; do not fix production code in this plan.

## Git workflow

Branch `advisor/003-tests-new-features`; commit `test: wants, preference board, 18+ tools`.

## Steps

### Step 1: Controller tests (pure `test`, no widgets)

In `new_features_test.dart`, group `'today wants'`:
1. `saveTodayWants({'Обнимашки','Прогулка вдвоём'})` → `todayWants(mine: true)` equals that set; `todayWants(mine: false)` is empty.
2. After `h.clock.current = h.clock.current.add(const Duration(days: 1));` → `todayWants(mine: true)` is empty (new day).
3. Two-harness sync (pattern above): partner saves `{'Тишина и покой'}`, export → import into `me` → `me.controller.todayWants(mine: false)` == `{'Тишина и покой'}`.
4. Exported records contain the wants (shared): `(await h.dependencies.repository.exportableRecords()).any((r) => r.id.startsWith('wants-'))` is `true`.

**Verify**: `flutter test test/wave3_tools/new_features_test.dart` → all pass.

### Step 2: TodayWantsCard widget tests

Group `'TodayWantsCard'`:
1. Pump `const SingleChildScrollView(child: TodayWantsCard())` via `pumpScreen`. Tap `find.byKey(const ValueKey('want-Обнимашки'))`, run async delay, pumpAndSettle → `h.controller.todayWants(mine: true)` contains `'Обнимашки'`.
2. Tap it again → set no longer contains it.
3. For each of light/dark at `textScale: 2.0`: no exception, contrast and tap-target guidelines pass (copy the exemplar block).

### Step 3: PartnerPreferenceBoard widget tests

Pump `SingleChildScrollView(child: PartnerPreferenceBoard(partner: {'favoriteFlowers': 'пионы', 'allergies': 'орехи', 'drinks': 'раф'}))`:
1. `find.text('пионы')` and `find.text('раф')` → `findsOneWidget`.
2. `find.byKey(const ValueKey('partner-avoid'))` → `findsOneWidget`; `find.textContaining('орехи')` → `findsOneWidget` (only inside the avoid card, not as a tile).
3. With `partner: {'drinks': 'чай'}` → `partner-avoid` `findsNothing`.
4. light/dark × textScale 2.0 → no exception, guidelines pass.

### Step 4: 18+ list assertion

In `test/wave3_tools/methods_test.dart` change
`expect(adult, containsAll(['rob-spoon-tune', 'rob-electric']));` to also include the five `sex-*` ids. Do not remove existing ids.

**Verify**: `flutter test` → all pass; `dart analyze` → no issues.

## Test plan

Summarised in steps: ≥4 controller tests, ≥4 card tests, ≥4 board tests, 1 strengthened assertion.

## Done criteria

- [ ] `flutter test` → `All tests passed!` with ≥12 more tests than before (`233`)
- [ ] `dart analyze` → `No issues found!`
- [ ] `git status --porcelain` lists only files under `test/` and `plans/README.md`
- [ ] `plans/README.md` row 003 updated

## STOP conditions

- Any new test fails because of production behavior (e.g. wants marked private, avoid items shown as tiles) — report the failing assertion; do not edit `lib/`.
- `exportableRecords`, `exportEncryptedPackage` or `importEncryptedPackageBytes` no longer exist.

## Maintenance notes

- If presets in `kTodayWantPresets` are renamed, update the `want-<text>` keys used here.
- Plans 004/005 should extend Step 4's id list with their new tool ids.
