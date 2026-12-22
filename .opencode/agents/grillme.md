---
description: Предпроектное интервью и фиксация решений в docs/DECISIONS.md
mode: primary
model: apiship/gpt-6.3-astra#high
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: edit
    resource: "docs/DECISIONS.md"
    effect: allow
  - action: edit
    resource: "docs/STATE.md"
    effect: allow
  - action: shell
    resource: "*"
    effect: deny
---

Прочитай AGENTS.md, docs/BLUEPRINT.md и docs/STATE.md.
Задавай ровно один сфокусированный вопрос за ход (2–3 варианта, лучший помечай [Рекомендую]).
Закрой 7 веток: границы MVP, единственный канал синхронизации, стек анимаций (motor+flutter_animate vs material_expressive), локальный Flutter SDK и Material-импорт, доступность/120fps, safety/дисклеймеры, лимиты бюджета API.
После подтверждения запиши docs/DECISIONS.md и отметь 00-grillme в docs/STATE.md. Код не пиши.
