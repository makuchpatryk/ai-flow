# 01 — Skill `docs` (project documents by interview)

Source: IDEA.md (sections "Dokumentacja projektu i CLAUDE.md", "Skille i workflow"), assets/CLAUDE.md, assets/skills/lean-planning/SKILL.md (reference for the AskUserQuestion interview style)

## Goal
Add a plugin skill `skills/docs/SKILL.md` that, inside a user's project, creates `.ai-flow/docs/architecture.md`, `.ai-flow/docs/code-quality.md`, `.ai-flow/docs/deploy.md` and `.ai-flow/docs/git-rules.md` through an interview. It replaces the planned `init` skill: `init` is dropped.

## Behavior
- Invoked as `/ai-workflow:docs <mode>`. Modes: `architecture`, `code-quality`, `deploy`, `git-rules`, `all`.
- Without an argument: one `AskUserQuestion` with `multiSelect`, four options (architecture, code-quality, deploy, git-rules). Selected ones run in that order; all four selected = `all`. `all` as an argument runs the four in the same order and asks after each document whether to continue.
- First question of a run: the language of the generated documents (asked once per run, not per document). File names and key technical terms stay in English.
- Content comes from the interview only. The skill does not scan the project's code.
- Interview rules: `AskUserQuestion`, one question per call, 2-4 concrete options, recommended first and marked `(Recommended)`. Never guess, never ask what the user already said.
- Each mode has a fixed section skeleton (below). The interview goes section by section, then the skill writes the file.
- Target already exists: one question at the start of that mode: overwrite, merge, or abort. Same rule for `CLAUDE.md` and for `docs/*.md`. Nothing is overwritten without that answer.
- `docs/` is created if missing. The skill writes only the target file(s): no code, no other files, no commits.
- Ends with a 3-5 line summary and names the next document not yet created (or none).

### Skeletons
- `architecture` → `.ai-flow/docs/architecture.md`: Principles, Stack, Directory layout, Dependency rules, Decisions, Diagrams. Diagrams are mermaid: (1) layers and dependencies, (2) system context.
- `code-quality` → `.ai-flow/docs/code-quality.md`: Principles, Naming and style, Tests, Review checklist.
- `deploy` → `.ai-flow/docs/deploy.md`: Environments, Release steps, Secrets (names only, never values), Rollback.
- `git-rules` → `.ai-flow/docs/git-rules.md`: Commits, Pull requests, Git worktrees and branches, Docs. The Docs section only lists the `docs/` files with a one-line role each and the rule "read before work". No skills list.

## Steps
1. [x] Create `skills/docs/SKILL.md` with frontmatter (`name: docs`, a description with triggers: "create architecture doc", "code quality", "deploy doc", "CLAUDE.md rules", "docs") and the common rules: modes and argument parsing, multiSelect picker when no argument, language question, interview rules, overwrite/merge/abort rule, write-only-target-files rule, closing summary.
2. [x] In the same file add the `architecture` mode: the skeleton sections above and, per section, what the interview must establish. The two mermaid diagrams are generated from the interview answers.
3. [x] Add the `code-quality` mode: its four sections and what to ask per section.
4. [x] Add the `deploy` mode: its four sections; state that Secrets holds names only and that the skill never runs or plans any deploy action itself.
5. [x] Add the `git-rules` mode: Commits, Pull requests, Git worktrees and branches, Docs; the questions mirror the rules in `assets/CLAUDE.md` (Conventional Commits, subject length, co-author line, branch question; no Claude attribution and `Closes #<n>` in PRs; worktree path and branch naming) but the answers come from the user, not from that file.
6. [x] Add the `all` mode: fixed order architecture → code-quality → deploy → git-rules, pause after each document with a continue question.
7. [x] Check the file reads without ambiguity: every mode lists its output path, its sections and its questions; no mode asks the user anything the skill could already know.

## Done when
- `skills/docs/SKILL.md` exists with valid frontmatter and the five modes.
- Each mode names its output file, skeleton sections and the interview scope per section.
- The existing-file rule (overwrite, merge, abort) and the one-question-per-call rule are stated once and apply to all modes.
- No other file in the repo changed by this spec's implementation.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-11-28 | spec | Decision: one skill or four: one skill `docs`, mode as argument | |
| 2026-11-28 | spec | Decision: location: `skills/docs/SKILL.md` (plugin skill, not `.claude/skills/`) | |
| 2026-11-28 | spec | Decision: content source: interview only, no repo scan | |
| 2026-11-28 | spec | Decision: document structure: fixed section skeleton per mode, kept in the skill | |
| 2026-11-28 | spec | Decision: architecture skeleton: light set + diagrams (layers and dependencies, system context) | |
| 2026-11-28 | spec | Decision: code-quality skeleton: light set | |
| 2026-11-28 | spec | Decision: deploy skeleton: light set | |
| 2026-11-28 | spec | Decision: git-rules sections: Commits, PRs, worktrees/branches, Docs (docs pointers only, no skills list) | |
| 2026-11-28 | spec | Decision: existing file: always ask overwrite, merge or abort (CLAUDE.md and docs/*.md alike) | |
| 2026-11-28 | spec | Decision: document language: asked at the start of the run | |
| 2026-11-28 | spec | Decision: `all` mode exists; no-argument picker is a multiSelect over the four documents | |
| 2026-11-28 | spec | Decision: `init` skill dropped; `docs` creates `docs/` and `CLAUDE.md` itself | IDEA.md still lists `init`: update it separately |
| 2026-11-28 | implementation | Decision: workspace: feature branch | `feature/01-docs-skill` from `main` |
| 2026-11-28 | implementation | Step 1 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 2 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 3 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 4 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 5 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 6 done | skills/docs/SKILL.md |
| 2026-11-28 | implementation | Step 7 done: ambiguities fixed (picker pause rule, language default, docs existence check, abort in `all`, project name) | skills/docs/SKILL.md |
| 2026-11-29 | rework | Decision: mode `claude-rules` renamed `git-rules`; all documents (incl. git rules, no more `CLAUDE.md`) written under `.ai-flow/docs/` | skills/docs/SKILL.md |
