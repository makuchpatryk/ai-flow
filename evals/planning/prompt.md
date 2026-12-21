---
max_turns: 60
timeout_seconds: 900
allowed_tools: [Skill, Read, Glob, Grep, Write, Agent]
---

Run /ai-flow:planning with this description: "Add a `farewell(name)` function to `src/greet.js` that returns `Goodbye, <name>!` (and `Goodbye, stranger!` for an empty name), with tests in `test/greet.test.js`."

Answers to the questions, so you do not need to ask them: depth Light; new task folder `.ai-flow/tasks/01-farewell/` (the recommended name); the docs exist, so no docs check; the repo scan summary is confirmed; the plan follows the existing pattern of `greet` (same file, same export style, `node --test`), with no new dependency, no configuration and no deploy; edge cases are the empty name and a missing argument; one risk: none; heavy checks for the `test` stage: none; no second model (skip it); write the plan now.

Write only the task folder files (`tech-analysis/plan.md` and `tech-analysis/log.md`). Do not change any code, do not commit and do not push. Do not start implementing.
