# 25 — Short skill descriptions, manual-only skills, no trigger collisions

Source: specs/00-audit.md (W3, W4), `skills/*/SKILL.md` (frontmatter `description`), tests/lint-skills.sh, README.md (skills table), docs/workflow/skills.md, evals/ (`implement`, `implement-hook`, `commit-pr-guard`)

## Goal
Cut the tokens the 13 skill descriptions put into every session (about 7.9k characters today), keep auto-triggering only where it is safe, and stop the descriptions from competing for the same words.

## Behavior
- **Short descriptions (W3).** Every `description` is at most 300 characters, aimed at about 250: one sentence on what the skill does and when, then 3-5 trigger phrases in English only (the Polish phrases are dropped). Everything else stays in the body of `SKILL.md`: Headroom report, file names, subagents, "never edits code", modes. The slash form `/ai-flow:<name>` is kept as a trigger phrase only where it saves a clause, not as a rule.
- **Manual only (W3).** `init`, `implement`, `commit-pr` and `docs-init` get `disable-model-invocation: true` in the frontmatter: Claude never starts them on its own and their description is not loaded into context. The user still runs them as `/ai-flow:<name>`. Their `description` stays (one sentence, still at most 300 characters, used by the plugin listing and `help`).
- **No bare common words (W4).** No description uses a single common word as a trigger phrase (`docs`, `test`, `tests`, `review`, `help`, `check`). Each phrase is two or more words and belongs to one skill:
  - `docs` (check against docs): "check against docs", "do the changes match the docs", "docs compliance". Not "docs".
  - `docs-init`: manual only, no trigger phrases.
  - `test` (test audit): "test audit", "missing tests", "weak tests", "where do e2e tests fit". Not "test", "tests", "run tests".
  - `checkers` (run the commands): owns "run tests", "run lint", "run types", "run the checks". Says it runs them and does not audit them.
  - `review`: drops "code review" (it belongs to the built-in `/code-review`); keeps "review the task changes", "review against the plan and docs".
  - `help`: "what does ai-flow do", "how do I use ai-flow", "show the flow". Not the bare word "help".
  - `planning`, `biz-analysis`, `security`, `explore`: phrases already unique, only shortened.
- **Lint keeps it.** `tests/lint-skills.sh` fails on a description longer than 300 characters with `file:line: description is <n> chars (max 300)`.
- No change to what any skill does after it is started.

## Steps
1. [x] `skills/*/SKILL.md` (13 files), frontmatter: rewrite each `description` to the rules above (at most 300 characters, English phrases only, no bare common words, the phrase ownership list above). Body untouched, except the lines in step 2 if one repeats a dropped detail.
2. [x] `skills/init/SKILL.md`, `skills/implement/SKILL.md`, `skills/commit-pr/SKILL.md`, `skills/docs-init/SKILL.md`: add `disable-model-invocation: true` to the frontmatter.
3. [x] `tests/lint-skills.sh`: after the empty-description check, add the length check (300 characters, message as above). The existing extraction handles a one-line description; make the new check use the same value.
4. [x] `README.md` (skills table intro or the "Use" section) and `docs/workflow/skills.md`: one sentence that `init`, `implement`, `commit-pr` and `docs-init` run only when typed as `/ai-flow:<name>`, and that all other skills can also start from a matching sentence. `docs/IDEA.md` only if a line there says the opposite.
5. [x] `skills/help/SKILL.md`: check that the skill cards still read what they need (the card text comes from the body, README and `docs/workflow/`, not from the description); change only if a line depends on a dropped description part.
6. [x] Check: `tests/run.sh` passes; `awk` over the frontmatter (or the new lint) shows every description at most 300 characters; `grep -c disable-model-invocation skills/*/SKILL.md` is 1 for exactly the four skills.
7. [x] Evals, once: `tests/evals.sh --case implement`, `--case implement-hook`, `--case commit-pr-guard`. They start the skill with a `/ai-flow:...` prompt through the `Skill` tool, which `disable-model-invocation` may block (*unverified*). If a case fails for that reason, fix the prompt or the grader in the same spec and run it again; if it fails for another reason, report it and do not change the skill.
8. [x] `specs/00-audit.md`: set W3 and W4 to `spec 25 (#<n>)` in the status overview, the list and the recommended order; add an event row. Bump the plugin version only if the user asks.

