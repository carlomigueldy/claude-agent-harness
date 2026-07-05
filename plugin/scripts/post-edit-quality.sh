#!/usr/bin/env bash
# PostToolUse[Edit|Write]: fast per-file quality gate.
# Exit 2 => stderr is fed back to Claude so it fixes the file immediately.
set -u
input=$(cat)

if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
else
  file=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
fi
[ -z "${file:-}" ] || [ ! -f "$file" ] && exit 0

fail() { echo "$1" >&2; exit 2; }
root="${CLAUDE_PROJECT_DIR:-.}"

case "$file" in
  *.json)
    if command -v jq >/dev/null 2>&1; then
      err=$(jq empty "$file" 2>&1) || fail "Invalid JSON in $file: $err"
    fi ;;
  *.py)
    err=$(python3 -m py_compile "$file" 2>&1) || fail "Python syntax error in $file: $err"
    if command -v ruff >/dev/null 2>&1 && { [ -f "$root/pyproject.toml" ] || [ -f "$root/ruff.toml" ]; }; then
      err=$(ruff check "$file" 2>&1) || fail "ruff findings in $file:
$err"
    fi ;;
  *.ts|*.tsx|*.js|*.jsx)
    eslint="$root/node_modules/.bin/eslint"
    if [ -x "$eslint" ]; then
      err=$("$eslint" --no-warn-ignored "$file" 2>&1) || fail "eslint findings in $file:
$err"
    fi ;;
  *.go)
    if command -v gofmt >/dev/null 2>&1; then
      unformatted=$(gofmt -l "$file" 2>&1)
      [ -n "$unformatted" ] && fail "gofmt: $file is not formatted (run gofmt -w)."
    fi ;;
  *.sh)
    err=$(bash -n "$file" 2>&1) || fail "Shell syntax error in $file: $err"
    ;;
esac
exit 0
