# Project State

## Roadmap по волнам

- Волна 1 (MVP): онбординг + дисклеймер, сопряжение по QR, 1 канал синхронизации, дизайн-система и анимационный слой, главный экран, «Карта любви», «Батарейка дня», благодарности, важные даты, награды без давления.
- Волна 2: чек-ин, ННО, SOS-режим, переводчик.
- Волна 3: Fair Play, 18+, цикл, виджеты рабочего стола, Firebase, второй канал синхронизации при необходимости.

## Phases Progress (Волна 1)

- [x] 00-grillme
- [x] 01-core-and-ui-spike
- [x] 02-single-channel-sync
- [ ] 03-design-system-and-motion
- [ ] 04-mvp-core-features
- [ ] 05-a11y-offline-qa
- [ ] 06-audit-readonly
- [ ] 07-fix-and-mvp-release

## Key Files Map (путь -> назначение)

- `docs/DECISIONS.md` — подтверждённые решения по продукту, синхронизации и зафиксированный в фазе 01 стек анимаций и импорт Material для Flutter 3.50.3.
- `docs/STATE.md` — статус фаз, карта ключевых файлов и ссылки на принятые решения.
- `lib/main.dart` — Material 3 Expressive spike-экран с интерактивной пружинной анимацией дерева тепла.
- `lib/core/motion/motion.dart` — фасад пространственных и эффектных токенов Motor с поддержкой reduce motion.
- `lib/core/db/app_database.dart` — drift-БД с таблицами `GratitudeEntries`, `LoveMapAnswers`, `BatteryLogs`, `ImportantDates` и общими системными полями `id`, `authorId`, `updatedAtUtc`, `deletedAtUtc`, `visibility`, `schemaVersion`.
- `lib/core/db/sync_repository.dart` — локальные операции CRUD/soft-delete, маппинг drift-строк в `SyncRecord`, проекция очков Дерева тепла по уникальным `entityId`.
- `lib/core/sync/sync_models.dart` — `SyncRecord`, `SyncPackage`, `MergeResolver` (LWW по `updatedAtUtc`, tie-breaker по `authorId`/каноническому payload, tombstone при равенстве), `ImportReport`.
- `lib/core/sync/sync_crypto.dart` — AES-256-GCM конверт: 12-байтовый случайный nonce, 16-байтовый MAC, AAD с `pairId` и версией протокола.
- `lib/core/sync/sync_service.dart` — экспорт только `shared`-записей, импорт в одной SQLite-транзакции, идемпотентность, жёсткая ошибка `MissingSyncKeyException` без ключа, проверка `pairId`/`protocolVersion`, отклонение `private`-записей из чужого пакета.
- `lib/core/sync/sync_share_channel.dart` — единственный канал синхронизации MVP: зашифрованный файл `.couplepkg` через системный share-sheet `share_plus`.
- `lib/core/pairing/pairing_models.dart` — формат `coupleapp://pair?...` (QR и копируемый LDR-код), генерация/валидация 256-битного ключа.
- `lib/core/pairing/pairing_store.dart` — `SecurePairingStore` поверх `flutter_secure_storage` (ключ никогда не пишется в SQLite) и `InMemoryPairingStore` для тестов.
- `lib/core/pairing/pairing_service.dart` — создание приглашения, принятие кода, хранение и очистка секрета пары.
- `lib/features/pairing/pairing_qr_view.dart` — виджет QR-кода и копируемого LDR-кода.
- `lib/features/pairing/pairing_scanner_view.dart` — сканер QR-кода через `mobile_scanner` с освобождением контроллера.
- `build.yaml` — опция drift `store_date_time_values_as_text` для сохранения микросекунд UTC.
- `test/sync/offline_gap_3_weeks_test.dart` — тест «offline gap 3 weeks»: 21 день независимых правок и удалений на двух устройствах, сходимость, tombstones, приватность, идемпотентный повторный импорт.
- `test/sync/sync_crypto_and_security_test.dart` — round-trip AES-256-GCM, случайные nonce, подмена/wrong key, жёсткая ошибка при отсутствии ключа.
- `test/sync/merge_and_idempotency_test.dart` — правила детерминированного слияния, tie-breaker, tombstone, все 4 типа сущностей, отклонение private/чужого pairId/версии.
- `test/pairing/pairing_test.dart` — генерация и разбор QR/LDR-кода, принятие приглашения, невалидные коды, unpair.
- `test/sync/sync_test_helpers.dart` — две изолированные in-memory drift-БД для моделирования двух устройств.
- `test/widget_test.dart` — smoke/widget-проверка интерактивного spike-экрана.
- `test/accessibility/spike_accessibility_test.dart` — проверки контраста, tap targets, reduce motion и масштаба шрифта 200%.
- `pubspec.yaml` — зависимости, добавленные через `flutter pub add`: `motor`, `flutter_animate`, `material_ui`, `drift`, `drift_flutter`, `cryptography`, `flutter_secure_storage`, `share_plus`, `qr_flutter`, `mobile_scanner`, `uuid`, `path_provider`; dev: `drift_dev`, `build_runner`.
- `scripts/verify-task.sh` — штатная проверка форматирования, анализа, тестов и условий выбранной фазы, окончания строк LF; при запуске под WSL перезапускается через Git Bash, чтобы использовать Windows Flutter SDK без CRLF-ошибок его sh-обёрток.
- `.gitattributes` — правило `*.sh text eol=lf`, защищающее Bash-скрипты от CRLF при checkout на Windows.

