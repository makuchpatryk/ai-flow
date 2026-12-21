#!/usr/bin/env bash
# Check 3: tests for hooks/block-checks.sh (the implement checks hook).
# Hook path: AI_FLOW_HOOK (default hooks/block-checks.sh), so a mutated copy can be tested.
# Exit codes of the hook: 0 allow, 2 block, 1 broken setup (never blocks work).
# Needs only bash: inputs are built with printf, no jq.
set -uo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hook=${AI_FLOW_HOOK:-$root/hooks/block-checks.sh}

if [ ! -f "$hook" ]; then
  echo "hook: $hook not found" >&2
  exit 1
fi

sid=s1
failures=0
total=0

# --- input builders ---
# The first argument is already JSON-escaped text (so a case can pass `ls\nnpm test`).
bash_in() { printf '{"session_id":"%s","tool_name":"Bash","tool_input":{"command":"%s"}}' "${2:-$sid}" "$1"; }
skill_in() { printf '{"session_id":"%s","tool_name":"Skill","tool_input":{"skill":"%s"}}' "${2:-$sid}" "$1"; }

# Optional per-case knobs (reset after each case):
#   CASE_SETUP=<function>  called with the project dir after the lock is written
#   CASE_PATH=<value>      PATH for the hook process
#   CASE_LOCK_FILE=<name>  lock file name (default implement-$sid.lock)
CASE_SETUP=""
CASE_PATH=""
CASE_LOCK_FILE=""

# run_case name lock_text input expected_exit expected_stderr_regex
#   lock_text "" = no lock file. expected_stderr_regex "" = stderr not checked.
run_case() {
  local name=$1 lock_text=$2 input=$3 want=$4 re=$5
  local dir err got
  total=$((total + 1))
  dir=$(mktemp -d)
  err="$dir/.stderr"
  if [ -n "$lock_text" ]; then
    mkdir -p "$dir/.ai-flow/internal-state/locks"
    printf '%s' "$lock_text" >"$dir/.ai-flow/internal-state/locks/${CASE_LOCK_FILE:-implement-$sid.lock}"
  fi
  [ -z "$CASE_SETUP" ] || "$CASE_SETUP" "$dir"

  if [ -n "$CASE_PATH" ]; then
    PATH=$CASE_PATH CLAUDE_PROJECT_DIR=$dir "$BASH" "$hook" <<<"$input" >/dev/null 2>"$err"
  else
    CLAUDE_PROJECT_DIR=$dir "$BASH" "$hook" <<<"$input" >/dev/null 2>"$err"
  fi
  got=$?

  if [ "$got" -ne "$want" ]; then
    echo "FAIL $name: got $got, expected $want"
    failures=$((failures + 1))
  elif [ -n "$re" ] && ! grep -Eq -- "$re" "$err"; then
    echo "FAIL $name: stderr does not match /$re/: $(tr '\n' ' ' <"$err")"
    failures=$((failures + 1))
  else
    echo "ok   $name"
  fi
  rm -rf "$dir"
  CASE_SETUP="" CASE_PATH="" CASE_LOCK_FILE=""
}

# Text locks (what implement writes): key: value lines, one `command:` line per check command.
lock_head=$'session_id: s1\ntask: demo\nworkspace: current branch\nstarted: 2026-12-20T10:00:00Z\n'
lock_cmds="${lock_head}command: npm test"$'\n'
lock_empty=$lock_head
lock_quoted="${lock_head}"'command: grep -q "x" f'$'\n'

# --- cases ---
case_no_lock() { run_case "no lock" "" "$(bash_in 'npm test')" 0 ""; }
case_project_command() { run_case "project command" "$lock_cmds" "$(bash_in 'npm test')" 2 'Blocked'; }
case_non_check_command() { run_case "non-check command" "$lock_cmds" "$(bash_in 'git status')" 0 ""; }
case_chained_and() { run_case "chained with &&" "$lock_cmds" "$(bash_in 'git status && npm test')" 2 'Blocked'; }
case_chained_semicolon_pipe() { run_case "chained with ; and pipe" "$lock_cmds" "$(bash_in 'echo hi; pytest -q')" 2 'Blocked'; }
case_builtin_runner() { run_case "built-in runner, no project command" "$lock_empty" "$(bash_in 'npm run lint')" 2 'Blocked'; }
case_go_cargo() {
  run_case "go test" "$lock_cmds" "$(bash_in 'go test ./...')" 2 'Blocked'
  run_case "cargo test" "$lock_cmds" "$(bash_in 'cargo test')" 2 'Blocked'
}
case_checkers_skill() {
  run_case "checkers skill" "$lock_cmds" "$(skill_in 'checkers')" 2 'Blocked'
  run_case "ai-flow:checkers skill" "$lock_cmds" "$(skill_in 'ai-flow:checkers')" 2 'Blocked'
}
case_other_skill() { run_case "other skill" "$lock_cmds" "$(skill_in 'review')" 0 ""; }

