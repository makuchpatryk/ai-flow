# 33 — Consistency: severity names, stale docs, language rule

Source: specs/00-audit.md (M1, M8, C3, C4), skills/review/SKILL.md ("Severity", "Log"), skills/test/SKILL.md, skills/security/SKILL.md, skills/_shared/audit-rounds.md, skills/planning/SKILL.md and references/fix-plan.md, skills/init/SKILL.md, skills/docs-init/SKILL.md, skills/_shared/interview.md ("Language"), README.md, evals/README.md, docs/IDEA.md, docs/workflow/ (skills.md, files.md), tests/lint-skills.sh, evals/review*.

## Goal
Remove four small inconsistencies from the audit. **M1:** `review` uses Important / Minor / Cosmetic while `test` and `security` use High / Medium / Nice to have; all three use High / Medium / Nice to have. **M8:** state the language rule of each skill in one place. **C3, C4:** fix stale text in `README.md` and `evals/README.md`.

## Behavior

### M1: one severity scale
- **Names.** `review` findings are `High`, `Medium` and `Nice to have`, replacing `Important`, `Minor` and `Cosmetic` one to one. The definitions in `review` stay as they are: High = a bug or crash, data loss, a broken docs rule, a plan step not done or done differently, a `Done when` item not met, a failing check, a security hole; Medium = maintainability, a missing test, an unhandled edge case, a stale doc, a small deviation from existing patterns; Nice to have = naming, formatting, comments, ordering.
- **Report.** The headings in `review/review.md` are `### High`, `### Medium` and `### Nice to have`. The log row becomes `findings: <n> high, <n> medium, <n> nice to have`.
- **Fix-list choice.** `review` options become **High + Medium (Recommended)** / **High only** / **All**, the same as `test` and `security` (`skills/_shared/audit-rounds.md` table, `review` row).
- **Old reports.** When `review` (a new round of an existing `review.md`) or `planning` reads a `review.md` that has the old labels, it reads `Important` as High, `Minor` as Medium and `Cosmetic` as Nice to have, and rewrites nothing. New rounds write the new names. One line in `review` "Severity" says this.
- **`test`, `security`:** unchanged. No new level, no change to their definitions.

### M8: language rule in one place
- No skill behavior changes. `init` and `docs-init` stay English by default (another language only on request); `biz-analysis`, `planning`, `review`, `test`, `security` use the language of the source (analysis, plan or description); `commit-pr` chat and `log.md` use the user's language, commit and PR text follow `git-rules.md` (English if it names none).
- A short table "Language per skill" is added to `docs/workflow/skills.md`, with one line of reason (project documents live long and many people read them; task work follows the task). `README.md` gets one sentence pointing to it.

### C3: stale command names
- `README.md` line 110: `docs code-quality`, `docs git-rules`, `docs architecture`, `docs deploy` become `docs-init code-quality` and so on (the `docs` skill is the checker).
- Any other place with the old form is fixed the same way (find with `grep -rn "docs \(architecture\|code-quality\|deploy\|git-rules\)" README.md docs skills libs`).

### C4: stale eval text
- `README.md` (section Tests): drop "model-based evals come in a later spec"; they exist and are described in `evals/README.md`.
- `evals/README.md`: add a "Cases" list with one line per case folder (there are 10 case folders under `evals/`, not 5), and change the Cost paragraph to say that the measured figure ($2.8, two runs) was for 5 cases and that the suite has grown since, so it is not remeasured.

