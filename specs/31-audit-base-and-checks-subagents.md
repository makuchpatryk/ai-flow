# 31 — Audit base SHA and checks in subagents

Source: specs/00-audit.md (W8, W12 and "Open questions", W12), skills/checkers/SKILL.md, skills/review/SKILL.md ("Checks"), skills/test/SKILL.md ("Checks"), skills/security/SKILL.md ("Automated checks"), skills/docs/SKILL.md ("Parameter"), skills/_shared/workspace.md, skills/implement/SKILL.md ("Workspace", "Log and rollback"), tests/lint-skills.sh, docs/IDEA.md, docs/workflow/.

## Goal
Two flow changes. **W12:** audits see only uncommitted changes, so a commit made between `implement` and the audit hides the work; `implement` records the base SHA and the audits read `base..HEAD` plus uncommitted. **W8:** `review`, `test` and `security` run checks in the foreground, so raw output lands in the main context; all checks move to background subagents on `haiku`, with one shared rule that `checkers` uses too.

## Behavior

### W12: base SHA
- **Row.** `implement` writes the plain row `base: <full sha>` (Result empty) right after `Decision: workspace`, in the same write, before the first edit and (in worktree mode) before the copy of the task folder, so both copies have it. The SHA is `HEAD` at that moment (for a worktree, the `HEAD` it is created from). Not a git repository: no row.
- **Once.** The row is written once per task. Resume, `fix step` runs and later runs never rewrite it. Old logs without the row are not backfilled.
- **Audit scope.** In `review`, `test` and `security`, when the task folder's `implement/log.md` has a `base:` row, the default scope (no paths, no `repo`) is everything that changed since the base: `git diff <sha>` in the workspace (committed since the base, staged and unstaged) plus untracked files. Same exclusions as today (`.ai-flow/`, `.claude/worktrees/`, lockfiles, build output, generated and vendored code) and the same pre-existing-work rule.
- **`docs` check.** The task-folder form uses the same base scope, and counts the commits `<sha>..HEAD` for the git-rules check as the range form does.
- **Fallback.** No `base:` row, no task folder, or no log: uncommitted changes only, as today. A `base:` SHA that is not an ancestor of `HEAD` (rebase, amend, `reset`): one line saying so, then uncommitted changes only. Never ask.
- **Unchanged.** Paths and `repo` still win and are read in full. The round row `scope: uncommitted` becomes `scope: since base` when the base scope is used.

### W8: checks in subagents
- **One shared rule** `skills/_shared/checks.md`: how a command is resolved (code-quality.md, then repo files, then one question or `check skipped: <name>, no command`), when tests are split into suites, how the subagents are started (one call, `run_in_background`, `model: haiku`), the prompt (exact command, `cd <workspace> && <command>`, run only that, change nothing, install nothing, no retry), and the answer format: `pass`, or `fail` with every problem as `file:line: <message>` (`file:line: n/a` when the tool prints none), or `error: <reason>`.
- **Where.** `checkers`, `review`, `test` and `security` all follow it. No check or scanner runs in the foreground of the main thread any more.
- **Questions stay.** `checkers` and `review` keep `Tests` / `Lint` / `Types`; `test` keeps `Run tests` / `Coverage`; `security` keeps its scanner question and the tests question. Only the execution moves. Commands are resolved by the main thread before any subagent starts; subagents never ask.
- **Timing in audits.** Subagents start right after the checks answers (after the inputs), the audit goes on reading code, and collects the answers before it writes the findings. No polling: the harness notifies.
- **Findings.** As today: a failing check is a finding (`review`: important; `test`: High, `Kind: weak`; `security`: only a guard test, or a scanner hit the skill confirmed in code). Coverage and scanner subagents return only items relevant to the scope as `file:line: <message>`; secret values are never in the answer (stated in the prompt).
- **Log rows.** Same plain rows as today (`Decision: checks`, `check skipped`, `checks: <name> pass/fail`), `error` counts as `checks: <name> error`.
- **`checkers` output unchanged:** the printed block and the final counts line. Only the model of its subagents changes (`haiku`).

