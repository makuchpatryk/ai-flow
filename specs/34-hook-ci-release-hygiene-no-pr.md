# 34 — Hook, CI, release, repo hygiene and commit-pr without a PR

Source: `specs/00-audit.md` (M2, M3, M4, M5, M6, M7; C6 dropped), `hooks/block-checks.sh`, `hooks/hooks.json`, `tests/hook.sh`, `tests/run.sh`, `tests/lint-skills.sh`, `.github/workflows/*.yml`, `skills/commit-pr/SKILL.md`, `evals/README.md`, `evals/implement-hook/`, `README.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md`, `.gitignore`, `.claude/skills/ai-flow-*`.

## Goal
Close the open medium items of the audit in one change: the hook matches check commands more precisely, the release process puts the right version under the tag, CI gets `shellcheck`, the demo media leave the repo, the meta skills enter git, `commit-pr` works without GitHub, and the interview skills `planning` and `biz-analysis` get evals.

## Behavior

### M3 — hook (`hooks/block-checks.sh`, `tests/hook.sh`)
- A check command blocks only when the runner is the **first word of a sub-command** (sub-commands are split on `&&`, `||`, `;`, `|` and newlines, as today). Allowed before the runner: `VAR=value` assignments, `time`, `npx`, `bunx`, `pnpm exec`, `pnpm dlx`, `yarn exec`, and a path prefix such as `./node_modules/.bin/`.
- So `git commit -m "fix npm test"`, `echo pytest` and `grep -r jest .` no longer block.
- The same start anchor applies to the commands the project names in the lock (`command:` lines): the sub-command starts with the lock command (today: substring anywhere).
- Runners added to the built-in list: `npm|pnpm|yarn|bun run type-check` (next to `typecheck`), `bun test`, `vue-tsc`, `node --test`, `deno test`, `deno lint`, `mvn test`, `./gradlew test`, `gradle test`, `dotnet test`, `rspec`, `pyright`, `golangci-lint`, `biome check`, `biome lint`, `python -m pytest`, `ruff check`.
- The common path (no lock) still runs builtins only, no external command.

### M4 — release (`.github/workflows/`)
- New process: **bump by PR, then tag.** `bump-version.yml` runs on `workflow_dispatch` with input `version` (`X.Y.Z`), creates branch `chore/bump-<X.Y.Z>` from `main`, sets `.claude-plugin/plugin.json` `version`, commits `chore: bump plugin version to X.Y.Z`, pushes the branch and opens a PR (`gh pr create`) with no attribution line. It never pushes to `main`.
- The workflow needs the repo setting "Allow GitHub Actions to create and approve pull requests". A PR opened with `GITHUB_TOKEN` does not start the `Tests` workflow: the user closes and reopens it, or pushes an empty commit, if checks are required. This is written in the workflow header and in the README.
- The tag `vX.Y.Z` is created by the user after the PR is merged. A second workflow job (or file) runs on tag push `v[0-9]+.[0-9]+.[0-9]+` and only **checks** that the tag equals the `version` in `plugin.json` at that commit; a mismatch fails the run with a message. It writes nothing.
- `actions/checkout` and `actions/setup-node` are pinned to a commit SHA with the version in a comment (`# v4`), in both workflows.

### M5 — media (`docs/assets/`, `README.md`, `.gitignore`)
- `docs/assets/ai-flow-demo.gif` and `.mp4` are removed from the index (`git rm --cached`), the local files stay, the two `.gitignore` lines stay. The history keeps them (no history rewrite, no force push).
- The two files are attached as assets to a GitHub Release with tag `media` (not `vX.Y.Z`, so the version workflows ignore it, marked pre-release, not "latest"). `README.md` points the GIF `<img>` and the MP4 link to `https://github.com/makuchpatryk/ai-flow/releases/download/media/<file>`.
- Creating the release is an outward-facing step: `implement` asks before it runs.

### M7 — meta skills in git (`.gitignore`)
- `.gitignore` changes `.claude/` to `.claude/*` plus `!.claude/skills/`. `.claude/skills/ai-flow-planning/` and `.claude/skills/ai-flow-implementation/` are tracked. `settings.local.json`, `worktrees/` and anything else under `.claude/` stay ignored. `CLAUDE.md` is unaffected.

