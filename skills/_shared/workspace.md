# Where the code is

Shared rule for the audit skills (`review`, `test`, `security`). The skill names what it leaves out of the scope.

No question. Read the plain row `Decision: workspace` of the task's `implement/log.md` (the copy in the task folder the user gave). Its Result says where the work is:

- **`worktree <path> (<branch>)`**: the code, git (`git -C <path>`) and the task folder (`<path>/.ai-flow/tasks/<NN-name>/`, with its `implement/log.md` and every report) are all in the worktree. Read and write there; the copy of the task folder in the main checkout is stale. A worktree row without a path (written by an older version): find the branch with `git worktree list --porcelain`; no single match: say so and stop.
- **Any other Result** (`feature branch <branch>`, `current branch <branch>`, a plain branch name), **no row or no log** (including `New task`): the current checkout.
- **A recorded worktree path that does not exist**: say so and stop. Never fall back to the main checkout, it holds the wrong code.

If the recorded branch is not the one checked out where the skill reads, say so in one line before the audit starts. Files that `implement/log.md` lists as pre-existing uncommitted work are left out of the scope unless a path names them.

The default scope depends on the base:

- **Since base.** The log has a plain row `base: <sha>` and the SHA is an ancestor of `HEAD` in the workspace (`git merge-base --is-ancestor <sha> HEAD`): everything that changed since the base, which is `git diff <sha>` of the workspace (committed since the base, staged and unstaged) plus the untracked files from `git status --short`. The round row says `scope: since base`.
- **Uncommitted.** No `base:` row, no task folder, or no log: `git status --short` plus `git diff` of the workspace: staged, modified and untracked files. The round row says `scope: uncommitted`.
- **Base not an ancestor** (rebase, amend, reset): say so in one line, then use the uncommitted scope. Never ask.