## Steps
1. [x] `skills/_shared/checks.md` (new): move into it from `checkers` the sections "Commands", "Splitting tests" and "Subagents", with `model: haiku`, the answer format above, the rule that the main thread resolves commands first, and the note for Coverage and scanners (return only in-scope `file:line` items, never secret values). Link it from `checkers`, `review`, `test` and `security`.
2. [x] `skills/checkers/SKILL.md`: replace the moved sections with a link to the shared rule. Keep the parameter, the question, the `workspace:` line, "Result" and the "fix step" hint. Drop "no `model` override".
3. [x] `skills/review/SKILL.md`, "Checks": keep the question and the log rows; replace the command order and "Run each chosen check once, in the foreground" with the shared rule, the timing rule and "a failing check is a finding (important)".
4. [x] `skills/test/SKILL.md`, "Checks": same for `Run tests` and `Coverage`; replace "in the foreground". Keep "No heavy tests" and the finding rules.
5. [x] `skills/security/SKILL.md`, "Automated checks": same for the scanners and the tests question; replace "in the foreground". Keep "Never install a tool", the secrets rule and "a scanner hit is a finding only after the skill read the code".
6. [x] `skills/implement/SKILL.md`: in "Workspace" write the `base: <sha>` row rule (once, right after `Decision: workspace`, before the worktree copy, none outside git); add `base` to the plain-rows list in "Log and rollback". The file is at 21998 of 22000 bytes: move text to a `references/` file or tighten wording so the lint (check 8) still passes.
7. [x] `skills/_shared/workspace.md`: replace the last line (default scope = uncommitted) with the base scope, the fallback and the not-ancestor line. `review`, `test`, `security`: change "Parameter" "Default" and the round row example to `scope: since base` where they say uncommitted. Keep "uncommitted" wording for the no-row case.
8. [x] `skills/docs/SKILL.md`, "Parameter" 1: task-folder form uses the base scope and the commits `<sha>..HEAD`; no row = as today.
9. [x] `tests/lint-skills.sh`: add check 9: `checkers`, `review`, `test` and `security` each link `_shared/checks.md`, and none of `review`, `test`, `security` contains "in the foreground". Update the header comment list.
10. [x] `docs/workflow/skills.md`, `docs/workflow/files.md` (the `Decision: workspace` paragraph and the `implement/log.md` rows), `docs/workflow/cycle.md` if it names the audit scope, `docs/IDEA.md` (`checkers` line 28, stages 5-7, `implement` stage) and `README.md` (the skills table rows for `review`, `test`, `security`, `docs`): describe the base scope and the checks in subagents. Find them with `grep -rn "uncommitted\|foreground\|checks" docs/ README.md`.
11. [x] `evals/`: check `evals/review/fixture.sh` and the review prompt; if the fixture's `implement/log.md` is read for scope, add a `base:` row or confirm the fallback still passes. Do not add cases (audit M6 is separate).
12. [x] `specs/00-audit.md`: W8 and W12 to `spec 31`, the Status overview, "Recommended order" item 7, the "Open questions" answers (W1 and W12 answered: yes) and an Event log row.

## Done when
- A task with a `base: <sha>` row and a commit made after `implement`: `review`, `test` and `security` list that commit's files in scope; the same task without a row behaves as before.
- A non-ancestor `base:` SHA gives one line and the uncommitted scope, with no question.
- `implement` writes exactly one `base:` row per task, right after `Decision: workspace`, in the main checkout log and in the worktree copy; none outside git.
- `review`, `test`, `security` and `checkers` start their checks as `haiku` background subagents following `_shared/checks.md`; the main thread never runs a check or scanner itself; the `checkers` printed block is unchanged.
- No subagent asks the user anything; commands are resolved before any subagent starts.
- `bash tests/run.sh` passes (validate, lint-skills with the new check 9 and the 22000-byte limit, hook).
- Docs and README describe both changes; `specs/00-audit.md` shows W8 and W12 as `spec 31`.

## Out of scope
- W7 (Headroom in `implement`), W10, W11, M1-M8, cosmetic items.
- A `base:` backfill for old tasks, or asking the user for a base.
- New evals for the audit skills (audit M6).
- Choosing the model by user question; `haiku` is fixed in the shared rule.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-21 | spec | Decision: scope: one spec for W8 and W12 | not two specs |
| 2026-12-21 | spec | Decision: where the base SHA goes: separate plain row `base: <sha>` in `implement/log.md` | not an addition to the `Decision: workspace` Result, so no parser of that Result changes |
| 2026-12-21 | spec | Decision: model for checks subagents: haiku | `checkers` and audits |
| 2026-12-21 | spec | Decision: Coverage and scanners: through subagents too, same answer format | nothing runs in the foreground |
| 2026-12-21 | spec | Decision: W12 open question answered: `base: <sha>` accepted as the audit base | |
| 2026-12-21 | spec | Decision: W1 open question answered: one-step fix is wanted (done in spec 29) | |
| 2026-12-21 | spec | GitHub issue created | issue: #77 https://github.com/makuchpatryk/ai-flow/issues/77 |
| 2026-12-21 | implementation | Decision: workspace: feature branch | feature/31-audit-base-and-checks-subagents |
| 2026-12-21 | implementation | Decision: stops: only when something comes up | |
| 2026-12-21 | implementation | Steps 1-5 done | skills/_shared/checks.md (new), skills/checkers, review, test, security |
| 2026-12-21 | implementation | Step 6 done | skills/implement/SKILL.md (21531 bytes), new references/worktree.md |
| 2026-12-21 | implementation | Deviation: the worktree bullet of "Workspace" moved to `references/worktree.md` | SKILL.md was at 21998 of 22000 bytes; the reference is read only in worktree mode |
| 2026-12-21 | implementation | Steps 7-8 done | skills/_shared/workspace.md, review, test, security, docs |
| 2026-12-21 | implementation | Step 9 done | tests/lint-skills.sh check 9; `bash tests/run.sh` passed |
| 2026-12-21 | implementation | Steps 10-12 done | docs/workflow/files.md, skills.md, docs/IDEA.md, README.md, specs/00-audit.md; evals/review fixture needs no change (no base row = uncommitted fallback) |
