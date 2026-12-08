# 12 — Global event id in every stage log; issue number only in commit-pr/info.md

Source: GitHub issue #31, docs/IDEA.md (section "Log zdarzeń", stage 8), docs/workflow/files.md, skills/*/SKILL.md (section "Log" of biz-analysis, planning, implementation, review, test, security, commit-pr), skills/planning/SKILL.md (plan skeleton)

## Goal
Every event in every stage log has one id that is unique across the task, so any row can be pointed at as `E<n>`. The GitHub issue of the task is stored in one place only, `commit-pr/info.md`, so a task folder is tied to its issue without repeating the number in plans or logs.

## Behavior
- **Row id.** Each `log.md` table gets a new first column `Id` with `E<n>`. The counter is global in the task folder: before writing a row, the skill reads every `*/log.md` of the task (including `design/log.md` when it exists), takes the highest `E<n>` and adds 1. Ids are never reused or renumbered; rows marked `superseded by rollback` or withdrawn keep their id. The first row of a task is `E1`.
  - New table: `| Id | Date and time | Stage | Event or decision | Result |`.
  - `Q<n>` (biz-analysis, tech-analysis), `S<n>` (implementation), `R<n>`, `TST<n>`, `SEC<n>` stay as they are, inside the event text. `E<n>` identifies the row, the others identify the question, step or finding.
- **Issue number: one place.** The task's issue is written only to `commit-pr/info.md`, as the line `issue: #<n> <url>`. Nothing else stores it: no `issue:` line under the title of `tech-analysis/plan.md` (dropped), no header in the logs (the original proposal of issue #31 is replaced by this). The `commit-pr/log.md` row "issue found or created" is an event, not storage, and may name the number as any event text does.
- **commit-pr flow.** `commit-pr` reads `commit-pr/info.md` for `issue: #<n>`, verifies it with `gh issue view <n>`, and falls back to the existing search / create steps when it is missing, closed or not found. When it has the number, it creates or replaces `commit-pr/info.md` (the issue is resolved before "Branch" and "Commits", so the file is committed with the rest). A plan that still has an old `issue:` line under the title is not read for it and not edited.
- **Rows after the commit.** `commit-pr/log.md` rows written after the commit (commit hashes, push, PR URL) stay as today: written when they happen, not part of the commits. No amend, no extra commit.
- **Old tasks.** Logs written before this change (no `Id` column) keep their layout and are not numbered or migrated. An old `issue:` line in a `plan.md` is ignored.
- **One rule, same text everywhere.** The same paragraph (Id column, `E<n>` counter) is in the "Log" section of all seven skills. `docs/workflow/files.md` holds the reference description, including `info.md`.

