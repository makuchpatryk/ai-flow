# 04 — Docs: skill `commit-pr` w kroku commit/PR (docs/workflow)

Source: docs/IDEA.md (stage "8. Commity i PR", section "Dokumentacja projektu"), docs/workflow/cycle.md, docs/workflow/skills.md, docs/workflow/files.md, README.md, specs/02-init-skill.md

## Goal
Update the docs so stage 8 "Commits and PR" is a dedicated skill `commit-pr` instead of a loose "per git-rules.md" note. Docs only: the skill itself (`skills/commit-pr/SKILL.md`) is not written here, it is shown as `planned`.

## Behavior
What the docs must say the skill does (invoked as `/ai-workflow:commit-pr`):
- **Rules.** Reads `.ai-flow/docs/git-rules.md` and follows it for commits, branch, PR title and body. If the file is missing: stops, writes nothing, proposes `/ai-workflow:docs git-rules`.
- **Issue check.** Looks for the task's issue number first in the task folder (`tech-analysis/plan.md`), then verifies it with `gh issue view`. No number saved: `gh issue list --search` by task title. Issue found: use it.
- **No issue.** `commit-pr` creates it itself with `gh issue create` from the task in `.ai-flow/tasks/NN-name/` (title and body from `tech-analysis/plan.md`), and saves the returned number in `tech-analysis/plan.md`. It does not call `planning`.
- **Commit and PR.** Commits per `git-rules.md`, pushes, opens the PR with `Closes #<n>` in the body. Never merges.
- **Log.** Writes `commit-pr/log.md` in the task folder (standard log table): issue found or created, commits, PR URL. The folder `commit-pr/` is created when the stage starts.
- `gh` missing or unauthenticated: say so and stop before any commit.

Docs touched:
- `docs/workflow/cycle.md`: node "8. Commits and PR" gets `skill: commit-pr`; the legend text and the "only `init` and `docs` exist" note stay accurate.
- `docs/workflow/skills.md`: add `commit-pr` to the diagram (reads `git-rules.md`, writes `commit-pr/log.md`, produces commits and PR) and replace the table row "commits and PR" with `commit-pr`, state `planned`, reads `git-rules.md`, `tech-analysis/plan.md`, code changes; writes commits, PR, issue if missing, `commit-pr/log.md`, issue number in `tech-analysis/plan.md`.
- `docs/workflow/files.md`: add `commit-pr/` with `log.md` to the task structure tree.
- `README.md`: stage "Commits and PR" in the flow diagram marked as skill, `commit-pr` row in the skills table (`planned`), "Rules of work" bullet mentions the skill.
- `docs/IDEA.md`: stage 8 text describes the skill (git-rules check, issue check or create, commits, push, PR with `Closes #<n>`, never merge); add `commit-pr/` to the `skills/` tree and to the task tree.

## Steps
1. [x] `docs/workflow/cycle.md`: change node I to `8. Commits and PR<br/>skill: commit-pr`. Check the legend and note below the diagram.
2. [x] `docs/workflow/skills.md`: add the `commit-pr` node and its edges to the diagram (reads `docs/` git-rules, code; writes `commit-pr/log.md`); replace the "commits and PR" table row with the `commit-pr` row as in Behavior; keep the "every stage appends to `log.md`" sentence true.
3. [x] `docs/workflow/files.md`: add `commit-pr/` with `log.md` to the structure tree and mention it in the stage-folders sentence if needed.
4. [x] `README.md`: update the flow diagram node, add the `commit-pr` row to the Skills table (command `/ai-workflow:commit-pr`, state `planned`), update the "Commits and PRs follow git-rules.md" bullet to name the skill, update the `planning, implementation, review, test, security` planned-row if it lists stages.
5. [x] `docs/IDEA.md`: rewrite section "### 8. Commity i PR" (numbered steps: git-rules, issue check, create issue if missing, commits, push and PR with `Closes #<n>`, no merge, `commit-pr/log.md`); add `commit-pr/` to the `skills/` tree and to the task folder tree; table row "8. Commity i PR" wynik: `Otwarty PR`, `commit-pr/log.md`.
6. [x] Read all touched files once for consistency: skill name `commit-pr` everywhere, state `planned`, the same behavior in every file, no mention of `planning` creating the issue.

## Done when
- Every file listed under "Docs touched" names the skill `commit-pr` for stage 8 and marks it `planned`.
- `docs/IDEA.md` stage 8 and `docs/workflow/skills.md` row describe the same behavior as this spec.
- Mermaid diagrams in `cycle.md`, `skills.md` and `README.md` stay valid and include the skill.
- No `skills/commit-pr/` folder and no other file outside the list changed.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-03 | spec | Decision: scope: docs only, no `SKILL.md` | skill shown as `planned` |
| 2026-12-03 | spec | Decision: skill name: `commit-pr` | `/ai-workflow:commit-pr`; asked twice, first answer `ship` was interrupted and re-asked |
| 2026-12-03 | spec | Decision: no issue: `commit-pr` creates it itself with `gh issue create` | user rejected `planning` and the meta-skill `/ai-flow-planning` as the creator |
| 2026-12-03 | spec | Decision: issue lookup: number saved in the task, verified with `gh issue view`, fallback `gh issue list --search` | |
| 2026-12-03 | spec | Decision: missing `git-rules.md`: stop and propose `/ai-workflow:docs git-rules` | |
| 2026-12-03 | spec | Decision: PR scope: push and open PR with `Closes #<n>`, never merge | |
| 2026-12-03 | spec | Decision: log: `commit-pr/log.md` in the task folder | |
| 2026-12-03 | spec | GitHub issue created | issue: #11 https://github.com/makuchpatryk/ai-flow/issues/11 |
| 2026-12-03 | implementation | Decision: workspace: feature branch | `feature/04-commit-pr-docs` from `main` HEAD |
| 2026-12-03 | implementation | Step 1 done | docs/workflow/cycle.md |
| 2026-12-03 | implementation | Step 2 done | docs/workflow/skills.md |
| 2026-12-03 | implementation | Step 3 done | docs/workflow/files.md |
| 2026-12-03 | implementation | Step 4 done | README.md |
| 2026-12-03 | implementation | Step 5 done | docs/IDEA.md |
| 2026-12-03 | implementation | Step 6 done: name `commit-pr` and state `planned` consistent in all 5 files, no `planning` creating issue, no `skills/commit-pr/` | README.md, docs/ |
| 2026-12-03 | implementation | Extra, asked by user outside the spec steps: wrote `skills/commit-pr/SKILL.md` and switched `commit-pr` from `planned` to `exists` in README.md, docs/workflow/skills.md, docs/IDEA.md | the "no `skills/commit-pr/`" item of Done when no longer holds |
