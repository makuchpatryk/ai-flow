# 18 — `implement` blocks checks with a hook until it is done

Source: GitHub issue #40, docs/IDEA.md (stage "4. Implementacja", "Skille pomocnicze", "Dokumentacja projektu"), docs/workflow/files.md, docs/workflow/skills.md, docs/workflow/cycle.md, README.md, skills/implement/SKILL.md (sections "Checks (never on its own)", "Parameter", "Resume", "Finish"), skills/checks/SKILL.md, skills/init/SKILL.md, specs/16-checks-skill.md (history only, not edited)

## Goal
While `implement` is running, no check (tests, lint, types) can run at all. A plugin hook enforces it, not only the skill text. `implement` stops asking about and running checks; the user runs `/ai-flow:checks` after `implement` is done.

## Behavior
- **Lock = "implement is not done yet".** The block is bound to the `implement` stage, not to the `checks` skill. It exists from the moment `implement` finishes its start questions until the run ends (finished or stopped). Outside that window nothing is blocked, and `checks` works normally. `checks` has no lock and no exception of its own.
- **Where the state lives: `.ai-flow/internal-state/`** (user decision). A new folder for machine state of the framework (locks in `locks/`, other state later); not documentation and not a task file. It is not linked from `INDEX.md`. It is git-ignored by a `.gitignore` inside it (`*` and `!.gitignore`), so `commit-pr` still ends with a clean tree (spec 14) and the project's own `.gitignore` is not touched. `init` creates the folder with that `.gitignore`; `implement` creates it too, with `locks/`, when missing (projects initialized earlier).
- **Lock file.** `.ai-flow/internal-state/locks/implement-<session_id>.json`, where `<session_id>` is `${CLAUDE_SESSION_ID}` (substituted in the skill text). Content: `session_id`, `task` (task folder, or `description`), `workspace`, `started` (ISO time) and `commands` (the check commands of the project, see below). The path is always under `${CLAUDE_PROJECT_DIR}` (the directory the session started in), also in worktree mode, so a worktree changes nothing.
- **How the skill sets it.** After the start questions and the Headroom baseline, before the first edit, `implement` reads the check commands from `.ai-flow/docs/code-quality.md`, then the repo (`Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml`, CI config and similar). It only reads them, never runs one, never invents one. Then it writes the lock file with them (empty list when none are named). It logs the plain row `lock: locks/implement-<session_id>.json`.
- **How the skill releases it.** It deletes the file in "Finish", as the very first thing, and when the user stops the run (`S<n> stopped`). On resume it writes the lock again (new session = new `session_id`). A crash leaves the file, but another session has another `session_id`, so it blocks nothing; a stale file in the same session is removed by resuming and finishing `implement`, or by `/clear`.
- **The hook.** Plugin hook in `hooks/hooks.json` (`PreToolUse`, matcher `Bash|Skill`), script `hooks/block-checks.sh` (bash + `jq`, user decision). From stdin it reads `session_id`, `tool_name`, `tool_input`. No lock file for that `session_id` = exit 0, no output (normal flow). With the lock:
  - `Bash`: the command is blocked when it matches a command from the lock's `commands` or the built-in list of popular runners: `npm|pnpm|yarn|bun test`, `npm|pnpm|yarn run test|lint|typecheck`, `pytest`, `jest`, `vitest`, `phpunit`, `go test`, `cargo test`, `eslint`, `tsc`, `ruff`, `mypy`, `make test|lint|check`. Every subcommand of `&&`, `;`, `|` is checked.
  - `Skill`: blocked when the skill is `checks` or `ai-flow:checks`.
  - Block = exit 2 and on stderr: `Blocked: implement is not done yet, so checks do not run. Run /ai-flow:checks after implement finishes.` The hook fires inside subagents too (same `session_id`), so subagents of `implement` are covered.
  - A missing `jq` or an unreadable lock must not block work: print one warning to stderr and exit 1 (non-blocking). README says `jq` is needed.
