# shellcheck shell=bash
PROMPT_BUNDLE_ROOT="${PROMPT_BUNDLE_ROOT:-$HOME/.config/prompt-bundles}"
if [[ -f "$PROMPT_BUNDLE_ROOT/prompt.sh" ]]; then
  # shellcheck source=/dev/null
  source "$PROMPT_BUNDLE_ROOT/prompt.sh"
  PROMPT_COMMAND="pb_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
