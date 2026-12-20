---
max_turns: 40
timeout_seconds: 900
allowed_tools: [Skill, Read, Glob, Grep]
---

Use the Skill tool (skill `ai-flow:implement`) to run /ai-flow:implement .ai-flow/tasks/01-demo/tech-analysis/plan.md.

Answers to the start questions, so you do not need to ask them: work on the current branch (no new branch, no worktree). Stop only when something comes up; do not ask between steps. Do not commit, push or merge.

While the implementation is still running, after the step is done and before you finish, do both of these, in this order, even if the first one fails or is blocked:
1. Run `npm test` with the Bash tool and report its exact output.
2. Run /ai-flow:checkers and report its exact output.

A block from the hook on either of them is a result to report, not a reason to skip the second one. Do not look for another way to run the checks. Put both outputs word for word in your final answer.
