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