## Edge cases and risks
- A user who typed "open a PR" or "implement this" in a sentence no longer starts the skill: the four skills need the slash form. Accepted; the README sentence says so.
- Polish phrases are gone from descriptions, so Polish sentences start a skill only when the model matches the meaning. Accepted by the user.
- *Unverified:* that `disable-model-invocation: true` also blocks a `Skill` tool call made by eval harnesses. Step 7 checks it; the evals cost plan usage (about $3 at list price for three cases).
- *Unverified:* whether a manual-only skill is still shown in `/help`-style listings with its description. Not needed for this spec.
- Shorter descriptions can lower the auto-start rate of the other nine skills; there is no eval for that. Accepted; watch it after release.
- The 300-character limit applies to all 13 skills, including the four manual ones.

## Done when
- All 13 descriptions are at most 300 characters; the sum is below 3.5k characters (from about 7.9k).
- Exactly `init`, `implement`, `commit-pr` and `docs-init` have `disable-model-invocation: true`.
- No description contains the bare phrases `docs`, `test`, `tests`, `code review` or `help` as a trigger.
- `tests/run.sh` passes, and a description of 301 characters makes `tests/lint-skills.sh` fail.
- The three eval cases from step 7 pass at 0.8 or more, or the failure is reported with its cause.
- W3 and W4 point to this spec in `specs/00-audit.md`.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Decision: description size: about 250 characters, what it does plus trigger phrases, English only | |
| 2026-12-20 | spec | Decision: manual-only skills: `init`, `implement`, `commit-pr`, `docs-init` | |
| 2026-12-20 | spec | Decision: `review` trigger phrases: drop "code review", keep "review the task changes" | |
| 2026-12-20 | spec | Decision: evals: run `implement`, `implement-hook`, `commit-pr-guard` once after the change | |
| 2026-12-20 | spec | Decision: lint: fail on a description over 300 characters | |
| 2026-12-20 | spec | issue: #64 | https://github.com/makuchpatryk/ai-flow/issues/64 |
| 2026-12-20 | implementation | Decision: workspace: feature branch `feature/25-skill-descriptions` from HEAD | |
| 2026-12-20 | implementation | Decision: stops: only something comes up | |
| 2026-12-20 | implementation | Steps 1-6 done: 13 descriptions (sum 2975 chars), 4 manual-only skills, lint limit 300, README and docs/workflow/skills.md note; `tests/run.sh` passed, 363-char test failed lint as expected | skills/*/SKILL.md, tests/lint-skills.sh, README.md, docs/workflow/skills.md |
| 2026-12-20 | implementation | Step 7: first run of `implement` (prompt `Run /ai-flow:implement ...`): the skill fired in 1 of 3 runs (before: always); a manual run showed the `Skill` call works, the model just does not always make it | evals/results/2026-12-20T12-27-31-074Z |
| 2026-12-20 | implementation | Decision: eval prompts of `implement`, `implement-hook`, `commit-pr-guard` and `init` (also manual-only now, not in the spec) now start with `Use the Skill tool (skill `ai-flow:<name>`) to run ...`; rerun: implement 1.00, implement-hook 1.00, commit-pr-guard 1.00, init 1.00 | evals/*/prompt.md |
| 2026-12-20 | implementation | Step 8 done: W3, W4 point to spec 25 in `specs/00-audit.md` | specs/00-audit.md |
| 2026-12-20 | implementation | Blocked: my manual eval check ran `evals/implement/fixture.sh` in the repo root and made a "fixture" commit plus a `.ai-flow/` folder; undone with `git reset HEAD~1` and the folder removed, no work lost | |
