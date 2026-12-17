#!/usr/bin/env bash
set -euo pipefail

# WSL's bash resolves the Windows Flutter SDK sh wrappers under /mnt/c. Those
# scripts are CRLF on this machine, so run the verification in Git Bash instead.
if [ -z "${COUPLE_APP_REEXEC_GIT_BASH:-}" ] &&
  [ -r /proc/version ] &&
  grep -qi microsoft /proc/version &&
  [ -x "/mnt/c/Program Files/Git/bin/bash.exe" ]; then
  SCRIPT_WIN="$(wslpath -w "$(realpath "$0")")"
  export COUPLE_APP_REEXEC_GIT_BASH=1
  exec "/mnt/c/Program Files/Git/bin/bash.exe" "${SCRIPT_WIN}" "$@"
fi

TASK_ID="${1:-all}"
echo "=== [VERIFY] Task: ${TASK_ID} ==="

dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test

case "${TASK_ID}" in
  01-core-and-ui-spike)
    test -s pubspec.yaml
    test -s docs/DECISIONS.md
    test -s docs/BLUEPRINT.md
    ;;
  02-single-channel-sync)
    flutter test --name "3 weeks|21 days|offline gap|3 недели|tombstone|private"
    ;;
  03-design-system-and-motion)
    test -d lib/core/theme
    test -f lib/core/motion/motion.dart
    grep -q "disableAnimationsOf" lib/core/motion/motion.dart || {
      echo "[FAIL] Motion не проверяет MediaQuery.disableAnimationsOf"
      exit 1
    }
    for widget in gradient_card swipe_deck battery_gauge ring_timer growth_tree empty_state; do
      find lib/shared/widgets -iname "*${widget}*.dart" | grep -q . || {
        echo "[FAIL] Отсутствует общий виджет: ${widget}"
        exit 1
      }
    done
    grep -rq "RepaintBoundary" lib/shared/widgets/ || {
      echo "[FAIL] Нет RepaintBoundary вокруг кастомных виджетов"
      exit 1
    }
    flutter test test/accessibility/
    flutter test test/goldens/
    ;;
  04-mvp-core-features)
    flutter test test/accessibility/
    ;;
  05-a11y-offline-qa)
    flutter test test/accessibility/
    flutter test test/goldens/
    flutter test --name "3 weeks|21 days|offline gap|3 недели"
    ;;
  06-audit-readonly)
    test -s docs/AUDIT.md
    grep -Eq "D-01" docs/AUDIT.md || { echo "[FAIL] Нет ID D-01"; exit 1; }
    grep -Eq "P0|P1|P2" docs/AUDIT.md || { echo "[FAIL] Нет приоритетов"; exit 1; }
    ;;
  07-fix-and-mvp-release)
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

echo "=== [VERIFY OK] Task: ${TASK_ID} ==="
