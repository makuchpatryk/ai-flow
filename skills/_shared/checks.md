# Running checks

Shared rule for `checkers`, `review`, `test` and `security`. Every check (tests, lint, types, coverage, scanners) runs in a background subagent, never in the foreground of the main thread, so raw tool output stays out of the main context. The calling skill keeps its own question (which checks to run), its log rows and its findings; this file only says how a chosen check is run.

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

Start every subagent in **one call** (several `Agent` calls in the same response), each with `run_in_background` and `model: haiku`: running a command and copying `file:line` needs no large model. One subagent per chosen check (and per test suite). Each prompt contains:

- the exact command and the working directory (the workspace, as an absolute path; the command runs as `cd <workspace> && <command>`),
- the rules: run only that command; change nothing; install nothing; do not retry, "fix" or re-run with other flags; never put a secret value in the answer,
- the answer format: `pass`, or `fail` with every problem as `file:line: <message>` (the tool's own message, trimmed). When the tool prints no `file:line`, write `file:line: n/a` and the message. A command that cannot start (missing tool, crash, timeout) is `error: <reason>`, never `pass`.

For Coverage the answer lists only uncovered lines or branches in the files of the scope, as `file:line: <message>`. For a scanner it lists only hits, as `file:line: <rule or advisory>` (`n/a` for a dependency advisory: the package and version instead).

Do not poll. The harness notifies the main thread when each subagent ends; collect the answers as they come.

## In an audit

Start the subagents right after the checks answers (after the inputs are read), go on reading the code, and collect every answer **before** the findings are written. An `error` is logged as `checks: <name> error`, a `fail` as `checks: <name> fail`, a `pass` as `checks: <name> pass`.