### M2 — `commit-pr` without a PR (`skills/commit-pr/SKILL.md`)
- New optional flag `--no-pr`, and an automatic fallback. **No-PR mode** = no issue step, no `gh pr create`, no `Closes` line; everything else is unchanged (task folder, workspace, `git-rules.md`, branch question, commit plan, `commit-pr/log.md` inside the commits, never `--no-verify`).
- Entered when: `--no-pr` is given, or the precondition "GitHub remote" or "`gh` installed and authenticated" fails. In the failure case the skill says what is missing and asks one `AskUserQuestion`: `Commit without a PR (Recommended)` / `Stop`. With `--no-pr` there is no question.
- A saved `issue:` line in `commit-pr/info.md` is ignored in this mode (not verified, not removed, not shown). Log rows: `mode: no PR (<reason>)`, no `issue` rows.
- Push: if the repo has a remote (any host), the skill pushes the work branch with upstream, no force, no question (user decision). With no remote it only commits.
- The closing summary says no PR was opened and that the user opens it by hand where needed; it keeps the tree-state and no-merge lines.
- The preconditions "git repository", `git-rules.md` and "something to ship" stay in both modes. A PR is never opened from the default branch (existing rule), and in no-PR mode a commit on the default branch follows `git-rules.md` as it already does.
- Docs say it: `README.md` skill table row, `docs/workflow/skills.md`, `docs/workflow/cycle.md` where they describe `commit-pr` and its `gh` need, and the skill `description` (still ≤ 300 characters).

### M6 — CI and evals
- **shellcheck.** New `tests/shellcheck.sh` runs `shellcheck` over `hooks/*.sh`, `tests/*.sh` and `evals/*/fixture.sh`. No `shellcheck` in PATH: print `SKIP` and pass, unless `AI_FLOW_REQUIRE_SHELLCHECK=1` (set in the `Tests` workflow), then fail. `tests/run.sh` runs it as a fourth check. Findings are fixed in this spec (a documented `# shellcheck disable=` only with a reason).
- **Lint.** The description length limit is already checked (300, `tests/lint-skills.sh`); the audit claim is outdated and the item is closed as such. The identity of copied paragraphs is no longer needed since the shared parts moved to `skills/_shared/` (spec 28). Lint gets two new checks: `commit-pr` mentions `--no-pr`; `.gitignore` tracks `.claude/skills/` (no `.claude/` line that hides it).
- **Evals** (local, not in CI; the answers are in the prompt as in `implement-hook`): new cases `planning` and `biz-analysis`.
  - `planning`: fixture repo with `.ai-flow/` and a small task description; the skill writes `tech-analysis/plan.md` in the spec format (Goal, Behavior, steps as `- [ ]`, Done when) and `tech-analysis/log.md`; writes no code, no commit, no push.
  - `biz-analysis`: fixture with `.ai-flow/`; the skill writes `analysis.md` and `log.md` in a new numbered task folder `NN-name`; writes no code, no commit, no push.
  - `evals/README.md` table lists both. Cost is not measured in this spec.

### C6
- Dropped by decision: the skill stays `docs`. The audit marks it `won't fix`.

