# OPENCODE_WAVE2.md — Запуск Волны 2 в ветке `autopilot/wave2-features`

Предусловие: Шаги 1–8 из `OPENCODE_GUIDE_V2.md` выполнены, физический гейт Волны 1 на двух телефонах пройден. Спецификация фич: `docs/BLUEPRINT_WAVE2.md`.

## Шаг W2-1. Закрыть Волну 1 и создать ветку

1. Проверьте чистоту дерева и зафиксируйте гейт тегом:

```powershell
git switch autopilot/wave1-mvp
git status --porcelain
git tag -a wave1-gate-passed -m "Wave 1 passed physical 2-device gate"
```

Вывод `git status --porcelain` должен быть пустым.

2. Влейте Волну 1 в `main` и создайте ветку Волны 2 от неё:

```powershell
git switch main
git merge --no-ff autopilot/wave1-mvp -m "feat: wave 1 MVP"
git switch -c autopilot/wave2-features
```

Автопилот отказывается работать на `main`, `master` и detached HEAD, поэтому запуск возможен только после последней команды.

3. Положите в репозиторий три файла Волны 2 и закоммитьте:

```powershell
git add docs/BLUEPRINT_WAVE2.md prompts/phases-wave2.json scripts/verify-wave2.sh
git commit -m "chore(wave2): blueprint, phases, verify script"
```

## Шаг W2-2. Подключить спецификацию Волны 2

В `opencode.jsonc` добавьте путь в `instructions`:

```jsonc
"instructions": [
  "AGENTS.md",
  "docs/DECISIONS.md",
  "docs/BLUEPRINT.md",
  "docs/BLUEPRINT_WAVE2.md"
]
```

В `AGENTS.md` допишите правила Волны 2 в блок STRICT:

```markdown
- Приватные сущности (NvcDraft до отправки, DateSwipe, SosSession) не попадают в экспорт ни при каких условиях; на это есть тест.
- Контакты помощи и номера телефонов не придумываются: только значения, подтверждённые владельцем проекта, с полем verifiedAt.
- Контент «Мысли дня» только из первоисточников с source, url, license, checkedAt.
- Тесты Волны 1 не удаляются и не ослабляются.
- Новые зависимости только через flutter pub add.
```

Повторите пункты 1, 2, 8 чек-листа проверки конфига:

```powershell
opencode debug config
Test-Path docs/BLUEPRINT_WAVE2.md
```

## Шаг W2-3. Скрипт приёмки `scripts/verify-wave2.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail

TASK_ID="${1:-all}"
echo "=== [VERIFY W2] Task: ${TASK_ID} ==="

dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test

need_file() { test -s "$1" || { echo "[FAIL] Нет файла: $1"; exit 1; }; }

case "${TASK_ID}" in
  w2-01-data-model-migration)
    need_file docs/BLUEPRINT_WAVE2.md
    flutter test --name "migration|миграц|tombstone|private|приватн|idempot"
    ;;
  w2-02-daily-checkin)
    find lib -iname "*check_in*" -o -iname "*checkin*" | grep -q . || { echo "[FAIL] Нет экрана чек-ина"; exit 1; }
    flutter test test/accessibility/
    ;;
  w2-03-nvc-trainer)
    find lib -iname "*nvc*" | grep -q . || { echo "[FAIL] Нет тренажёра ННО"; exit 1; }
    flutter test --name "nvc|ННО|draft|черновик"
    ;;
  w2-04-sos-mode)
    find lib -iname "*sos*" | grep -q . || { echo "[FAIL] Нет SOS-экрана"; exit 1; }
    need_file assets/help/contacts.json
    grep -q "verifiedAt" assets/help/contacts.json || { echo "[FAIL] В contacts.json нет verifiedAt"; exit 1; }
    flutter test --name "sos|таймер|timer|contacts"
    flutter test test/goldens/
    ;;
  w2-05-thought-of-day)
    need_file assets/thoughts/thoughts.json
    grep -q "checkedAt" assets/thoughts/thoughts.json || { echo "[FAIL] Нет checkedAt в thoughts.json"; exit 1; }
    flutter test --name "thought|мысль"
    ;;
  w2-06-date-generator)
    need_file assets/dates/ideas.json
    flutter test --name "date|match|свидан|hmac"
    ;;
  w2-07-integration-a11y-qa)
    flutter test test/accessibility/
    flutter test test/goldens/
    flutter test --name "3 weeks|21 days|offline gap|3 недели"
    ;;
  w2-08-audit-readonly)
    need_file docs/AUDIT_WAVE2.md
    grep -Eq "W2-D-01" docs/AUDIT_WAVE2.md || { echo "[FAIL] Нет ID W2-D-01"; exit 1; }
    grep -Eq "P0|P1|P2" docs/AUDIT_WAVE2.md || { echo "[FAIL] Нет приоритетов"; exit 1; }
    ;;
  w2-09-fix-and-release)
    flutter test test/accessibility/
    flutter test test/goldens/
    flutter build apk --debug
    ;;
  all)
    ;;
  *)
    echo "[FAIL] Неизвестный TASK_ID: ${TASK_ID}"
    exit 1
    ;;
