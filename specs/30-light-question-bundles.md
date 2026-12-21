# 30 — Question bundles in Light mode

Source: specs/00-audit.md (W2), docs/IDEA.md ("Zasada pytań", stage 1 and 3), README.md (flow, "The agent asks one question per call"), docs/workflow/cycle.md (line 32), docs/workflow/skills.md ("Every skill asks the control questions ..."), skills/_shared/interview.md ("Questions", "Start group"), skills/_shared/second-model.md ("Comparison"), skills/biz-analysis/SKILL.md ("Interview rules", "Depth"), skills/planning/SKILL.md ("Interview rules", "Depth").

## Goal
Each interview question is a full turn with the whole context, so a Light interview of about 10-14 questions costs as many turns. In **Light** mode let `biz-analysis` and `planning` ask up to 4 independent questions of the area being closed in one `AskUserQuestion` call. **Deep** keeps one question per call. Each question stays its own `Q<n>` in the log.

## Behavior
- **Deep.** Unchanged: one question per call.
- **Light, bundle.** Within the area being closed (see "Mandatory areas"), the skill may ask up to 4 questions in one `AskUserQuestion` call. Each question keeps its own options and its recommended-first rule.
- **Independence.** A question that depends on the answer to another question of the same area is not put in the bundle. It waits for the answer and goes in its own call. The skill decides this before sending the call.
- **Area scope.** A bundle never spans two areas. A question about a later area waits until the earlier area is closed.
- **Log.** Each question of a bundle gets its own `Q<n>` in numbering order, and its own row (`Q<n>: <question>` -> answer), written in the order asked, as in the start group. Rollback (`cofnij do Q<n>`) works per `Q<n>`, as now.
- **Unchanged.** The start group (already bundled), the second-model comparison questions (one per call), the second-model `Skip` question, audits and their questions, every skill that is not `biz-analysis` or `planning`, and `commit-pr`.

## Steps
1. [x] `skills/_shared/interview.md`, "Questions": keep "one question per call" as the rule, add the Light exception: in Light a call may hold up to 4 questions of the area being closed when none depends on another's answer. Name the rule per depth: Deep one per call, Light bundles as above.
2. [x] `skills/_shared/interview.md`, "Start group": no change; add one line that the Light bundle is a second, different exception and is not the start group.
3. [x] `skills/biz-analysis/SKILL.md`, "Interview rules" and the description line that says "one question at a time": state the Light bundle (link to `_shared/interview.md#questions`), keep "one question at a time" for Deep. Keep the file under the lint limit (22000 bytes).
4. [x] `skills/planning/SKILL.md`, "Interview rules" and the description line that says "one at a time": the same change as step 3. Check the size limit (currently about 19.6 KB).
5. [x] `docs/IDEA.md`, "Zasada pytań" (line about one question per call) and stage 1/3 text: add the Light bundle, with the same independence and area rules.
6. [x] `README.md` (line "The agent asks one question per call, until nothing is unclear") and `docs/workflow/cycle.md` (line "At every stage Claude asks ... one question per call"): say Deep is one per call; Light bundles in `biz-analysis` and `planning`.
7. [x] `docs/workflow/skills.md` ("Every skill asks the control questions ... the questions about the task stay one per call"): add that `biz-analysis` and `planning` in Light bundle within an area.
8. [x] `specs/00-audit.md`: W2 status to `spec 30, implemented` (or `planned` until implemented), and add an Event log row. Recommended order item 7 stays `W2 (spec 30)`, next after W1.
9. [x] Run `bash tests/run.sh` (validate, lint-skills, hook) and fix any lint failure in the changed skills.

## Done when
- In Light, `biz-analysis` and `planning` can send up to 4 independent questions of one area in one call; each answer is its own `Q<n>` row, in the order asked.
- A question that depends on another question of the same area is asked in its own call.
- A bundle never mixes two areas.
- In Deep, both skills ask one question per call, as before.
- The second-model comparison questions and the `Skip` question stay one per call.
- `docs/IDEA.md`, `README.md`, `docs/workflow/cycle.md`, `docs/workflow/skills.md` and `skills/_shared/interview.md` state the same rule; no other doc says one question per call for `biz-analysis` or `planning`.
- `bash tests/run.sh` passes.

## Out of scope
- Second-model comparison questions (one per call stays, `skills/_shared/second-model.md`, "Comparison"). Not asked explicitly; kept as a default.
- Start group and its bundles (already there).
- Audit skills (`review`, `test`, `security`) and their questions.
- `commit-pr` interview.
- W8 (checks in four places) and W12 (audit base sha).

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Decision: scope: Light only, Deep stays one per call | |
| 2026-12-20 | spec | Decision: skills: `biz-analysis` and `planning` | `commit-pr` unchanged |
| 2026-12-20 | spec | Decision: log: own `Q<n>` and row per question in a bundle | rollback per `Q<n>` |
| 2026-12-20 | spec | Decision: dependent question in the same area: own call | |
| 2026-12-20 | spec | Default, not asked: second-model comparison questions stay one per call | `skills/_shared/second-model.md` unchanged |
| 2026-12-20 | spec | GitHub issue created | issue: #74 https://github.com/makuchpatryk/ai-flow/issues/74 |
| 2026-12-21 | implementation | Decision: workspace: feature branch `feature/30-light-question-bundles` | |
| 2026-12-21 | implementation | Decision: stops: only when something comes up | |
| 2026-12-21 | implementation | Steps 1-2 done | skills/_shared/interview.md |
| 2026-12-21 | implementation | Steps 3-4 done | skills/biz-analysis/SKILL.md, skills/planning/SKILL.md |
| 2026-12-21 | implementation | Step 5 done | docs/IDEA.md |
| 2026-12-21 | implementation | Steps 6-7 done | README.md, docs/workflow/cycle.md, docs/workflow/skills.md |
| 2026-12-21 | implementation | Step 8 done | specs/00-audit.md |
| 2026-12-21 | implementation | Step 9 done: `bash tests/run.sh` passed | |
