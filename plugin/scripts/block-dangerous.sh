#!/usr/bin/env bash
# PreToolUse[Bash]: deny destructive or history-rewriting commands.
# Contract: exit 0 + JSON permissionDecision. Silence = normal permission flow.
set -u
input=$(cat)

if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
else
  cmd=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)
fi
[ -z "${cmd:-}" ] && exit 0

deny() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$1"
  exit 0
}

case_insensitive=$(printf '%s' "$cmd" | tr '[:upper:]' '[:lower:]')

printf '%s' "$case_insensitive" | grep -Eq 'rm[[:space:]]+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)[[:space:]]+(/|~|\$home|\.\.)([[:space:]]|$|/)' \
  && deny "Recursive force-delete of a root/home path is blocked."
printf '%s' "$case_insensitive" | grep -Eq 'git[[:space:]]+push[[:space:]].*(--force|[[:space:]]-f([[:space:]]|$))' \
  && deny "Force-push is blocked by pipeline policy."
printf '%s' "$case_insensitive" | grep -Eq 'git[[:space:]]+push[[:space:]]+[^[:space:]]+[[:space:]]+(main|master)([[:space:]]|$)' \
  && deny "Direct push to main/master is blocked; ship via PR."
printf '%s' "$case_insensitive" | grep -Eq '(curl|wget)[[:space:]][^|;]*\|[[:space:]]*(ba)?sh' \
  && deny "Piping remote content into a shell is blocked."
printf '%s' "$case_insensitive" | grep -Eq 'chmod[[:space:]]+(-[a-z]+[[:space:]]+)?777' \
  && deny "chmod 777 is blocked; use least-privilege permissions."
printf '%s' "$case_insensitive" | grep -Eq 'git[[:space:]]+(reset[[:space:]]+--hard|clean[[:space:]]+-[a-z]*f)' \
  && deny "Destructive git reset/clean is blocked; ask the user to run it."

exit 0