- **`implement` no longer runs checks.** Removed: the `--checks` parameter, the end question about checks, `Decision: checks`, the rows `checks: ...` and `check skipped`, and the run of the `checks` skill. The rule "never runs a check on its own" stays and the hook now backs it. A user who asks for checks in text during the run is told they run after `implement` finishes. Writing the tests that a step names is still part of the step, running them is not.
- **Closing summary and snippets.** The summary line about checks becomes `checks: not run in implement, use /ai-flow:checks`. The snippets block gets `/ai-flow:checks` first (before `review`, `test`, `security`, `commit-pr`). A resume snippet is printed when steps are left or the run stopped, as before.
- **`checks` skill.** Unchanged in behavior. Only the text that says `implement` calls it with a list and its workspace is removed; the optional workspace path parameter stays for any caller.
- **Headroom report, clearer (user request during implementation).** The end report of `implement` becomes a table: what the run would have used **without Headroom**, what it used **with Headroom** (cache included), and the **difference**, in tokens and in dollars, with one final total. Same data as spec 15 (`mcp__headroom__headroom_stats`, baseline before the first edit, difference to the baseline, this run only, `n/a` for a missing field, report only, Skip prints nothing), new layout and rules:

  ```text
  Headroom (this run)
                         Without Headroom   With Headroom   Saved
    Tokens (estimated)   ~<n>               ~<n>            ~<n>
    Cost (estimated)     $<n>               $<n>            $<n>

    Saved in total: ~<n> tokens, $<n>
      compression  <n> tokens removed (avg <p>%), $<c>
      cache        <n> cache-read tokens, $<k>
    Requests: <n> (<n> compressed, <n> not compressed)
  ```

  - **Tokens.** `Without` = `removed / (avg / 100)` (tokens that would have been sent); `Saved` = tokens removed by compression + cache-read tokens; `With` = `Without − Saved`. Estimated, formula named in one line under the block. `n/a` when `Tokens removed`, `Avg compression` or `cache-read tokens` is missing.
  - **Cost.** `With` = the tool's `With Headroom` (difference to the baseline); `Saved` = compression savings + cache savings (differences to the baseline); `Without` = `With + Saved`. The tool's own `Without Headroom` is not used, because it leaves the cache effect out (its difference to `With` equals the compression savings only). `n/a` when a field is missing.
  - **Final total** is the line `Saved in total`: tokens and dollars, compression and cache together.
  - Spec 15 is history and is not edited; this replaces its layout.
- **Specs.** Spec 16 is history and is not edited; this spec reverses its "`implement` reuses it" rewire.
- **Docs.** `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/files.md`, `docs/workflow/cycle.md` and `README.md` describe the hook, the lock, `.ai-flow/internal-state/` and the removed `implement` checks.