## Steps
1. [x] `docs/workflow/files.md`: section "Log" gets the new table layout with `Id` and the `E<n>` rule (global in the task folder, max + 1 over all `*/log.md`, never reused, old logs not migrated); the file tree and its comment for `commit-pr/` list `info.md` (the task's issue, `issue: #<n> <url>`, the only place the number is stored). This text is the reference the skills copy.
2. [x] `skills/commit-pr/SKILL.md`, "Issue": step 1 reads `commit-pr/info.md` instead of `tech-analysis/plan.md`; step 4 "Save the number" writes `commit-pr/info.md` (`issue: #<n> <url>`, create `commit-pr/` if needed, replace a stale line) and no longer touches `plan.md`; the issue body still comes from `tech-analysis/plan.md`. The "writes only" list / intro mention `commit-pr/info.md`.
3. [x] `skills/commit-pr/SKILL.md`, "Log": table gets the `Id` column and the standard paragraph from step 1; note that rows after the commit are not part of it.
4. [x] `skills/planning/SKILL.md`: plan skeleton note (line about `commit-pr` writing `issue:` under the H1) is removed or reworded (nothing is written under the H1; the issue lives in `commit-pr/info.md`); "no GitHub issue (`commit-pr` creates it)" stays. Section "Log" and "Existing log": same paragraph and new table; resume keeps existing ids and continues the counter.
5. [x] `skills/biz-analysis/SKILL.md`, section "Log": same paragraph and new table.
6. [x] `skills/implementation/SKILL.md`, section "Log": same paragraph and new table; `S<n>` step rows keep `S<n>` in the event text; a rollback marks later rows `superseded by rollback to S<n>` without touching ids.
7. [x] `skills/review/SKILL.md`, `skills/test/SKILL.md`, `skills/security/SKILL.md`, section "Log": same paragraph and new table; `## Round <n>` appends continue the global counter.
8. [x] `docs/IDEA.md`: section "Log zdarzeń" shows the table with `Id` and says ids are global per task; stage 8 points 3-4 say the issue number comes from and is saved to `commit-pr/info.md` (not `plan.md`); the task tree lists `info.md`. `docs/workflow/*` and `README.md`: change only where they mention the `issue:` line in `plan.md` or show the log table. Specs 01-11 and `.claude/skills/` are not touched.
9. [x] Check: `grep -rn "Date and time" skills docs README.md` shows no table without the `Id` column; the log paragraph is word for word the same in all seven SKILL.md files (`diff` the extracted paragraphs); `grep -rn "issue: #\|issue:\` line" skills docs README.md` finds the number only in `commit-pr/info.md` contexts, none about `plan.md`.

## Done when
- A task run through `biz-analysis` → `planning` → `implementation` → `commit-pr` has `E1, E2, ...` in strictly increasing order across all its `log.md` files, with no duplicates.
- `commit-pr` writes `commit-pr/info.md` with `issue: #<n> <url>` before the first commit, so the file is in the commits; `tech-analysis/plan.md` and the logs contain no issue number line.
- A second `commit-pr` run on the same task reads `commit-pr/info.md`, verifies the issue and does not create a second one.
- A later `review` / `test` / `security` round appends rows with the next `E<n>`.
- All seven SKILL.md files and `docs/workflow/files.md` describe the `Id` column with the same wording; `docs/IDEA.md` and `docs/workflow/files.md` name `commit-pr/info.md` as the only place of the issue number.
- Logs of old tasks (no `Id` column) are not rewritten.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-08 | spec | Issue: #31 https://github.com/makuchpatryk/ai-flow/issues/31 | PR closes it: `Closes #31` |
| 2026-12-08 | spec | Decision: row identification: new `Id` column per row | user: every entry should have an incrementing id so it is easy to say what happens |
| 2026-12-08 | spec | Decision: id scope: global in the task, not per log | user chose "Id globalne w zadaniu" |
| 2026-12-08 | spec | Decision: id format: `E<n>`, max + 1 over all `*/log.md` of the task | user chose the recommended option |
| 2026-12-08 | spec | Decision: issue stays created in `commit-pr`, before the commits, so what it writes is committed | user: issue creation and writing to documents must come before the commit |
| 2026-12-08 | spec | Decision: issue number saved only in `commit-pr/info.md`, nowhere else (no `plan.md` line, no log header) | user: "niech numer issue będzie zapisywany w commit-pr/info.md i nigdzie indziej"; replaces the earlier header + backfill decision |
| 2026-12-08 | spec | Decision: same paragraph in every SKILL.md, reference text in docs/workflow/files.md | user chose the recommended option |
| 2026-12-08 | spec | Decision: `commit-pr/log.md` rows after the commit stay outside the commits; old logs not migrated | default chosen by planning; user did not pick an option |
| 2026-12-08 | implementation | Decision: workspace: feature branch | `feature/12-log-issue-and-event-id` from `main` HEAD |
| 2026-12-08 | implementation | Decision: stops: only when something comes up | |
| 2026-12-08 | implementation | Steps 1-8 done | docs/workflow/files.md, skills/{commit-pr,planning,biz-analysis,implementation,review,test,security}/SKILL.md, docs/IDEA.md, docs/workflow/skills.md |
| 2026-12-08 | implementation | Step 8 note: README.md and the rest of docs/workflow unchanged (no log table, no `plan.md` issue line there) | |
| 2026-12-08 | implementation | Step 9 done: `Id` paragraph md5-identical in all 7 SKILL.md; no `plan.md` issue-line refs left | |
