# Project State

## Roadmap по волнам

- Волна 1 (MVP): онбординг + дисклеймер, сопряжение по QR, 1 канал синхронизации, дизайн-система и анимационный слой, главный экран, «Карта любви», «Батарейка дня», благодарности, важные даты, награды без давления.
- Волна 2: чек-ин, ННО, SOS-режим, переводчик.
- Волна 3: Fair Play, 18+, цикл, виджеты рабочего стола, Firebase, второй канал синхронизации при необходимости.

## Phases Progress (Волна 1)

- [x] 00-grillme
- [x] 01-core-and-ui-spike
- [x] 02-single-channel-sync
- [x] 03-design-system-and-motion
- [x] 04-mvp-core-features
- [x] 05-a11y-offline-qa
- [x] 06-audit-readonly
- [x] 07-fix-and-mvp-release

## Phases Progress (Волна 2)

- [x] w2-01-data-model-migration
- [x] w2-02-daily-checkin
- [x] w2-03-nvc-trainer
- [x] w2-04-sos-mode
- [x] w2-05-thought-of-day
- [x] w2-06-date-generator
- [x] w2-07-integration-a11y-qa
- [x] w2-08-audit-readonly
- [x] w2-09-fix-and-release

## Key Files Map (путь -> назначение)

- `docs/DECISIONS.md` — подтверждённые решения по продукту, синхронизации и зафиксированный в фазе 01 стек анимаций и импорт Material для Flutter 3.50.3.
- `docs/STATE.md` — статус фаз, карта ключевых файлов и ссылки на принятые решения.
- `docs/AUDIT_WAVE2.md` — read-only аудит Волны 2 (W2-D-01…W2-D-09).
- `docs/AUDIT.md` — read-only аудит фазы 06: 9 находок (D-01…D-09; P0 — 0, P1 — 4, P2 — 5), подтверждённые сильные стороны и список ручных проверок перед физическим гейтом.
- `lib/main.dart` — точка входа `MyApp`: по умолчанию запускает локальное приложение `CoupleApp`; параметр `home` сохранён для spike-экрана и его тестов.
- `lib/core/motion/motion.dart` — фасад пространственных и эффектных токенов Motor (`spatialFast/Default/Slow`, `effectsFast/Default`, `cardEffectDuration` 240 мс, `saveGlowDuration` 600 мс, `effectsEmphasizedDecelerate`, `sharedAxisOffset` 24 dp, `sendAwayDuration` 300 мс, `fastFade` 120 мс), `MotionSpringController` для прерываемых жестов с передачей velocity, `MotionSharedAxisSwitcher` (shared-axis и reduce-motion кроссфейд), `MotionHaptics`, `MotionLifecycle`, `effectiveDuration` и поддержка `MediaQuery.disableAnimationsOf(context)`.
- `lib/core/db/app_database.dart` — drift-БД: таблицы Волны 1 (`GratitudeEntries`, `LoveMapAnswers`, `BatteryLogs`, `ImportantDates`) с общими полями `id`, `authorId`, `updatedAtUtc`, `deletedAtUtc`, `visibility`, `schemaVersion`; таблицы Волны 2 (`CheckIns`, `NvcDrafts`, `DateIdeas`, `DateSwipes`, `DateMatches`, `SosSessions`) с `createdAtUtc`, `updatedAtUtc`, `deletedAtUtc`, `authorDeviceId`, `isPrivate`; `schemaVersion = 2` и миграция `onUpgrade` с сохранением данных Волны 1.
- `lib/core/db/sync_repository.dart` — локальные операции CRUD/soft-delete, маппинг drift-строк в `SyncRecord` (включая 6 сущностей Волны 2), проекция очков Дерева тепла по уникальным `entityId`, доменная валидация payload, upsert чек-ина «один на автора и день», `exportableRecords()` на уровне запросов исключает `DateSwipes`/`SosSessions`, неотправленные `NvcDrafts`, нерасшаренные `CheckIns` и встроенные `DateIdeas`.
- `lib/core/sync/sync_models.dart` — `SyncRecord`, `SyncPackage`, `MergeResolver` (LWW по `updatedAtUtc`, tie-breaker по `authorId`/каноническому payload, tombstone при равенстве), `ImportReport`, типы сущностей Волны 2 и правило `SyncEntityTypes.isExportableRecord`.
- `lib/core/sync/sync_crypto.dart` — AES-256-GCM конверт: 12-байтовый случайный nonce, 16-байтовый MAC, AAD с `pairId` и версией протокола.
- `lib/core/sync/sync_service.dart` — экспорт только `exportableRecords()` (private, локальные и неотправленные не покидают устройство), импорт в одной SQLite-транзакции, идемпотентность, жёсткая ошибка `MissingSyncKeyException` без ключа, проверка `pairId`/`protocolVersion`, отклонение `private`/неэкспортируемых записей из чужого пакета, обновление партнёра до транзакции и оборачивание ошибок payload в `InvalidSyncPackageException`.
- `lib/core/sync/sync_share_channel.dart` — единственный канал синхронизации MVP: зашифрованный файл `.couplepkg` через системный share-sheet `share_plus`.
- `lib/core/pairing/pairing_models.dart` — формат `coupleapp://pair?...` (QR и копируемый LDR-код), генерация/валидация 256-битного ключа.
- `lib/core/pairing/pairing_store.dart` — `SecurePairingStore` поверх `flutter_secure_storage` (ключ никогда не пишется в SQLite), строгая валидация повреждённой identity без `TypeError`/`FormatException`, и `InMemoryPairingStore` для тестов.
- `lib/core/pairing/pairing_service.dart` — создание приглашения, принятие кода, хранение и очистка секрета пары.
- `lib/features/pairing/pairing_qr_view.dart` — виджет QR-кода и копируемого LDR-кода.
- `lib/features/pairing/pairing_scanner_view.dart` — сканер QR-кода через `mobile_scanner` с освобождением контроллера.
- `lib/core/theme/app_tokens.dart` — семантические токены `AppColors` (Light/Dark), включая токены Волны 2 `sosAccent`, `checkinWarm`, `matchGlow`, градиенты, автоматический контрастный scrim `contrastScrimFor`, спейсинг/радиусы.
- `lib/core/theme/app_theme.dart` — темы Material 3 Expressive Light/Dark, `ThemeExtension<AppColors>` и contrast-safe `InputDecorationThemeData` для всех состояний полей ввода.
- `lib/shared/widgets/gradient_card.dart` — `GradientCard`: скругление 24, автоконтрастный scrim, пружинное сжатие 0.97, Hero и семантика.
- `lib/shared/widgets/swipe_deck.dart` — `SwipeDeck`: три слоя карточек, наклон ±12°, передача velocity в пружину, 3D-переворот ответа/партнёра, reduce-motion cross-fade.
- `lib/shared/widgets/battery_gauge.dart` — `BatteryGauge`: плавная заливка CustomPainter в `RepaintBoundary`, интерполяция терракота→мёд→шалфей, тап/перетаскивание, `onChangeEnd`, хаптика на порогах.
- `lib/shared/widgets/ring_timer.dart` — `RingTimer`: дуга таймера в `RepaintBoundary`, пресеты 6с/20с/20м, пульсирующий ореол с отключением по reduce motion.
- `lib/shared/widgets/growth_tree.dart` — `GrowthTreeView`: 5 стадий Дерева тепла, плавные переходы, ограниченное конфетти, семантика.
- `lib/shared/widgets/empty_state.dart` — `EmptyState`: тёплая иллюстрация, поддержка и одна целевая кнопка.
- `lib/app/app_controller.dart` — единый `ChangeNotifier`-контроллер: онбординг, благодарности/отклики/удаление, ответы Карты любви, батарейка дня, важные даты, напоминания, сопряжение, экспорт/импорт, личный бэкап, настройки, ежедневный чек-ин (`ownCheckInToday`, `partnerCheckInToday`, `saveCheckIn`) и ННО (`saveNvcDraft`, `sendNvcDraft`, `activeNvcDraft`, `sentNvcDrafts`, `partnerNvcDrafts`); ошибки чтения pairing изолируются в `pairingError` без блокировки локальных данных.
- `lib/app/app_dependencies.dart`, `app_scope.dart`, `app_routes.dart`, `view_models.dart` — сборка зависимостей и in-memory тестового контура, `InheritedNotifier`-скоуп, именованные маршруты, разбор `SyncRecord` в UI-модели.
- `lib/app/couple_app.dart` — корневой `CoupleApp`: выбор онбординга/оболочки, `MotionLifecycle` и `MediaQuery.disableAnimations`, нижняя навигация из 4 вкладок (`Сегодня`, `Карта`, `Даты`, `Пара`) с `PopScope`-возвратом на «Сегодня» по системной кнопке «Назад»; маршруты чек-ина `/check-in` и ННО `/nvc`.
- `lib/core/profile/profile_models.dart`, `profile_store.dart` — профиль (`RelationshipStage`, валидация имени 2–40, флаг дисклеймера) и secure/in-memory хранилище.
- `lib/core/preferences/app_preferences.dart` — настройки темы, анимаций и вибрации в защищённом хранилище.
- `lib/core/dates/date_math.dart` — локальные календарные операции, хранение даты в UTC-полдень, ежегодный перенос, счётчик дней.
- `lib/core/reminders/local_reminder_scheduler.dart` — планировщик локальных напоминаний с учётом часового пояса (напоминание в 09:00 за N дней до даты, due/upcoming).
- `lib/core/rewards/growth_stage.dart` — пороги 0/4/10/18/30 некарающих стадий роста и следующая цель.
- `lib/core/sync/personal_backup.dart` — личный бэкап с приватными записями: PBKDF2-HMAC-SHA256 (120 000 итераций, 16-байтовая соль) + AES-256-GCM, отдельный пароль пользователя, проверка метаданных (`protocolVersion`, `pairId=personal-backup`, `senderMemberId=local`) до транзакции.
- `lib/features/onboarding/onboarding_screen.dart` — 3 шага онбординга: имя, этап отношений, обязательные дисклеймер/приватность и согласие.
- `lib/features/home/ambient_header.dart` — живая амбиентная шапка (`CustomPainter` в `RepaintBoundary`, три размытых пятна, время суток + батарейка, статичный кадр и остановка тикера при reduce motion/фоне).
- `lib/features/home/home_screen.dart` — «Сегодня»: шапка, баннер непарности, карточка «Вы сегодня» с мягкими индикаторами чек-ина без чисел и сравнений, Дерево тепла, батарейки свои/партнёра, быстрая благодарность с «Только для меня», лента-превью/`EmptyState`, ближайшая дата, напоминания.
- `lib/features/check_in/check_in_screen.dart` — `CheckInScreen`: настроение и энергия 1..5, заметка до 280 символов, переключатель «Поделиться с партнёром», одна запись на автора и день; пружинный Spatial-ползунок и масштаб 1.0→1.12, Effects-смена фона 240 мс, ореол сохранения 600 мс с haptic, reduce motion без тикеров.
- `lib/core/nvc/nvc_soft_check.dart` — мягкая проверка слов-оценок ННО («всегда», «никогда», «ты опять» и др.): только предложение переформулировать, без блокировки сохранения/отправки.
- `lib/features/nvc/nvc_trainer_screen.dart` — `NvcTrainerScreen` (маршрут `/nvc`): 4 шага (наблюдение, чувство, потребность, просьба), один шаг на экран, дуга прогресса из 4 сегментов в `RepaintBoundary`, примеры-подсказки, приватный черновик до явной отправки, read-only карточки отправленных и полученных сообщений, `MotionSharedAxisSwitcher` (shared-axis 24 dp + fade, Spatial default) и Effects-уход карточки при отправке 300 мс; reduce motion — кроссфейд 120 мс/мгновенно, без очков и таймеров.
- `lib/features/gratitude/gratitude_journal_screen.dart` — дневник благодарностей с фильтрами Все/Мои/Партнёра, откликами и удалением.
- `lib/features/love_maps/love_map_questions.dart`, `love_maps_screen.dart` — банк вопросов и экран «Карта любви» на `SwipeDeck` с bottom sheet ответа, скрытым ответом партнёра до своего и 3D-сравнением.
- `lib/features/dates/important_dates_screen.dart` — важные даты: список, обратный отсчёт, добавление/редактирование/удаление, выбор напоминания, блок due/upcoming.
- `lib/features/pair_sync/pair_sync_screen.dart` — «Пара и синк»: согласие и QR/LDR-приглашение, ввод/сканер кода, отвязка, экспорт/шаринг и импорт зашифрованного пакета с отчётом и понятными ошибками, личный бэкап, настройки.
- `lib/shared/utils/formatters.dart` — форматирование дат, обратного отсчёта, смещения напоминаний.
- `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `android/app/src/main/kotlin/com/coupleapp/vmeste/MainActivity.kt` — пользовательское имя «Вместе», `applicationId`/`namespace` `com.coupleapp.vmeste`, отключён Android backup (`allowBackup=false`, `fullBackupContent=false`), release-подпись требует отдельного keystore перед публикацией.
- `test/phase04/app_controller_test.dart`, `date_and_reminder_test.dart`, `widget_flow_test.dart` — unit/widget-покрытие Волны 1: онбординг, благодарности, батарейка, Карта любви, даты, напоминания, стадии роста, сопряжение, жёсткие ошибки синка, личный бэкап, настройки и UI-потоки.
- `test/phase07/audit_fixes_test.dart` — регрессии фазы 07: повреждённые pairing identity/профиль не блокируют запуск, отклонение невалидных payload с атомарным импортом, проверка метаданных личного бэкапа, контраст семантических токенов обеих тем.
- `test/accessibility/phase07_a11y_test.dart` — контраст/tap targets состояний напоминания и успешного бэкапа в Light и Dark темах (включая сфокусированные поля ввода).
- `test/phase07/navigation_test.dart` — возврат системной кнопкой «Назад» с вторичной вкладки на «Сегодня».
- `test/accessibility/phase04_a11y_test.dart` — контраст/tap targets всех экранов Волны 1, 200% шрифт без overflow, reduce motion и отсутствие оставшихся тикеров.
- `test/accessibility/phase05_a11y_lifecycle_test.dart` — disableAnimations на всех 6 экранах Волны 1, остановка амбиентного тикера в фоне/возобновление, освобождение `AnimationController` и `MotionSpringController` при размонтировании.
- `test/goldens/widgets_golden_test.dart`, `home_golden_test.dart` — golden-тесты общих виджетов и главного экрана в Light/Dark.
- `test/helpers/app_test_helpers.dart` — in-memory drift-стенд, фиксируемые часы, seed профиля/настроек/секрета пары и обёртки `pumpScreen`/`pumpCoupleApp`.
- `build.yaml` — опция drift `store_date_time_values_as_text` для сохранения микросекунд UTC.
- `test/sync/offline_gap_3_weeks_test.dart` — тест «offline gap 3 weeks»: 21 день независимых правок и удалений на двух устройствах, сходимость, tombstones, приватность, идемпотентный повторный импорт.
- `test/sync/sync_crypto_and_security_test.dart` — round-trip AES-256-GCM, случайные nonce, подмена/wrong key, жёсткая ошибка при отсутствии ключа.
- `test/sync/merge_and_idempotency_test.dart` — правила детерминированного слияния, tie-breaker, tombstone, все 4 типа сущностей, отклонение private/чужого pairId/версии.
- `test/pairing/pairing_test.dart` — генерация и разбор QR/LDR-кода, принятие приглашения, невалидные коды, unpair.
- `test/sync/sync_test_helpers.dart` — две изолированные in-memory drift-БД для моделирования двух устройств.
- `test/wave2/data_model_migration_test.dart` — тесты Волны 2: миграция со `schemaVersion = 1` с сохранением данных Волны 1, идемпотентный повторный импорт, tombstones, запрет утечки private/локальных сущностей (`NvcDraft`, `DateSwipe`, `SosSession`, нерасшаренный `CheckIn`, встроенный `DateIdea`), один чек-ин на автора и день, жёсткая ошибка без ключа.
- `test/wave2/daily_checkin_test.dart` — unit/widget-тесты чек-ина: одна запись на автора и день, валидация 1..5 и 280 символов, приватность до шаринга и исключение из экспорта, вклад в Дерево тепла один раз в сутки без штрафов, мягкие индикаторы «Вы сегодня» без чисел, анимации и reduce motion, вход с Главной в 1 касание.
- `test/accessibility/wave2_checkin_a11y_test.dart` — контраст/tap targets `CheckInScreen` и Главной с чек-инами в Light/Dark, `TextScaler.linear(2.0)` без overflow, `disableAnimations` без активных тикеров; контраст токенов `checkinWarm`/`matchGlow` и параметры токенов `Motion`.
- `test/wave2/nvc_trainer_test.dart` — unit/widget-тесты ННО: приватность черновика до явной отправки и отсутствие в экспорте, одна редактируемая запись, валидация 4 шагов, мягкие подсказки без блокировки, отправка сохраняет копию у автора и создаёт read-only копию у партнёра после обмена пакетом, shared-axis/Effects-анимации и reduce motion без тикеров.
- `test/accessibility/wave2_nvc_a11y_test.dart` — контраст/tap targets `NvcTrainerScreen` в Light/Dark (с мягкой подсказкой и read-only карточками), масштаб шрифта 200% без overflow, reduce motion (кроссфейд 120 мс, отсутствие тикеров), контраст токенов на tinted/checkinWarm поверхностях.
- `test/goldens/checkin_golden_test.dart` — golden-тесты `CheckInScreen` Light/Dark (`light/check_in_screen.png`, `dark/check_in_screen.png`).
- `test/widget_test.dart` — smoke/widget-проверка интерактивного spike-экрана.
- `test/accessibility/spike_accessibility_test.dart` — проверки контраста, tap targets, reduce motion и масштаба шрифта 200%.
- `pubspec.yaml` — зависимости, добавленные через `flutter pub add`: `motor`, `flutter_animate`, `material_ui`, `drift`, `drift_flutter`, `cryptography`, `flutter_secure_storage`, `share_plus`, `qr_flutter`, `mobile_scanner`, `uuid`, `path_provider`; dev: `drift_dev`, `build_runner`.
- `scripts/verify-task.sh` — штатная проверка форматирования, анализа, тестов и условий выбранной фазы, окончания строк LF; при запуске под WSL перезапускается через Git Bash, чтобы использовать Windows Flutter SDK без CRLF-ошибок его sh-обёрток.
- `.gitattributes` — правило `*.sh text eol=lf`, защищающее Bash-скрипты от CRLF при checkout на Windows.
- `lib/core/sos/sos_models.dart` — SOS: длительность 20 мин, дыхание 4/6 с (`SosBreathState.at` по времени, синусоида радиуса), `SosSessionItem` (остаток по `endsAtUtc`), 14 фраз-ремонтов, `HelpContact` с фильтром `TODO_OWNER_VERIFY`.
- `lib/features/sos/sos_screen.dart` — `SosScreen`: фон `sosSurface` за 600 мс (Effects), круг дыхания в `RepaintBoundary`, восстановление после фона, haptic на смену фазы, сообщение партнёру через share_plus, фразы-ремонты (копировать/отправить), «Вернуться к разговору»; reduce motion — статичный круг и «вдох 4, выдох 6».
- `lib/features/sos/not_therapy_screen.dart` — дисклеймер и только подтверждённые контакты из `assets/help/contacts.json` (сейчас 112).
- `assets/help/contacts.json` — 112 + запись `TODO_OWNER_VERIFY`; у каждой записи `verifiedAt`.
- `lib/core/thoughts/thought_of_day.dart`, `lib/features/home/thought_of_day_card.dart` — «Мысль дня»: `i = (dayOfYear + seed) mod N`, seed = FNV-1a от ключа пары, без сети.
- `assets/thoughts/thoughts.json` — 75 стихов Синодального перевода (public domain), сверены 2026-12-25 с azbyka.ru по `data-verse`.
- `lib/core/dates/date_ideas.dart` — каталог, фильтры, `dateLikeHash` = HMAC-SHA256(ключ пары, ideaId), детерминированный `dateMatchId`, `mutualLikes`.
- `assets/dates/ideas.json` — 64 встроенные идеи (8 категорий, бюджет 0..3, очно/дистанционно).
- `lib/features/date_ideas/date_ideas_screen.dart` — `DateIdeasScreen` на `SwipeDeck` + кнопки «Нравится/Пропустить», фильтры, список совпадений, `MatchRevealCard` (половинки сходятся на `Motion.spatialSlow`, свечение `matchGlow`, без конфетти), «Запланировать» → важная дата.
- `lib/core/sync/sync_service.dart`, `sync_models.dart` — в пакете только `likeHashes` лайков; пересечение при импорте, `ImportReport.newMatches`.
- `lib/shared/widgets/swipe_deck.dart` — `SwipeDirection`, `onSwipedDirection`, `SwipeDeckController`.
- `lib/app/app_routes.dart` — маршруты `/sos`, `/sos/start`, `/sos/not-therapy`, `/date-ideas`; `routeForDeepLink` для `coupleapp://open/<route>`.
- `lib/features/home/home_screen.dart` — закреплённая кнопка SOS (шалфей, не красная), быстрые действия Чек-ин/ННО/Идея свидания, «Мысль дня»; напоминания скрыты во время SOS.
- `test/wave2/sos_mode_test.dart`, `thought_of_day_test.dart`, `date_generator_test.dart`, `integration_wave2_test.dart`; `test/accessibility/wave2_sos_a11y_test.dart`, `wave2_date_ideas_a11y_test.dart`; `test/goldens/sos_golden_test.dart`, `match_golden_test.dart`.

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

