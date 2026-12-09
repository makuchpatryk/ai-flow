# Claude Code Guidelines for ai-flow

## Commits

- **Follow Conventional Commits**
- **One line only:** subject line, short (≤50 chars), imperative mood, no body
- **No co-author line** — skip `Co-Authored-By: ...`
- **Ask where to commit, every time**: before any commit ask whether to commit on `main` or on a dedicated branch (suggest a name such as `fix/<task>`). Never pick a branch or `main` on your own

Examples:
- `feat: add review skill`
- `fix: keep ticks on resume`

## Pull requests

- **No Claude attribution in PR descriptions.** Never add the "🤖 Generated with [Claude Code]" footer or any other Claude Code credit line when opening a PR with `gh pr create`. Body is the content only
- **Connect the GitHub issue.** Every PR links its issue in the body with a closing keyword on its own line (`Closes #<n>`). If the work has no issue or the right one is unclear, ask the user; never guess the number


## Git worktrees

- **Ask where to work, every run**: implementation asks whether to work on a feature branch (`feature/<task-name>`, created from the current `HEAD`), in its own git worktree (`.claude/worktrees/<task-name>` on branch `feature/<task-name>`, created from the current `HEAD`; main checkout untouched) or on the current branch; `<task-name>` = spec file name without `.md`. Review does not ask: it reads the workspace from `Decision: workspace` in `implementation/log.md`. Never assume. If the directory is not a git repository, skills work in place and say so
