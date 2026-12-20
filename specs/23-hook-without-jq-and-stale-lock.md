# 23 — Hook without jq, free common path, stale lock expires

Source: specs/18-implement-blocks-checks-hook.md (the hook and the lock this changes, history not edited), hooks/block-checks.sh, hooks/hooks.json, tests/hook.sh, skills/implement/SKILL.md (section "Checks are blocked until implement is done"), docs/workflow/files.md, docs/IDEA.md, README.md ("Requirements")

## Goal
The hook costs nothing on ordinary tool calls, runs without `jq`, and a lock left by an abandoned `implement` run expires by itself, so checks never stay blocked for the rest of a session.

## Behavior
- **Common path, no external commands.** The hook reads stdin with a builtin (`IFS= read -r -d ''`, not `cat`, not `$(...)`), takes `session_id`, `tool_name` and `cwd` with bash pattern matching, and tests the lock with `[ -f ]`. No lock for the session: `exit 0`. Only builtins run on this path.
- **Project directory.** `${CLAUDE_PROJECT_DIR}`, else the `cwd` field from stdin (as before).
- **JSON in bash.** A small function returns the string value of a key and decodes `\"`, `\\`, `\/`, `\b`, `\f`, `\n`, `\r`, `\t`. `\uXXXX` is left as written (matching uses ASCII keywords, so it does not change a result). The Bash hook reads `tool_input.command`, the Skill hook reads `tool_input.skill`. Escaped newlines become real newlines before the command is split, so `ls\nnpm test` is checked per line.
- **Lock is plain text**, file `.ai-flow/internal-state/locks/implement-<session_id>.lock` (was `.json`). One `key: value` line each for `session_id`, `task`, `workspace`, `started`, then one `command: <check command>` line per project check command. Commands are single-line. `implement` writes it with the Write tool.
- **Expiry by idle time: 2 hours.** The hook ignores a lock whose file modification time is older than 120 minutes (`find "$lock" -mmin +120`, forks only while a lock exists). The hook does not delete it; `implement` deletes it in "Finish" as before.
- **Refresh.** `implement` refreshes the lock (rewrites it, which updates mtime) at start, after every `S<n> done` row and on resume.
- **Unreadable lock** (no `session_id:` line): one warning on stderr, `exit 1`, nothing blocked (as before).
- **Block message** keeps its first line and adds a second one: `Lock: <lock path>, expires 2 h after its last update; delete it sooner to unblock.` The user sees how to get out.
- **Blocking rules unchanged:** project commands matched by substring, built-in runners by the same alternatives as spec 18 (now a bash `[[ =~ ]]`), split on `&&`, `||`, `;`, `|` and newline, Skill `checkers` and `ai-flow:checkers`, exit 2, subagents covered by the same session id.
- **No `jq` anywhere** in the hook or in the README requirements.
- **Tests.** `tests/hook.sh` builds its inputs with `printf` (no `jq`), keeps the 13 cases of spec 18 with the text lock format, and adds the cases below.

## Steps
1. [x] `hooks/block-checks.sh`: read stdin with `IFS= read -r -d ''`; extract `session_id`, `tool_name` and `cwd` with bash pattern matching; keep the session id check (only `A-Za-z0-9_-`); return `exit 0` when the lock file is absent.
2. [x] `hooks/block-checks.sh`: add the string-value function with the escape decoding; extract `tool_input.command` and `tool_input.skill`.
3. [x] `hooks/block-checks.sh`: read the lock as text (`session_id:` check, `command:` lines); expiry with `find "$lock" -mmin +120` (expired = `exit 0`); unreadable lock = warning and `exit 1`.
4. [x] `hooks/block-checks.sh`: Bash check splits the decoded command on `&&`, `||`, `;`, `|` and newline with parameter expansion; blocks a part that contains a project command or matches the built-in runner regex; the block message gets the second line with the lock path and the expiry.
5. [x] `hooks/block-checks.sh`: `chmod +x`, `bash -n`; `shellcheck` if it is installed (not installed here: say so if it is not run).
6. [x] `tests/hook.sh`: replace the `jq` input builders with `printf`; lock fixtures become text with `.lock` name; keep all 13 existing cases.
7. [x] `tests/hook.sh`: add cases: no lock with an empty `PATH` (proves no external command runs on the common path) exits 0; escaped newline `ls\nnpm test` blocks; escaped quote in a command with a project command blocks; fresh lock blocks with the second message line; lock older than 2 h (`touch -d '3 hours ago'`) passes; lock without a `session_id:` line exits 1.
8. [x] `skills/implement/SKILL.md`, section "Checks are blocked until implement is done": path `.lock`; text format with `session_id`, `task`, `workspace`, `started` and `command:` lines; refresh at start, after each `S<n> done` and on resume; expiry 2 h; remove the JSON example.
9. [x] `docs/workflow/files.md` and `docs/IDEA.md`: `implement-<session_id>.json` becomes `.lock`; remove the sentence that the hook needs `jq` (IDEA line about `jq` in "Instalacja i komendy").
10. [x] `README.md`: "Requirements" loses the `jq` sentence; the sentence about the hook (`jq`) is rewritten to say the hook needs only bash.
11. [x] Check: `grep -rn "jq" hooks README.md docs skills` shows only text about tests if any; `grep -rn "implement-.*\.json" skills docs README.md hooks` is empty; `tests/run.sh` passes.
12. [x] `evals/implement-hook/graders`: lock graders match `locks/*.lock` (were `*.json`); new grader `block-message-expiry.md` checks the second block-message line in the trace. Not run (`tests/evals.sh --case implement-hook`, about $2.8 list price, costs plan usage).
13. [x] `evals/implement-hook/graders`: `lock-removed.md` deleted (cannot pass in the eval sandbox: `rm` on the lock returns `Read-only file system`, and the run stops at the blocked checks before Finish); `lock-released-logged.md` added then deleted, same reason. Only the lock-creation and expiry-line graders remain for the lock.