## Проверки фазы 04

- [x] Прочитаны `AGENTS.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT.md`, `docs/STATE.md`; скоуп ограничен функциями Волны 1 из BLUEPRINT.
- [x] Реализованы экраны Волны 1 на дизайн-токенах, фасаде `Motion` и 6 общих виджетах: онбординг с обязательными дисклеймером/приватностью и согласием, «Сегодня» с амбиентной шапкой, Деревом тепла, «Батарейкой дня», быстрой благодарностью и ближайшей датой, «Карта любви» на `SwipeDeck`, дневник благодарностей с фильтрами и откликами, важные даты с напоминаниями, «Пара и синк» с QR/LDR-сопряжением, экспортом/импортом `.couplepkg`, личным бэкапом и настройками.
- [x] Локальные напоминания реализованы без стороннего плагина уведомлений: чистый Dart-планировщик с учётом часового пояса (09:00 за N дней, ежегодный перенос) и блоком due/upcoming в интерфейсе. Личный бэкап шифруется отдельным паролем: PBKDF2-HMAC-SHA256 (120 000 итераций, 16-байтовая соль) + AES-256-GCM.
- [x] Очки Дерева тепла вычисляются проекцией по уникальным живым shared-сущностям: приватные записи не участвуют, редактирование и повторный импорт не накручивают баллы; стадии 0/4/10/18/30 без штрафов.
- [x] Добавлены unit/widget-тесты (`test/phase04/`), тесты доступности всех экранов Волны 1 (`test/accessibility/phase04_a11y_test.dart`) и golden-тесты главного экрана Light/Dark (`test/goldens/home_golden_test.dart`).
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found.
- [x] `flutter test` — 99 тестов пройдено.
- [x] `bash scripts/verify-task.sh 04-mvp-core-features` — OK: форматирование, анализатор, все 99 тестов и accessibility-прогон.

