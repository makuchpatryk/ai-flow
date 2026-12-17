# 20 — Static evals: plugin validate, skill lint, hook tests

Source: user request 2026-12-17 (evals for the framework, split into three specs by layer), `hooks/hooks.json`, `hooks/block-checks.sh`, `skills/*/SKILL.md`, `README.md`, `docs/workflow/skills.md`, `.github/workflows/bump-version.yml` (CI style), `claude plugin validate` (Claude Code 2.1.352, checked to exit 0 with no login and no network use). Later layers: specs 21 (`claude plugin eval`) and 22 (end-to-end).

## Goal
Catch a broken plugin manifest, skill drift between `skills/`, README and docs, dead relative links, and a regression in the `implement` checks hook, on every PR, with zero model tokens.

## Behavior
- One entry point, `tests/run.sh`, runs three checks in order: `validate`, `lint-skills`, `hook`. It runs all three even if one fails, prints a summary per check, and exits 0 only when all pass.
- **`claude plugin validate .`** runs in CI and locally. A non-zero exit fails the check. Warnings are printed and do not fail (today the repo gets two warnings: marketplace description, and `CLAUDE.md` at plugin root; both are known and do not fail).
  - Locally, if `claude` is not in `PATH`, the check prints `skipped: claude not in PATH` and passes.
  - With `AI_FLOW_REQUIRE_CLAUDE=1` (set in CI) a missing `claude` fails the check, so CI never skips silently.
  - Needs no subscription login and no API key: verified with `HOME` pointing to an empty directory.
- **`lint-skills`** checks, for every `skills/<name>/SKILL.md`:
  1. The file starts with YAML frontmatter that has `name` equal to the folder name and a non-empty `description`.
  2. `<name>` appears in the skills table of `README.md` and in `docs/workflow/skills.md`.
  3. Every relative markdown link in `README.md`, `docs/**/*.md`, `skills/**/*.md` and `libs/*.md` points to a file that exists. Only the path part is checked (text after `#` is dropped). `http(s)://` and `mailto:` links are skipped.
  Each failure prints `file:line: message` and the check exits 1.
- **`hook`** runs `hooks/block-checks.sh` with JSON on stdin and asserts exit code and stderr. The hook path comes from `AI_FLOW_HOOK` (default `hooks/block-checks.sh`), so a mutated copy can be tested. Each case gets its own temp project dir (`mktemp -d`, removed after), with `CLAUDE_PROJECT_DIR` set to it.

  | Case | Lock file | Input | Expected |
  | --- | --- | --- | --- |
  | no lock | none | Bash `npm test` | exit 0 |
  | project command | `commands: ["npm test"]` | Bash `npm test` | exit 2, stderr has `Blocked` |
  | non-check command | lock | Bash `git status` | exit 0 |
  | chained with `&&` | lock | Bash `git status && npm test` | exit 2 |
  | chained with `;` and pipe | lock | Bash `echo hi; pytest -q` | exit 2 |
  | built-in runner, no project command | lock, `commands: []` | Bash `npm run lint` | exit 2 |
  | `go test` / `cargo test` | lock | Bash `go test ./...` | exit 2 |
  | checks skill | lock | Skill `checks` and `ai-flow:checks` | exit 2 both |
  | other skill | lock | Skill `review` | exit 0 |
  | bad session id | lock path would be `../x` | Bash `npm test` | exit 0, nothing read |
  | lock is not JSON | broken lock | Bash `npm test` | exit 1, not 2 |
  | jq missing | lock | `PATH=/nonexistent` | exit 1, warning on stderr |
  | empty input | lock | empty stdin | exit 0 |

  Exit codes: 0 allow, 2 block, 1 broken setup (never blocks work).

- **CI:** `.github/workflows/tests.yml` runs on `pull_request` and on `push` to `main`. It installs `@anthropic-ai/claude-code@2.1.352` with npm (pinned, so results do not move with releases), sets `AI_FLOW_REQUIRE_CLAUDE=1` and runs `tests/run.sh`. No API key, no model call. Node 22 on `ubuntu-latest`; `jq` is preinstalled there.
- Pure bash. No bats, no new dependency beyond `jq` (already required by the hook) and, in CI, the Claude Code CLI.

