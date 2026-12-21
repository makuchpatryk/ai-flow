# 00 — Audit ai-flow v2.2.1: main report

Source: whole repo at `cbba342` (v2.2.1), read on 2026-12-20: `skills/*/SKILL.md` (13 skills), `hooks/`, `tests/`, `evals/`, `.github/workflows/`, `docs/workflow/`, `docs/IDEA.md`, `README.md`, `libs/`, `specs/01-22`.

## Goal
One place for the audit of the framework: what is wrong, what is costly, what can be better, ordered by importance. Each item has a status and, when it is planned, a link to its spec. This file is the index: it is updated when an item gets a spec or is done. Items are not implemented here.

## How to read it
- Severity: **critical** (broken path or wrong behavior), **important** (token and time costs, bottlenecks), **medium** (inconsistencies, gaps), **cosmetic**.
- Each item: where (`file:line`), what is wrong, the fix proposed in the audit.
- Status: `open`, `spec NN` (planned in that spec), `done`.
- Items marked *unverified* were not checked by running code; they are claims from reading the source.

## Recommended order
1. K3 + K4 (hook): spec 23, issue #60: done (PR #61).
2. K1, K5, K6 (`commit-pr`): spec 24, issue #62: done (PR #63).
3. W3 + W4 (skill descriptions, `disable-model-invocation`): spec 25, issue #64: done (PR #65).
4. W9 (`/clear` advice in snippets): spec 26, issue #66: done (PR #67).
5. K2 (worktree): spec 27, issue #68: done (PR #69).
6. W5 + W6 (remove `E<n>` counter, shared parts in `skills/_shared/` and references), with C1, C2, C5: spec 28, issue #70: done (PR #71).
7. W1 (spec 29, issue #72: done, PR #73), W2 (spec 30, issue #74: done, PR #75), W8 and W12 (spec 31, issue #77: done, PR #78).
8. W7, W10, W11: spec 32, issue #79: done (PR #80).
9. M1, M8, C3 and C4: spec 33, issue #81: done (PR #82).
10. M2, M3, M4, M5, M6 (partly), M7 and C6 (won't fix): spec 34, issue #83: done (PR pending).
11. The rest.

## Status overview

| Item | Area | Status |
| --- | --- | --- |
| K1 | `commit-pr` blocks tasks without `plan.md` | done (spec 24, #63) |
| K2 | worktree mode broken in 3 skills | done (spec 27, #69) |
| K3 | hook runs `jq` and forks on every Bash call | done (spec 23, #61) |
| K4 | stale lock blocks checks for the whole session | done (spec 23, #61) |
| K5 | `commit-pr` creates a public issue without asking | done (spec 24, #63) |
| K6 | `commit-pr` contradicts itself on a failed hook | done (spec 24, #63) |
| W1 | fix loop too expensive for small fixes | done (spec 29, #73) |
| W2 | "one question per call" multiplies cost | done (spec 30, #75) |
| W3 | skill descriptions always in context | done (spec 25, #65) |
| W4 | trigger word collisions | done (spec 25, #65) |
| W5 | `E<n>` counter costly and unused | done (spec 28, #71) |
| W6 | skills too long, same blocks copied | done (spec 28, #71) |
| W7 | Headroom built into `implement` core | done (spec 32, #80) |
| W8 | checks run in four places, two styles | done (spec 31, #77, PR #78) |
| W9 | no advice to run each stage in a fresh session | done (spec 26, #67) |
| W10 | repo scan repeated on resume; second model re-explores | done (spec 32, #80) |
| W11 | `docs-init` forbids reading the repo | done (spec 32, #80) |
| W12 | audits look only at uncommitted changes | done (spec 31, #77, PR #78) |
| M1 | severity names differ between audits | done (spec 33, #81, PR #82) |
| M2 | `commit-pr` works only with GitHub | done (spec 34, #83, PR pending) |
| M3 | hook regex misses runners and gives false positives | done (spec 34, #83, PR pending) |
| M4 | `bump-version` workflow order and branch protection | done (spec 34, #83, PR pending) |
| M5 | 22 MB of media in the repo | done (spec 34, #83, PR pending) |
| M6 | eval gaps and missing `shellcheck` in CI | partly done (spec 34, #83, PR pending); open: evals for `test`, `security` and full `commit-pr` |
| M7 | meta skills in `.claude/` not in git | done (spec 34, #83, PR pending) |
| M8 | language defaults differ between skills | done (spec 33, #81, PR #82) |
| C1, C2, C5 | cosmetic | done (spec 28, #71) |
| C3, C4 | cosmetic | done (spec 33, #81, PR #82) |
| C6 | cosmetic | won't fix (decision) |

## Critical

### K1. A task made from a description cannot go through `commit-pr`
- `implement` with a description creates a folder without `tech-analysis/plan.md`, then suggests `/ai-flow:commit-pr <task>` (`skills/implement/SKILL.md`, "Finish", snippets).
- `commit-pr` refuses a folder without `plan.md` (`skills/commit-pr/SKILL.md`, "Task folder").
- The same happens to "New task" in `review`, `test` and `security`.
- **Fix:** `commit-pr` takes the title and body from `plan.md`, and when it is missing from the `task description` row of the log. Without a description it asks.
- Status: **done** (spec 24, issue #62, PR #63).

### K2. Worktree mode is broken in several places
- `checkers` without a workspace path runs tests in the main checkout, so it tests the wrong code. The snippet from `implement` does not pass the workspace (`skills/checkers/SKILL.md`, "Parameter"; `implement` snippets).
- `commit-pr` never reads `Decision: workspace`. It commits from the current directory, while the changes are in the worktree.
- `implement` copies only the source file and `implement/log.md` into the worktree (`implement`, "Workspace"). If `.ai-flow/tasks/` is not committed, the worktree lacks `analysis.md`, `tech-analysis/log.md` and `fix-*.md`. `review`, `test`, `security` and fix planning then read an incomplete folder.
- Two diverging copies of the task folder; merge conflicts in the `log.md` files.
- **Fix:** one source of truth for `.ai-flow/tasks/`: always the main checkout, absolute path. Worktree only for code. `checkers` and `commit-pr` take the task folder and read the workspace from it.
- Status: **done** (spec 27, issue #68, PR #69). The fix went the other way than proposed above: after `implement` starts, the worktree copy of the whole task folder is the source of truth (the PR commits it from the worktree branch).

### K3. The hook runs `jq` and forks on every Bash call, in every project
- Status: **done** (spec 23, issue #60, PR #61).
- The hook runs on every Bash and Skill call in every project, including projects without `.ai-flow/` (`hooks/hooks.json`, matcher `Bash|Skill`).
- Without `jq` it exits 1 before it reads the lock, so a warning appears on every command (`hooks/block-checks.sh:7-10`).
- With `jq` present, each Bash call still forks `cat`, `jq` (twice for `session_id` and `tool_name`), `sed` and `grep` before it checks whether a lock exists (`hooks/block-checks.sh:12-14, 25`).
- **Fix (spec 23):** builtins only on the common path; no `jq` at all (bash JSON decoder); lock as plain text.

### K4. A stale lock blocks checks for the whole session
- Status: **done** (spec 23, issue #60, PR #61).
- The lock belongs to `session_id` (`implement`, "Checks are blocked until implement is done"). If a run is abandoned (Esc, compaction, a run that was dropped), nothing removes the lock, and checks stay blocked in that session with no way out in the skill.
- *Unverified:* whether `claude --resume` keeps the same `session_id`. The spec does not depend on it: the lock now expires.
- **Fix (spec 23):** the lock expires after 2 hours without an update; `implement` refreshes it; the block message names the lock path.

### K5. `commit-pr` creates a public GitHub issue without asking
- `skills/commit-pr/SKILL.md`, "Issue", step 3: `gh issue create` from the text of `plan.md`.
- That publishes internal details of the plan on the public repo, with no confirmation.
- **Fix:** show the title and body, then ask: create (Recommended) / edit / skip.
- Status: **done** (spec 24, issue #62, PR #63).

### K6. `commit-pr` contradicts itself on a failed hook
- "If a hook fails, fix the cause and make a new commit" (`skills/commit-pr/SKILL.md`, "Commits", step 4) means editing code. The same skill says "No code edits" (Writes).
- **Fix:** a failed hook stops the skill; show the error and ask the user, or send them to `implement`.
- Status: **done** (spec 24, issue #62, PR #63).

## Important

### W1. The fix loop is too expensive for small fixes
- A typo or a type error found by `checkers` goes through the whole path: `planning` (start group, docs check, repo scan with confirmation, interview, close gate, model choice), then `fix-*.md`, `implement`, `checkers`, `review`. That is often 10 or more `AskUserQuestion` turns for one line of code.
- **Fix:** a fast path, e.g. `implement <task folder> "<description>"` adds a one-step fix to an existing task (today a description always creates a new folder, `implement`, "New task folder"). Or `checkers` offers "Fix now as one step / Plan it".
- Status: **done** (spec 29, issue #72, PR #73). Chosen: `implement <task folder> "<description>"`, one step in the existing task, record only in `implement/log.md`, only `checkers` afterwards.

### W2. "One question per call" multiplies the cost
- Each question is a full turn with the whole context: the skill text (about 7k tokens for `planning`), docs, scan and Q&A. Deep mode is 20-40 turns, even with the prompt cache.
- **Fix:** in Light mode allow a bundle of up to 4 independent questions from one area (`AskUserQuestion` supports it). Deep stays one at a time.
- Status: **done** (spec 30, issue #74, PR #75). Light bundle in `biz-analysis` and `planning`; Deep, second-model questions, audits and `commit-pr` unchanged.

### W3. Skill descriptions are always in context
- The 13 descriptions are about 7.9k characters, roughly 2k tokens, loaded in every session and project. Longest: `explore` 868, `implement` 813 (it describes the Headroom report), `help` 686.
- **Fix:** shorten each description to about 200 characters (what it does and when). Add `disable-model-invocation: true` to `init`, `implement`, `commit-pr` and `docs-init`: they have side effects, and auto-triggering on "open a PR" is risky. Their descriptions then stay out of context.
- Status: **done** (spec 25, issue #64, PR #65).

### W4. Trigger collisions
- `docs-init` and `docs` both match the word "docs".
- `test` matches "test" and "tests"; `checkers` matches "run tests". "Run tests" is ambiguous.
- `review` collides with the built-in `/code-review`.
- **Fix:** unique phrases in descriptions, no bare common words.
- Status: **done** (spec 25, issue #64, PR #65).

### W5. The `E<n>` counter is costly and nothing reads it
- Before every log row each skill reads all `*/log.md` of the task (`docs/workflow/files.md`, "Log"; the same paragraph in seven skills).
- No skill ever reads `E<n>` back. The counter is written and never used.
- In a worktree with two copies of the logs the counter can diverge; two parallel sessions can race.
- **Fix:** remove `E<n>`. Minimum: read the logs once per stage and count in memory.
- Status: open.

### W6. Skills are too long and the same blocks are copied
- Sizes: `planning` 31 KB (about 7.7k tokens), `security` 23 KB, `implement` 23 KB, `test` 22 KB. The text stays in context through the whole interview.
- The same blocks are copied: the log section in seven skills; "New task folder" in five; "Where the code is" and the round rules in three audits; "Interview rules" and "Writes" (`planning` has "Writes" twice, lines 10 and 366).
- The copies already drift (see C1, C2).
- **Fix:** shared files in `skills/_shared/` (`log.md`, `task-folder.md`, `workspace.md`, `audit-rounds.md`) and progressive disclosure as in `explore`: fix-plan mode, the second model and the comparison, test contract examples and the Headroom report are loaded only when needed. Estimate: 30-40% fewer tokens per call.
- Status: open.

### W7. Headroom is built into the core of `implement`
- About 40 lines of instructions loaded on every run, a ToolSearch at start and an extra question at the end. This applies to users without Headroom too (`implement`, "Headroom baseline" and "Finish").
- **Fix:** a separate reference loaded only when the tool exists, or a helper skill.
- Status: **done** (spec 32, issue #79, PR #80). Chosen: `implement/references/headroom.md`, read only when `mcp__headroom__headroom_stats` is on the tool list; otherwise no call, question or row.

### W8. Checks live in four places, in two styles
- `checkers` runs them in background subagents. `review` (`skills/review/SKILL.md`, "Checks"), `test` and `security` run them in the foreground, so the test output lands in the main context.
- **Fix:** the audits delegate to `checkers`; a subagent returns only `pass` or `file:line`. The checker subagents can use a smaller model, since running a command and parsing the output does not need a large one.
- Status: **done** (spec 31, issue #77, PR #78). Chosen: `skills/_shared/checks.md` used by `checkers`, `review`, `test` and `security`; every check, coverage run and scanner is a background `haiku` subagent that answers `pass`, `file:line: <message>` or `error: <reason>`.

### W9. No advice to start each stage in a fresh session
- All state is in files, but a full cycle in one session carries the instructions of all skills plus the history, about 35k tokens of instructions alone.
- **Fix:** add "`/clear`, then: ..." to the closing snippets. Cheap and a large cost saving.
- Status: **spec 26 (#66)**, implemented, PR pending.

### W10. Repo scan repeats on resume; the second model explores again
- `planning` (scan on resume) and `biz-analysis` (app scan on resume) read the repo again (`skills/planning/SKILL.md`, "Repo scan", Rules; `skills/biz-analysis/SKILL.md`, "App scan", Rules).
- The second model in `planning` explores the repo on its own (`skills/planning/SKILL.md`, "Second model").
- **Fix:** store the confirmed summary with the HEAD SHA in `internal-state`; rescan only when HEAD or files in scope change. Give the second model the scan's file list instead of letting it search from zero.
- Status: **done** (spec 32, issue #79, PR #80). Chosen: `.ai-flow/internal-state/scans/<task>-<skill>.md` (`_shared/scan-cache.md`); same `HEAD` and unchanged files = reuse without a question; second model gets summary and file list.

### W11. `docs-init` forbids reading the repo
- `skills/docs-init/SKILL.md`, "Interview rules": "Content comes from the interview only." In an existing project the user has to type the stack, layout and linter that are visible in `package.json` or the config. That breaks the rule "never ask what the repo already shows", which other skills follow.
- **Fix:** scan, propose, confirm (as `planning` does). Keep `git-rules` without suggestions on purpose.
- Status: **done** (spec 32, issue #79, PR #80). Chosen: question by question, the repo value as the first `(Recommended)` option; reads manifests, config and tree, for `deploy` only CI and Docker files, never secrets.

### W12. Audits look only at uncommitted changes by default
- `review`, `test`, `security` and `docs` default to `git status` plus `git diff` (`skills/review/SKILL.md`, "Where the code is"). If something is committed in between, the audit sees nothing.
- **Fix:** `implement` records `base: <sha>` with `Decision: workspace`; audits take `base..HEAD` plus uncommitted changes.
- Status: **done** (spec 31, issue #77, PR #78). Chosen: a separate plain row `base: <sha>` (not an addition to the `Decision: workspace` Result); audits and the `docs` task-folder form read `git diff <sha>` plus untracked files, with the uncommitted scope as fallback.

## Medium

- **M1. Severity names differ.** `review` uses `important / minor / cosmetic`; `test` and `security` use `High / Medium / Nice to have`. Default fix-list choices differ too. Unify.  Status: **done** (spec 33, issue #81, PR #82): `review` uses High / Medium / Nice to have; old reports are read with the old labels.
- **M2. `commit-pr` works only with GitHub** (`gh` is required and blocks everything else). Consider a mode "commit and push without a PR". Status: **done** (spec 34, issue #83, PR pending): `--no-pr` and an automatic fallback.
- **M3. Hook regex gaps and false positives.** Missed: `npm run type-check`, `vue-tsc`, `node --test`, `deno test`, `mvn test`, `./gradlew test`, `dotnet test`, `rspec`, `pyright`, `golangci-lint`, `biome`. False positive: a substring match on the lock commands, e.g. `git commit -m "... npm test ..."`. *Spec 23 moved the regex to bash; spec 34 anchors the match to the start of the sub-command (also for lock commands) and adds the missing runners.* Status: **done** (spec 34, issue #83, PR pending).
- **M4. `bump-version` workflow.** The tag is created before the bump, so `plugin.json` under the tag has the old version. A direct push to `main` fails under branch protection. Actions are not pinned to a SHA, which the `security` skill itself would flag (Medium). Status: **done** (spec 34, issue #83, PR pending): bump by PR, then tag; actions pinned. The tag check workflow was removed later (user decision).
- **M5. Media in the repo.** GIF and MP4, 22 MB together, copied into the plugin cache with every version. In this environment `~/.claude/plugins/cache/ai-flow` is 109 MB (five versions). Move them to a GitHub Release or user attachments. Status: **done** (spec 34, issue #83, PR pending): untracked, on the `media` release; history keeps them.
- **M6. Eval and CI gaps.**
  - The interview skills (`biz-analysis`, `planning`), `test`, `security` and a full `commit-pr` have no evals, because the eval runs have no `AskUserQuestion`. They can be run with the answers in the prompt, as `implement-hook` does.
  - No `shellcheck` for the hook in CI. Done (spec 34): `tests/shellcheck.sh`, required in CI.
  - Lint does not check the description length limit or the identity of shared paragraphs, although spec 12 required it. Closed (spec 34): the length limit is already checked; the shared parts moved to `skills/_shared/`.
  - Status: **partly done** (spec 34, issue #83, PR pending): evals `planning` and `biz-analysis` added. Open: evals for `test`, `security` and a full `commit-pr`.
- **M7. Meta skills in `.claude/skills/ai-flow-*` are not in git** (`.gitignore` has `.claude/`). They are lost with the disk. Status: **done** (spec 34, issue #83, PR pending): `.claude/*` plus `!.claude/skills/`.
- **M8. Language defaults differ.** `init` and `docs-init` default to English for a Polish user; `biz-analysis` and `planning` use the language of the description; `commit-pr` uses the user's language. Docs in English, analyses in Polish.  Status: **done** (spec 33, issue #81, PR #82): English stays for `init` and `docs-init`; the rule per skill is written once in `docs/workflow/skills.md`.

## Cosmetic

- **C1.** `skills/test/SKILL.md` (line 215) uses `fix-tests-1.md` as the example; `planning` names the files `fix-test-…` (`skills/planning/SKILL.md`, "Fix file").
- **C2.** The audits look for `→ <fix file>` (`skills/review/SKILL.md` line 64, same in test and security); `planning` writes ` -> ` in ASCII (`skills/planning/SKILL.md`, "Ticking the reports"). It works today because the model smooths it over, but it is an easy way to a wrong match.
- **C3.** `README.md:108`: "`docs code-quality`, `docs git-rules`" uses the old name from before the rename. Today those words would run the `docs` checker instead of `docs-init`.  Status: **done** (spec 33, issue #81, PR #82).
- **C4.** `README.md` (section Tests) says "model-based evals come in a later spec", but the evals exist. `evals/README.md` lists 7 cases; the folder has 7 case folders.  Status: **done** (spec 33, issue #81, PR #82).
- **C5.** `implement` repeats the `--checks` rule (lines 14 and 25). The "Writes" section of `planning` appears twice.
- **C6.** The skill name `docs` is easy to confuse with the `.ai-flow/docs/` folder and with `docs-init`. A name like `docs-check` would be clearer. The rename was recent, so this is only a note. Status: **won't fix** (decision, spec 34): the skill stays `docs`.

## Open questions for the author
- K4: does `claude --resume` keep the `session_id`? Spec 23 does not depend on the answer, but the documentation should say which case it is.
- W1: answered, yes: a one-step fix is wanted (spec 29).
- W12: answered, yes: `base: <sha>` is the audit base, as a separate row (spec 31).

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | audit | Audit written from the repo at `cbba342` | this file |
| 2026-12-20 | audit | K3 and K4 taken to spec 23 | `specs/23-hook-without-jq-and-stale-lock.md`, issue #60 |
| 2026-12-20 | audit | K3 and K4 done: spec 23 merged | PR #61, `91afd7a` |
| 2026-12-20 | audit | K1, K5 and K6 taken to spec 24 and implemented | `specs/24-commit-pr-fixes.md`, issue #62, PR pending |
| 2026-12-20 | audit | W3 and W4 taken to spec 25 and implemented | `specs/25-skill-descriptions.md`, issue #64, PR pending |
| 2026-12-20 | audit | K1, K5 and K6 merged: spec 24 | PR #63, `1e174e8` |
| 2026-12-20 | audit | W3 and W4 implemented, PR open | spec 25, issue #64, PR #65 |
| 2026-12-20 | audit | W3 and W4 merged: spec 25 | PR #65 |
| 2026-12-20 | audit | W9 taken to spec 26 and implemented | `specs/26-clear-advice-in-snippets.md`, issue #66, PR #67 |
| 2026-12-20 | audit | W9 merged: spec 26 | PR #67, `a325167` |
| 2026-12-20 | audit | K2 taken to spec 27 and implemented | `specs/27-worktree-mode-fixes.md`, issue #68, PR pending |
| 2026-12-20 | audit | K2 merged: spec 27 | PR #69, `65bbd11` |
| 2026-12-20 | audit | W5, W6, C1, C2 and C5 taken to spec 28 and implemented | `specs/28-remove-event-id-and-shared-parts.md`, issue #70, PR pending |
| 2026-12-20 | audit | W5, W6, C1, C2 and C5 merged: spec 28 | PR #71, `aaf4474` |
| 2026-12-20 | audit | W1 taken to spec 29 and implemented | `specs/29-fast-fix-step.md`, issue #72, PR pending |
| 2026-12-20 | audit | W1 implemented, PR open | spec 29, issue #72, PR #73 |
| 2026-12-21 | audit | W2 taken to spec 30 and implemented | `specs/30-light-question-bundles.md`, issue #74, PR #75 |
| 2026-12-21 | audit | W1 merged: spec 29 | PR #73, `ce99919` |
| 2026-12-21 | audit | W2 merged: spec 30 | PR #75, `82dd672` |
| 2026-12-21 | audit | W8 and W12 taken to spec 31 and implemented | `specs/31-audit-base-and-checks-subagents.md`, issue #77, PR #78 |
| 2026-12-21 | audit | W8 and W12 merged: spec 31 | PR #78, `a578749` |
| 2026-12-21 | audit | W7, W10 and W11 taken to spec 32 and implemented | `specs/32-headroom-reference-scan-cache-docs-init-scan.md`, issue #79, PR #80 |
| 2026-12-21 | audit | M1, M8, C3 and C4 taken to spec 33 and implemented | `specs/33-consistency-severity-docs-language.md`, issue #81, PR #82 |
| 2026-12-21 | audit | M2, M3, M4, M5, M6 (partly), M7 taken to spec 34 and implemented; C6 won't fix | `specs/34-hook-ci-release-hygiene-no-pr.md`, issue #83, PR pending |