Фаза 04 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся. Проверки на физических устройствах и FPS относятся к фазе 05.

## Проверки фазы 05

- [x] Расширено покрытие `test/accessibility/` на все экраны Волны 1: `ensureSemantics`, `textContrastGuideline`, `labeledTapTargetGuideline`, `androidTapTargetGuideline`, `TextScaler.linear(2.0)` без overflow и `disableAnimations` (включая статичный рендер и отсутствие оставшихся тикеров после размонтирования).
- [x] Добавлены тесты жизненного цикла тикеров: амбиентная шапка «Сегодня» останавливает `AnimationController` в `inactive`/`hidden`/`paused`, возобновляет в `resumed` и освобождает ресурсы при unmount; `RingTimer` освобождает `AnimationController` при unmount.
- [x] Повторно прогнан тест 3-недельного офлайн-разрыва (`offline gap 3 weeks`, 21 день независимых правок и удалений на двух устройствах): сходимость, tombstones, приватность, идемпотентный повторный импорт.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found.
- [x] `flutter test` — 107 тестов пройдено.
- [x] `bash scripts/verify-task.sh 05-a11y-offline-qa` — OK: форматирование, анализатор, 107 тестов, 31 accessibility-тест, 12 golden-тестов и 1 тест офлайн-разрыва.