## Steps
1. [x] `tests/validate.sh`: if `claude` is missing, follow the skip / require rule above; otherwise run `claude plugin validate .` from the repo root, print its output, exit with its code. Use `env -i`-free invocation, no `HOME` override.
2. [x] `tests/lint-skills.sh`: implement rules 1-3 from Behavior. Read files with `awk`/`grep -n`/`sed` only, no parser dependency. Use `set -euo pipefail`. Output `file:line: message`.
3. [x] Run `tests/lint-skills.sh` once on the current repo. If it reports real doc drift (missing skill in README or `docs/workflow/skills.md`, or a dead link), fix that doc line in this PR and add one Event log row per fix. Do not loosen a rule to make it pass.
4. [x] `tests/hook.sh`: one function per row of the table in Behavior. Helper `run_case name lock_json input_json expected_exit expected_stderr_regex`. Print `ok` or `FAIL name: got <exit>, expected <exit>` and count failures. Honour `AI_FLOW_HOOK`.
5. [x] Mutation check for the hook test (not kept in the repo): copy `hooks/block-checks.sh` to the scratchpad, change `block()` to `exit 0`, run `AI_FLOW_HOOK=<copy> tests/hook.sh`, confirm it fails. Record the result in the Event log.
6. [x] `tests/run.sh`: run the three scripts in order, keep going after a failure, print a final `passed` / `failed: <names>` line, exit 1 if any failed. `chmod +x` all four scripts.
7. [x] `.github/workflows/tests.yml`: triggers as in Behavior; `permissions: contents: read`; steps: checkout, `npm install -g @anthropic-ai/claude-code@2.1.352`, `tests/run.sh` with `AI_FLOW_REQUIRE_CLAUDE=1`.
8. [x] README: add a short `## Tests` section after `## Install`: one command, `tests/run.sh`, and one sentence: the static checks cost no tokens; model-based evals come in a later spec.
9. [x] Do not change `hooks/block-checks.sh` or any skill behavior in this spec. If a hook case fails on the real hook, stop, report the failing case with its output to the user, and leave the case failing. It is a bug for its own spec, not a reason to weaken the test.
10. [x] Final check: `tests/run.sh` passes locally with `claude` on PATH; with `claude` removed from PATH it still passes (validate skipped); with `AI_FLOW_REQUIRE_CLAUDE=1` and no `claude` it fails. `git status` shows only the files listed here (plus any doc fix from step 3).

## Done when
- `tests/run.sh` exits 0 on the branch, with and without `claude` on PATH (the latter prints the skip line).
- The GitHub Action `tests` passes on the PR and runs no model call (no `ANTHROPIC_API_KEY` in the workflow).
- The hook test fails when the hook is mutated to allow a block (step 5 evidence in the Event log).
- A SKILL.md with a wrong `name:` makes `lint-skills` exit 1 and print the file and line (checked by hand, then reverted).
- The README has the `## Tests` section and the new files are the only additions outside `specs/`.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-17 | spec | Decision: evals split into three specs by layer (static, plugin eval, end-to-end) | 20, 21, 22 |
| 2026-12-17 | spec | Decision: static checks run locally and on PR (GitHub Action) | |
| 2026-12-17 | spec | Decision: `claude plugin validate` also in CI, CLI pinned to 2.1.352 via npm | |
| 2026-12-17 | spec | Decision: tests in pure bash, no bats | |
| 2026-12-17 | spec | Decision: lint rules: frontmatter name and description, skill listed in README and docs/workflow/skills.md, relative links exist | |
| 2026-12-17 | spec | GitHub issue created | issue: #49 |
| 2026-12-17 | implementation | Decision: workspace: feature branch `feature/20-static-evals` from `feature/19-help-skill` HEAD | |
| 2026-12-17 | implementation | Decision: stops: only when something comes up | |
| 2026-12-17 | implementation | Step 1 done | tests/validate.sh |
| 2026-12-17 | implementation | Step 2 done: links inside fenced code blocks are skipped (examples, not links) | tests/lint-skills.sh |
| 2026-12-17 | implementation | Step 3 done: first run flagged 6 dead links, all template links inside a fenced block in `skills/init/SKILL.md` (lines 55-84); no real doc drift, no doc fix needed. Rule refined to skip fenced blocks. Wrong `name:` and a dead README link checked by hand: exit 1 with `file:line`, reverted | |
| 2026-12-17 | implementation | Step 4 done: 15 cases, all ok on the real hook | tests/hook.sh |
| 2026-12-17 | implementation | Step 5 done: mutant (`block()` exit 2 -> exit 0) fails 8 of 15 cases, exit 1. Extra mutant (session id check removed) fails `bad session id`. Copies kept in the scratchpad only | |
| 2026-12-17 | implementation | Step 6 done | tests/run.sh |
| 2026-12-17 | implementation | Step 7 done | .github/workflows/tests.yml |
| 2026-12-17 | implementation | Step 8 done | README.md |
| 2026-12-17 | implementation | Step 9 done: no hook case failed, hook and skills untouched | |
| 2026-12-17 | implementation | Step 10 done: `tests/run.sh` exit 0 with `claude`; exit 0 without it (prints `skipped: claude not in PATH`); exit 1 with `AI_FLOW_REQUIRE_CLAUDE=1` and no `claude`. `git status`: README.md, tests/, .github/workflows/tests.yml, spec | |
