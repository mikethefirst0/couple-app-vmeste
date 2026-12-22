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
echo "=== [VERIFY W2] Task: ${TASK_ID} ==="

dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test

# Windows batch wrappers (`flutter.bat` via cmd.exe) misparse `|` inside
# `--name` regexes passed from bash. On Windows run each alternative separately
# and treat package:test exit code 79 ("no tests matched") as a non-failure,
# requiring at least one alternative to match.
run_flutter_test_named() {
  local pattern="$1"
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      local term code matched=0
      local -a terms=()
      IFS='|' read -r -a terms <<< "$pattern"
      for term in "${terms[@]}"; do
        [ -n "$term" ] || continue
        set +e
        flutter test --name "$term"
        code=$?
        set -e
        if [ "$code" -eq 0 ]; then
          matched=1
        elif [ "$code" -ne 79 ]; then
          return "$code"
        fi
      done
      if [ "$matched" -eq 0 ]; then
        echo "[FAIL] Ни один тест не соответствует: ${pattern}"
        return 1
      fi
      ;;
    *)
      flutter test --name "$pattern"
      ;;
  esac
}

need_file() { test -s "$1" || { echo "[FAIL] Нет файла: $1"; exit 1; }; }

case "${TASK_ID}" in
  w2-01-data-model-migration)
    need_file docs/BLUEPRINT_WAVE2.md
    run_flutter_test_named "migration|миграц|tombstone|private|приватн|idempot"
    ;;
  w2-02-daily-checkin)
    find lib -iname "*check_in*" -o -iname "*checkin*" | grep -q . || { echo "[FAIL] Нет экрана чек-ина"; exit 1; }
    flutter test test/accessibility/
    ;;
  w2-03-nvc-trainer)
    find lib -iname "*nvc*" | grep -q . || { echo "[FAIL] Нет тренажёра ННО"; exit 1; }
    run_flutter_test_named "nvc|ННО|draft|черновик"
    ;;
  w2-04-sos-mode)
    find lib -iname "*sos*" | grep -q . || { echo "[FAIL] Нет SOS-экрана"; exit 1; }
    need_file assets/help/contacts.json
    grep -q "verifiedAt" assets/help/contacts.json || { echo "[FAIL] В contacts.json нет verifiedAt"; exit 1; }
    run_flutter_test_named "sos|таймер|timer|contacts"
    flutter test test/goldens/
    ;;
  w2-05-thought-of-day)
    need_file assets/thoughts/thoughts.json
    grep -q "checkedAt" assets/thoughts/thoughts.json || { echo "[FAIL] Нет checkedAt в thoughts.json"; exit 1; }
    run_flutter_test_named "thought|мысль"
    ;;
  w2-06-date-generator)
    need_file assets/dates/ideas.json
    run_flutter_test_named "date|match|свидан|hmac"
    ;;
  w2-07-integration-a11y-qa)
    flutter test test/accessibility/
    flutter test test/goldens/
    run_flutter_test_named "3 weeks|21 days|offline gap|3 недели"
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
