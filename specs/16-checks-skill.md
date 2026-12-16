# 16 — `checks` helper skill: ask and run checks in subagents

Source: GitHub issue #43 (and #40 for the `implement` side), docs/IDEA.md (stage "4. Implementacja", section "Instalacja i komendy"), docs/workflow/skills.md, README.md, skills/implement/SKILL.md (sections "Checks (never on its own)" and "Finish"), skills/review/SKILL.md (section "Checks", history only), specs/11, specs/13 and specs/15 (history only, not edited)

## Goal
Add a helper skill `checks` that asks which checks to run (tests, lint, types) and runs each chosen check in its own subagent, at any time, outside any stage. `implement` stops carrying its own check procedure: its end question stays, the run is delegated to `checks`, so there is one definition of how checks run.

## Behavior
- **Helper skill, not a stage.** `/ai-flow:checks [--checks tests,lint,types]`. Not numbered, no task folder, no `log.md`, **writes no file at all** (user decision). The summary is printed only. The skill never edits code.
- **Always asks.** Unless `--checks` (any subset of `tests`, `lint`, `types`; another value: say so and stop) or the invocation text names the checks, it asks one `multiSelect` `AskUserQuestion`: `Tests`, `Lint`, `Types`. Choosing none is valid: nothing runs and the summary says `checks not run (none chosen)`. A check is never run without this answer.
- **Commands from the project, found by the main thread.** For each chosen check, in order: `.ai-flow/docs/code-quality.md`, then the repo (`Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml`, CI config and similar). If neither names a command, ask one question for the command ("Other") or skip that check and report `check skipped: <name>, no command`. Never invent a command, never install a tool; a missing tool is reported and the check is skipped. Commands are resolved **before** any subagent starts, so subagents never ask the user anything.
- **One subagent per check, in parallel.** Every chosen check runs in its own background subagent (`Agent` tool, `run_in_background`, no `model` override: the session model, user decision), all started in one call. **Tests are split further** only when the project's own config shows separate suites (monorepo packages or workspaces, separate test scripts or directories such as `test:unit` and `test:integration`): one subagent per suite. A single test command is never split by guessing. The main thread only collects the results.
- **Subagent contract.** The prompt gives: the exact command, the working directory (the workspace), and the rules: run only that command, change nothing, install nothing, do not retry or "fix" a failure. It returns: `pass` or `fail`, and for a failure each problem as `file:line: <message>` (the tool's own message, trimmed). If the tool prints no `file:line`, the line is the message with `file:line: n/a`. A command that cannot start (missing tool, crash, timeout) is `error: <reason>`, never `pass`.
- **Workspace.** The current checkout, unless the caller passes another path (`implement` passes its workspace: the branch checkout or the worktree).
- **Result.** A short summary, one block per check (and per test suite): `pass`, `fail` with the failures, or `error`. No fixing: a failed check is reported. Fixing goes through `planning` → `implement`, or the user says what to do.
- **`implement` reuses it (#40, rewire only).** `implement` keeps its rule "never runs a check on its own" and its end question (`Tests`, `Lint`, `Types`; `--checks` or free text replaces the question). After the list is known it runs `checks` with that list and its workspace (the `Skill` tool, args `--checks <list>`, so the question is skipped) instead of running commands itself. `implement` still logs `Decision: checks: <list or none>` and a plain row `checks: <name> pass/fail`, fixes only code written in the run and re-runs only the failed checks through `checks`. The command-discovery text lives only in `checks`. The hook of #40 is **not** part of this spec.
- **`review`, `test`, `security` unchanged.** They keep their own checks questions (history of specs 10 and 11).
- **Docs.** `docs/IDEA.md`, `docs/workflow/skills.md` and `README.md` describe the skill and the `implement` change.

## Steps
1. [x] Create `skills/checks/SKILL.md`: frontmatter (`name: checks`, a `description` with triggers "checks", "run checks", "uruchom testy", "run tests, lint and types", `/ai-flow:checks`; never edits code, writes no file); intro; "Parameter" (`--checks` list, validation, optional workspace path from a caller); "Question" (one `multiSelect`, none valid, skipped when named); "Commands" (order, ask once, never invent, never install, resolved before subagents); "Splitting tests" (separate suites only when the project's config shows them); "Subagents" (one background `Agent` per check or suite, session model, one call, prompt contract with the exact command, workspace and the no-edit/no-install/no-retry rules); "Result" (per-check block format with `file:line`, `error: <reason>`, `checks not run (none chosen)`, `check skipped: <name>, no command`); "Boundaries" (no fixing, no files, no commit; failed check points to `planning` → `implement`).
2. [x] `skills/implement/SKILL.md`, "Checks (never on its own)": keep the never-on-its-own rule and the "named in invocation / text / Other, else the end question" logic; remove the "Check commands" list (it moves to `checks`) and say the run is done by `checks`.
3. [x] `skills/implement/SKILL.md`, "Finish" step 1: after the list is known, run `checks` with `--checks <list>` and the workspace instead of running commands in the foreground; log `Decision: checks: <list or none>` and `checks: <name> pass/fail`; on failures fix only code written in the run and re-run only the failed checks through `checks`; say so in the summary when a failure cannot be fixed. Keep the summary line `checks: <results>` or `checks not run (none chosen)`.
4. [x] `skills/implement/SKILL.md`, frontmatter description and intro: one phrase that checks run through the `checks` skill; keep "never runs a check on its own". Plain row `check skipped` stays in the log rows list (now fed by `checks`).
5. [x] `docs/IDEA.md`: stage 4 point 3 says the end checks run in subagents through the `checks` skill; add a short section "Skille pomocnicze" (under "Skille i workflow") describing `checks` (`/ai-flow:checks [--checks tests,lint,types]`, pyta o checki, każdy w osobnym subagencie, nic nie zapisuje i nie naprawia); in "Instalacja i komendy" add `checks` to the "Stan dziś" list and to the `skills/` tree.
6. [x] `docs/workflow/skills.md`: add a `checks` row to the table (reads: `.ai-flow/docs/code-quality.md`, manifests and config; writes: nothing, "helper, not a stage"); a paragraph for `checks`; the `implement` paragraph says the end checks run through `checks` in subagents.
7. [x] `README.md`: add a `checks` row to the skills table (`/ai-flow:checks [--checks tests,lint,types]`), mention it in the `implement` row, add `checks` to the "Status" skills list and to the `skills/` row of "Repo layout".
8. [x] `docs/workflow/cycle.md`, line with "Plugin skills that exist for now": add `checks` (helper, outside the stages).
9. [x] Read all edited files once: `grep -rn -i "checks" skills/checks skills/implement docs README.md` shows the same wording for the question options (`Tests`, `Lint`, `Types`), the flag (`--checks tests,lint,types`) and the result lines (`checks not run (none chosen)`, `check skipped: <name>, no command`); `skills/implement/SKILL.md` no longer lists check commands; `review`, `test`, `security` and specs 01-15 are unchanged (`git diff --stat`).

## Done when
- `/ai-flow:checks` asks one `multiSelect` (`Tests`, `Lint`, `Types`); with `--checks` (or named in the text) the question is skipped; choosing none runs nothing and prints `checks not run (none chosen)`.
- Each chosen check, and each separate test suite when the project has several, runs in its own background subagent started in one call; the main thread only collects.
- Every result is `pass`, `fail` with `file:line: <message>` lines, or `error: <reason>`; no code and no file is changed or written.
- A check with no command in `code-quality.md` or the repo asks once or is skipped with `check skipped: <name>, no command`; nothing is invented or installed.
- `implement`'s end question is unchanged, but the chosen checks run through `checks`, and `skills/implement/SKILL.md` no longer holds the command-discovery text.
- `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md` and `README.md` describe the skill. `review`, `test`, `security` and specs 01-15 are unchanged.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-16 | spec | Issue: #43 https://github.com/makuchpatryk/ai-flow/issues/43 | PR closes it: `Closes #43` (#40 stays open: hook not in this spec) |
| 2026-12-16 | spec | Decision: skill name `checks` | issue suggested it; not asked |
| 2026-12-16 | spec | Decision: spec also rewires `implement` Finish to call `checks` | user chose "Also rewire implement"; hook of #40 stays out |
| 2026-12-16 | spec | Decision: `checks` writes no file, no task folder, no log | user chose "Never write files" (issue allowed an optional summary in the task folder) |
| 2026-12-16 | spec | Decision: subagents use the session model | user chose "Session model" |
| 2026-12-16 | spec | Decision: commands are resolved by the main thread before subagents start; subagents never ask | default chosen by planning; not asked |
| 2026-12-16 | spec | Decision: tests split only when project config shows separate suites; never by guessing | default chosen by planning; not asked |
| 2026-12-16 | spec | Decision: workspace = current checkout unless the caller (`implement`) passes a path | default chosen by planning; not asked |
| 2026-12-16 | spec | Decision: no new GitHub issue; #43 already exists | default chosen by planning; not asked |
| 2026-12-16 | implementation | Decision: workspace: feature branch | `feature/16-checks-skill` from `main` HEAD |
| 2026-12-16 | implementation | Decision: stops: only when something comes up | |
| 2026-12-16 | implementation | Step 1 done | skills/checks/SKILL.md |
| 2026-12-16 | implementation | Steps 2-4 done | skills/implement/SKILL.md |
| 2026-12-16 | implementation | Steps 5-8 done | docs/IDEA.md, docs/workflow/skills.md, docs/workflow/cycle.md, README.md |
| 2026-12-16 | implementation | Step 9 done: greps consistent, review/test/security and specs 01-15 untouched | |
