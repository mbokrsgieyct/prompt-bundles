#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=/dev/null
source "$REPO_ROOT/prompt.sh"

failures=0
check() {
  local label="$1"
  local actual="$2"
  local expected="$3"
  if [[ "$actual" != "$expected" ]]; then
    printf 'FAIL %s: got [%s] want [%s]\n' "$label" "$actual" "$expected" >&2
    failures=$((failures + 1))
  fi
}

check 'exit zero' "$(_pb_exit_segment 0 ok bad)" 'ok'
check 'exit seven' "$(_pb_exit_segment 7 ok bad)" 'bad7'
check 'trim short' "$(_pb_trim_branch main 8)" 'main'
check 'trim long' "$(_pb_trim_branch feature/very-long 8)" '...-long'

if (( failures > 0 )); then
  exit 1
fi
printf 'prompt checks passed\n'
