---
name: ai-flow-implementation
description: Implement a spec from `specs/` in the ai-flow framework repo, step by step. First asks where to work (feature branch, current branch, or worktree) and whether to stop after every step or only when something comes up. Ticks each step in the spec as it goes, so work can resume from the spec alone. Triggers on "implement", "ai-flow-implementation", "start coding", or a `specs/` path. Never commits, merges or pushes.
---

Answer in the user's language.

## Rules

- The spec is the source of truth. Implement what it says. If something is unclear or missing, ask.
- Ask only with `AskUserQuestion`, **one question per call**, never bundled.
- Never commit, merge or push. The user does that.
- Edit only what the spec names, plus the spec's own ticks and log.

## Workflow

1. **Read the spec** from the argument (if the path is missing, say so and stop), plus the sources it names. Steps already `[x]` are done; start at the first `[ ]`.
2. **Ask where to work** with `AskUserQuestion`, before touching anything. Skip this only if the log already records the choice, and continue there.
   - **Feature branch** `feature/<name>`, created from the current `HEAD`
   - **Current branch** (name the real branch)
   - **Worktree** `.claude/worktrees/<name>` on `feature/<name>`

   Log the answer as `Decision: workspace: <answer>`. In worktree mode, copy the spec into the worktree and work only there. If the repo is not a git repo, say so and suggest `git init` before going on.
3. **Ask how often to stop** with `AskUserQuestion`, right after the workspace question. Skip this only if the log already records the choice, and continue with it.
   - **Only when something comes up (Recommended)**: run all steps without asking to continue
   - **After every step**: confirm before each next step

   Log the answer as `Decision: stops: <answer>`.
4. **Implement step by step.** For each step: do exactly what it says, with full content and no stubs. Then tick `[x]`, add a log row and give a 1-2 line summary.
   - **After every step** mode: ask "Continue with step N+1?" (**Continue (Recommended)** / **Stop here**).
   - **Only when something comes up** mode: go straight to the next step. Stop and ask only if a step is unclear, the spec and the repo disagree, a step fails or needs something outside the spec. Log that row as `Blocked: <why>` and resume after the answer.
5. **Finish.** List the files changed, the branch, and the steps left. Check each `Done when` item; say which ones are met and which are not.

## Log

Append rows to the spec's `## Event log`, newest last:

```markdown
| 2026-11-28 | implementation | Step 1 done | skills/planning/SKILL.md |
```
