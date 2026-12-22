#!/usr/bin/env bash
set -euo pipefail

TASK_ID="${1:-all}"
echo "=== [VERIFY W3] Task: ${TASK_ID} ==="

dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test

need_file() { test -s "$1" || { echo "[FAIL] Нет файла: $1"; exit 1; }; }

case "${TASK_ID}" in
  w3-01-data-model-migration)
    need_file docs/BLUEPRINT_WAVE3.md
    flutter test --name "migration|миграц|tombstone|private|приватн|idempot"
    ;;
  w3-02-chore-map-fair-play)
    find lib -iname "*chore*" | grep -q . || { echo "[FAIL] Нет модуля Карта быта"; exit 1; }
    need_file assets/chores/cards.json
    PY_BIN="$(command -v python3 || command -v python)"
    "${PY_BIN}" -c "import json,sys; d=json.load(open('assets/chores/cards.json',encoding='utf-8')); items=d if isinstance(d,list) else d.get('cards',[]); sys.exit(0 if len(items)>=40 else 1)" || {
      echo "[FAIL] В assets/chores/cards.json меньше 40 карточек"
      exit 1
    }
    flutter test --name "chore|быт|fair"
    ;;
  w3-03-intimacy-module)
    find lib -iname "*intimacy*" | grep -q . || { echo "[FAIL] Нет модуля близости 18+"; exit 1; }
    flutter test --name "intimacy|близост|nagoshi|сигнал"
    ;;
  w3-04-private-cycle-calendar)
    find lib -iname "*cycle*" | grep -q . || { echo "[FAIL] Нет экрана календаря цикла"; exit 1; }
    flutter test --name "cycle|цикл|consent|согласи"
    if grep -rEqi "ovulation|fertileWindow|contracept|овуляц|безопасн.*дн" lib/; then
      echo "[WARN] Проверьте, что совпадения относятся только к дисклеймеру, а не к логике прогноза"
    fi
    ;;
  w3-05-home-widgets)
    find lib -iname "*home_widget*" -o -iname "*app_widget*" -o -iname "*widget_snapshot*" -o -iname "*widget_sync*" | grep -q . || { echo "[FAIL] Нет кода виджета рабочего стола"; exit 1; }
    flutter test --name "widget|виджет|snapshot"
    ;;
  w3-06-second-sync-transport)
    find lib -iname "*transport*" -o -iname "*webdav*" -o -iname "*gdrive*" -o -iname "*drive*" | grep -q . || {
      echo "[FAIL] Нет реализации SyncTransport"
      exit 1
    }
    if grep -rE "(client_secret|BEGIN PRIVATE KEY|AIza[0-9A-Za-z_-]{35})" lib/ test/; then
      echo "[FAIL] Обнаружен возможный секрет в коде"
      exit 1
    fi
    flutter test --name "transport|sync|конфликт|conflict|offline|офлайн"
    ;;
  w3-07-integration-a11y-qa)
    flutter test test/accessibility/
    flutter test test/goldens/
    flutter test --name "3 weeks|21 days|offline gap|3 недели"
    ;;
  w3-08-audit-readonly)
    need_file docs/AUDIT_WAVE3.md
    grep -Eq "W3-D-01" docs/AUDIT_WAVE3.md || { echo "[FAIL] Нет ID W3-D-01"; exit 1; }
    grep -Eq "P0|P1|P2" docs/AUDIT_WAVE3.md || { echo "[FAIL] Нет приоритетов"; exit 1; }
    ;;
  w3-09-fix-and-release)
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

echo "=== [VERIFY W3 OK] Task: ${TASK_ID} ==="
