# 32 — Headroom reference, scan cache, docs-init scan

Source: specs/00-audit.md (W7, W10, W11), skills/implement/SKILL.md ("Headroom baseline", "Finish" step 3, "Log and rollback"), skills/implement/references/rollback-resume.md, skills/planning/SKILL.md ("Repo scan"), skills/biz-analysis/SKILL.md ("App scan"), skills/_shared/second-model.md, skills/docs-init/SKILL.md ("Interview rules", the four modes), docs/workflow/ (skills.md, files.md, cycle.md), docs/IDEA.md, libs/headroom.md, README.md, tests/lint-skills.sh.

## Goal
Three token-cost fixes from the audit. **W7:** the Headroom baseline and report leave the core of `implement` and load only when the tool exists. **W10:** the confirmed scan of `planning` and `biz-analysis` is stored with the `HEAD` SHA, so resume reuses it, and the second model of `planning` starts from the scan's file list. **W11:** `docs-init` reads the repo and offers what it finds as the recommended option.

## Behavior

### W7: Headroom out of `implement` core
- **Reference.** The baseline, the report layout and all the formulas move unchanged to `skills/implement/references/headroom.md`. `SKILL.md` keeps one line at the start and one in "Finish" that point to it.
- **Detection, no call.** The skill reads the reference only when `mcp__headroom__headroom_stats` is on the list of tools it has, loaded or deferred. If it is not, the skill does nothing about Headroom: no `ToolSearch`, no `headroom: unavailable` note, no question at the end, no `Decision: headroom` row, no line in the summary. If the tool is listed but its call fails, the reference says what it said before (`headroom: unavailable (<reason>)`, go on).
- **Same behavior when present.** The baseline is taken after the start questions and before the lock, on every run and resume. The final question (**Show Headroom savings (Recommended)** / **Skip**), the report layout, the `Decision: headroom` row and the `headroom` row stay as they are.
- **Resume.** `references/rollback-resume.md` keeps its line about the baseline taken again, now conditional on the tool being present.

