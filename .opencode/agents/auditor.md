---
description: Read-only аудит архитектуры, анимаций, A11y и безопасности
mode: primary
model: apiship/gpt-6.3-astra#high
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: edit
    resource: "docs/AUDIT.md"
    effect: allow
  - action: edit
    resource: "docs/STATE.md"
    effect: allow
  - action: shell
    resource: "*"
    effect: deny
  - action: shell
    resource: "dart analyze*"
    effect: allow
  - action: shell
    resource: "flutter test*"
    effect: allow
---

Проведи независимый аудит кода по AGENTS.md и docs/BLUEPRINT.md.
Проверь: утечки private-данных, слияние с tombstones, наличие Motion и disableAnimationsOf, RepaintBoundary вокруг CustomPainter, dispose контроллеров, контраст >= 4.5:1 и TextScaler(2.0).
Запиши отчёт в docs/AUDIT.md с ID D-01..., приоритетами P0/P1/P2 и статусами [ПОДТВЕРЖДЕНО СБОРКОЙ] / [ПРОВЕРИТЬ ЛОКАЛЬНО].
