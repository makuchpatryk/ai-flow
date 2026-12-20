# Fix step in an existing task

The short path for a small fix (a typo, a type error that `checkers` found): `/ai-flow:implement <task folder> "<description>"`, where the folder is an existing one under `.ai-flow/tasks/`. It adds one step to the task with no `planning`. No plan is read and no plan file is written.

- **No new folder, no plan file.** The folder is the one given. Nothing is written to `tech-analysis/`. Add the plain row `fix step: <description>`, then run the description as one step as in "Description is one step": `S<n> started: <description>` and `S<n> done`, with the next free `S<n>` across the whole log, ticked in the log only.
- **Plan it first.** The check of "Description is one step" applies: if the description clearly needs several steps or has open decisions, ask **Plan it first (Recommended)** / **Do it as one step**.
- **Start questions.** Only **Stops** is asked. "Which plan" and "New task folder" do not apply.
- **Workspace.** Read `Decision: workspace` from the log of the given folder (the main checkout copy, as in Resume) and continue in that workspace without asking. Ask the workspace question only when the log has no such row.
- **Lock and checks.** As in every run: the lock is written, checks are blocked and the lock is released in "Finish".
- **Finish.** Print only `/ai-flow:checkers <task folder>`, then `/ai-flow:commit-pr <task folder>`, with the one-sentence `/clear` note. `review`, `test` and `security` run only if the user asks.