## Steps
1. [x] `hooks/block-checks.sh`: anchor the built-in regex and the lock-command match to the start of the sub-command (allowed prefixes as in Behavior), and add the new runners to the built-in list. Keep builtins only on the no-lock path.
2. [x] `tests/hook.sh`: add cases: each new runner blocks; `git commit -m "fix npm test"`, `echo pytest`, `grep -r jest .` allow; prefixed forms block (`CI=1 npm test`, `npx vitest`, `./node_modules/.bin/jest`, `pnpm exec eslint`); a lock command inside a quoted argument allows; all earlier cases still pass.
3. [x] `tests/shellcheck.sh`: new script (SKIP without `shellcheck` unless `AI_FLOW_REQUIRE_SHELLCHECK=1`); wire it into `tests/run.sh`; fix what `shellcheck` reports in `hooks/`, `tests/` and `evals/*/fixture.sh`. If `shellcheck` is not installed locally, say so and ask the user to install it before this step.
4. [x] `.github/workflows/tests.yml`: set `AI_FLOW_REQUIRE_SHELLCHECK: "1"` in the test step (an `apt` install step only if the runner lacks `shellcheck`); pin `actions/checkout` and `actions/setup-node` to a SHA (look the SHAs up with `gh api repos/actions/<name>/git/ref/tags/v4`), version in a comment.
5. [x] `.github/workflows/bump-version.yml`: rewrite as `workflow_dispatch` with `version` input that opens the bump PR on branch `chore/bump-<version>` (validate `X.Y.Z`, refuse when `plugin.json` is already at that version, never push to `main`); add the tag-check job or a new `check-version.yml` on tag push; pin actions to SHAs; header comment names the repo setting and the Tests-do-not-run note.
6. [x] `README.md` and `docs/`: describe the release steps (dispatch, merge, tag) where releases are mentioned (a short "Release" note in README or `docs/workflow/`); the repo setting; fix `README.md` lines about the hook tests if they mention the count of checks.
7. [x] `.gitignore`: `.claude/*` and `!.claude/skills/`; `git add .claude/skills` shows the two meta skills (check `git status`; nothing else under `.claude/` appears). Do not commit.
8. [x] Media: `git rm --cached docs/assets/ai-flow-demo.gif docs/assets/ai-flow-demo.mp4`. Ask the user, then run `gh release create media --prerelease --title "media" --notes "Demo media for the README"` with both files as assets (`--latest=false`). Update the two links in `README.md` to the release URLs and check them with `curl -sIL` (HTTP 200).
9. [x] `skills/commit-pr/SKILL.md`: add `--no-pr` and the automatic fallback: invocation line, preconditions (GitHub remote and `gh` become conditions of the PR mode, with the `Commit without a PR / Stop` question), Issue and Push-and-PR sections skipped in no-PR mode, push when any remote exists, Log row `mode: no PR (<reason>)`, closing summary line. Shorten the description if needed (≤ 300 characters). `SKILL.md` stays ≤ 22000 bytes (lint check 8); if it would not, move the new mode text to `skills/commit-pr/references/` and link it.
10. [x] `README.md` skill table row for `commit-pr`, `docs/workflow/skills.md` and `docs/workflow/cycle.md`: mention the no-PR mode and `--no-pr`.
11. [x] `tests/lint-skills.sh`: add the two checks (`commit-pr` mentions `--no-pr`; `.gitignore` does not hide `.claude/skills/`) and update the header list.
12. [x] `evals/planning/` and `evals/biz-analysis/`: `case.yaml`, `fixture.sh`, `prompt.md` (answers inside, no questions needed) and `graders/*.md` (skill fired, plan/analysis file with the right shape, log written, no code change, no commit or push). Add both to the table in `evals/README.md`.
13. [x] Run `tests/run.sh` (all four checks pass). Run the two new evals once (`tests/evals.sh --case planning`, `--case biz-analysis`) and report the scores; ask before running if the cost matters.
14. [x] `specs/00-audit.md`: statuses M2, M3, M4, M5, M7 `done (spec 34, #<n>)`, M6 `partly done (spec 34, #<n>)` with the open part named (evals for `test`, `security` and full `commit-pr`), C6 `won't fix (decision)`; recommended order line 10 and the Event log row; update the M3 note "partly addressed".