## Steps
1. [x] Create `hooks/hooks.json`: top-level `description`, `hooks.PreToolUse` with matcher `Bash|Skill` and one `command` handler in exec form (`command`: `${CLAUDE_PLUGIN_ROOT}/hooks/block-checks.sh`, `timeout` 10).
2. [x] Create `hooks/block-checks.sh` (executable, bash + `jq`): reads stdin JSON; looks for `${CLAUDE_PROJECT_DIR}/.ai-flow/internal-state/locks/implement-<session_id>.json`; no file = `exit 0` silent; `Skill` blocks `checks` and `ai-flow:checks`; `Bash` splits the command on `&&`, `;`, `|` and blocks a part that contains a command from the lock's `commands` or matches the built-in runner regex list; block = message to stderr and `exit 2`; missing `jq` or broken lock JSON = one warning on stderr and `exit 1`. Check with `bash -n` and four manual runs (no lock, lock + `npm test`, lock + `ls`, lock + Skill `checks`).
3. [x] `skills/implement/SKILL.md`, parameter: remove the `--checks` parameter from the invocation line, from "Parameter" and from the frontmatter description and intro; a mention of checks in the invocation is answered with "checks run after implement via `/ai-flow:checks`".
4. [x] `skills/implement/SKILL.md`: replace the section "Checks (never on its own)" with "Checks are blocked until implement is done": the never-on-its-own rule, the lock (path, JSON fields, written after the start questions and the Headroom baseline, `${CLAUDE_SESSION_ID}`, `${CLAUDE_PROJECT_DIR}`, read-only discovery of commands from `code-quality.md` and the repo, creation of `.ai-flow/internal-state/` and its `.gitignore` when missing), the release rules, and what to answer when the user asks for checks mid-run. Add the plain row `lock: ...` and drop `Decision: checks`, `checks: ...` and `check skipped` from "Plain rows".
5. [x] `skills/implement/SKILL.md`, "Finish": step 1 becomes "Release the lock" (delete the file, log `lock released`); drop the question and the run of `checks`; the summary line becomes `checks: not run in implement, use /ai-flow:checks`; add `/ai-flow:checks` to the snippets; "Stopped" path also deletes the lock. "Resume": remove the sentence about checks being asked again and add that the lock is written again.
6. [x] `skills/checks/SKILL.md`: remove the sentence that `implement` calls it with the list and its workspace (intro and description); keep the workspace path parameter for other callers.
7. [x] `skills/init/SKILL.md`: create `.ai-flow/internal-state/.gitignore` (`*` and `!.gitignore`) in the skeleton (`locks/` is not created by `init`: git tracks no empty folder, `implement` creates it when it writes a lock); add it to the created-files list and to the "already exists" check wording if it lists files; `INDEX.md` skeleton is unchanged (no link to `internal-state/`) and a sentence says why.
8. [x] `docs/IDEA.md`: stage 4 point 3 loses the end-checks question (checks run only through `/ai-flow:checks` after implement; a hook blocks them while implement runs); stage 4 point 6 says the summary points to `/ai-flow:checks`; the `checks` bullet in "Skille pomocnicze" drops "Z tego samego skilla korzysta `implement` na końcu"; "Dokumentacja projektu" tree gets `internal-state/` with a one-line note; "Instalacja i komendy" tree gets `hooks/` (`hooks.json`, `block-checks.sh`) and says `jq` is needed.
9. [x] `docs/workflow/skills.md` (the `implement` and `checks` paragraphs), `docs/workflow/files.md` (tree with `internal-state/`), `docs/workflow/cycle.md` (the `implement` node or legend if it mentions end checks) and `README.md` (the `implement` row without `--checks`, a `checks` row without "`implement` runs through it", a short "Requirements: `jq`" note, `hooks/` in "Repo layout"): same wording as IDEA.md.
10. [x] Read all edited files once: `grep -rn -i "\-\-checks" skills/implement docs README.md` shows `--checks` only for `checks`; `grep -rn "internal-state" skills docs README.md hooks` shows one path spelling; `skills/review`, `skills/test`, `skills/security` and specs 01-17 are unchanged (`git diff --stat`); `bash -n hooks/block-checks.sh` passes and `chmod +x` is set.

11. [x] `skills/implement/SKILL.md`, "Finish" step 3: replace the layout block and its rules (`Tokens sent (estimated)`, dollar figures, `n/a`) with the table above, the token and cost formulas, the estimate note and the `Saved in total` line; keep the question, Skip, the failure line, the "report only" rule and the `headroom` log row (same numbers on one line).
12. [x] `skills/implement/SKILL.md`, intro and frontmatter description: the report is described as without vs with Headroom (cache included) and the total saved, in tokens and dollars.
13. [x] `docs/IDEA.md` (stage 4 point 6), `docs/workflow/skills.md`, `README.md` and `libs/headroom.md`: replace the sentence about what the report shows with the same wording.
14. [x] Check: `grep -n -i "headroom" skills/implement/SKILL.md docs README.md libs` shows the same field names; spec 15 is unchanged.