## Decisions (пополняется после grillme и в ходе фаз)

- Семь решений предпроектного интервью зафиксированы в `docs/DECISIONS.md`.
- Для Фазы 01 выбран стек `motor` + `flutter_animate` поверх Material 3 Expressive.
- Spike использует Material библиотеку из установленного Flutter 3.50.3 по импорту `package:material_ui/material_ui.dart`.
- Фаза 02: БД на `drift` + `drift_flutter`; шифрование пакета `cryptography` (`AesGcm.with256bits()`, nonce 12 байт, MAC 16 байт); ключ хранится только в `flutter_secure_storage`; QR-код через `qr_flutter`, сканирование через `mobile_scanner`; единственный канал синхронизации — системный share-sheet `share_plus` с файлом `.couplepkg` (решение 2 из `docs/DECISIONS.md`).
- `custom_lint` удалён через `flutter pub remove` (не использовался и требовал analyzer ^8, несовместимый с `drift_dev` 2.36 / analyzer 14); `build_runner` обновлён через `flutter pub add --dev build_runner` до 2.17.2.
- `sqlite3` 3.9.3 (native assets через `drift_flutter`) работает в `flutter test` без ручной установки DLL; `flutter build apk --debug` успешно собирает проект с `mobile_scanner` и `flutter_secure_storage`.

## Проверки фазы 01

- [x] Прочитаны AGENTS.md, DECISIONS.md, BLUEPRINT.md и STATE.md.
- [x] Проверен локальный стабильный Flutter 3.50.3, Dart 3.14.3 и импорт Material по исходнику SDK и анализатору.
- [x] Через Context7 повторно проверены Motor и flutter_animate. Отдельные версии Motor 2.0.0 и Flutter 3.50.3 не индексированы, возвращена актуальная документация. Рекомендация импорта material_ui также найдена в документации Flutter и подтверждена исходником локального SDK.
- [x] Через `flutter pub add` установлены motor 2.0.0, flutter_animate 4.5.2 и прямая зависимость material_ui 1.14.0. Существующие остальные зависимости сохранены. Новые пакеты синхронизации и БД оставлены фазе 02.
- [x] Реализован демонстрационный экран. Кнопка переключает размер иллюстрации, данные и награды не начисляются и не сохраняются.
- [x] Токены Motion соответствуют числам BLUEPRINT, эффекты появления ограничены первыми шестью элементами с шагом 40 мс, reduce motion отключает анимации, MotionLifecycle выключает тикеры вне resumed.
- [x] `dart format lib test` — без изменений при заключительном запуске.
- [x] `dart analyze` — No issues found.
- [x] `flutter test` — 5 тестов пройдено, заключительный запуск без предупреждений. Проверены пружина и смена направления, параметры физики, фон/размонтирование, контраст, tap targets, шрифт 200% и reduce motion.
- [x] `flutter build apk --debug` — успешная повторная Android-сборка итогового исходного кода. Артефакт `build/app/outputs/flutter-apk/app-debug.apk`.
- [x] Прочитана `.autopilot/last_diag.txt` попытки 1. Устранена конкретная ошибка `set: pipefail\r: invalid option name` нормализацией `scripts/verify-task.sh` в LF. В `.gitattributes` закреплены LF для `*.sh`.
- [x] Штатный `scripts/verify-task.sh 01-core-and-ui-spike` успешно выполнен через `C:/Program Files/Git/bin/bash.exe`, включая повторный запуск после `flutter pub add motor flutter_animate material_ui`. Код завершения 0, форматирование без изменений, анализ без замечаний, 5 тестов пройдены.