## Steps
1. [x] `skills/review/SKILL.md`: rename the three severity labels in "Severity", the report headings, the log row `findings: ...`, the fix-list option text and the intro line; add the old-label line. Find all with `grep -n -i "important\|minor\|cosmetic" skills/review/SKILL.md`.
2. [x] `skills/_shared/audit-rounds.md`: `review` row options → **High + Medium (Recommended)** / **High only** / **All**.
3. [x] `skills/planning/SKILL.md` and `skills/planning/references/fix-plan.md`: grep for the old labels. If either reads severity names from `review.md`, rename and add the old-label equivalence; if not, change nothing.
4. [x] `evals/review*/` (prompt, graders, fixture): grep for the old labels; rename where a grader or prompt depends on them. No new cases.
5. [x] `README.md`, `docs/workflow/files.md`, `docs/workflow/skills.md`, `docs/IDEA.md`: replace "important / minor / cosmetic" with "high / medium / nice to have" in the `review` descriptions. Find with `grep -rn -i "important\|minor\|cosmetic" README.md docs`; leave `skills/explore/templates/` and `specs/` alone.
6. [x] `docs/workflow/skills.md`: add the "Language per skill" table; `README.md`: one sentence pointing to it.
7. [x] `README.md`: C3 (line 110 and any other old `docs <mode>` form) and C4 (the Tests sentence). `evals/README.md`: "Cases" list and the Cost paragraph.
8. [x] `tests/lint-skills.sh`: check 11: no `Important`, `Minor`, `Cosmetic` as a severity label in `skills/review/SKILL.md` and `skills/_shared/audit-rounds.md` (the old-label line is allowed: match only the heading and option forms `### Important`, `### Minor`, `### Cosmetic`, `**Important`, `**Minor`, `**Cosmetic`, and exclude the single compatibility line by its marker `old labels`). Update the header comment list.
9. [x] `specs/00-audit.md`: M1, M8, C3, C4 to `spec 33` (Status overview, bodies, "Recommended order", Event log).

## Done when
- `review` writes High / Medium / Nice to have headings, the `findings:` row with the new names and offers **High + Medium (Recommended)**; its severity definitions are unchanged.
- A `review.md` with old headings is read with the old labels mapped, and not rewritten.
- `grep -rn -i "important\|minor\|cosmetic" skills/review skills/_shared README.md docs` shows only the old-label compatibility line (and unrelated uses of the word, such as "important" in prose).
- `docs/workflow/skills.md` has the language table; the README points to it.
- README no longer says `docs code-quality` for the init skill or "later spec" for evals; `evals/README.md` lists all case folders and states the cost caveat.
- `bash tests/run.sh` passes (new lint check 11).
- `specs/00-audit.md` shows M1, M8, C3 and C4 as `spec 33`.

## Out of scope
- M2-M7, C6.
- Changing the definitions of any severity level, or the `test` and `security` scales.
- Changing the language behavior of any skill (the `init` and `docs-init` English default stays).
- Rewriting old `review.md` files, new eval cases, remeasuring eval cost.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-21 | spec | Decision: scope: M1, M8, C3, C4 in one spec | not M2-M7, not C6 |
| 2026-12-21 | spec | Decision: M1 scale: High / Medium / Nice to have in `review`, `test` and `security` | not Important / Minor / Cosmetic, not a name map |
| 2026-12-21 | spec | Decision: M1 old reports: read old labels as High / Medium / Nice to have, rewrite nothing | not a migration |
| 2026-12-21 | spec | Decision: M8: English stays for `init` and `docs-init`; the rule is written once in a table | not language-of-user, not a language question in `init` |
| 2026-12-21 | spec | issue: #81 | https://github.com/makuchpatryk/ai-flow/issues/81 |
| 2026-12-21 | implementation | Decision: workspace: feature branch `feature/33-consistency-severity-docs-language` from main | |
| 2026-12-21 | implementation | Decision: stops: only when something comes up | |
| 2026-12-21 | implementation | Steps 1-2 done | skills/review/SKILL.md, skills/_shared/audit-rounds.md |
| 2026-12-21 | implementation | Steps 3-4 done: no severity labels in planning, fix-plan or evals, nothing to change | |
| 2026-12-21 | implementation | Step 5 done | README.md, docs/workflow/files.md, docs/workflow/skills.md, docs/IDEA.md |
| 2026-12-21 | implementation | Step 6 done | docs/workflow/skills.md, README.md |
| 2026-12-21 | implementation | Step 7 done | README.md, evals/README.md |
| 2026-12-21 | implementation | Step 8 done | tests/lint-skills.sh (check 11) |
| 2026-12-21 | implementation | Step 9 done: "Recommended order" left alone to avoid a conflict with PR #80 (it edits the same lines) | specs/00-audit.md |
