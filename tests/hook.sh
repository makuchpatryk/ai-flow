#!/usr/bin/env bash
# Check 3: tests for hooks/block-checks.sh (the implement checks hook).
# Hook path: AI_FLOW_HOOK (default hooks/block-checks.sh), so a mutated copy can be tested.
# Exit codes of the hook: 0 allow, 2 block, 1 broken setup (never blocks work).
set -uo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hook=${AI_FLOW_HOOK:-$root/hooks/block-checks.sh}

if ! command -v jq >/dev/null 2>&1; then
  echo "hook: jq is required to run these tests" >&2
  exit 1
fi
if [ ! -f "$hook" ]; then
  echo "hook: $hook not found" >&2
  exit 1
fi

sid=s1
failures=0
total=0

# --- input builders ---
bash_in() { jq -nc --arg c "$1" --arg s "${2:-$sid}" '{session_id: $s, tool_name: "Bash", tool_input: {command: $c}}'; }
skill_in() { jq -nc --arg k "$1" --arg s "${2:-$sid}" '{session_id: $s, tool_name: "Skill", tool_input: {skill: $k}}'; }

# Optional per-case knobs (reset after each case):
#   CASE_SETUP=<function>  called with the project dir after the lock is written
#   CASE_PATH=<value>      PATH for the hook process
#   CASE_LOCK_FILE=<name>  lock file name (default implement-$sid.json)
CASE_SETUP=""
CASE_PATH=""
CASE_LOCK_FILE=""

# run_case name lock_json input expected_exit expected_stderr_regex
#   lock_json "" = no lock file. expected_stderr_regex "" = stderr not checked.
run_case() {
  local name=$1 lock_json=$2 input=$3 want=$4 re=$5
  local dir err got
  total=$((total + 1))
  dir=$(mktemp -d)
  err="$dir/.stderr"
  if [ -n "$lock_json" ]; then
    mkdir -p "$dir/.ai-flow/internal-state/locks"
    printf '%s' "$lock_json" >"$dir/.ai-flow/internal-state/locks/${CASE_LOCK_FILE:-implement-$sid.json}"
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

lock_cmds='{"commands": ["npm test"]}'
lock_empty='{"commands": []}'

# --- cases, one function per row of the table in the spec ---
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
_traversal_setup() { mkdir -p "$1/.ai-flow/internal-state/locks/implement-s1"; }
case_bad_session_id() {
  CASE_SETUP=_traversal_setup CASE_LOCK_FILE=x.json
  run_case "bad session id" "$lock_cmds" "$(bash_in 'npm test' 's1/../x')" 0 ""
}

case_lock_not_json() { run_case "lock is not JSON" "this is not json" "$(bash_in 'npm test')" 1 'not valid JSON'; }
case_jq_missing() {
  CASE_PATH=/nonexistent
  run_case "jq missing" "$lock_cmds" "$(bash_in 'npm test')" 1 'jq not found'
}
case_empty_input() { run_case "empty input" "$lock_cmds" "" 0 ""; }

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
case_lock_not_json
case_jq_missing
case_empty_input

if [ "$failures" -eq 0 ]; then
  echo "hook: $total cases ok"
  exit 0
fi
echo "hook: $failures of $total cases failed"
exit 1