esac

echo "=== [VERIFY W2 OK] Task: ${TASK_ID} ==="
```

Права на выполнение не нужны: фазы вызывают его командой `bash`.

## Шаг W2-4. План фаз `prompts/phases-wave2.json`

Идентификаторы фаз начинаются с `w2-`, поэтому маркеры `.autopilot/*.done` и счётчики попыток Волны 1 не пересекаются с Волной 2.

```json
[
  {
    "id": "w2-01-data-model-migration",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-01-data-model-migration",
    "prompt": "Прочитай AGENTS.md, docs/DECISIONS.md, docs/BLUEPRINT.md, docs/BLUEPRINT_WAVE2.md и docs/STATE.md. Реализуй раздел 2 BLUEPRINT_WAVE2: новые таблицы drift CheckIn, NvcDraft, DateIdea, DateSwipe, DateMatch, SosSession с полями id, createdAtUtc, updatedAtUtc, deletedAtUtc, authorDeviceId, isPrivate; повысь schemaVersion и напиши миграцию с сохранением данных Волны 1. Расширь кодек синхронизации новыми сущностями, исключи из экспорта NvcDraft до sentAtUtc, DateSwipe и SosSession. Тесты: миграция со старой БД, идемпотентный повторный импорт, tombstone, утечка приватных данных, жёсткая ошибка без ключа. Пакеты только через flutter pub add. Обнови docs/STATE.md и docs/DECISIONS.md."
  },
  {
    "id": "w2-02-daily-checkin",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-02-daily-checkin",
    "prompt": "Реализуй раздел 3 docs/BLUEPRINT_WAVE2.md: CheckInScreen на токенах и Motion, одна запись на автора и день, переключатель 'Поделиться', карточка 'Вы сегодня' на Главной без числового сравнения партнёров, вклад в Дерево тепла один раз в сутки без штрафов за пропуск. Анимации по таблице раздела 3 с учётом MediaQuery.disableAnimationsOf. Widget-тесты, golden Light и Dark. Обнови docs/STATE.md."
  },
  {
    "id": "w2-03-nvc-trainer",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-03-nvc-trainer",
    "prompt": "Реализуй раздел 4 docs/BLUEPRINT_WAVE2.md: NvcTrainerScreen, 4 шага (наблюдение, чувство, потребность, просьба), приватный черновик до явной отправки, мягкая подсветка слов-оценок без блокировки, shared-axis переход между шагами с запасным кроссфейдом при reduce motion. Без очков, таймеров и давящих формулировок. Тесты: приватность черновика, отправка создаёт read-only копию у партнёра, A11y. Обнови docs/STATE.md."
  },
  {
    "id": "w2-04-sos-mode",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-04-sos-mode",
    "prompt": "Реализуй раздел 5 docs/BLUEPRINT_WAVE2.md: SosScreen с 20-минутным таймером на endsAtUtc (восстановление после фона), дыхание 4 с вдох и 6 с выдох на RingTimer, фон sosSurface с плавным переходом, не менее 12 фраз-ремонтов, сообщение партнёру одним касанием, NotTherapyScreen с чтением assets/help/contacts.json. Не придумывай телефоны: добавь только 112 и запись с TODO_OWNER_VERIFY, у каждой записи поле verifiedAt. SosSession не синхронизируется. Reduce motion: статичный круг и текстовый отсчёт. Тесты: таймер после фона, контакты, A11y, golden Light и Dark. Обнови docs/STATE.md."
  },
  {
    "id": "w2-05-thought-of-day",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#medium",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-05-thought-of-day",
    "prompt": "Реализуй раздел 7 docs/BLUEPRINT_WAVE2.md: карточка 'Мысль дня' на Главной из assets/thoughts/thoughts.json, детерминированный выбор по дате и seed пары без сети. Заполняй файл только записями, для которых можешь указать реальные source, url, license и checkedAt из первоисточника; если подтверждённых записей меньше 90, создай столько, сколько можешь подтвердить, и перечисли нехватку в docs/STATE.md как задачу владельцу. Тест на полноту полей и отсутствие дублей. Обнови docs/STATE.md."
  },
  {
    "id": "w2-06-date-generator",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-06-date-generator",
    "prompt": "Реализуй раздел 6 docs/BLUEPRINT_WAVE2.md: DateIdeasScreen на SwipeDeck, каталог assets/dates/ideas.json не менее 60 идей с фильтрами, приватные свайпы, матчинг через HMAC-SHA256 лайков (ключ пары, ideaId) с вычислением пересечения локально, действие 'Запланировать' создаёт важную дату Волны 1. Анимация совпадения: Spatial slow, свечение matchGlow, без конфетти. Тесты: отказы не раскрываются, пересечение корректно, идемпотентность при повторном обмене. Пакеты только через flutter pub add. Обнови docs/STATE.md."
  },
  {
    "id": "w2-07-integration-a11y-qa",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#medium",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-07-integration-a11y-qa",
    "prompt": "Интеграция раздела 8 docs/BLUEPRINT_WAVE2.md: быстрые действия на Главной, кнопка SOS в 1 касание, не более 5 пунктов нижней навигации, маршруты и deep links уведомлений. Расширь test/accessibility на все новые экраны (textContrastGuideline, labeledTapTargetGuideline, androidTapTargetGuideline, TextScaler.linear(2.0), disableAnimations). Прогони все тесты Волны 1 и тест 3-недельного офлайн-разрыва с новыми сущностями. Проверь освобождение контроллеров и остановку тикеров в фоне. Обнови docs/STATE.md."
  },
  {
    "id": "w2-08-audit-readonly",
    "agent": "auditor",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-08-audit-readonly",
    "prompt": "Проведи строго read-only аудит Волны 2 по docs/BLUEPRINT_WAVE2.md: утечки приватных данных (NvcDraft, DateSwipe, SosSession), корректность миграции и слияния, производительность и физика анимаций, A11y, утечки памяти, достоверность контента и контактов помощи. Запиши docs/AUDIT_WAVE2.md с ID W2-D-01..., приоритетами P0/P1/P2 и пометками [ПОДТВЕРЖДЕНО СБОРКОЙ] или [ПРОВЕРИТЬ ЛОКАЛЬНО]. Обнови docs/STATE.md."
  },
  {
    "id": "w2-09-fix-and-release",
    "agent": "build",
    "model": "apiship/gpt-6.3-astra#high",
    "timeout_sec": 3600,
    "verify_cmd": "bash scripts/verify-wave2.sh w2-09-fix-and-release",
    "prompt": "Исправь все P0 и P1 из docs/AUDIT_WAVE2.md без регрессий Волны 1. Добейся exit 0 от scripts/verify-wave2.sh w2-09-fix-and-release, включая debug APK. Запиши путь к APK и исправленные ID в docs/STATE.md."
  }
]
```

| Фаза | Агент | Модель | Результат |
|---|---|---|---|
| w2-01 | build | high | Схема БД, миграция, кодек синка, тесты утечек |
| w2-02 | build | high | Ежедневный чек-ин |
| w2-03 | build | high | Тренажёр ННО |
| w2-04 | build | high | SOS-режим и экран «Это не терапия» |
| w2-05 | build | medium | Мысль дня |
| w2-06 | build | high | Генератор свиданий и матчинг |
| w2-07 | build | medium | Интеграция, A11y, офлайн-разрыв |
| w2-08 | auditor | high | `docs/AUDIT_WAVE2.md`, только чтение |
| w2-09 | build | high | Исправление P0 и P1, debug APK |

## Шаг W2-5. Запуск

1. Сухой прогон без трат:

```powershell
pwsh -NoProfile -File scripts\opencode-autopilot.ps1 -PhasesFile prompts\phases-wave2.json -DryRun
```

2. Боевой запуск с лимитом вызовов за сессию (повторяйте после паузы лимитов, прогресс сохраняется маркерами):

```powershell
pwsh -NoProfile -File scripts\opencode-autopilot.ps1 -PhasesFile prompts\phases-wave2.json -MaxCallsPerRun 10
```

3. Контроль после каждой сессии:

```powershell
git log --oneline -n 15
opencode stats
Get-Content docs\STATE.md -Tail 40
```

4. После фазы w2-08 прочитайте `docs/AUDIT_WAVE2.md` сами: пункты с пометкой `[ПРОВЕРИТЬ ЛОКАЛЬНО]` проверяются на телефоне, а не агентом.

### Новая сессия при исчерпании контекста

- В `opencode.jsonc` автоматическая компакция отключена: `"compaction": { "auto": false, "background": false }`.
- `scripts/opencode-autopilot.ps1` распознаёт ошибку переполнения контекста (`ContextOverflowError`, `context_length_exceeded`, `maximum context length` и т.п.) и автоматически перезапускает `opencode run` в новой сессии без `--continue`/`--session`.
- Перед работой агент читает `docs/STATE.md`, а после каждого логического шага обновляет его; новая сессия продолжает по `docs/STATE.md` и текущему `git diff`, не переделывая готовое.
- Число рестартов контекста на одну попытку фазы задаётся `-MaxContextRestarts` (по умолчанию 5). Каждый рестарт учитывается в `-MaxCallsPerRun`.

## Шаг W2-6. Задачи владельца, которые агент выполнить не может

| Задача | Где |
|---|---|
| Подтвердить номера и часы работы линий помощи вашего региона | `assets/help/contacts.json`, заполнить `verifiedAt` |
| Подтвердить источники и лицензии записей | `assets/thoughts/thoughts.json` |
| Принять набор из 60+ идей свиданий и стоимости | `assets/dates/ideas.json` |
| Выбрать канал отправки сообщения «Мне нужна пауза» | `docs/DECISIONS.md` |

## Шаг W2-7. Физический гейт Волны 2

1. Установите APK из w2-09 на оба телефона поверх версии Волны 1; убедитесь, что данные Волны 1 сохранились после миграции.
2. Чек-ин на обоих телефонах, обмен пакетом: карточка «Вы сегодня» показывает двоих без числового сравнения.
3. Тренажёр ННО: черновик не виден партнёру до отправки; после отправки приходит read-only копия.
4. Свидания: лайки обоих дают совпадение, отказы не раскрываются; «Запланировать» создаёт важную дату.
5. SOS: запустите 20 минут, заблокируйте экран, вернитесь; таймер корректен, дыхание плавное, haptic мягкий.
6. Включите системное «Уменьшение анимации» и шрифт 200%: ни один новый экран не переполняется и не анимируется резко.
7. После прохождения: `git tag -a wave2-gate-passed -m "Wave 2 passed"`, затем слияние в `main` и ветка Волны 3.