Фаза 05 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся. Проверки FPS на физических устройствах остаются для финальной приёмки.

## Проверки фазы 06

- [x] Проведён строго read-only аудит `lib/`, `test/`, `android/`, `docs/` без изменения исходного кода приложения.
- [x] Создан `docs/AUDIT.md`: ID `D-01`…`D-09` (P0 — 0, P1 — 4, P2 — 5), статусы `[ПОДТВЕРЖДЕНО СБОРКОЙ]` и `[ПРОВЕРИТЬ ЛОКАЛЬНО]`, счётчики совпадают с числом записей.
- [x] Ключевые находки P1: повреждённая identity пары (D-01) и профиль (D-02) могут блокировать запуск; импорт не валидирует доменные поля payload (D-03); недостаточный контраст акцентного текста в Light-теме (D-04).
- [x] Зафиксированы сильные стороны: AES-256-GCM без plaintext-fallback, единый канал `.couplepkg`, private-фильтрация, детерминированное слияние/tombstones, идемпотентность, проекция очков, Motion/reduce-motion/тикеры/RepaintBoundary, 200% масштаб текста.
- [x] `bash scripts/verify-task.sh 06-audit-readonly` — OK: форматирование без изменений, `dart analyze` без замечаний, 107 тестов пройдено.
- [ ] Ручные проверки на устройстве (камера, share-sheet, FPS, Android backup, физический 2-устройственный гейт) отмечены в `docs/AUDIT.md` как `[ПРОВЕРИТЬ ЛОКАЛЬНО]`.

