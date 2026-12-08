# 11 — Accept an analysis conflict in planning; checks opt-in in implementation

Source: GitHub issues #28 and #29, docs/IDEA.md (stages "3. Analiza techniczna", "4. Implementacja"), docs/workflow/skills.md, README.md, skills/planning/SKILL.md, skills/implementation/SKILL.md, specs/05, specs/06, specs/10 (history only, not edited)

## Goal
Two small changes to the skills, one plan. (1) `planning` lets the user keep `analysis.md` as it is when a decision in it is technically impossible or too costly, and plans the accepted conflict as a risk instead of stopping. (2) `implementation` stops asking the mandatory "Checks" start question: checks are off by default and run, once at the end, only when the user asks.

## Behavior
- **Planning: conflict with the business analysis** (issue #28).
  - When a decision in `analysis.md` is technically impossible or disproportionately costly, planning states which point is the problem and why, then asks one control question (not numbered):
    - **Back to biz-analysis (Recommended)**: add the plain row `stopped: conflict with analysis (<point>)`, write no plan, point to `/ai-flow:biz-analysis <task folder>`.
    - **Continue with the analysis as is**: add the plain row `conflict accepted: <point>`, keep `analysis.md` unchanged, go on with the interview.
  - The decision is the user's. Planning never edits `analysis.md` and never decides alone.
  - An accepted conflict is written into the plan so later stages see it: a `[risk]` item in "Edge cases and risks" (`<conflict> - accepted by the user, <consequence>. (analysis.md: <point>)`), and, when the conflict needs something from the user (for example a plan upgrade or a budget), a `User action:` line in "Done when". The comparison with the second model treats accepted conflicts as given: the second model receives them in its prompt and must not reopen them.
  - **Resume.** A run whose log ends in `stopped: conflict with analysis (<point>)` is resumed as today (resume / restart / abort question, "Existing log"); after the resume the same conflict question is asked again, with both options, before the interview goes on.
  - The fix-plan mode uses the same rule unchanged.
- **Implementation: checks are opt-in** (issue #29).
  - The start question "3. Checks" is removed. Start questions are only workspace and stops.
  - Default: no checks. The run adds the plain row `Decision: checks: none` right after the stops question. A resume keeps the earlier `Decision: checks` row and does not ask again.
  - Checks run only when the user asks explicitly: in the invocation (`/ai-flow:implementation <plan> --checks tests,lint,types`, any subset of `tests`, `lint`, `types`), in free text at any point of the run, or in "Other" of any question.
  - **Always once, at the end.** There is no "when" question and no per-step checks. If the request names checks, they are the list. If it only says "run checks", ask one `multiSelect` (`Tests`, `Lint`, `Types`; none is not offered). Log `Decision: checks: <list>, once at the end`; a later request replaces the earlier row's effect and is logged the same way.
  - Command discovery stays as today (`code-quality.md`, repo files, ask once, never invent, never install).
  - Step loop: the "Checks" part of a step is removed. Finish: "Final checks" runs only when checks were chosen (one full run of the chosen checks); otherwise nothing runs and the summary says `checks not run (none chosen)`.
  - This differs from issue #29, which keeps the "after every step / once at the end" question when the user asks; the user chose once at the end only.
- **Docs.** `docs/IDEA.md`, `docs/workflow/skills.md` and `README.md` describe both changes. `review`, `test`, `security` keep their own checks questions. `assets/`, `.claude/skills/` and specs 05, 06, 10 are not touched.

## Steps
1. [x] `skills/planning/SKILL.md`, section "Conflict with the business analysis": replace the unconditional stop with the control question (**Back to biz-analysis (Recommended)** / **Continue with the analysis as is**), the two log rows (`stopped: conflict with analysis (<point>)`, `conflict accepted: <point>`), the rule that `analysis.md` is never edited and the decision is the user's, and the rule that an accepted conflict is carried into the plan.
2. [x] `skills/planning/SKILL.md`, "Existing log": a run stopped on a conflict is resumed with the usual question and then asks the conflict question again; no new rule is needed for a run with `conflict accepted` (it is an ordinary active session; a resume does not ask the conflict question for an accepted point again).
3. [x] `skills/planning/SKILL.md`, "Output" and plan skeleton: in "Edge cases and risks" add the accepted-conflict `[risk]` item format and in "Done when" the `User action:` line for an accepted conflict; in "Two drafts, in parallel" add the accepted conflicts (points from `conflict accepted` rows) to what the second model receives, with the instruction not to reopen them; in the comparison, accepted conflicts are not a difference to resolve.
4. [x] `skills/planning/SKILL.md`: frontmatter description and intro keep the "never reopens business decisions" wording but say a conflict can be accepted; "Which questions get a number": the conflict question is a control question, the plain rows list adds `conflict accepted`; the fix-plan section keeps "applies unchanged".
5. [x] `skills/implementation/SKILL.md`, frontmatter description and intro: remove "which checks to run" from the questions the skill asks; say checks run only when asked.
6. [x] `skills/implementation/SKILL.md`, "Start questions": remove "3. Checks" and replace it with a section "Checks (opt-in)": default `Decision: checks: none` row logged after the stops question; triggers (`--checks tests,lint,types` in the invocation, free text, "Other"); names given = the list, no names = one `multiSelect` question; always once at the end; `Decision: checks: <list>, once at the end`; command discovery text unchanged. Add the `--checks` flag to "Parameter" and to the invocation line.
7. [x] `skills/implementation/SKILL.md`, "Step loop": remove the "Checks" item and renumber the rest; the "Tick and log" row loses "check results" except when checks ran in a previous request; "Stop and ask" drops "a chosen check fails" (it stays in Finish); "Resume": checks are no longer asked again, the earlier `Decision: checks` row applies; "Finish": "Final checks" runs only when checks were chosen, the summary line becomes `checks: <results>` or `checks not run (none chosen)`; plain rows list keeps `Decision: ...` and `check skipped`.
8. [x] `docs/IDEA.md`: stage 3 point 5 says an analysis conflict stops planning unless the user chooses to continue with the analysis as is (accepted conflict goes to the plan as a risk and a user action); stage 4 point 3 drops "które checki uruchamiać" from the start questions and adds that checks run only on request, once at the end (`--checks`).
9. [x] `docs/workflow/skills.md`: the `implementation` paragraph drops "checks run" from the start questions and says checks run only on request, once at the end; the `planning` paragraph mentions the accepted conflict.
10. [x] `README.md`: the `implementation` row says checks are opt-in (`--checks`) and the invocation shows the flag; the `planning` row mentions that an analysis conflict can be accepted.
11. [x] Rename the plugin `ai-workflow` → `ai-flow`: `.claude-plugin/plugin.json` (`name`), `.claude-plugin/marketplace.json` (plugin `name`; the marketplace `name` is already `ai-flow`), every `/ai-workflow:` and `ai-workflow` in `skills/`, `docs/`, `README.md`. Fix the README "Install" block to the real Claude Code flow: `/plugin marketplace add makuchpatryk/ai-flow`, then `/plugin install ai-flow@ai-flow`, then `/ai-flow:init`. `specs/01-10` stay as history. Do this step last, after steps 1-10, so earlier edits are renamed too.
12. [x] Read all edited files once: `grep -n -i "check" skills/implementation/SKILL.md docs README.md` shows no remaining mandatory checks question, no "after every step" checks mode, and the log row names (`Decision: checks: none`, `conflict accepted`) are identical in skills and docs; `grep -n -i "conflict" skills/planning/SKILL.md` shows both options everywhere the conflict is described.

## Done when
- `/ai-flow:planning` on an analysis with an impossible decision asks the conflict question with **Back to biz-analysis** first; choosing **Continue with the analysis as is** logs `conflict accepted: <point>`, leaves `analysis.md` byte for byte unchanged and produces a plan with a `[risk]` item for the conflict (and a `User action:` in "Done when" when it needs one).
- Choosing **Back to biz-analysis** logs `stopped: conflict with analysis (<point>)`, writes no plan, and a later resume asks the conflict question again.
- `/ai-flow:implementation <plan>` with no mention of checks asks only workspace and stops, runs no check command, and the log has `Decision: checks: none`; the final summary says checks were not run.
- `/ai-flow:implementation <plan> --checks tests,lint` (or the same request in text) runs those checks once after the last step, with commands from `code-quality.md` or the repo, and logs `Decision: checks: tests, lint, once at the end`.
- A resume does not ask about checks again and keeps the earlier decision.
- `docs/IDEA.md`, `docs/workflow/skills.md` and `README.md` describe both changes. `assets/`, `.claude/skills/` and specs 01-10 are unchanged.
- `grep -rn "ai-workflow" --exclude-dir=.git --exclude-dir=specs .` finds nothing; commands read `/ai-flow:<skill>`; `plugin.json` and `marketplace.json` name the plugin `ai-flow`; README install is `/plugin marketplace add makuchpatryk/ai-flow` + `/plugin install ai-flow@ai-flow`.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-08 | spec | Decision: one combined plan for issues #28 (planning: accept analysis conflict) and #29 (implementation: checks opt-in) | stated by user in the request |
| 2026-12-08 | spec | Decision: checks, when named in a flag or text: no "when" question; checks always run once at the end, never per step | user chose "Tylko tryb 'raz na końcu'" (differs from issue #29) |
| 2026-12-08 | spec | Decision: checks requested without names: one `multiSelect` (Tests, Lint, Types); `--checks` takes any subset of `tests`, `lint`, `types` | default chosen by planning; not asked |
| 2026-12-08 | spec | Decision: accepted conflict goes to the second model as given input and is not a comparison difference; a resume asks the conflict question again only for a stopped (not accepted) conflict | default chosen by planning; not asked |
| 2026-12-08 | spec | Decision: specs 05, 06, 10 stay unchanged as history; `review`/`test`/`security` keep their checks questions | default chosen by planning (as in spec 10); not asked |
| 2026-12-08 | spec | Decision: plugin renamed `ai-workflow` → `ai-flow` in this spec, as the last step | user: "niech skill się nazywa ai-flow"; chose "Dodaj krok do spec 11" |
| 2026-12-08 | spec | Issues: #28 https://github.com/makuchpatryk/ai-flow/issues/28, #29 https://github.com/makuchpatryk/ai-flow/issues/29 | PR closes both: `Closes #28`, `Closes #29` |
| 2026-12-08 | implementation | Decision: workspace: feature branch | `feature/11-conflict-and-checks-opt-in` from `main` HEAD |
| 2026-12-08 | implementation | Decision: stops: only when something comes up | |
| 2026-12-08 | implementation | Steps 1-4 done | skills/planning/SKILL.md |
| 2026-12-08 | implementation | Steps 5-7 done | skills/implementation/SKILL.md |
| 2026-12-08 | implementation | Steps 8-10 done | docs/IDEA.md, docs/workflow/skills.md, README.md |
| 2026-12-08 | implementation | Steps 11-12 done: rename ai-workflow → ai-flow (plugin.json, marketplace.json, skills, docs, README), install block fixed; greps clean (review/test keep their own checks questions) | |
