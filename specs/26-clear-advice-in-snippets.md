# 26 — Advise `/clear` before the next stage

Source: specs/00-audit.md (W9), `skills/{biz-analysis,planning,implement,review,test,security}/SKILL.md` (closing snippets), `tests/lint-skills.sh`, README.md, docs/workflow/cycle.md

## Goal
All state lives in files, so each stage can start in a fresh session. A full cycle in one session carries the instructions of every skill plus the whole history (about 35k tokens of instructions alone). Each stage that ends with a "next stage" snippet tells the user to run `/clear` first.

## Behavior
- **Scope.** The six stages with a next-stage snippet: `biz-analysis`, `planning`, `implement`, `review`, `test`, `security`. Not `commit-pr` (last stage, nothing follows) and not the helpers (`checkers`, `docs`, `help`, `explore`, `init`, `docs-init`).
- **Format.** One plain sentence in the user's language, placed before the code block with the snippet: the state is in the task folder files, so `/clear` first starts the next stage without this session's history. The snippet block stays unchanged and fully pasteable (no `/clear` line inside it).
- **Where.**
  - `biz-analysis` "Closing", `planning` "Closing": before the one snippet.
  - `implement` "Next steps": before the snippet block that follows a plan, a description or a fix plan.
  - `review`, `test`, `security` "Finish": one sentence before the first snippet block (it covers both "Changes requested" and "Approved").
- **No advice on resume.** The resume snippet of `implement` (steps left or run stopped) gets no `/clear` sentence: a stopped run may still have the reason it stopped in context.
- **Same wording** in all six skills (one English instruction line each; the model writes the sentence in the user's language).
- No change to what any skill reads, writes or asks.

## Steps
1. [x] `skills/biz-analysis/SKILL.md` ("Closing") and `skills/planning/SKILL.md` ("Closing"): add the instruction line before the snippet: say in one sentence that the state is in files and that `/clear` first saves tokens; keep the snippet unchanged.
2. [x] `skills/implement/SKILL.md` ("Next steps", step 5): same line before the snippet block; state that the resume snippet gets no such sentence.
3. [x] `skills/review/SKILL.md`, `skills/test/SKILL.md`, `skills/security/SKILL.md` ("Finish"): same line before the first snippet block.
4. [x] `tests/lint-skills.sh`: add check 4, the six skills above must contain the literal `/clear`; message `skills/<name>/SKILL.md:1: no /clear advice before the next-stage snippet`. Update the header comment list.
5. [x] `README.md` (Use section) and `docs/workflow/cycle.md`: one sentence that each stage ends with a snippet and advises `/clear` first, because the state is in the task folder. `docs/IDEA.md` only if a line says the opposite.
6. [x] Check: `tests/run.sh` passes; removing `/clear` from one of the six skills makes `tests/lint-skills.sh` fail (revert after); `grep -c '/clear' skills/*/SKILL.md` is 1 or more for exactly those six.
7. [x] `specs/00-audit.md`: W9 `spec 26 (#<n>)` in the status overview, the list and the recommended order; add an event row. Bump the plugin version only if the user asks.

## Edge cases and risks
- A user who does not clear loses nothing: the sentence is advice, the snippet works either way.
- `/clear` is a built-in command the model cannot run; the skill only advises it.
- Sentence length differs by language; kept to one sentence so the closing summary stays at 3-5 lines plus snippet.
- *Unverified:* no eval covers the closing text, so a run that skips the sentence is caught only by the lint (literal `/clear` in the file), not by behavior.

## Done when
- The six skills tell the model to advise `/clear` before the snippet; resume snippet and the other nine skills unchanged.
- `tests/run.sh` passes and the new lint fails when the line is missing.
- README and `docs/workflow/cycle.md` mention it.
- W9 points to this spec in `specs/00-audit.md`.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Decision: scope: six stages with a next-stage snippet (not commit-pr, not helpers) | |
| 2026-12-20 | spec | Decision: format: one sentence before the snippet, snippet unchanged | |
| 2026-12-20 | spec | Decision: resume snippet of implement: no advice | |
| 2026-12-20 | spec | Decision: lint: grep for `/clear` in the six skills | |
| 2026-12-20 | spec | issue: #66 | https://github.com/makuchpatryk/ai-flow/issues/66 |
| 2026-12-20 | implementation | Decision: workspace: feature branch `feature/26-clear-advice-in-snippets` from HEAD | |
| 2026-12-20 | implementation | Decision: stops: only something comes up | |
| 2026-12-20 | implementation | Steps 1-3 done: one `/clear` instruction line in 6 skills | skills/{biz-analysis,planning,implement,review,test,security}/SKILL.md |
| 2026-12-20 | implementation | Step 4 done: lint check 4; removing `/clear` from review fails lint (exit 1) | tests/lint-skills.sh |
| 2026-12-20 | implementation | Step 5 done: sentence in README and Fresh session section | README.md, docs/workflow/cycle.md |
| 2026-12-20 | implementation | Steps 6-7 done: `tests/run.sh` passed; W9, W3, W4 updated in audit | specs/00-audit.md |