Фаза 06 выполнялась в корневом приложении `couple_app`; исходники приложения и вложенный шаблон `love_map_app` не изменялись.

## Проверки фазы 07

- [x] Исправлены все P0/P1 из `docs/AUDIT.md` (P0 — 0, P1 — 4) и P2 D-05…D-09:
  - **D-01:** `SecurePairingStore.read()` валидирует JSON/типы и преобразует любое повреждение identity в `MissingSyncKeyException`; `AppController.initialize()` изолирует ошибку pairing в `pairingError` и не блокирует запуск приложения.
  - **D-02:** `UserProfile.fromJson()` не использует небезопасный `as String?`, а `SecureProfileStore.read()` при любом повреждении возвращает `null` (безопасный повтор онбординга вместо `initializationError`).
  - **D-03:** `SyncRepository.write()` централизованно валидирует доменные поля (`level` 0..100, `reminderDaysBefore` -1..365, непустые/ограниченные строки, диапазон дат, ID/authorId/schemaVersion); `InvalidSyncRecordException` оборачивается в `InvalidSyncPackageException`/`PersonalBackupException`, транзакция откатывается атомарно.
  - **D-04:** убраны неконтрастные акцентные текстовые цвета (`okStyle`, напоминание на «Сегодня»); добавлен `InputDecorationThemeData` с ink-цветами для label/floating/helper/hint во всех состояниях (включая фокус).
  - **D-05:** `PersonalBackupService.restoreBackup()` проверяет `protocolVersion`, `pairId=personal-backup`, `senderMemberId=local` до записи в БД.
  - **D-06:** обновление `partnerMemberId`/`partnerDisplayName` выполняется до SQLite-транзакции импорта, чтобы ошибка secure storage не давала ложный частичный успех.
  - **D-07:** `AppShell` использует `PopScope`: системная «Назад» на вторичной вкладке возвращает на «Сегодня».
  - **D-08:** `android:label="Вместе"`, `applicationId`/`namespace` `com.coupleapp.vmeste`, `MainActivity.kt` перенесён, отключён Android backup (`allowBackup=false`, `fullBackupContent=false`), release-подпись задокументирована как требующая отдельного keystore.
  - **D-09:** добавлены a11y-тесты Light/Dark для due-напоминания и успешного бэкапа (с фокусом поля ввода), а также регрессионные тесты `test/phase07/`.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found.
