---
name: checkers
description: Helper, not a stage: runs the chosen checks (tests, lint, types), each in a background subagent, and prints pass or failures with `file:line`. Never edits code. Use for "run tests", "run lint", "run the checks" or `/ai-flow:checkers`. A hook blocks it while `implement` runs.
---

# checkers - run tests, lint and types in subagents

Helper skill, usable at any time, outside the numbered stages. It asks which checks to run and runs every chosen check in its own background subagent, in parallel, so the main thread is never blocked by a long test run. The main thread only collects the results and prints a short summary.

Invoked as `/ai-flow:checkers [<task folder>] [--checks tests,lint,types]`. Run it when `implement` is done: while an `implement` run is not done, a plugin hook blocks checks and this skill.

It asks only with `AskUserQuestion`, **one question per call**, never bundled, with 2-4 concrete options and the recommended one first, marked `(Recommended)`. It never guesses and never asks what the repo or the docs already answer.

It **changes no code and writes no file**: no report, no log, no task folder. The summary is printed only. It never commits, installs a tool, fixes a failure or runs anything that deploys.

## Parameter

- **`--checks <list>`** (optional) = the user already says which checks to run. The list is any subset of `tests`, `lint`, `types`, comma separated. A value outside them: say so and stop. When given, the question below is not asked.
- **Checks named in the text** of the invocation ("run tests and lint") count the same as `--checks`.
- **Task folder** `.ai-flow/tasks/NN-name/` (optional) = run in that task's workspace. Read the plain row `Decision: workspace` of its `implement/log.md`: `worktree <path> (<branch>)` = the workspace is `<path>`; a worktree row without a path (older version) = find the branch with `git worktree list --porcelain`, no single match = say so and stop; any other Result or no row = the current checkout. A recorded worktree path that does not exist: say so and stop, never fall back to the main checkout (it holds the wrong code).
- **Workspace path** (optional, passed by a caller) = the directory all commands run in. It wins over the task folder. Without a task folder and without it: the current checkout.

Before the question print one line `workspace: <path>` (the current directory when it is the current checkout), so the user sees where the checks run. This is output, not a file.

## Question

Unless the list is already known, ask one `AskUserQuestion` with `multiSelect`: `Tests`, `Lint`, `Types`. Choosing none is valid: run nothing and print `checks not run (none chosen)`. A check is never run without this answer or the parameter.

## Commands

For each chosen check, in this order:

1. `.ai-flow/docs/code-quality.md`.
2. The repo: `Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml`, CI config and similar.
3. Neither names one: ask one question for the command ("Other"), or skip that check and report `check skipped: <name>, no command`.

Never invent a command and never install a tool. A missing tool is reported and the check is skipped.

All commands are resolved **by the main thread, before any subagent starts**. Subagents never ask the user anything.

## Splitting tests

`Tests` is one subagent, unless the project's own config shows separate suites: monorepo packages or workspaces, separate test scripts or directories such as `test:unit` and `test:integration`. Then each suite gets its own subagent. A single test command is never split by guessing.

## Subagents

Start every subagent in **one call** (several `Agent` calls in the same response), each with `run_in_background`, no `model` override (they use the session model). One subagent per chosen check (and per test suite). Each prompt contains:

- the exact command and the working directory (the workspace, as an absolute path; the command runs as `cd <workspace> && <command>`),
- the rules: run only that command; change nothing; install nothing; do not retry, "fix" or re-run with other flags,
- the answer format: `pass`, or `fail` with every problem as `file:line: <message>` (the tool's own message, trimmed). When the tool prints no `file:line`, write `file:line: n/a` and the message. A command that cannot start (missing tool, crash, timeout) is `error: <reason>`, never `pass`.

Do not poll. The harness notifies the main thread when each subagent ends; collect the answers as they come.

## Result

When every subagent has answered, print one short block per check (per suite for split tests):

```text
checks
  Tests (<suite>)  pass
  Lint             fail
    src/a.ts:12: <message>
    src/b.ts:40: <message>
  Types            error: <reason>
```

Then one line: `checks: <n> pass, <n> fail, <n> error, <n> skipped`, followed by the `check skipped: <name>, no command` lines when any.

A failed check is reported, not fixed. Say that a small fix can go as one step with `/ai-flow:implement <task folder> "<check and file:line>"`, a larger one through `/ai-flow:planning` and then `/ai-flow:implement`, or that the user can say what to do.