## Done when
- With `implement` running (lock file present for the session), `npm test`, `pytest`, a command listed in `code-quality.md`, and the Skill `checks` are rejected with the message above, in the main thread and in subagents; `ls` or `git status` are not.
- After `implement` finishes or is stopped, the lock file is gone and `/ai-flow:checks` runs normally.
- `implement` has no `--checks`, asks no checks question and runs no check; its summary points to `/ai-flow:checks`.
- `.ai-flow/internal-state/` holds the lock, is git-ignored by its own `.gitignore`, is created by `init` (and by `implement` when missing) and leaves the working tree clean for `commit-pr`.
- A missing `jq` or a broken lock file never blocks work.
- The Headroom report shows tokens and cost without Headroom, with Headroom (cache included) and saved, plus one `Saved in total` line; `Skip` still prints nothing and a missing tool still prints `Headroom: unavailable (<reason>)`.
- `docs/IDEA.md`, `docs/workflow/*` and `README.md` describe it. `review`, `test`, `security` and specs 01-17 are unchanged.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-17 | spec | Issue: #40 https://github.com/makuchpatryk/ai-flow/issues/40 | PR closes it: `Closes #40` |
| 2026-12-17 | spec | Decision: hook script language | user chose "Bash + jq" |
| 2026-12-17 | spec | Decision: `implement` never runs checks, not even at the end; `checks` runs only after it is done | user: "implement nie powinien odpalać testów, później checks może" |
| 2026-12-17 | spec | Decision: block only while implement is not done; lock removed at finish or stop | user: "blokada tylko kiedy implement nie jest jeszcze gotowe" |
| 2026-12-17 | spec | Decision: block belongs to `implement`, not to `checks` (no special case in `checks`) | user: "blokada ma być na implement a nie na checks" |
| 2026-12-17 | spec | Decision: state in `.ai-flow/internal-state/` (replaces plugin data) | user: "osobny folder `.ai-flow/internal-state`" |
| 2026-12-17 | spec | Decision: hook recognizes checks by commands stored in the lock file (read from `code-quality.md` and the repo) plus a built-in runner list | user: "informacja w internal-state"; built-in list added by planning, not asked |
| 2026-12-17 | spec | Decision: `internal-state/` git-ignored by its own `.gitignore`, not linked from `INDEX.md` | default chosen by planning; not asked |
| 2026-12-17 | spec | Decision: lock keyed by `${CLAUDE_SESSION_ID}`, path from `${CLAUDE_PROJECT_DIR}` (worktree-proof) | default chosen by planning; not asked |
| 2026-12-17 | spec | Decision: no new GitHub issue; #40 already exists | default chosen by planning; not asked |
| 2026-12-17 | spec | Decision: locks in a subfolder `.ai-flow/internal-state/locks/implement-<session_id>.json` | user: "session id w folderze locks w internal-state" |
| 2026-12-17 | implementation | Decision: workspace: feature branch | `feature/18-implement-blocks-checks-hook` from `main` HEAD |
| 2026-12-17 | implementation | Decision: stops: only when something comes up | |
| 2026-12-17 | implementation | Steps 1-2 done: hook tested by hand (no lock, lock + `npm test`, `ls`, Skill `checks`, project command, other session, broken lock) | hooks/hooks.json, hooks/block-checks.sh |
| 2026-12-17 | implementation | Steps 3-5 done | skills/implement/SKILL.md |
| 2026-12-17 | implementation | Steps 6-7 done | skills/checks/SKILL.md, skills/init/SKILL.md |
| 2026-12-17 | implementation | Steps 8-9 done | docs/IDEA.md, docs/workflow/skills.md, docs/workflow/files.md, docs/workflow/cycle.md, README.md |
| 2026-12-17 | implementation | Step 10 done: greps consistent, `bash -n` ok, `chmod +x` set, review/test/security skills and specs 01-17 untouched | |
| 2026-12-17 | spec | Decision: Headroom report gets without / with / saved columns and a final total, added to this spec | user: "bez Headroom, z Headroom z cache, różnica razem z cache, finalna liczba tokenów i pieniądze"; user chose "Dopisz do specu 18" |
| 2026-12-17 | spec | Decision: cost without Headroom = with + compression savings + cache savings (the tool's `Without Headroom` leaves cache out); tokens saved = removed + cache-read | default chosen by planning from the tool output (without minus with = compression savings only); not asked |
| 2026-12-17 | implementation | Steps 11-12 done: Headroom report table (without / with / saved, `Saved in total`) | skills/implement/SKILL.md |
| 2026-12-17 | implementation | Step 13 done | docs/IDEA.md, docs/workflow/skills.md, README.md |
| 2026-12-17 | implementation | deviation: `libs/headroom.md` not edited | it has no sentence about the report (install guide only); spec 15 step 4 listed it |
| 2026-12-17 | implementation | Step 14 done: no old field names left, spec 15 and libs unchanged | |