- [x] `flutter test` — 119 тестов пройдено (включая 35 accessibility и 12 golden).
- [x] `bash scripts/verify-task.sh 07-fix-and-mvp-release` — `=== [VERIFY OK] ===`: 119 тестов, accessibility, goldens, успешная Android debug-сборка.
- [x] APK: `build/app/outputs/flutter-apk/app-debug.apk`.
- [ ] Ручные проверки на физическом устройстве из `docs/AUDIT.md` (`[ПРОВЕРИТЬ ЛОКАЛЬНО]`: QR-камера, share-sheet, FPS, Android backup, физический 2-устройственный гейт).

Фаза 07 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся.

## Проверки фазы w2-01 (попытка 2/3)

- [x] Прочитаны `AGENTS.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT.md`, `docs/BLUEPRINT_WAVE2.md`, `docs/STATE.md`, `prompts/phases-wave2.json`, `scripts/verify-wave2.sh` и `.autopilot/last_diag.txt`.
- [x] Реализован раздел 2 `docs/BLUEPRINT_WAVE2.md`: таблицы drift `CheckIns`, `NvcDrafts`, `DateIdeas`, `DateSwipes`, `DateMatches`, `SosSessions` с `id`, `createdAtUtc`, `updatedAtUtc`, `deletedAtUtc`, `authorDeviceId`, `isPrivate`; `schemaVersion` повышен с 1 до 2; `onUpgrade` создаёт новые таблицы без изменения данных Волны 1.
- [x] Кодек синхронизации расширен новыми сущностями; `exportableRecords()` исключает `DateSwipes` и `SosSessions` на уровне запроса, `NvcDraft` до `sentAtUtc`, `CheckIn` до `sharedAtUtc` и встроенные `DateIdea`; импорт дополнительно отклоняет такие записи из чужого пакета.
- [x] Добавлен `test/wave2/data_model_migration_test.dart`: миграция с legacy v1 БД, идемпотентный повторный импорт, tombstone, утечка private/локальных данных, один чек-ин на автора и день, жёсткая ошибка без ключа и защита от smuggling.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found; `flutter test` — 124 теста пройдено (включая все тесты Волны 1).
- [x] Новые пакеты не требовались; зависимости не менялись.

## Проверки фазы w2-01 (попытка 3/3)

- [x] Прочитана `.autopilot/last_diag.txt` (таймаут 900s предыдущей попытки); воспроизводимого блокера кода или зависания нет: полный `flutter test` завершается за ~28 с, `bash scripts/verify-wave2.sh w2-01-data-model-migration` — за ~111 с.
- [x] Повторно проверены `dart format lib test` (без изменений), `dart analyze` (No issues found), `flutter test` (124 теста) и `bash scripts/verify-wave2.sh w2-01-data-model-migration` (`=== [VERIFY W2 OK] ===`).
- [x] Изменения кода и тестов Волны 2 сохранены без регрессий; новые зависимости не добавлялись.

Фаза w2-01 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся.

## Проверки фазы w2-02 (попытка 2/3)

- [x] Прочитаны `AGENTS.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT_WAVE2.md` (раздел 3), `docs/STATE.md`, `prompts/phases-wave2.json`, `scripts/verify-wave2.sh`; `.autopilot/last_diag.txt` отсутствовал.
- [x] Реализован раздел 3: `CheckInScreen` на токенах `AppColors`/`AppSpacing`/`AppRadii` и фасаде `Motion`, одна запись на автора и локальный день (`DateMath.localDayKey`), повторное сохранение редактирует ту же запись, настроение/энергия 1..5, заметка до 280 символов, переключатель «Поделиться с партнёром».
- [x] Приватность: без шаринга `isPrivate = true` и `sharedAtUtc = null`, запись отсутствует в `exportableRecords()`; выключение шаринга возвращает запись в приватное состояние и убирает её из будущего экспорта; партнёру показываются только shared-записи после обмена пакетом.
- [x] Карточка «Вы сегодня» на Главной: два мягких индикатора (настроение/энергия) словами и точками, без числовых оценок и сравнения «кто лучше»; вход в чек-ин с Главной в 1 касание; состояния «нет чек-ина», «приватный», «оба поделились».
- [x] Дерево тепла: `warmthPoints()` начисляет чек-ин один раз на автора и день среди живых shared-записей; повторное редактирование не добавляет баллов, пропуск дня ничего не вычитает и не обнуляет прогресс.
- [x] Анимации по таблице раздела 3: выбор деления — `Motion.spatialDefault` (0.78/380) со смещением ползунка и масштабом 1.0→1.12; смена фона карточки — Effects 240 мс `effectsEmphasizedDecelerate`; сохранение — тёплый ореол `matchGlow` 600 мс + `selectionClick`; при `MediaQuery.disableAnimationsOf(context)` — мгновенная смена без масштаба и без тикера ореола, только haptic.
- [x] Схема drift не менялась (таблица `CheckIns` уже создана в w2-01); новые зависимости не добавлялись.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found; `flutter test` — 144 теста пройдено (включая golden Light/Dark чек-ина и обновлённые golden Главной).
- [x] `bash scripts/verify-wave2.sh w2-02-daily-checkin` — `=== [VERIFY W2 OK] ===`.

Фаза w2-02 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся.

## Проверки фазы w2-03 (попытка 2/3)

