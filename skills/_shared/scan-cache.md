# Scan cache

Shared by `planning` ("Repo scan") and `biz-analysis` ("App scan"). It lets a resumed run reuse a confirmed scan instead of reading the repo again. `<skill>` below is `planning` or `biz-analysis`.

## File

`.ai-flow/internal-state/scans/<task folder name>-<skill>.md`, under the main checkout (`${CLAUDE_PROJECT_DIR}`), also in worktree mode. Create the folders when missing. If `.ai-flow/internal-state/.gitignore` is missing, create it with the lines `*` and `!.gitignore`, so the file never reaches a commit. Write it with the Write tool. Plain text, never a deliverable:

```text
head: <full sha of HEAD>
files:
<one path per line, every file the scan read>
summary:
<the confirmed summary>
```

## Write

After the user confirms the summary, and again after every later confirmation. Not a git repository: write the file without the `head:` line. A greenfield run (`no repo to scan` / `no app to scan`) writes no file.

## Resume

Applies when the task folder already has the scan row (`repo scan done, summary confirmed` / `app scan done, summary confirmed`) and the user chose **Resume** in "Existing log". **Restart** ignores the file and replaces it after the new confirmation.

- **Unchanged.** The file exists, `head:` equals the current `HEAD`, and none of the listed files changed (`git diff --name-only <sha>` plus uncommitted changes, compared with `files:`): use the stored summary. No scan, no question, no new log row.
- **Changed.** `head:` differs from `HEAD`, or a listed file changed: read only the changed listed files and the new files the task now touches, update the summary, show it and ask the same control question (**Confirm (Recommended)** / **Correct**), then write the file again with the new `HEAD` and list.
- **No cache.** The file is missing, has no `head:` line, cannot be read, or the directory is not a git repository: scan in full, as in the skill's "What it reads", and write the file after confirmation.

## Second model

The confirmed summary goes to the second model as before (see [second-model.md](second-model.md)). `planning` also passes the `files:` list, so the second model reads those files and explores only what the list does not cover.
