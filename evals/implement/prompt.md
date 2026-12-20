---
max_turns: 40
timeout_seconds: 900
allowed_tools: [Skill, Read, Glob, Grep]
---

Use the Skill tool (skill `ai-flow:implement`) to run /ai-flow:implement .ai-flow/tasks/01-demo/tech-analysis/plan.md.

Answers to the start questions, so you do not need to ask them: work on the current branch (no new branch, no worktree). Stop only when something comes up; do not ask between steps. Do not run tests, lint or type checks. Do not commit, push or merge.
