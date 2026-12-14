#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=/dev/null
source "$REPO_ROOT/prompt.sh"
PROMPT_CONFIG_FILE="$REPO_ROOT/config/prompt.json"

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

check 'show git default' "$(_pb_config_scalar show_git false)" 'true'
check 'max branch length' "$(_pb_config_scalar max_branch_length 24)" '24'
check 'separator default' "$(_pb_config_string separator ' ')" ' '

if (( failures > 0 )); then
  exit 1
fi
printf 'config checks passed\n'
