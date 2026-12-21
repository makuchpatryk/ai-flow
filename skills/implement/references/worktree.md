# Worktree mode: rows and copy

Read only when the workspace is a worktree (new or reused). The worktree is created as in "Workspace" of SKILL.md.

- **Rows first.** The `Decision: workspace` row, with the path, and the row `base: <sha>` are written to the main checkout log **before** the copy, so every other skill finds the worktree from the task folder it is given, and both copies of the log have both rows.
- **Copy.** Copy the **whole** task folder (`.ai-flow/tasks/<NN-name>/`: every stage folder, every `log.md`, `fix-*.md`, `design/`) and the **missing** files of `.ai-flow/docs/` into the same relative paths of the worktree. Never copy `.ai-flow/internal-state/`: the lock stays in the main checkout, where the hook reads it.
- **Source of truth.** From here the worktree is the workspace for the code and for the task folder: the source file, `implement/log.md` and every later row live in the worktree copies, and the copies in the main checkout stay stale until the branch is merged.
- **Reused worktree.** Files that already exist in it win and are not overwritten; copy only the missing ones and say in one line which copy is used.
