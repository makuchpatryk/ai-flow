# Rollback of interview questions

Shared by `biz-analysis` and `planning`. The output file is the skill's (`analysis.md` or `plan.md`).

The user can go back at any question by writing in "Other", for example `cofnij do Q5` or `zmień Q5`. Both mean the same single mode: no separate "keep Q5" variant and no dependency analysis.

When the user rolls back to `Q<n>`:

1. Mark `Q<n>` and every later numbered row in the Result column with `superseded by rollback to Q<n>`. Keep the rows in the log; do not delete or rewrite them.
2. Superseded rows no longer count as answers or assumptions. Use only the active rows from then on.
3. Ask the question of `Q<n>` again under the **next free number** (if the highest used was `Q9`, the re-asked question is `Q10`). The interview then goes on with new numbers.
4. If the drafts of the second model or the output file already exist, they are invalid. Discard the drafts; leave an existing output file on disk until the final version replaces it. Redo the drafts after the interview closes again (see [second model](second-model.md)).

Plain control rows (task folder, depth, scan, model choice, the `saved` row) are outside rollback and stay as they are.

Recognise a rollback only when the wording is clearly one (`cofnij`, `zmień`, `wróć do`, `back to` plus a `Q` number). If the wording is unclear, ask one control question about what the user meant (roll back to which Q, or answer the current question with this text).