### W10: scan cache
- **File.** After the user confirms a scan (`planning` "Repo scan", `biz-analysis` "App scan"), the skill writes `.ai-flow/internal-state/scans/<task folder name>-<skill>.md` (`<skill>` = `planning` or `biz-analysis`; created with the folder, under the main checkout, also in worktree mode). Plain text: `head: <full sha>`, then `files:` with one path per line (every file the scan read), then `summary:` with the confirmed summary. `.ai-flow/internal-state/.gitignore` already keeps it out of commits. Written again after each later confirmation; never part of a deliverable.
- **Resume, reuse.** On resume (**Resume** in "Existing log", or a task folder that already has a `repo scan done` / `app scan done` row), when the file exists: if `HEAD` equals `head:` and none of the listed `files:` changed (`git diff --name-only <sha>` plus uncommitted changes, compared with the list), use the stored summary with no scan and no question. The log gets no new row.
- **Resume, changed.** `HEAD` differs, or a listed file changed: read only the changed listed files (and the new files the task now touches), update the summary, show it and ask the same **Confirm (Recommended)** / **Correct** question, then write the file again with the new SHA and list.
- **No cache.** No file, no `head:` line, not a git repository, or an unreadable file: scan in full as today, and write the file after confirmation. Restart (**Restart** in "Existing log") ignores and replaces the file. Greenfield (`no repo to scan` / `no app to scan`) writes none.
- **Second model (`planning`).** The prompt gets the confirmed summary and the `files:` list. The instruction becomes: read the listed files; explore only what the list does not cover (the task's other areas); never read other task folders. `biz-analysis` keeps passing only the summary (its second model never explores). `skills/_shared/second-model.md` carries the change in the `planning` column ("Scan summary", "Instructions").
- **Shared rule.** The file format and the reuse rule live once in `skills/_shared/scan-cache.md`, linked from `planning` and `biz-analysis`.

### W11: `docs-init` reads the repo
- **Scope.** In `architecture`, `code-quality` and `deploy` the skill reads, once per run, before the first section question: manifests and tool config (`package.json`, `pyproject.toml`, `go.mod`, `composer.json`, `Cargo.toml`, `Makefile`, linter and formatter configs, `tsconfig`), the top-level directory tree, and for `deploy` only CI workflow files and `Dockerfile`/compose files. Never `.env*`, secret or key files, or the contents of any credential store. `git-rules` reads nothing and stays without suggestions.
- **Form.** The interview stays section by section, one question per call. When the repo shows a value for a question (stack item, directory layout, linter, test command, environment in CI, release step in a workflow), that value is the first option, marked `(Recommended)`, with a short note where it was found; the user can pick another option or type their own. A fact the repo does not show is asked as today. A question the repo settles with no ambiguity is still asked once, as the recommended option, so the user stays in control; no value is written without an answer.
- **Greenfield or nothing found.** No manifests and no code: no recommended-from-repo options, same questions as today.
- **`all` mode.** The repo is read once for the whole run; later documents reuse it.
- **Rules.** "Content comes from the interview only" in "Interview rules" becomes: content comes from the user's answers; the repo only supplies options; the allowed reads are the existing target file, the files above and the existence checks listed today. Secret values are never read or written. `deploy` still never runs or plans a deploy.

## Steps
1. [x] `skills/implement/references/headroom.md` (new): move into it, unchanged, "Headroom baseline" and "Finish" step 3 (question, layout, token and cost formulas, `n/a` rules, failure line, `headroom` row), plus the detection rule and the "tool absent = silent" rule above.
2. [x] `skills/implement/SKILL.md`: replace both sections with one line each (start: before the lock, read `references/headroom.md` only when `mcp__headroom__headroom_stats` is on the tool list; Finish step 3: the same). Fix the intro (line 9: "optional Headroom report ... ") and "Plain rows" mentions only if their meaning changes. Keep the file under 22000 bytes (it should shrink).
3. [x] `skills/implement/references/rollback-resume.md`: make the baseline line on resume conditional on the tool being present.
4. [x] `skills/_shared/scan-cache.md` (new): file path and format, written after confirmation, reuse and changed rules, no-cache cases, restart, greenfield, worktree path.
5. [x] `skills/planning/SKILL.md`, "Repo scan": replace the "Resume" rule with a link to `_shared/scan-cache.md`; add the write after confirmation; update the "Second model" rule. `skills/biz-analysis/SKILL.md`, "App scan": same for its "Resume" rule.
6. [x] `skills/_shared/second-model.md`: `planning` column: "Scan summary" = the confirmed summary plus the `files:` list; "Instructions" = read the listed files, explore only what they do not cover. `biz-analysis` column unchanged.
7. [x] `skills/docs-init/SKILL.md`: change "Interview rules" (content from answers, repo supplies options, allowed reads); add a short "Repo read" subsection under "Common rules" (scope, never secrets, once per run, recommended-first form, greenfield); in the `architecture`, `code-quality` and `deploy` modes add one line each saying what the read feeds; `git-rules` says it reads nothing. Mode `all` reads once. Update the `description` only if needed (keep it short).
8. [x] `tests/lint-skills.sh`: check 10: `planning` and `biz-analysis` link `_shared/scan-cache.md`; `implement/SKILL.md` has no `headroom_stats` call text (`ToolSearch`/layout lines live only in `references/headroom.md`). Update the header comment list. Check 7 already covers that the new shared file is linked.
9. [x] Docs: `docs/workflow/skills.md` (`implement`, `planning`, `biz-analysis`, `docs-init` rows and paragraphs), `docs/workflow/files.md` (`internal-state/scans/`), `docs/workflow/cycle.md` if it names the scan or Headroom, `docs/IDEA.md` (the `implement` stage 4 line 87, scan lines, `docs-init`), `libs/headroom.md` (the Purpose line stays true; add that `implement` skips Headroom silently when the tool is absent), `README.md` (skills table rows for `implement`, `planning`, `biz-analysis`, `docs-init`). Find them with `grep -rn -i "headroom\|scan\|Content comes from" docs/ README.md libs/`.
10. [x] `evals/`: check the `implement` and `planning` fixtures and prompts for Headroom or scan expectations; adjust only what breaks. Do not add cases (audit M6 is separate).
11. [x] `specs/00-audit.md`: W7, W10 and W11 to `spec 32` in the Status overview and item bodies, "Recommended order" item 8, an Event log row.

## Done when
- With no Headroom tool, an `implement` run makes no Headroom call, asks no Headroom question and logs no Headroom row; `SKILL.md` has no Headroom layout or formula text; with the tool, the baseline and report are identical to today.
- `planning` or `biz-analysis` resumed on an unchanged `HEAD` and unchanged listed files: no scan, no scan question; changed: only the changed files are read and the user confirms the updated summary; no cache or Restart: full scan as today.
- The stored scan file is under `.ai-flow/internal-state/scans/`, never reaches a commit, and holds `head:`, `files:`, `summary:`.
- The second model of `planning` gets the summary and the file list and does not re-explore the listed files; it never reads other task folders.
- `docs-init architecture|code-quality|deploy` in a repo with a manifest offers repo values as the first `(Recommended)` option with the source named, reads no `.env*` or secret file, and writes nothing without an answer; `git-rules` and an empty repo behave as before.
- `bash tests/run.sh` passes (lint with the new check, `SKILL.md` size limit 22000).
- Docs and README describe the three changes; `specs/00-audit.md` shows W7, W10, W11 as `spec 32`.

## Out of scope
- M1-M8, C3, C4, C6.
- Caching in `explore` (it has its own `internal-state`).
- Compression of the `planning` fix-plan scan, or any scan outside `planning` and `biz-analysis`.
- Suggestions in `git-rules`, reading `git log`, reading env or secret files.
- A separate Headroom skill.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-21 | spec | Decision: scope: W7, W10 and W11 in one spec (token cost group) | not M or C items |
| 2026-12-21 | spec | Decision: W7 mechanism: reference loaded only when the tool is on the tool list | not always-`ToolSearch`, not a separate skill |
| 2026-12-21 | spec | Decision: W10 storage: `internal-state/scans/<task>-<skill>.md` | not in `log.md`, not no-store |
| 2026-12-21 | spec | Decision: W10 resume: same `HEAD` and unchanged files = reuse without a question; else re-read only changed files and ask Confirm/Correct | not always-ask, not full rescan |
| 2026-12-21 | spec | Decision: W10 second model: summary plus file list, explore only outside the list | not a ban on exploring, not unchanged |
| 2026-12-21 | spec | Decision: W11 scope: architecture and code-quality from manifests, config, layout; deploy from CI and Docker files only; `git-rules` untouched | not secrets, not `git log` |
| 2026-12-21 | spec | Decision: W11 form: question by question, repo value as the first `(Recommended)` option | not a summary with Confirm/Correct |
| 2026-12-21 | spec | issue: #79 | https://github.com/makuchpatryk/ai-flow/issues/79 |
| 2026-12-21 | implementation | Decision: workspace: feature branch `feature/32-headroom-reference-scan-cache-docs-init-scan` from main | |
| 2026-12-21 | implementation | Decision: stops: only when something comes up | |
| 2026-12-21 | implementation | Steps 1-3 done | skills/implement/references/headroom.md, skills/implement/SKILL.md, skills/implement/references/rollback-resume.md |
| 2026-12-21 | implementation | Steps 4-6 done | skills/_shared/scan-cache.md, skills/planning/SKILL.md, skills/biz-analysis/SKILL.md, skills/_shared/second-model.md |
| 2026-12-21 | implementation | Step 7 done | skills/docs-init/SKILL.md |
| 2026-12-21 | implementation | Step 8 done | tests/lint-skills.sh (check 10) |
| 2026-12-21 | implementation | Step 9 done | docs/workflow/skills.md, docs/workflow/files.md, docs/IDEA.md, libs/headroom.md, README.md |
| 2026-12-21 | implementation | Step 10 done: no Headroom or scan expectations in evals/, nothing to change | |
| 2026-12-21 | implementation | Step 11 done | specs/00-audit.md |
