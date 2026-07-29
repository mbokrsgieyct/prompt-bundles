#!/usr/bin/env bash
# Modular prompt loader. Source from .bashrc.

PROMPT_BUNDLE_ROOT="${PROMPT_BUNDLE_ROOT:-$HOME/.config/prompt-bundles}"
PROMPT_CONFIG_FILE="${PROMPT_CONFIG_FILE:-$PROMPT_BUNDLE_ROOT/prompt.json}"

_pb_config_raw() {
  local key="$1"
  if [[ -f "$PROMPT_CONFIG_FILE" ]]; then
    sed -n "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\([^,}]*\).*/\1/p" "$PROMPT_CONFIG_FILE" | head -n 1
  fi
}

_pb_config_string() {
  local key="$1"
  local fallback="$2"
  local raw
  raw="$(_pb_config_raw "$key")"
  raw="${raw%\"}"
  raw="${raw#\"}"
  if [[ -n "$raw" ]]; then
    printf '%s' "$raw"
  else
    printf '%s' "$fallback"
  fi
}

_pb_config_scalar() {
  local key="$1"
  local fallback="$2"
  local raw
  raw="$(_pb_config_raw "$key")"
  raw="${raw//[[:space:]]/}"
  if [[ -n "$raw" ]]; then
    printf '%s' "$raw"
  else
    printf '%s' "$fallback"
  fi
}

_pb_trim_branch() {
  local branch="$1"
  local limit="$2"
  if (( ${#branch} <= limit )); then
    printf '%s' "$branch"
    return 0
  fi
  local keep=$(( limit - 3 ))
  if (( keep < 1 )); then
    keep=1
  fi
  printf '...%s' "${branch: -keep}"
}

_pb_git_branch() {
  command -v git >/dev/null 2>&1 || return 1
  local branch
  branch="$(git symbolic-ref --short HEAD 2>/dev/null)" || branch="$(git rev-parse --short HEAD 2>/dev/null)" || return 1
  if [[ -z "$branch" ]]; then
    return 1
  fi
  local limit
  limit="$(_pb_config_scalar max_branch_length 24)"
  if [[ ! "$limit" =~ ^[0-9]+$ ]]; then
    limit=24
  fi
  _pb_trim_branch "$branch" "$limit"
}

_pb_exit_segment() {
  local code="$1"
  local ok_text="$2"
  local bad_text="$3"
  if [[ "$code" -eq 0 ]]; then
    printf '%s' "$ok_text"
  else
    printf '%s%s' "$bad_text" "$code"
  fi
}

pb_prompt() {
  local code=$?
  local separator
  local show_git
  local show_exit
  local exit_ok
  local exit_bad
  local branch_icon
  local prompt_symbol
  separator="$(_pb_config_string separator ' ')"
  show_git="$(_pb_config_scalar show_git true)"
  show_exit="$(_pb_config_scalar show_exit true)"
  exit_ok="$(_pb_config_string exit_ok 'ok')"
  exit_bad="$(_pb_config_string exit_bad 'err')"
  branch_icon="$(_pb_config_string branch_icon 'git:')"
  prompt_symbol="$(_pb_config_string prompt_symbol '$')"
  local parts=()
  if [[ "$show_exit" == "true" ]]; then
    parts+=("$(_pb_exit_segment "$code" "$exit_ok" "$exit_bad")")
  fi
  if [[ "$show_git" == "true" ]]; then
    local branch
    branch="$(_pb_git_branch)"
    if [[ -n "$branch" ]]; then
      parts+=("${branch_icon}${branch}")
    fi
  fi
  local joined=''
  local part
  for part in "${parts[@]}"; do
    if [[ -z "$joined" ]]; then
      joined="$part"
    else
      joined="${joined}${separator}${part}"
    fi
  done
  if [[ -n "$joined" ]]; then
    PS1="${joined}${separator}${prompt_symbol} "
  else
    PS1="${prompt_symbol} "
  fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf 'source this file from .bashrc\n' >&2
  exit 2
fi