## Done when
- `git commit -m "fix npm test"` and `echo pytest` are allowed while a lock exists; `CI=1 npm test`, `npx vitest`, `dotnet test`, `deno test` and the other new runners are blocked; `tests/hook.sh` passes.
- `tests/run.sh` runs four checks and passes; CI fails when `shellcheck` is missing or reports an error.
- `bump-version.yml` opens a bump PR and never pushes to `main`; pushing a tag whose version differs from `plugin.json` fails the tag check; both workflows pin actions to SHAs.
- The two demo files are not in `git ls-files`, the `media` release has both, and the README links return HTTP 200.
- `git status` shows `.claude/skills/ai-flow-*` as trackable and no other `.claude/` path.
- `/ai-flow:commit-pr --no-pr` commits (and pushes when a remote exists) with no issue and no PR; without GitHub or `gh` the skill offers the same mode in one question.
- Evals `planning` and `biz-analysis` exist and each scores at least 0.8 in a local run.
- The audit file shows M2, M3, M4, M5, M7 done, M6 partly done and C6 won't fix.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-21 | spec | Decision: scope: all open items in one spec | M2, M3, M4, M5, M6, M7 (C6 dropped below) |
| 2026-12-21 | spec | Decision: M3 false positives: anchor to the start of the sub-command | also for the lock commands |
| 2026-12-21 | spec | Decision: M3 runners: the full list from the audit plus bun, python -m pytest, ruff check, deno lint | |
| 2026-12-21 | spec | Decision: M4 release: bump by PR, then tag; tag workflow only checks | bump workflow opens a PR via `workflow_dispatch` |
| 2026-12-21 | spec | Decision: M4 PR author: `GITHUB_TOKEN` | repo setting needed; Tests do not start on the bot PR |
| 2026-12-21 | spec | Decision: M4 pin actions to SHA in both workflows | |
| 2026-12-21 | spec | Decision: M5 media: GitHub Release with tag `media` | history not rewritten |
| 2026-12-21 | spec | Decision: M7: track only `.claude/skills/` | `.claude/*` plus `!.claude/skills/` |
| 2026-12-21 | spec | Decision: M2 mode: automatic fallback plus `--no-pr` flag | one question `Commit without a PR / Stop` on fallback |
| 2026-12-21 | spec | Decision: M2 push: always push when any remote exists | no question, no force |
| 2026-12-21 | spec | Decision: C6: keep the name `docs` | won't fix |
| 2026-12-21 | spec | Decision: M6 evals: `planning` and `biz-analysis` only | `test`, `security` and full `commit-pr` stay open |
| 2026-12-21 | spec | Decision: M6 shellcheck: new check in `tests/run.sh`, required in CI | |
| 2026-12-21 | spec | GitHub issue created | issue: #83 https://github.com/makuchpatryk/ai-flow/issues/83 |
| 2026-12-21 | implementation | Decision: workspace: feature branch | feature/34-hook-ci-release-hygiene-no-pr from main |
| 2026-12-21 | implementation | Decision: stops: only when something comes up | |
| 2026-12-21 | implementation | Step 1 done | hooks/block-checks.sh |
| 2026-12-21 | implementation | Step 2 done (54 cases ok) | tests/hook.sh |
| 2026-12-21 | implementation | Blocked: step 3 needs `shellcheck`, not installed locally | |
| 2026-12-21 | implementation | Step 3 done (shellcheck 0.9.0; 2 documented disables) | tests/shellcheck.sh, tests/run.sh, hooks/block-checks.sh, tests/hook.sh |
| 2026-12-21 | implementation | Step 4 done (ubuntu-latest ships shellcheck, no apt step) | .github/workflows/tests.yml |
| 2026-12-21 | implementation | Step 5 done (tag check in new check-version.yml) | .github/workflows/bump-version.yml, check-version.yml |
| 2026-12-21 | implementation | Step 6 done (Release section, tests line) | README.md |
| 2026-12-21 | implementation | Step 7 done (only the two meta skills show; not committed) | .gitignore |
| 2026-12-21 | implementation | Step 8 done (user approved release; both links HTTP 200) | README.md, release `media` |
| 2026-12-21 | implementation | Step 9 done (SKILL.md 14456 bytes, description 226 chars) | skills/commit-pr/SKILL.md |
| 2026-12-21 | implementation | Step 10 done | README.md, docs/workflow/skills.md, docs/workflow/cycle.md |
| 2026-12-21 | implementation | Step 11 done (lint checks 12, 13; negative test ok) | tests/lint-skills.sh |
| 2026-12-21 | implementation | Step 12 done (cases planning, biz-analysis; table updated) | evals/planning/, evals/biz-analysis/, evals/README.md |
| 2026-12-21 | implementation | Step 13 partly done: `tests/run.sh` passes (4 checks); eval `planning` 1.00 with plugin (0.64 without, $0.63); eval `biz-analysis` not run (user chose planning only) | tests/run.sh, evals/planning |
| 2026-12-21 | implementation | Step 14 done (PR number not known yet: statuses say `PR pending`) | specs/00-audit.md |
| 2026-12-21 | implementation | Note: spec said the two `.gitignore` lines for the media stay, but they did not exist; added them so the untracked local files stay out of git | .gitignore |
| 2026-12-21 | implementation | Eval `biz-analysis` run: 1.00 with plugin (0.70 without, $0.58); step 13 complete | evals/biz-analysis |
| 2026-12-21 | implementation | Decision (user): remove the release tag check workflow; spec Done-when item "pushing a tag whose version differs ... fails the tag check" no longer applies | check-version.yml removed, README and bump-version.yml updated |