- [x] Прочитаны `AGENTS.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT.md`, `docs/BLUEPRINT_WAVE2.md` (раздел 4), `docs/STATE.md`, `scripts/verify-wave2.sh`; `.autopilot/last_diag.txt` отсутствовал.
- [x] Реализован раздел 4: `NvcTrainerScreen` (маршрут `/nvc` в `AppRoutes`/`CoupleApp`) с 4 шагами (наблюдение, чувство, потребность, просьба), один шаг на экран, `RingTimer`-подобная дуга прогресса из 4 сегментов в `RepaintBoundary`, примеры-подсказки на каждом шаге, без очков, таймеров и давящих формулировок.
- [x] Мягкая проверка слов-оценок (`NvcSoftCheck`: «всегда», «никогда», «ты опять», «вечно», «постоянно», «опять») подсвечивает слова и предлагает переформулировать, не блокируя переход и отправку.
- [x] Приватность: черновик `NvcDraft` сохраняется с `isPrivate = true` и `sentAtUtc = null`, отсутствует в `exportableRecords()` и пакете пары; явная отправка «Отправить партнёру» заполняет `sentAtUtc`, переводит запись в shared, оставляет копию у автора и после обмена пакетом создаёт у партнёра read-only копию (только чтение, без редактирования).
- [x] Анимации: переход между шагами — `MotionSharedAxisSwitcher` (смещение 24 dp по X + fade, `Motion.spatialDefault`), отправка — Effects-уход карточки 300 мс с затуханием; при `MediaQuery.disableAnimationsOf` — кроссфейд 120 мс без spatial-пружины и без тикера отправки; все контроллеры освобождаются, после размонтирования активных тикеров нет.
- [x] Тесты: `test/wave2/nvc_trainer_test.dart` (приватность черновика, отсутствие в экспорте, отправка и read-only копия у партнёра, валидация, мягкие подсказки, анимации/reduce motion) и `test/accessibility/wave2_nvc_a11y_test.dart` (контраст/tap targets Light/Dark, 200% шрифта без overflow, reduce motion). Схема drift и зависимости не менялись.
- [x] `dart format lib test` — без изменений; `dart analyze` — No issues found; `flutter test` — 156 тестов пройдено.
- [x] `bash scripts/verify-wave2.sh w2-03-nvc-trainer` — `=== [VERIFY W2 OK] ===`.

Фаза w2-03 выполнялась в корневом приложении `couple_app`; вложенный шаблон `love_map_app` не изменялся.

## Blockers

- Активных блокеров нет. Замечание WSL/CRLF фазы 01 остаётся закрытым: `scripts/verify-task.sh` успешно выполняется через WSL `bash` и напрямую через Git Bash. Таймаут предыдущей попытки w2-01 не воспроизводится: штатный прогон `verify-wave2.sh` занимает около двух минут.

## Волна 2: фазы 04–07 (выполнено 2026-12-25 вручную после остановки автопилота по лимиту бесплатной модели)

