---
name: checkers
description: Helper skill, not a stage - asks which checks (tests, lint, types) to run and runs each chosen check in its own background subagent, then prints one short result per check (pass, or failures with `file:line`). Takes `--checks tests,lint,types` to skip the question. Finds commands in `.ai-flow/docs/code-quality.md` and the repo, never invents one, never installs a tool, never edits code and writes no file. Use when the user says "checks", "run checks", "run tests, lint and types", "uruchom testy", "uruchom checki", or runs `/ai-flow:checkers`. Run it after `implement` is done: while an `implement` run is not done, a hook blocks it.
---

# checkers - run tests, lint and types in subagents

Helper skill, usable at any time, outside the numbered stages. It asks which checks to run and runs every chosen check in its own background subagent, in parallel, so the main thread is never blocked by a long test run. The main thread only collects the results and prints a short summary.

Invoked as `/ai-flow:checkers [--checks tests,lint,types]`. Run it when `implement` is done: while an `implement` run is not done, a plugin hook blocks checks and this skill.

It asks only with `AskUserQuestion`, **one question per call**, never bundled, with 2-4 concrete options and the recommended one first, marked `(Recommended)`. It never guesses and never asks what the repo or the docs already answer.

It **changes no code and writes no file**: no report, no log, no task folder. The summary is printed only. It never commits, installs a tool, fixes a failure or runs anything that deploys.

## Parameter

- **`--checks <list>`** (optional) = the user already says which checks to run. The list is any subset of `tests`, `lint`, `types`, comma separated. A value outside them: say so and stop. When given, the question below is not asked.
- **Checks named in the text** of the invocation ("run tests and lint") count the same as `--checks`.
- **Workspace path** (optional, passed by a caller) = the directory all commands run in: the feature branch checkout or the worktree. Without it, the current checkout.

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

- the exact command and the working directory (the workspace),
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

A failed check is reported, not fixed. Say that fixing goes through `/ai-flow:planning` and then `/ai-flow:implement`, or that the user can say what to do.