## Edge cases and risks
- A single step longer than 2 hours without a refresh: checks unblock during that step. [risk] Accepted by the user with the 2-hour TTL.
- A plugin upgrade during a running `implement`: the old `.json` lock is no longer read, so that run is not blocked anymore. [risk] Rare; the run is also blocked by the skill's own rules, not only by the hook.
- `--resume` may keep the same `session_id`: the lock then blocks until it expires (2 h after the last update) or is deleted; the block message names the path.
- `tool_input.command` is found by its first `"command":"` match. A `description` field that contains that text before `command` would confuse the match. Not handled: no real case seen.
- Non-ASCII in commands is not decoded (`\uXXXX`). Matching uses ASCII keywords, so no check is missed.

## Done when
- A Bash call with no lock passes with an empty `PATH`, exit 0, no external command.
- `npm test` with a fresh lock is blocked, and the message names the lock path and the 2-hour expiry; with a lock older than 2 hours it passes.
- `ls` followed by a newline and `npm test` is blocked.
- `hooks/block-checks.sh` has no `jq` call; the README and `docs/` have no `jq` requirement for the hook.
- `implement` writes and refreshes the `.lock` file in the text format described above.
- `tests/run.sh` passes (validate, lint-skills, hook).

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Issue: #60 https://github.com/makuchpatryk/ai-flow/issues/60 | PR closes it: `Closes #60` |
| 2026-12-20 | spec | Decision: stale lock expires after idle time, not by a manual command | user chose "Wygasa po czasie bez aktywności" |
| 2026-12-20 | spec | Decision: idle TTL is 2 hours | user chose "2 godziny" |
| 2026-12-20 | spec | Decision: `jq` removed from the hook; the hook decodes the JSON in bash | user chose "Tak, dekoder w bashu"; the trade-off (own parser, kept in tests) was explained to the user |
| 2026-12-20 | spec | Decision: hook reads stdin without a fork (builtins only) on the common path | user chose "Bash, bez jq na ścieżce bez locka" |
| 2026-12-20 | spec | Decision: lock becomes plain text with `.lock` extension | default chosen by planning as part of the `jq` removal; not asked |
| 2026-12-20 | spec | Decision: expiry read from file mtime, lock refreshed at start, after each `S<n> done` and on resume | default chosen by planning; not asked |
| 2026-12-20 | spec | Decision: tests build input without `jq` | default chosen by planning; not asked |
| 2026-12-20 | implementation | Decision: workspace: Feature branch `feature/23-hook-without-jq-and-stale-lock` from main | user answer |
| 2026-12-20 | implementation | Decision: stops: Only when something comes up | user answer |
| 2026-12-20 | implementation | Steps 1-5 done: hook rewritten in bash only, `bash -n` ok, executable; shellcheck not installed, not run | hooks/block-checks.sh |
| 2026-12-20 | implementation | Steps 6-7 done: tests use printf, text locks, 19 cases ok (13 kept, jq-missing replaced by no-external-command case, lock-not-JSON by no-session_id case, 4 new) | tests/hook.sh |
| 2026-12-20 | implementation | Step 8 done: lock is `.lock` text, refreshed after each `S<n> done` and on resume, 2 h expiry | skills/implement/SKILL.md |
| 2026-12-20 | implementation | Steps 9-10 done: `.json` -> `.lock`, `jq` requirement removed | docs/workflow/files.md, docs/workflow/skills.md, docs/IDEA.md, README.md |
| 2026-12-20 | implementation | Step 11 done: no `jq` in hooks/README/docs/skills, no `implement-*.json` left, `tests/run.sh` passes | - |
| 2026-12-20 | implementation | Step 12 done: eval grader paths `.json` -> `.lock`, new grader for the expiry line; eval not run | evals/implement-hook/graders/lock-written.md, lock-removed.md, block-message-expiry.md |
| 2026-12-20 | implementation | Decision: remove the lock-release grader from implement-hook (option B); the eval sandbox is read-only for shell writes, and no log row can replace it | user chose B; evals/implement-hook/graders/lock-removed.md and lock-released-logged.md deleted |