- [x] w2-04: SOS, таймер на `endsAtUtc`, контакты, A11y, golden Light/Dark.
- [x] w2-05: «Мысль дня». **Задача владельцу:** подтверждено 75 из 90 записей; нужно ещё 15 записей с реальными `source`, `url`, `license`, `checkedAt`.
- [x] w2-06: генератор свиданий, HMAC-матчинг, идемпотентность.
- [x] w2-07: быстрые действия, SOS в 1 касание, 4 пункта навигации, deep links, A11y новых экранов, 3-недельный офлайн-тест с сущностями Волны 2.
- **Задача владельцу:** проверить и дописать номера помощи в `assets/help/contacts.json` (сейчас только 112).
- Ограничение: хеши лайков партнёра не хранятся; совпадение по лайку, поставленному после обмена, появится при следующем обмене пакетами.
- [x] w2-08: `docs/AUDIT_WAVE2.md` — 9 находок (P0 — 0, P1 — 3, P2 — 6).
- [x] w2-09: исправлены W2-D-01 (приглушение интерфейса SOS матрицей насыщенности 0.55) и W2-D-06 (автозапись `completedAtUtc` при истечении паузы на экране). W2-D-02 и W2-D-03 — контент владельца (15 мыслей дня, номера помощи), кодом не закрываются.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`. `scripts/verify-wave2.sh w2-09-fix-and-release` — exit 0.
- Следующий шаг: физический гейт Волны 2 на двух телефонах (раздел 10 BLUEPRINT_WAVE2), затем Волна 3.


## Wave 3 — Инструменты пары (2026-12-25)

- [x] Таблица ToolEntries (schema v3), SyncEntityTypes.toolEntry, saveToolEntry
- [x] Анкета любимой: адреса/доставка (по умолчанию private), еда, цветы, книги, музыка; подсказки доставки
- [x] Языки любви: тест 10 вопросов + оговорка Impett, Park & Muise 2024
- [x] Теория ложек: 0–12, share-переключатель, протокол «мало ложек»
- [x] Словарь ННО (CNVC Feelings/Needs Inventory, атрибуция) + 4 практики
- [x] Fair Play: 24 карточки, владелец, CPE, минимальный стандарт
- [x] Визуал: AppShadows (двухслойные тени), иконки в тонированных плашках, акцентная левая кромка
- [x] Тесты test/wave3_tools (20), всего 216 зелёных

### Key Files Map (Wave 3)
- lib/core/tools/{partner_profile,love_languages,spoons,nvc_vocabulary,fair_play,tools_controller}.dart
- lib/features/tools/tools_screens.dart
- lib/shared/widgets/tool_tile.dart
- Маршруты: /tools, /tools/profile, /tools/love-languages, /tools/spoons, /tools/nvc-vocab, /tools/fair-play

### Wave 3.1 — Методики из книг (2026-12-25)
- [x] lib/core/tools/couple_methods.dart: ЭФТ (A.R.E., демонические диалоги, «Обними меня крепче»), Робинсон, «Парадокс страсти», Грэй (только здравое ядро); у каждой методики уровень доказательности и URL источника
- [x] lib/features/tools/methods_screen.dart: библиотека + еженедельная A.R.E.-проверка (private) с финальным экраном (peak-end)
- [x] Хаб: hero-плитка (эффект фон Ресторфф), ступенчатое появление через Motion.entrance
- [x] Маршрут /tools/methods; тесты test/wave3_tools/methods_test.dart; всего 224 зелёных

### Wave 3.2 — Однокнопочные инструменты (2026-12-25)
- [x] Тренажёр ННО: все 4 шага на одном экране; у каждого — примеры, «было → стало», подсказки; для чувств и потребностей — слова по нажатию (lib/features/nvc/nvc_step_guides.dart), предупреждение о псевдочувствах
- [x] «Анкета любимой» → «Карта любви», вкладка «Карта» (lib/features/love_maps/love_map_tab.dart: «Вопросы» | «Карта любви»)
- [x] Методики разделены на отдельные инструменты CoupleToolScreen: польза + одна кнопка + шаги + финал (peak-end); названия книг убраны с плиток, источник — в «Откуда методика»
- [x] Формула признания исправлена на оригинальную (Acknowledgment Formula Робинсона); добавлены «Правым или любимым?» (WILL WISE)
- [x] Теория ложек удалена; «Сонастройка в позе ложек» и «Электрический секс» — за 18+ (AdultToolsScreen, приватный флаг adult.gate)
- [x] Плашка сопряжения убрана с «Сегодня»; сопряжение только во вкладке «Пара» (тест phase04 обновлён под новое место)
- [x] 229 тестов зелёные

### Wave 3.3 — Вкладка «Инструменты», иконка (2026-12-25)
- [x] Вкладки: Сегодня | Инструменты | Карта | Пара; «Даты» — инструмент (ImportantDatesPage, маршрут /dates)
- [x] «Сегодня» — только ежедневное: чек-ин, батарейка, благодарность, мысль дня, напоминания, SOS
- [x] ToolValueBanner — одна строка практической пользы вверху каждого инструмента
- [x] Иконка приложения: assets/icon/app_icon_src.png → mipmap-* (скругление, System.Drawing)
- [x] Тесты обновлены под новое расположение; 229 зелёных; APK установлен по ADB
- Правило: после каждого изменения — сборка APK и adb install -r

### Wave 3.4 — Свои пункты, фразы примирения (2026-12-25)
- [x] CustomItem + customItems/addCustomItem/deleteCustomItem (toolId custom.<kind>): Честный быт (общие карточки), словарь ННО и тренажёр (свои чувства/потребности, приватно), Карта любви (свои пункты с переключателем «видно партнёру»), фразы примирения
- [x] lib/core/tools/repair_phrases.dart: 6 категорий Gottman Repair Checklist (~40 фраз, адаптированы); RepairPhrasesScreen; AffirmationCard в SOS, тренажёре ННО, инструментах для ссор и на «Сегодня» («Скажите сегодня»)
- [x] «Сегодня»: приветственная шапка убрана; порядок: мысль дня → фраза дня → благодарность → SOS → чек-ин
- [x] Тест тикера AmbientHeader переведён на сам виджет; 233 теста зелёные; APK установлен по ADB

## Wave 3.5 (2026-12-25)
- Мысль дня: 75 стихов из Восточного перевода (CARS, © IMB-ERTP и Biblica, до 500 стихов с уведомлением); url на media.ipsapps.org/cars.
- SOS-пауза убрана с главного экрана (только в «Инструментах»), добавлена кнопка «Остановить паузу» (sos-stop).
- Дерево тепла перенесено во вкладку «Пара» (WarmthTreeCard).
- Новая карточка «Чего я хочу сегодня» (today.wants, общая, свои варианты CustomKinds.want).
- Быстрая благодарность без переключателя «Только для меня».
- Карта любви: вводная карточка, сегменты «Узнаём друг друга» / «Что радует» с подсказками.
- dart analyze чисто, flutter test 233/233.

## Wave 3.6 (2026-12-25)
- Мысль дня: 79 стихов Нового Завета из Современного русского перевода РБО (bible.com/versions/1999), © РБО в карточке.
- Визуал: крупный заголовок «Сегодня» с датой, пилюли-чипы, тема NavigationBar, обводка карточек.
- Публичный репозиторий: github.com/mikethefirst0/couple-app-vmeste, релиз v1.0.0 (APK не загружен: 401 на uploads.github.com).


## Wave 3.7 (2026-12-25)
- Название: Together (values) / Вместе (values-ru), окно Windows, иконка .ico.
- Визуал: градиент мысли дня, пружинные чипы с хаптикой, выделенный блок пожеланий партнёра.
- Windows: flutter build windows, MSI (WiX 7, installer/Together.wxs, per-user), ZIP.
- README и описание репозитория на EN/RU. Версия 1.1.0+2.


## Wave 3.8 (2026-12-25)
- Вкладка «Инструменты» → «Практики».
- 18+: Газ и тормоз, Желание приходит в процессе (Нагоски), Сенсорный фокус, Сначала она (Кернер + Frederick 2018), Да/нет/может быть.
- Карта любви: PartnerPreferenceBoard — прогресс-кольцо, плитки с иконками, блок «Точно не дарить».
- CI: .github/workflows/release.yml собирает APK/MSI/ZIP и прикрепляет к релизу.


## Wave 3.9 (2026-12-25)
- Планы plans/001-005 выполнены автопилотом: стабильный ключ подписи (вне репо, секреты GitHub), релиз из тега, 16 новых тестов, разделы «Новое и игры» (Aron 2000, Melton 2019) и «Деньги вдвоём» (Dew 2012). 249 тестов. Версия 1.2.0+3.

