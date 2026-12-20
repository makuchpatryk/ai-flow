#!/usr/bin/env bash
# ai-flow PreToolUse hook: while an `implement` run is not done, block checks.
# Lock file: <project>/.ai-flow/internal-state/locks/implement-<session_id>.lock (plain text)
# No lock for this session = exit 0, no output (normal permission flow).
# Block = exit 2 with the reason on stderr. A broken setup never blocks work (exit 1).
# Needs only bash. The common path (no lock) runs builtins only, no external command.

IFS= read -r -d '' input

# Plain value (no escapes expected): sets REPLY, empty when the key is missing.
json_plain() {
  REPLY=""
  local re="\"$1\"[[:space:]]*:[[:space:]]*\"([^\"]*)\""
  if [[ $input =~ $re ]]; then REPLY=${BASH_REMATCH[1]}; fi
}

json_plain session_id
session_id=$REPLY
json_plain tool_name
tool_name=$REPLY
json_plain cwd
cwd=$REPLY

# The session id becomes part of a file name: accept only a plain id.
case "$session_id" in
  "" | *[!A-Za-z0-9_-]*) exit 0 ;;
esac

project_dir=${CLAUDE_PROJECT_DIR:-$cwd}
[ -n "$project_dir" ] || exit 0

lock="$project_dir/.ai-flow/internal-state/locks/implement-$session_id.lock"
[ -f "$lock" ] || exit 0

# --- lock exists: from here external commands are allowed ---

# Idle for more than 2 hours = abandoned run, ignore the lock (implement deletes it in Finish).
if [ -n "$(find "$lock" -mmin +120 2>/dev/null)" ]; then
  exit 0
fi

# String value of a key with JSON escapes decoded: sets REPLY.
# \" \\ \/ \b \f \n \r \t are decoded; \uXXXX is left as written (matching uses ASCII only).
json_string() {
  REPLY=""
  local re="\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\""
  [[ $input =~ $re ]] || return 0
  local rest=${BASH_REMATCH[1]} out="" c
  while [[ $rest == *\\* ]]; do
    out+=${rest%%\\*}
    rest=${rest#*\\}
    c=${rest:0:1}
    rest=${rest:1}
    case "$c" in
      n) out+=$'\n' ;;
      t) out+=$'\t' ;;
      r) out+=$'\r' ;;
      b) out+=$'\b' ;;
      f) out+=$'\f' ;;
      '"') out+='"' ;;
      '\') out+='\' ;;
      /) out+='/' ;;
      *) out+="\\$c" ;;
    esac
  done
  REPLY=$out$rest
}

# Lock: a `session_id:` line proves it is readable, `command:` lines are the project's checks.
has_session=0
known=()
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    "session_id:"*) has_session=1 ;;
    "command:"*)
      cmd=${line#command:}
      cmd=${cmd# }
      [ -z "$cmd" ] || known+=("$cmd")
      ;;
  esac
done <"$lock"

if [ "$has_session" -ne 1 ]; then
  echo "ai-flow hook: $lock has no session_id line, checks are not blocked." >&2
  exit 1
fi

block() {
  echo "Blocked: implement is not done yet, so checks do not run. Run /ai-flow:checkers after implement finishes." >&2
  echo "Lock: $lock, expires 2 h after its last update; delete it sooner to unblock." >&2
  exit 2
}

case "$tool_name" in
  Skill)
    json_string skill
    case "$REPLY" in
      checkers | *:checkers) block ;;
    esac
    ;;
  Bash)
    json_string command
    command=$REPLY
    [ -n "$command" ] || exit 0

    # Commands the project names (written into the lock by implement).
    for cmd in "${known[@]}"; do
      case "$command" in
        *"$cmd"*) block ;;
      esac
    done

    # Popular runners, checked per sub-command of && || ; | and newlines.
    builtin='(^|[[:space:]/])((npm|pnpm|yarn|bun)[[:space:]]+(run[[:space:]]+)?(test|lint|typecheck)([:[:space:]]|$)|(pytest|jest|vitest|phpunit|eslint|tsc|ruff|mypy)([[:space:]]|$)|go[[:space:]]+test([[:space:]]|$)|cargo[[:space:]]+test([[:space:]]|$)|make[[:space:]]+(test|lint|check)([[:space:]]|$))'
    split=${command//&&/$'\n'}
    split=${split//\|\|/$'\n'}
    split=${split//;/$'\n'}
    split=${split//\|/$'\n'}
    while IFS= read -r part || [ -n "$part" ]; do
      if [[ $part =~ $builtin ]]; then
        block
      fi
    done <<<"$split"
    ;;
esac

exit 0