# Bad session id: a lock sits where "../" in the id would reach it. The hook must not read it.
# shellcheck disable=SC2317,SC2329 # called indirectly through CASE_SETUP
_traversal_setup() { mkdir -p "$1/.ai-flow/internal-state/locks/implement-s1"; }
case_bad_session_id() {
  CASE_SETUP=_traversal_setup CASE_LOCK_FILE=x.lock
  run_case "bad session id" "$lock_cmds" "$(bash_in 'npm test' 's1/../x')" 0 ""
}

case_lock_without_session_id() {
  run_case "lock without session_id line" "this is not a lock" "$(bash_in 'npm test')" 1 'no session_id'
}
case_empty_input() { run_case "empty input" "$lock_cmds" "" 0 ""; }

# --- cases added by spec 23 ---
case_no_lock_empty_path() {
  CASE_PATH=/nonexistent
  run_case "no lock, no external command (PATH unusable)" "" "$(bash_in 'npm test')" 0 ""
}
case_escaped_newline() { run_case "escaped newline splits commands" "$lock_empty" "$(bash_in 'ls\nnpm test')" 2 'Blocked'; }
case_escaped_quote() { run_case "escaped quote in a project command" "$lock_quoted" "$(bash_in 'grep -q \"x\" f')" 2 'Blocked'; }
case_message_second_line() {
  run_case "block message names lock and expiry" "$lock_cmds" "$(bash_in 'npm test')" 2 'Lock: .*implement-s1\.lock, expires 2 h'
}
# shellcheck disable=SC2317,SC2329 # called indirectly through CASE_SETUP
_old_lock_setup() { touch -d '3 hours ago' "$1/.ai-flow/internal-state/locks/implement-$sid.lock"; }
case_expired_lock() {
  CASE_SETUP=_old_lock_setup
  run_case "lock older than 2 h passes" "$lock_cmds" "$(bash_in 'npm test')" 0 ""
}

# --- cases added by spec 34 ---
case_new_runners() {
  local c
  for c in 'npm run type-check' 'pnpm type-check' 'bun test' 'bun run typecheck' 'vue-tsc --noEmit' \
    'node --test' 'deno test' 'deno lint' 'mvn test' './gradlew test' 'gradle test' 'dotnet test' \
    'rspec spec/' 'pyright' 'golangci-lint run' 'biome check .' 'biome lint .' \
    'python -m pytest' 'python3 -m pytest -q' 'ruff check .'; do
    run_case "new runner: $c" "$lock_empty" "$(bash_in "$c")" 2 'Blocked'
  done
}
case_no_false_positives() {
  run_case "commit message with runner" "$lock_cmds" "$(bash_in 'git commit -m \"fix npm test\"')" 0 ""
  run_case "echo runner" "$lock_cmds" "$(bash_in 'echo pytest')" 0 ""
  run_case "grep for runner" "$lock_cmds" "$(bash_in 'grep -r jest .')" 0 ""
  run_case "echo runner, no project command" "$lock_empty" "$(bash_in 'echo pytest')" 0 ""
}
case_prefixed_forms() {
  run_case "VAR=value prefix" "$lock_empty" "$(bash_in 'CI=1 npm test')" 2 'Blocked'
  run_case "npx prefix" "$lock_empty" "$(bash_in 'npx vitest')" 2 'Blocked'
  run_case "bunx prefix" "$lock_empty" "$(bash_in 'bunx jest')" 2 'Blocked'
  run_case "time prefix" "$lock_empty" "$(bash_in 'time pytest')" 2 'Blocked'
  run_case "path prefix" "$lock_empty" "$(bash_in './node_modules/.bin/jest')" 2 'Blocked'
  run_case "pnpm exec prefix" "$lock_empty" "$(bash_in 'pnpm exec eslint .')" 2 'Blocked'
  run_case "pnpm dlx prefix" "$lock_empty" "$(bash_in 'pnpm dlx vitest')" 2 'Blocked'
  run_case "yarn exec prefix" "$lock_empty" "$(bash_in 'yarn exec jest')" 2 'Blocked'
  run_case "project command with prefix" "$lock_cmds" "$(bash_in 'CI=1 npm test')" 2 'Blocked'
}
case_lock_command_anchor() {
  run_case "lock command inside a quoted argument" "$lock_cmds" "$(bash_in 'echo \"npm test\"')" 0 ""
  run_case "lock command after a separator" "$lock_cmds" "$(bash_in 'cd app; npm test -- --watch')" 2 'Blocked'
}

case_no_lock
case_project_command
case_non_check_command
case_chained_and
case_chained_semicolon_pipe
case_builtin_runner
case_go_cargo
case_checkers_skill
case_other_skill
case_bad_session_id
case_lock_without_session_id
case_empty_input
case_no_lock_empty_path
case_escaped_newline
case_escaped_quote
case_message_second_line
case_expired_lock
case_new_runners
case_no_false_positives
case_prefixed_forms
case_lock_command_anchor

if [ "$failures" -eq 0 ]; then
  echo "hook: $total cases ok"
  exit 0
fi
echo "hook: $failures of $total cases failed"
exit 1