- [x] Контрольный прогон попытки 1/3: `flutter --version` — Flutter 3.50.3 / Dart 3.14.3; импорт Material подтверждён (`material_ui`); `flutter pub add motor flutter_animate material_ui` — зависимости актуальны; `scripts/verify-task.sh 01-core-and-ui-spike` — OK; `flutter build apk --debug` — успешная сборка; `dart analyze` — без замечаний; `flutter test` — 5 тестов пройдено.
- [x] Попытка 2/3: прочитана `.autopilot/last_diag.txt`; конкретная ошибка `shared.sh: line 5: $'\r': command not found` воспроизведена под системным WSL `bash` и устранена автоматическим делегированием `scripts/verify-task.sh` в Git Bash. `flutter --version` — Flutter 3.50.3 / Dart 3.14.3; Context7 подтвердил API `motor`, `flutter_animate` и импорт `package:material_ui/material_ui.dart`; `flutter pub add motor flutter_animate material_ui` — зависимости актуальны; `bash scripts/verify-task.sh 01-core-and-ui-spike` — OK (WSL и Git Bash); `dart analyze` — без замечаний; `flutter test` — 5 тестов пройдено; `flutter build apk --debug` — успешная сборка.

Фаза выполнялась в корневом приложении `couple_app`. Вложенный шаблон `love_map_app` сохранён без изменений. Проверки на физических устройствах, FPS и golden-тесты в этой фазе не выполнялись.

## Проверки фазы 02

- [x] Прочитаны `AGENTS.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT.md`, `docs/STATE.md`, `prompts/phases.json`, `scripts/verify-task.sh`; `.autopilot/last_diag.txt` отсутствовал.
- [x] Через `flutter pub add` добавлены `drift`, `drift_flutter`, `cryptography`, `flutter_secure_storage`, `share_plus`, `qr_flutter`, `mobile_scanner`, `uuid`, `path_provider`; dev: `drift_dev`; обновлён `build_runner` через `flutter pub add --dev`.
- [x] Через Context7 проверены API `drift`/`drift_flutter` (tables, `driftDatabase`, `NativeDatabase.memory()`), `cryptography` (`AesGcm.with256bits()`, `SecretBox`), `flutter_secure_storage`, `share_plus` (`SharePlus.instance.share(ShareParams(files: ...))`), `mobile_scanner` и `qr_flutter`.
- [x] Сгенерирован `lib/core/db/app_database.g.dart` командой `dart run build_runner build`.
- [x] Реализованы drift-БД, репозиторий, AES-256-GCM конверт, детерминированное слияние с tombstones, идемпотентный импорт в транзакции, жёсткая ошибка при отсутствии ключа, фильтрация `private`-записей на экспорте и импорте, QR/LDR-сопряжение и единственный канал `share_plus`.
- [x] Добавлены тесты `offline gap 3 weeks` / `21 days` / `tombstone` / `private`, криптографии, отсутствия ключа, слияния и QR-сопряжения. Всего 31 тест, все проходят.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found.
- [x] `bash scripts/verify-task.sh 02-single-channel-sync` — OK: форматирование, анализатор, все 31 тест и фильтр по имени (5 тестов) пройдены.
- [x] `flutter build apk --debug` — успешная Android-сборка с новыми плагинами; артефакт `build/app/outputs/flutter-apk/app-debug.apk`.
- [x] В `android/app/src/main/AndroidManifest.xml` добавлено разрешение `CAMERA` для `mobile_scanner`; `minSdk` остаётся `flutter.minSdkVersion` (установленный Flutter задаёт значение >= 23, требуемого плагином).

Фаза 02 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся. Проверки на физических устройствах, FPS и golden-тесты в этой фазе не выполнялись.

## Blockers

- Активных блокеров фазы 02 нет. Замечание WSL/CRLF фазы 01 остаётся закрытым: `scripts/verify-task.sh` успешно выполняется через WSL `bash` и напрямую через Git Bash.
