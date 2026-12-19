#!/usr/bin/env bash
# ai-flow PreToolUse hook: while an `implement` run is not done, block checks.
# Lock file: <project>/.ai-flow/internal-state/locks/implement-<session_id>.json
# No lock for this session = exit 0, no output (normal permission flow).
# Block = exit 2 with the reason on stderr. A broken setup never blocks work (exit 1).

if ! command -v jq >/dev/null 2>&1; then
  echo "ai-flow hook: jq not found, checks are not blocked during implement. Install jq." >&2
  exit 1
fi

input=$(cat)
session_id=$(jq -r '.session_id // empty' <<<"$input" 2>/dev/null)
tool_name=$(jq -r '.tool_name // empty' <<<"$input" 2>/dev/null)

# The session id becomes part of a file name: accept only a plain id.
case "$session_id" in
  "" | *[!A-Za-z0-9_-]*) exit 0 ;;
esac

project_dir=${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null)}
[ -n "$project_dir" ] || exit 0

lock="$project_dir/.ai-flow/internal-state/locks/implement-$session_id.json"
[ -f "$lock" ] || exit 0

if ! jq -e 'type == "object"' "$lock" >/dev/null 2>&1; then
  echo "ai-flow hook: $lock is not valid JSON, checks are not blocked." >&2
  exit 1
fi

block() {
  echo "Blocked: implement is not done yet, so checks do not run. Run /ai-flow:checkers after implement finishes." >&2
  exit 2
}

case "$tool_name" in
  Skill)
    skill=$(jq -r '.tool_input.skill // empty' <<<"$input")
    case "$skill" in
      checkers | *:checkers) block ;;
    esac
    ;;
  Bash)
    command=$(jq -r '.tool_input.command // empty' <<<"$input")
    [ -n "$command" ] || exit 0

    # Commands the project names (written into the lock by implement).
    while IFS= read -r known; do
      [ -n "$known" ] || continue
      case "$command" in
        *"$known"*) block ;;
      esac
    done < <(jq -r '.commands[]? | strings' "$lock")

    # Popular runners, checked per sub-command of && || ; | and newlines.
    builtin='(^|[[:space:]/])((npm|pnpm|yarn|bun)[[:space:]]+(run[[:space:]]+)?(test|lint|typecheck)([:[:space:]]|$)|(pytest|jest|vitest|phpunit|eslint|tsc|ruff|mypy)([[:space:]]|$)|go[[:space:]]+test([[:space:]]|$)|cargo[[:space:]]+test([[:space:]]|$)|make[[:space:]]+(test|lint|check)([[:space:]]|$))'
    while IFS= read -r part; do
      if grep -Eq -- "$builtin" <<<"$part"; then
        block
      fi
    done < <(sed -e 's/&&/\n/g' -e 's/||/\n/g' -e 's/[;|]/\n/g' <<<"$command")
    ;;
esac

exit 0
