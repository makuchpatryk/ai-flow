# Stage log

Shared rule for the `log.md` of every stage. The skill's own "Log" section names the file, the stage name, its key events and an example row.

## Table

```markdown
| Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- |
| 2026-12-03 10:15 | <stage> | <event> | <result> |
```

- Date and time as `YYYY-MM-DD HH:MM`. Stage is the stage name the skill gives.
- Create the file with the header and separator when the first row is written.
- Write each row right after its event (for a question, right after the answer is given), so an interrupted run can resume. Rows are never batched.
- Ids of questions, steps and findings (`Q<n>`, `S<n>`, `R<n>`, `TST<n>`, `SEC<n>`) are part of the event text. The row itself has no id and no other log is read to write it.
- Plain rows only for the key events the skill lists.
- An existing log is appended to, never overwritten. Rows are never deleted or rewritten; a superseded row only gets a note in its Result column.

## Old logs

A log written with the older 5-column header (an `Id` column before `Date and time`) keeps its layout and is not migrated. Append new rows in that file's own layout and leave the `Id` cell empty. New logs always use the 4-column table above.
