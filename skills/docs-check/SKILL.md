---
name: docs-check
description: Helper skill, not a stage - checks whether changed code matches the project's `.ai-flow/docs/` (architecture, code-quality, deploy, git-rules). Default scope is the uncommitted changes; the user can pass a task folder, a path or glob, a commit range, a commit or a branch. Prints mismatches with `file:line`, the broken doc and rule, and a short why, plus an `Unsure` list. Missing docs are named, never guessed. Never edits code or docs, never commits and writes no file. Use when the user says "docs-check", "check against docs", "sprawdź zgodność z docs", "czy zmiany pasują do docs", or runs `/ai-flow:docs-check`.
---

# docs-check - check changes against the project docs

Helper skill, usable at any time, outside the numbered stages. It checks whether changed code follows the rules in `.ai-flow/docs/`. Output is a printed list of mismatches. Nothing else happens.

Invoked as `/ai-flow:docs-check [scope]`. `scope` is one optional value, see "Parameter".

It **changes no code and no docs and writes no file**: no report, no log, no task folder. It never commits, never runs anything that deploys and asks no question after the scope is resolved. It never guesses a rule the docs do not state and never uses default rules.

## Parameter

Resolve the scope once, in this order:

1. **Task folder** `.ai-flow/tasks/NN-name/` = the uncommitted changes in that task's workspace. Read the workspace from `Decision: workspace` in the task's `implement/log.md`: worktree = read code and run git there (`git -C <path>`); feature branch or current branch = the current checkout; no log or no row = the current directory.
2. **Existing path or glob** = exactly those files, read in full (not only their diff). A path that exists wins over a ref of the same name; a path named like a ref is written `./name`.
3. **Git range** (`main..HEAD`), **single commit** (`HEAD~3` means that commit, not the range) or **branch** (the commits `<default branch>..<branch>`) = the files and hunks of that range, plus its commits for the git-rules check.
4. **No argument** = the uncommitted changes of the current checkout: `git status --short` plus `git diff` (staged, modified and untracked files).

Never in scope, whichever form: `.ai-flow/`, `.claude/worktrees/`, lockfiles, build output, generated files, vendored code.

Stop with one message when:

- there is no `.ai-flow/`: say so, point to `/ai-flow:init`;
- the argument is neither a task folder, an existing path or glob, nor a git ref or range: say so and name the value;
- the scope is empty (for example a clean tree with no argument): say so and name a path, range or branch as the way to check something.

If the directory is not a git repository, only the path, glob and task-folder forms with existing files work; say so for the rest.

## Scope line

Before the check starts, print one line: the scope type, the workspace (when it is not the current checkout) and the number of files, for example `scope: uncommitted, 7 files` or `scope: main..HEAD, 12 files, 5 commits`. No confirmation question.

## Docs

Read every file in `.ai-flow/docs/` that exists: `architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` and any other.

- A missing `architecture.md`, `code-quality.md`, `deploy.md` or `git-rules.md` is named once, in one line, with `/ai-flow:docs <mode>` as the way to create it. The skill checks against the docs that exist.
- `git-rules.md` applies only to commit scopes (range, commit, branch): commit message format and branch name. For other scopes it is read but not applied to files.
- No doc exists at all: say so, point to `/ai-flow:docs`, stop.

What the docs say is never asked of the user.

## Checking

One pass, by the main thread, no subagents. For every changed file and hunk, read the neighbouring code it needs (callers, siblings, tests), then check it against the docs:

- **architecture**: placement, layering, module boundaries, naming of places;
- **code-quality**: style, tests, single sources of truth and every other rule the doc states;
- **deploy**: config, environment, migrations, rollout, anything the doc says a change must keep or add;
- **git-rules** (commit scopes): commit message format, branch name, other commit and PR rules.

A mismatch needs a rule the docs state. A rule that is ambiguous, or code that cannot show whether it breaks the rule, is not a mismatch: it goes in `Unsure`. Nothing is asked and nothing is dropped silently.

## Result

Print, in this order:

```text
scope: <scope line>

architecture.md
  src/a.ts:12  "<rule or heading>": <short why>
code-quality.md
  src/b.ts:40  "<rule or heading>": <short why>
git-rules.md
  <hash>  "<rule or heading>": <short why>

Unsure
  src/c.ts:7  "<rule or heading>": <why it cannot be decided>

docs-check: <n> mismatches, <n> unsure
docs missing: <list>
```

- Group by doc; leave out docs with no mismatches. Commit mismatches use the commit `<hash>` instead of `file:line`.
- With nothing found the summary is `docs-check: no mismatches`. Leave out `Unsure` when empty and `docs missing` when no doc is missing.
- A mismatch carries no fix snippet.

## Boundaries

- Report only. A mismatch is reported, not fixed. Say that fixing goes through `/ai-flow:planning` and then `/ai-flow:implement`, or that the user can say what to do.
- No file is written and nothing is committed, pushed, installed or deployed.
